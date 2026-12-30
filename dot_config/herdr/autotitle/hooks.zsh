# Herdr 0.9.5 exposes pane.updated only through the socket API.
autoload -Uz add-zsh-hook

_herdr_title_set() {
  emulate -L zsh
  local tab info label position
  tab=$(herdr pane get "$HERDR_PANE_ID" | jq -er '.result.pane.tab_id') || return 1
  # Default labels follow the visible workspace order, even after tabs close.
  info=$(herdr tab list | jq -er --arg tab "$tab" '
    .result.tabs as $tabs
    | ($tabs[] | select(.tab_id == $tab)) as $current
    | [$tabs[] | select(.workspace_id == $current.workspace_id) | .tab_id]
    | index($tab) + 1
    | "\(.)\t\($current.label)"') || return 1
  position=${info%%$'\t'*}
  label=${info#*$'\t'}
  # Leave manually named tabs alone. Clearing the name re-enables updates.
  [[ $label == "$position" || $label == "$_herdr_last_title" ]] || return 1
  if [[ $label != "$1" ]]; then
    herdr tab rename "$tab" "$1" >/dev/null || return 1
  fi
  typeset -g _herdr_last_title="$1"
}

_herdr_title_preexec() {
  emulate -L zsh
  local -a words
  words=( ${(z)1} )
  while [[ $words[1] == *=* || $words[1] == (command|exec|noglob) ]]; do
    shift words
  done
  local name=${words[1]:t} arg
  [[ $name =~ '^[a-zA-Z0-9_.+-]+$' ]] || return 0
  # Never copy prompts, environment assignments or arbitrary arguments.
  if [[ $name == (pnpm|npm|yarn|bun) ]]; then
    for arg in "${words[@]:1}"; do
      [[ $arg =~ '^[a-zA-Z0-9_][a-zA-Z0-9_:.-]*$' ]] || break
      name+=" $arg"
      [[ $arg == run ]] || break
    done
  fi
  _herdr_title_set "${name[1,40]}" 2>/dev/null || return 0
  if [[ $name == (claude|codex) ]]; then
    typeset -g _herdr_title_file=$(mktemp) || return 0
    exec {_herdr_title_fd}> >(python3 ~/.config/herdr/autotitle/watch.py "$name" "$_herdr_title_file" 2>/dev/null)
  fi
  return 0
}

_herdr_title_precmd() {
  emulate -L zsh
  if [[ -n $_herdr_title_fd ]]; then
    print -u $_herdr_title_fd stop 2>/dev/null
    exec {_herdr_title_fd}>&-
    unset _herdr_title_fd
    if [[ -s $_herdr_title_file ]]; then
      _herdr_last_title=$(<"$_herdr_title_file")
    fi
    command rm -f -- "$_herdr_title_file"
    unset _herdr_title_file
  fi
  _herdr_title_set "${${PWD:t}:-/}" 2>/dev/null
  return 0
}

add-zsh-hook preexec _herdr_title_preexec
add-zsh-hook precmd _herdr_title_precmd
