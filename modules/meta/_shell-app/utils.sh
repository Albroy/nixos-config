# shellcheck disable=SC2034 # a script uses only some of the colors
if [ -t 2 ] && [ -z "${NO_COLOR:-}" ]; then
  case "${TERM:-}" in
    *-256color | *direct*) C_ACCENT=$'\e[38;5;135m' ;;
    *) C_ACCENT=$'\e[35m' ;;
  esac
  C_RED=$'\e[31m' C_YELLOW=$'\e[33m' C_GREEN=$'\e[32m'
  C_BOLD=$'\e[1m' C_DIM=$'\e[2m' C_RESET=$'\e[0m'
else
  C_ACCENT='' C_RED='' C_YELLOW='' C_GREEN=''
  C_BOLD='' C_DIM='' C_RESET=''
fi

step() { echo "${C_BOLD}${C_ACCENT}== $*${C_RESET}" >&2; }
info() { echo "$*" >&2; }
ok() { echo "${C_BOLD}${C_GREEN}$*${C_RESET}" >&2; }
warn() { echo "${C_BOLD}${C_YELLOW}warning:${C_RESET} $*" >&2; }
die() {
  echo "${C_BOLD}${C_RED}error:${C_RESET} $*" >&2
  exit 1
}
run() {
  [ -z "${VERBOSE:-}" ] || echo "${C_DIM}+ $*${C_RESET}" >&2
  "$@"
}
