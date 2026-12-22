out=$(tmux list-sessions -F '#S' \
  | fzf-tmux -p 90%,70% --expect=tab,right --preview 'tmux capture-pane -ep -t ={}:' --preview-window=right:55%:wrap) || exit 0
key=$(sed -n 1p <<<"$out")
sess=$(sed -n 2p <<<"$out")
[ -n "$sess" ] || exit 0

if [ -z "$key" ]; then
  exec tmux switch-client -t "=$sess"
fi

pane=$(tmux list-panes -s -t "=$sess" -F '#{pane_id} #I.#P #W #{pane_current_command}' \
  | fzf-tmux -p 90%,70% --preview 'tmux capture-pane -ep -t {1}' --preview-window=right:55%:wrap \
  | cut -d' ' -f1) || exit 0
[ -n "$pane" ] || exit 0
tmux switch-client -t "$pane"
