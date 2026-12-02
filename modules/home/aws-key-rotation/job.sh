#!/usr/bin/env bash
# Rotate one AWS profile's access key when due. Run by launchd (see default.nix), which provides:
#   JOB_NAME PROFILE LOG_ROOT STATE_ROOT RETENTION_DAYS ANCHOR_DATE CADENCE_UNIT CADENCE_VALUE
# To test by hand, export those variables first.
set -euo pipefail

: "${JOB_NAME:?} ${PROFILE:?} ${LOG_ROOT:?} ${STATE_ROOT:?} ${RETENTION_DAYS:?}"
: "${ANCHOR_DATE:?} ${CADENCE_UNIT:?} ${CADENCE_VALUE:?}"

JOB_LOG_DIR="$LOG_ROOT/$JOB_NAME"
        JOB_STATE_DIR="$STATE_ROOT/jobs"
        LOCK_ROOT="$STATE_ROOT/locks"
        LOCK_DIR="$LOCK_ROOT/$JOB_NAME.lock"
        STATE_FILE="$JOB_STATE_DIR/$JOB_NAME.json"
        AUDIT_FILE="$JOB_LOG_DIR/audit.jsonl"

        mkdir -p "$JOB_LOG_DIR" "$JOB_STATE_DIR" "$LOCK_ROOT"
        chmod 700 "$LOG_ROOT" "$JOB_LOG_DIR" "$STATE_ROOT" "$JOB_STATE_DIR" "$LOCK_ROOT" 2>/dev/null || true

        RUN_STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
        RUN_LOG="$JOB_LOG_DIR/run-$RUN_STAMP.log"
        : >"$RUN_LOG"

        sanitize_stream() {
          sed -E \
            -e 's/(aws_secret_access_key[[:space:]]*=[[:space:]]*).*/\1[REDACTED]/I' \
            -e 's/(AWS_SECRET_ACCESS_KEY[[:space:]]*=[[:space:]]*).*/\1[REDACTED]/I' \
            -e 's/(SecretAccessKey[[:space:]]*[:=][[:space:]]*).*/\1[REDACTED]/I'
        }

        audit() {
          local event="$1"
          local status="$2"
          local message="$3"
          local data="${4:-{}}"

          if ! jq -nc \
            --arg timestamp "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
            --arg job "$JOB_NAME" \
            --arg profile "$PROFILE" \
            --arg event "$event" \
            --arg status "$status" \
            --arg message "$message" \
            --arg dataRaw "$data" \
            '{
              timestamp: $timestamp,
              job: $job,
              profile: $profile,
              event: $event,
              status: $status,
              message: $message,
              data: (
                ($dataRaw | fromjson?)
                // (
                  if ($dataRaw | length) == 0
                  then {}
                  else { raw: $dataRaw, encoding: "raw-string" }
                  end
                )
              )
            }' >>"$AUDIT_FILE"
          then
            printf '%s\n' "Audit serialization failed for event=$event status=$status" >>"$RUN_LOG" || true
          fi
        }

        prune_old_logs() {
          if [[ "$RETENTION_DAYS" -lt 1 ]]; then
            return
          fi
          find "$JOB_LOG_DIR" -type f -name 'run-*.log' -mtime +"$RETENTION_DAYS" -delete || true
        }

        if ! mkdir "$LOCK_DIR" 2>/dev/null; then
          audit "skipped_locked" "info" "A previous invocation is still running."
          exit 0
        fi

        TMP_DIR="$(mktemp -d "$JOB_STATE_DIR/tmp.$JOB_NAME.XXXXXX")"
        cleanup() {
          rm -rf "$LOCK_DIR" "$TMP_DIR"
        }
        trap cleanup EXIT

        DUE_INFO_FILE="$TMP_DIR/due-info.json"
        if ! python3 - "$STATE_FILE" "$ANCHOR_DATE" "$CADENCE_UNIT" "$CADENCE_VALUE" >"$DUE_INFO_FILE" <<'PY'
import calendar
import datetime
import json
import os
import sys

state_file, anchor_date, cadence_unit, cadence_value = sys.argv[1:]
cadence_value = int(cadence_value)
today = datetime.date.today()

def add_months(date_obj, months):
    month_index = date_obj.month - 1 + months
    year = date_obj.year + (month_index // 12)
    month = month_index % 12 + 1
    day = min(date_obj.day, calendar.monthrange(year, month)[1])
    return datetime.date(year, month, day)

base_source = "anchor"
base_date_str = anchor_date

if os.path.exists(state_file):
    try:
        with open(state_file, "r", encoding="utf-8") as fp:
            state = json.load(fp)
        previous = state.get("lastSuccessfulRotationDate")
        if previous:
            base_date_str = previous
            base_source = "state"
    except Exception:
        pass

base_date = datetime.date.fromisoformat(base_date_str)
if cadence_unit == "days":
    next_due = base_date + datetime.timedelta(days=cadence_value)
else:
    next_due = add_months(base_date, cadence_value)

result = {
    "today": today.isoformat(),
    "baseDate": base_date.isoformat(),
    "baseSource": base_source,
    "cadenceUnit": cadence_unit,
    "cadenceValue": cadence_value,
    "nextDueDate": next_due.isoformat(),
    "due": today >= next_due,
}
print(json.dumps(result))
PY
        then
          audit "schedule_error" "error" "Failed to evaluate rotation cadence."
          printf '%s\n' "Failed to evaluate rotation cadence for $PROFILE." >>"$RUN_LOG"
          exit 1
        fi

        audit "run_invoked" "info" "Rotation check started." "$(cat "$DUE_INFO_FILE")"

        if [[ "$(jq -r '.due' "$DUE_INFO_FILE")" != "true" ]]; then
          next_due="$(jq -r '.nextDueDate' "$DUE_INFO_FILE")"
          printf '%s\n' "Not due. Next due date: $next_due" >>"$RUN_LOG"
          audit "skipped_not_due" "info" "Rotation skipped because cadence is not yet due." "$(cat "$DUE_INFO_FILE")"
          prune_old_logs
          exit 0
        fi

        audit "run_started" "info" "Rotation is due and execution is starting." "$(cat "$DUE_INFO_FILE")"

        PRE_KEYS_FILE="$TMP_DIR/pre-keys.json"
        if aws --profile "$PROFILE" iam list-access-keys --output json >"$PRE_KEYS_FILE" 2>>"$RUN_LOG"; then
          audit "pre_snapshot_captured" "info" "Captured pre-rotation key snapshot."
        else
          printf '{}' >"$PRE_KEYS_FILE"
          audit "pre_snapshot_failed" "warning" "Failed to capture pre-rotation key snapshot."
        fi

        ROTATE_OUTPUT_FILE="$TMP_DIR/rotate-output.log"
        set +e
        aws-rotate-key -profile "$PROFILE" -y 2>&1 | sanitize_stream | tee -a "$RUN_LOG" >"$ROTATE_OUTPUT_FILE"
        rotate_exit=${PIPESTATUS[0]}
        set -e

        while IFS= read -r line; do
          if [[ "$line" =~ ^Created[[:space:]]access[[:space:]]key:[[:space:]]([A-Z0-9]+)$ ]]; then
            access_key_id="${BASH_REMATCH[1]}"
            audit "key_created" "info" "Access key created." "$(jq -nc --arg accessKeyId "$access_key_id" '{accessKeyId: $accessKeyId}')"
          elif [[ "$line" =~ ^Deleted[[:space:]]old[[:space:]]access[[:space:]]key:[[:space:]]([A-Z0-9]+)$ ]]; then
            access_key_id="${BASH_REMATCH[1]}"
            audit "key_deleted" "info" "Old access key deleted." "$(jq -nc --arg accessKeyId "$access_key_id" '{accessKeyId: $accessKeyId}')"
          elif [[ "$line" =~ ^Deleted[[:space:]]access[[:space:]]key:[[:space:]]([A-Z0-9]+)$ ]]; then
            access_key_id="${BASH_REMATCH[1]}"
            audit "key_deleted" "info" "Access key deleted." "$(jq -nc --arg accessKeyId "$access_key_id" '{accessKeyId: $accessKeyId}')"
          elif [[ "$line" =~ ^Deactivated[[:space:]]old[[:space:]]access[[:space:]]key:[[:space:]]([A-Z0-9]+)$ ]]; then
            access_key_id="${BASH_REMATCH[1]}"
            audit "key_deactivated" "info" "Old access key deactivated." "$(jq -nc --arg accessKeyId "$access_key_id" '{accessKeyId: $accessKeyId}')"
          fi
        done <"$ROTATE_OUTPUT_FILE"

        if [[ "$rotate_exit" -ne 0 ]]; then
          audit "run_failed" "error" "aws-rotate-key exited with an error." "$(jq -nc --arg exitCode "$rotate_exit" '{exitCode: (($exitCode | tonumber?) // $exitCode)}')"
          prune_old_logs
          exit "$rotate_exit"
        fi

        POST_KEYS_FILE="$TMP_DIR/post-keys.json"
        if aws --profile "$PROFILE" iam list-access-keys --output json >"$POST_KEYS_FILE" 2>>"$RUN_LOG"; then
          audit "post_snapshot_captured" "info" "Captured post-rotation key snapshot."
        else
          printf '{}' >"$POST_KEYS_FILE"
          audit "post_snapshot_failed" "warning" "Failed to capture post-rotation key snapshot."
        fi

        SNAPSHOT_EVENTS_FILE="$TMP_DIR/snapshot-events.jsonl"
        python3 - "$PRE_KEYS_FILE" "$POST_KEYS_FILE" >"$SNAPSHOT_EVENTS_FILE" <<'PY'
import json
import sys

pre_path, post_path = sys.argv[1:]

def load(path):
    try:
        with open(path, "r", encoding="utf-8") as fp:
            payload = json.load(fp)
        return {entry["AccessKeyId"]: entry for entry in payload.get("AccessKeyMetadata", [])}
    except Exception:
        return {}

pre = load(pre_path)
post = load(post_path)

for key_id, key_data in post.items():
    if key_id not in pre:
        print(json.dumps({
            "event": "key_created_snapshot",
            "accessKeyId": key_id,
            "status": key_data.get("Status"),
            "createDate": key_data.get("CreateDate"),
        }))

for key_id in pre:
    if key_id not in post:
        print(json.dumps({
            "event": "key_deleted_snapshot",
            "accessKeyId": key_id,
        }))

for key_id, key_data in post.items():
    if key_id in pre:
        previous_status = pre[key_id].get("Status")
        current_status = key_data.get("Status")
        if previous_status != current_status:
            print(json.dumps({
                "event": "key_status_changed_snapshot",
                "accessKeyId": key_id,
                "oldStatus": previous_status,
                "newStatus": current_status,
            }))
PY

        while IFS= read -r event_json; do
          [[ -z "$event_json" ]] && continue
          event_name="$(jq -r '.event' <<<"$event_json")"
          audit "$event_name" "info" "Snapshot-derived key lifecycle event." "$event_json"
        done <"$SNAPSHOT_EVENTS_FILE"

        last_success_date="$(date +%Y-%m-%d)"
        last_success_timestamp="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
        state_tmp="$TMP_DIR/state.json"
        jq -nc \
          --arg job "$JOB_NAME" \
          --arg profile "$PROFILE" \
          --arg lastSuccessfulRotationDate "$last_success_date" \
          --arg lastSuccessfulRotationAt "$last_success_timestamp" \
          --arg cadenceUnit "$CADENCE_UNIT" \
          --arg cadenceValue "$CADENCE_VALUE" \
          '{
            job: $job,
            profile: $profile,
            lastSuccessfulRotationDate: $lastSuccessfulRotationDate,
            lastSuccessfulRotationAt: $lastSuccessfulRotationAt,
            cadence: {
              unit: $cadenceUnit,
              value: (($cadenceValue | tonumber?) // $cadenceValue)
            }
          }' >"$state_tmp"
        mv "$state_tmp" "$STATE_FILE"

        audit "run_finished" "info" "Rotation completed successfully." "$(jq -nc --arg stateFile "$STATE_FILE" '{stateFile: $stateFile}')"
        prune_old_logs
