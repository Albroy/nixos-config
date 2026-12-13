if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
    alias ip='ip --color=auto'
fi

for repo in "$WORKSPACE"/*/; do
    [ -d "$repo" ] || continue
    repo=${repo%/}
    alias "${repo##*/}"="tmuxinator dev ${repo##*/}"
done
unset repo

[ -f ~/.bash_aliases ] && . ~/.bash_aliases
