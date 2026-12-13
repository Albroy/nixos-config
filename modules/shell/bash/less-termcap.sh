# based on https://gist.github.com/bahamas10
#
# tput setaf 135 | cat -v
case "$TERM" in
  *-256color|*direct*) COLOR=$'\e[38;5;135m' ;;  # violet (setaf 135)
  *)                   COLOR=$'\e[31m' ;;        # rouge  (setaf 1)
esac
BOLD=$'\e[1m'
SGR0=$'\e[0m'
set -a
# Blinking text (usually not supported → use bold instead)
LESS_TERMCAP_mb="${BOLD}${COLOR}"

# Bold text (section titles in man pages)
LESS_TERMCAP_md="${BOLD}${COLOR}"

# Reset all styles
LESS_TERMCAP_me=$SGR0

# End standout mode
LESS_TERMCAP_se=$SGR0

# Standout mode (search results in less)
# → bold + yellow text + blue background
LESS_TERMCAP_so=$'\e[1m\e[33m\e[44m'

# End underline
LESS_TERMCAP_ue=$SGR0

# Underline mode
# → underline + bold + green text
LESS_TERMCAP_us=$'\e[4m\e[1m\e[32m'

# Reverse colors (swap foreground/background)
LESS_TERMCAP_mr=$'\e[7m'

# Dim text (less visible)
LESS_TERMCAP_mh=$'\e[2m'

GROFF_NO_SGR=1
MANPAGER='less'
set +a
unset COLOR BOLD SGR0
