# eza listings: names first, details only when asked for.
#
#   l   [dir]         grid of names
#   la  [dir]         grid of names, hidden files too   (ls = la)
#   ll  [flags] [dir] numbered table: name on the left, size / modified / git / permissions on the right
#   lla [flags] [dir] same table, hidden files too
#   lt  [depth] [dir] tree of names only (default depth 2), skips .git, node_modules and git-ignored files
#   lta [depth] [dir] same tree, hidden files too
#   lx  [dir]         everything eza knows, classic long view, for when you need it all
#
# Extra eza flags pass through, e.g. `ll -s size -r`, `lt 4 src`, `lt -l` (tree with details).

if ! (( $+commands[eza] )); then
  print "eza is not installed. Please install it for better 'ls' functionality."
  return
fi

# Drop aliases from older configs so re-sourcing this file works.
unalias l la ls ll lla lt lta lx lt1 lt2 lt3 lta1 lta2 lta3 2>/dev/null

typeset -ga _EZA_BASE=(--icons=auto --group-directories-first --no-quotes)
typeset -g  _EZA_TREE_IGNORE='.git|node_modules|.DS_Store'

# eza reads file names from stdin when it isn't a terminal and no path is given,
# so always pass a path.
_eza_with_path() {
  local arg
  for arg in "$@"; do [[ $arg != -* ]] && { eza "$@"; return } done
  eza "$@" .
}

function l   { _eza_with_path $_EZA_BASE "$@" }
function la  { _eza_with_path $_EZA_BASE -a "$@" }
alias ls='la'

function lt {
  local depth=2
  [[ ${1-} == <-> ]] && { depth=$1; shift }
  _eza_with_path --tree --level=$depth $_EZA_BASE --git-ignore --ignore-glob="$_EZA_TREE_IGNORE" "$@"
}
function lta { lt "$@" -a }

function lx { _eza_with_path -lag --git --header --time-style=long-iso $_EZA_BASE "$@" }

# Numbered table with the name first. eza always prints the name last in long
# view, so names and details come from two eza calls with the same sorting and
# are joined line by line.
function _eza_table {
  emulate -L zsh
  setopt extended_glob

  local -a args=("$@")
  local target=.
  local arg
  for arg in $args; do [[ $arg != -* ]] && target=$arg; done
  [[ $target == . ]] && args+=(.)

  local -a git_flag=()
  git -C ${target:A} rev-parse --is-inside-work-tree &>/dev/null && git_flag=(--git)

  local -a names metas
  names=(${(f)"$(eza -1 --icons=always --color=always --group-directories-first --no-quotes $args)"})
  metas=(${(f)"$(eza -l --color=always --group-directories-first --no-user \
                 --time-style='+%Y-%m-%d %H:%M' $git_flag $args)"})

  if (( $#names == 0 )); then
    print -P '%F{8}(empty)%f'
    return
  fi
  if (( $#names != $#metas )); then
    # Unexpected shape (several directories, odd flags): fall back to plain eza.
    eza -l $_EZA_BASE $git_flag $args
    return
  fi

  local esc=$'\e\[[0-9;]#m'
  local -a hdr=('#' 'Name' 'Size' 'Modified')
  (( $#git_flag )) && hdr+=('Git')
  hdr+=('Permissions')
  local ncol=$#hdr

  # Split each details line into cells: perms, size, date, time, [git], name...
  local -a rows=()
  local -A cell
  local i f
  for (( i = 1; i <= $#names; i++ )); do
    f=(${=metas[i]})
    cell[$i,1]=$i
    cell[$i,2]=${names[i]}
    cell[$i,3]=$f[2]
    cell[$i,4]="$f[3] $f[4]"
    if (( $#git_flag )); then
      cell[$i,5]=${f[5]:#*--*}   # blank when unchanged
      cell[$i,6]=$f[1]
    else
      cell[$i,5]=$f[1]
    fi
  done

  # Column widths from visible text (colors stripped).
  local -a width
  local c plain
  for (( c = 1; c <= ncol; c++ )); do
    width[c]=${#hdr[c]}
    for (( i = 1; i <= $#names; i++ )); do
      plain=${(S)cell[$i,$c]//${~esc}/}
      (( ${#plain} > width[c] )) && width[c]=${#plain}
    done
  done

  local dim=$'\e[90m' bold=$'\e[1m' reset=$'\e[0m'
  local line top mid bot
  for (( c = 1; c <= ncol; c++ )); do
    line=${(l:$((width[c] + 2))::─:)}
    top+=$line; mid+=$line; bot+=$line
    (( c < ncol )) && { top+='┬'; mid+='┼'; bot+='┴' }
  done
  print -r -- "$dim╭$top╮$reset"

  local out pad
  out="$dim│$reset"
  for (( c = 1; c <= ncol; c++ )); do
    out+=" $bold${(r:$width[c]:)hdr[c]}$reset $dim│$reset"
  done
  print -r -- "$out"
  print -r -- "$dim├$mid┤$reset"

  for (( i = 1; i <= $#names; i++ )); do
    out="$dim│$reset"
    for (( c = 1; c <= ncol; c++ )); do
      plain=${(S)cell[$i,$c]//${~esc}/}
      pad=$(( width[c] - ${#plain} ))
      if (( c == 1 || c == 3 )); then
        # numbers and sizes right-aligned
        out+=" $dim${(l:$pad:: :)}${cell[$i,$c]}$reset $dim│$reset"
      else
        out+=" ${cell[$i,$c]}$reset${(l:$pad:: :)} $dim│$reset"
      fi
    done
    print -r -- "$out"
  done
  print -r -- "$dim╰$bot╯$reset"
}

function ll  { _eza_table "$@" }
function lla { _eza_table -a "$@" }
