autoload -Uz compinit
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then
  # Dump file is newer than 24 hours, skip security check
  compinit -C -i
else
  # Dump file is old or missing, run security check
  compinit -i
fi
