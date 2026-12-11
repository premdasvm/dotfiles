# --- Environment Variables ---
export STARSHIP_CONFIG=$HOME/.config/starship.toml
export EDITOR='nano'
export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_NO_ANALYTICS=1

# Java (resolved dynamically — skipped if JDK 17 not installed)
if /usr/libexec/java_home -v 17 &>/dev/null; then
    export JAVA_HOME="$(/usr/libexec/java_home -v 17)"
fi

export ANDROID_HOME=$HOME/Library/Android/sdk

# --- PATH ---
typeset -U path
path=(
    $HOME/.codeium/windsurf/bin
    $HOME/.pub-cache/bin
    $path
)
[[ -d "$ANDROID_HOME/emulator" ]] && path=($ANDROID_HOME/emulator $path)
[[ -d "$ANDROID_HOME/platform-tools" ]] && path=($ANDROID_HOME/platform-tools $path)

# --- Zap Plugin Management ---
if [[ -f "${XDG_DATA_HOME:-$HOME/.local/share}/zap/zap.zsh" ]]; then
    source "${XDG_DATA_HOME:-$HOME/.local/share}/zap/zap.zsh"

    # Core utilities
    plug "wintermi/zsh-brew"

    # fzf
    plug "zap-zsh/fzf"
    plug "Aloxaf/fzf-tab"

    # Autosuggestions and syntax highlighting
    plug "zsh-users/zsh-autosuggestions"
    plug "zsh-users/zsh-syntax-highlighting"

    # History and navigation
    plug "zsh-users/zsh-history-substring-search"
else
    echo "Zap is not installed. Please install it for Zsh plugin management."
fi

# --- Completion System (cached — refresh once per day) ---
# Extra completion definitions from `brew install zsh-completions` (must precede compinit)
[[ -d /opt/homebrew/share/zsh-completions ]] && fpath=(/opt/homebrew/share/zsh-completions $fpath)
autoload -Uz compinit
ZCOMPDUMP="${ZDOTDIR:-$HOME}/.zcompdump"
if [[ -n "$ZCOMPDUMP"(#qN.mh+24) ]]; then
    compinit -d "$ZCOMPDUMP"
else
    compinit -C -d "$ZCOMPDUMP"
fi

# Auto-generate completions for CLIs that can print their own
[[ -f "$HOME/.config/zsh/auto-completions.zsh" ]] && source "$HOME/.config/zsh/auto-completions.zsh"

# --- History ---
HISTSIZE=5000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt extended_history

# --- Misc ergonomics ---
setopt auto_cd

# --- Completion Styling ---
zstyle ':completion:*' menu select
zstyle ':completion:*' group-name ''
zstyle ':completion:*' completer _extensions _complete _approximate # Fix typos when no exact match
zstyle ':completion:*:approximate:*' max-errors 2 numeric
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS} # Colorize completion matches
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}' # Case-insensitive matching
zstyle ':fzf-tab:complete:*' fzf-preview 'ls --color $realpath'
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza --icons --color=always $realpath'

# --- zsh-history-substring-search Configuration ---
bindkey '^[[A' history-substring-search-up    # Up arrow
bindkey '^[[B' history-substring-search-down  # Down arrow

# --- rbenv (Ruby Version Management) ---
if command -v rbenv &>/dev/null; then
    eval "$(rbenv init - zsh)"
fi

# --- zoxide (Directory Navigation) ---
if command -v zoxide &>/dev/null; then
    eval "$(zoxide init zsh)"
    alias cd="z"
    alias cdi="zi"
else
    echo "zoxide is not installed. Please install it for directory navigation."
fi

# --- Atuin (searchable shell history; Ctrl-R) ---
# Up arrow stays with zsh-history-substring-search. Loaded after Zap so it
# takes Ctrl-R over from fzf.
if command -v atuin &>/dev/null; then
    eval "$(atuin init zsh --disable-up-arrow)"
fi

# --- fnm (Node.js Version Management) ---
if command -v fnm &>/dev/null; then
    eval "$(fnm env --use-on-cd --shell zsh)" # Initialize fnm with auto-switching
else
    echo "fnm is not installed. Please install it for Node.js version management."
fi

# --- Starship Prompt ---
if command -v starship &>/dev/null; then
    eval "$(starship init zsh)" # Initialize Starship manually
else
    echo "Starship is not installed. Please install it for the prompt."
fi

# --- Aliases & Functions ---
[[ -f "$HOME/.config/zsh/aliases.zsh" ]] && source "$HOME/.config/zsh/aliases.zsh"

# --- eza (Better `ls`) ---
if command -v eza &>/dev/null; then
    alias l="eza --icons --group-directories-first"
    alias ls="eza -a --icons --color=always --group-directories-first"
    alias ll="eza -lg --icons --group-directories-first"
    alias la="eza -lag --icons --group-directories-first"
    alias lt1="eza -lTg --level=1 --icons --group-directories-first"
    alias lt2="eza -lTg --level=2 --icons --group-directories-first"
    alias lt3="eza -lTg --level=3 --icons --group-directories-first"
    alias lta="eza -lTag --icons --group-directories-first"
    alias lta1="eza -lTag --level=1 --icons --group-directories-first"
    alias lta2="eza -lTag --level=2 --icons --group-directories-first"
    alias lta3="eza -lTag --level=3 --icons --group-directories-first"
else
    echo "eza is not installed. Please install it for better 'ls' functionality."
fi
export PATH="$HOME/.local/bin:$PATH"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# Pi (pinned to one Node version: update this when fnm switches the default)
export PATH="$HOME/.local/share/fnm/node-versions/v24.15.0/installation/bin:$PATH"

# Hutch
export PATH="$HOME/.hutch/bin:$PATH"

# >>> localcan >>>
export PATH="$HOME/.localcan/bin:$PATH"
# <<< localcan <<<


# Added by Antigravity CLI installer
export PATH="$HOME/.local/bin:$PATH"

# --- Machine-local settings and secrets (git-ignored, never committed) ---
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
