run_action() {
  "$ACTIONS/$1" "$2" && return
  warn "$1 failed, press a key"
  read -rsn1
  return 1
}
if [ "${1:-}" = --run ]; then
  run_action "$2" "$3" || true
  exit 0
fi

fzf_args=(
  --delimiter=$'\t' --with-nth=2.. --no-sort
  --header="$HEADER"
  --bind="ctrl-r:reload($LIST)"
)
[ -z "$EXIT_KEYS" ] || fzf_args+=(--expect="$EXIT_KEYS")
for k in "${LOOP_KEYS[@]}"; do
  fzf_args+=(--bind="$k:execute($0 --run $k {1})+reload($LIST)")
done
[ -z "$PREVIEW" ] || fzf_args+=(--preview="$PREVIEW {1}" --preview-window=down:40%:wrap)

while :; do
  out=$("$LIST" | fzf "${fzf_args[@]}") || exit 0
  key=$(sed -n 1p <<<"$out")
  line=$(sed -n 2p <<<"$out")
  [ -n "$key" ] && [ -n "$line" ] || exit 0
  run_action "$key" "${line%%$'\t'*}" && exit 0
done
