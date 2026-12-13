HISTTIMEFORMAT="%Y-%m-%d %T "

if [ -z "$TMUX" ] && [ -z "$SSH_CONNECTION" ]; then
    tmux has-session -t default 2>/dev/null || tmux new-session -s default
fi

[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

PS1='\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
case "$TERM" in
    xterm*|rxvt*) PS1="\[\e]0;\u@\h: \w\a\]$PS1" ;;
esac
