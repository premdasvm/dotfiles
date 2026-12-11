# --- Aliases ---
alias cat="bat --paging=never"
alias catc="bat --paging=never --style=plain"
alias rmf="rm -rfI"

# --- Git ---
alias gc="git commit -m"
alias gca="git commit -a -m"
alias gp="git push origin HEAD"
alias gpu="git pull origin"
alias gst="git status"
alias glog="git log --graph --topo-order --pretty='%w(100,0,6)%C(yellow)%h%C(bold)%C(black)%d %C(cyan)%ar %C(green)%an%n%C(bold)%C(white)%s %N' --abbrev-commit"
alias gdiff="git diff"
alias gco="git checkout"
alias gb="git branch"
alias gba="git branch -a"
alias gadd="git add"
alias ga="git add -p"
alias gcoall="git checkout -- ."   # discards ALL unstaged changes in the repo
alias gr="git remote"
alias gre="git reset"

# --- Docker ---
alias dco="docker compose"
alias dps="docker ps"
alias dpa="docker ps -a"
alias dl="docker ps -l -q"
alias dx="docker exec -it"


listening() {
  lsof -iTCP -sTCP:LISTEN -n -P | awk 'NR>1{print $1, $2, $9}' | sort -t: -k2 -n | \
  awk 'BEGIN{
    printf "┌──────────────────────┬────────┬──────────────────────┐\n"
    printf "│ %-20s │ %-6s │ %-20s │\n", "COMMAND", "PID", "ADDRESS"
    printf "├──────────────────────┼────────┼──────────────────────┤\n"
  }
  { printf "│ %-20s │ %-6s │ %-20s │\n", $1, $2, $3 }
  END{
    printf "└──────────────────────┴────────┴──────────────────────┘\n"
  }'
}

# Kill process running on a specific port
# Usage: killport 3000
killport() {
  local port=$1
  if [[ -z "$port" ]]; then
    echo "Usage: killport <port>"
    return 1
  fi
  local pids=(${(f)"$(lsof -ti tcp:$port)"})
  if (( ${#pids} == 0 )); then
    echo "❌ No process found on port $port"
    return 1
  fi
  for pid in $pids; do
    local pgid=$(ps -o pgid= -p $pid | tr -d ' ')
    echo "🔪 Killing PID $pid (PGID $pgid) on port $port"
    kill -TERM -$pgid 2>/dev/null || kill -TERM $pid 2>/dev/null
    sleep 0.3
    kill -KILL -$pgid 2>/dev/null || kill -KILL $pid 2>/dev/null
  done
}

ws() { open "${1:-.}" -a "Windsurf"; }

wind() {
    if [ $# -eq 0 ]; then
        windsurf .
    else
        windsurf "$@"
    fi
}
