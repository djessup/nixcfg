function sft-connect() {
  local query=$1
  local target=$(sft list-servers -columns hostname | grep $query | head -n1)
  if [[ -z "${target}" ]]; then
    echo "No matching server found"
    return 1
  fi
  echo "Connecting to ${target}"
  sft ssh "${target}"
}
