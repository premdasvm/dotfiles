# Auto-generate zsh completions for CLIs that can print their own.
#
# When Tab is pressed on a command that has no completion, this asks the
# command for a zsh completion script (`<cmd> completion zsh` and similar),
# caches it, and loads it. Commands that can't produce one fall back to
# normal file completion and are remembered so they aren't asked again.
#
# Source this AFTER compinit.
#
# Cache:   ${XDG_CACHE_HOME:-~/.cache}/zsh/auto-completions
# Skip:    add names to AUTOCOMP_IGNORE, e.g. AUTOCOMP_IGNORE+=(mytool)
# Retry:   autocomp-reset [cmd]   (no argument clears the whole cache)

typeset -ga AUTOCOMP_IGNORE
typeset -g _AUTOCOMP_DIR=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/auto-completions
[[ -d $_AUTOCOMP_DIR/.none ]] || mkdir -p $_AUTOCOMP_DIR/.none

zmodload -F zsh/stat b:zstat 2>/dev/null
zmodload zsh/zselect 2>/dev/null

# Run a command with stdin closed and a time limit (tenths of a second).
# Usage: _autocomp_run <outfile> <tenths> <cmd> [args...]
_autocomp_run() {
  setopt local_options no_monitor no_notify
  local out=$1 limit=$2; shift 2
  "$@" </dev/null >$out 2>/dev/null &
  local pid=$! i
  for (( i = 0; i < limit; i++ )); do
    kill -0 $pid 2>/dev/null || break
    zselect -t 10 2>/dev/null || sleep 0.1
  done
  kill $pid 2>/dev/null
  wait $pid 2>/dev/null
}

# Try to generate a completion script for $1. Returns 0 on success.
_autocomp_generate() {
  local cmd=$1 bin=$commands[$1]
  local file=$_AUTOCOMP_DIR/$cmd.zsh tmp=$_AUTOCOMP_DIR/.tmp.$$
  local -a tries

  # Only ask commands whose help text mentions completion.
  _autocomp_run $tmp 20 $bin --help
  if ! grep -qi 'completion' $tmp 2>/dev/null; then
    _autocomp_run $tmp 20 $bin help
    grep -qi 'completion' $tmp 2>/dev/null || { rm -f $tmp; return 1 }
  fi

  tries=(
    'completion zsh'
    'completions zsh'
    '--completions zsh'
    '--completion zsh'
    'completion -s zsh'
    'generate-shell-completion zsh'
    'shell-completion zsh'
    'complete zsh'
  )
  local t
  for t in $tries; do
    _autocomp_run $tmp 30 $bin ${=t}
    if [[ -s $tmp ]] && grep -q 'compdef' $tmp && zsh -n $tmp 2>/dev/null; then
      mv -f $tmp $file
      return 0
    fi
  done
  rm -f $tmp
  return 1
}

# Fallback completer for every command without its own completion.
_autocomp_fallback() {
  local cmd=${words[1]}
  local file=$_AUTOCOMP_DIR/$cmd.zsh none=$_AUTOCOMP_DIR/.none/$cmd

  if [[ -n $cmd && $cmd != */* && -n $commands[$cmd] ]] \
     && (( ! ${AUTOCOMP_IGNORE[(Ie)$cmd]} )); then
    # Forget a "no completion" verdict after 7 days or when the binary changes.
    if [[ -e $none ]] && [[ -n $none(#qNm+7) || $commands[$cmd] -nt $none ]]; then
      rm -f $none
    fi
    if [[ ! -e $none && ! -e $file ]]; then
      _autocomp_generate $cmd || : >| $none
    fi
    if [[ -e $file ]]; then
      source $file
      if [[ -n $_comps[$cmd] && $_comps[$cmd] != _autocomp_fallback ]]; then
        $_comps[$cmd] "$@"
        return
      fi
    fi
  fi
  _default "$@"
}

autocomp-reset() {
  if (( $# )); then
    local c
    for c; do rm -f $_AUTOCOMP_DIR/$c.zsh $_AUTOCOMP_DIR/.none/$c; done
  else
    rm -rf $_AUTOCOMP_DIR && mkdir -p $_AUTOCOMP_DIR/.none
  fi
}

compdef _autocomp_fallback -default-

# Load cached scripts at startup. Drop stale ones (binary upgraded or gone);
# they regenerate on the next Tab.
() {
  local f cmd
  for f in $_AUTOCOMP_DIR/*.zsh(N); do
    cmd=${f:t:r}
    if [[ -z $commands[$cmd] || $commands[$cmd] -nt $f ]]; then
      rm -f $f
    else
      source $f
    fi
  done
}
