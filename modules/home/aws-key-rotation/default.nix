{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    concatMapStringsSep
    escapeShellArg
    filterAttrs
    flatten
    mapAttrs
    mapAttrs'
    mapAttrsToList
    mkEnableOption
    mkIf
    mkOption
    nameValuePair
    optionalString
    types
    ;
  inherit (lib.strings) toIntBase10;

  cfg = config.services.awsKeyRotation;
  stateRoot = "${config.home.homeDirectory}/.local/state/aws-key-rotation";

  calendarIntervalEntryType = types.submodule {
    options = {
      Minute = mkOption {
        type = types.nullOr (types.ints.between 0 59);
        default = null;
        description = "Minute (0-59). Null means wildcard.";
      };

      Hour = mkOption {
        type = types.nullOr (types.ints.between 0 23);
        default = null;
        description = "Hour (0-23). Null means wildcard.";
      };

      Day = mkOption {
        type = types.nullOr (types.ints.between 1 31);
        default = null;
        description = "Day of month (1-31). Null means wildcard.";
      };

      Weekday = mkOption {
        type = types.nullOr (types.ints.between 0 7);
        default = null;
        description = "Weekday (0-7, where 0 and 7 are Sunday). Null means wildcard.";
      };

      Month = mkOption {
        type = types.nullOr (types.ints.between 1 12);
        default = null;
        description = "Month (1-12). Null means wildcard.";
      };
    };
  };

  parseTimeOrNull =
    value:
    let
      match = builtins.match "^([01][0-9]|2[0-3]):([0-5][0-9])$" value;
    in
    if match == null then
      null
    else
      {
        hour = toIntBase10 (builtins.elemAt match 0);
        minute = toIntBase10 (builtins.elemAt match 1);
      };

  mkDailyCalendar =
    value:
    let
      parsed = parseTimeOrNull value;
    in
    if parsed == null then
      [
        {
          Hour = 0;
          Minute = 0;
        }
      ]
    else
      [
        {
          Hour = parsed.hour;
          Minute = parsed.minute;
        }
      ];

  enabledJobs = filterAttrs (_: job: job.enable) cfg.jobs;

  mkJobScript =
    name: job:
    let
      cadenceUnit = if job.rotation.every.days != null then "days" else "months";
      cadenceValue =
        if job.rotation.every.days != null then job.rotation.every.days else job.rotation.every.months;
    in
    pkgs.writeShellApplication {
      name = "aws-key-rotation-${name}";
      runtimeInputs = with pkgs; [
        aws-rotate-key
        awscli2
        coreutils
        findutils
        gnused
        jq
        python3
      ];
      text = ''
        set -euo pipefail

        JOB_NAME=${escapeShellArg name}
        PROFILE=${escapeShellArg job.profile}
        LOG_ROOT=${escapeShellArg cfg.auditLogPath}
        STATE_ROOT=${escapeShellArg stateRoot}
        RETENTION_DAYS=${toString cfg.logRetentionDays}
        ANCHOR_DATE=${escapeShellArg job.rotation.anchorDate}
        CADENCE_UNIT=${escapeShellArg cadenceUnit}
        CADENCE_VALUE=${toString cadenceValue}
      ''
      + builtins.readFile ./job.sh;
    };

  scripts = mapAttrs mkJobScript enabledJobs;

  mkLaunchdAgent =
    name: job:
    let
      schedule =
        if job.launchd.startCalendarInterval != null then
          job.launchd.startCalendarInterval
        else
          mkDailyCalendar job.trigger.time;
    in
    nameValuePair "aws-key-rotation-${name}" {
      enable = true;
      config = {
        Label = "com.${config.home.username}.aws-key-rotation.${name}";
        ProgramArguments = [ "${scripts.${name}}/bin/aws-key-rotation-${name}" ];
        ProcessType = "Background";
        RunAtLoad = job.trigger.runAtLoad;
        StartCalendarInterval = schedule;
        StandardOutPath = "${cfg.auditLogPath}/${name}/launchd-stdout.log";
        StandardErrorPath = "${cfg.auditLogPath}/${name}/launchd-stderr.log";
      };
    };

  jobAssertions = flatten (
    mapAttrsToList (
      name: job:
      let
        cadenceCount =
          (if job.rotation.every.days != null then 1 else 0)
          + (if job.rotation.every.months != null then 1 else 0);
      in
      [
        {
          assertion = !(cfg.enable && job.enable) || cadenceCount == 1;
          message = "services.awsKeyRotation.jobs.${name}: set exactly one of rotation.every.days or rotation.every.months.";
        }
        {
          assertion =
            !(cfg.enable && job.enable)
            || (builtins.match "^[0-9]{4}-[0-9]{2}-[0-9]{2}$" job.rotation.anchorDate != null);
          message = "services.awsKeyRotation.jobs.${name}.rotation.anchorDate must be in YYYY-MM-DD format.";
        }
        {
          assertion =
            !(cfg.enable && job.enable) || job.rotation.every.days == null || job.rotation.every.days > 0;
          message = "services.awsKeyRotation.jobs.${name}.rotation.every.days must be greater than zero when set.";
        }
        {
          assertion =
            !(cfg.enable && job.enable) || job.rotation.every.months == null || job.rotation.every.months > 0;
          message = "services.awsKeyRotation.jobs.${name}.rotation.every.months must be greater than zero when set.";
        }
        {
          assertion =
            !(cfg.enable && job.enable)
            || job.launchd.startCalendarInterval != null
            || builtins.match "^([01][0-9]|2[0-3]):([0-5][0-9])$" job.trigger.time != null;
          message = "services.awsKeyRotation.jobs.${name}.trigger.time must be HH:MM (24-hour clock), or set launchd.startCalendarInterval.";
        }
      ]
    ) cfg.jobs
  );
in
{
  options.services.awsKeyRotation = {
    enable = mkEnableOption "declarative per-profile AWS key rotation jobs";

    logRetentionDays = mkOption {
      type = types.ints.positive;
      default = 90;
      description = "How many days to keep per-run logs before pruning.";
    };

    auditLogPath = mkOption {
      type = types.str;
      default = "${config.home.homeDirectory}/Library/Logs/aws-key-rotation";
      defaultText = ''"''${config.home.homeDirectory}/Library/Logs/aws-key-rotation"'';
      description = "Base directory for job logs and audit files.";
    };

    jobs = mkOption {
      default = { };
      type = types.attrsOf (
        types.submodule {
          options = {
            enable = mkEnableOption "AWS key rotation job" // {
              default = true;
            };

            profile = mkOption {
              type = types.str;
              description = "AWS profile passed to `aws-rotate-key -profile`.";
            };

            rotation = {
              every = {
                days = mkOption {
                  type = types.nullOr types.int;
                  default = null;
                  example = 90;
                  description = "Rotate every N days.";
                };

                months = mkOption {
                  type = types.nullOr types.int;
                  default = null;
                  example = 3;
                  description = "Rotate every N months.";
                };
              };

              anchorDate = mkOption {
                type = types.str;
                example = "2026-01-12";
                description = ''
                  Date of the last known successful rotation in `YYYY-MM-DD` format.
                  When no runtime state exists yet, cadence is computed from this date.
                '';
              };
            };

            trigger = {
              time = mkOption {
                type = types.strMatching "^([01][0-9]|2[0-3]):([0-5][0-9])$";
                default = "03:00";
                example = "01:30";
                description = "Daily local-time trigger in `HH:MM` format.";
              };

              runAtLoad = mkOption {
                type = types.bool;
                default = true;
                description = "Run once when the launchd agent is loaded (safe because due-check guards execution).";
              };
            };

            launchd.startCalendarInterval = mkOption {
              type = types.nullOr (
                types.either calendarIntervalEntryType (types.nonEmptyListOf calendarIntervalEntryType)
              );
              default = null;
              description = ''
                Expert override for launchd `StartCalendarInterval`. When set, this is used instead
                of deriving a daily trigger from `trigger.time`.
              '';
            };
          };
        }
      );
      description = "Per-profile AWS key rotation jobs.";
    };
  };

  config = mkIf cfg.enable {
    assertions = jobAssertions;

    home.packages = with pkgs; [
      aws-rotate-key
      awscli2
      jq
      python3
    ];

    launchd.agents = mapAttrs' mkLaunchdAgent enabledJobs;

    home.activation.awsKeyRotationDirs = lib.hm.dag.entryAfter [ "writeBoundary" ] (
      ''
        $DRY_RUN_CMD mkdir -p ${escapeShellArg cfg.auditLogPath}
        $DRY_RUN_CMD mkdir -p ${escapeShellArg stateRoot}
      ''
      + optionalString (enabledJobs != { }) (
        "\n"
        + concatMapStringsSep "\n" (
          name: "$DRY_RUN_CMD mkdir -p ${escapeShellArg "${cfg.auditLogPath}/${name}"}"
        ) (builtins.attrNames enabledJobs)
      )
      + "\n"
    );
  };
}
