# dotfiles

My personal dotfiles for macOS, managed with [GNU Stow](https://www.gnu.org/software/stow/) and kept in sync with GitHub automatically.

## What's included

| Package                  | Description                                                       |
| ------------------------ | ----------------------------------------------------------------- |
| `zsh/`                   | Zsh shell config — plugins, aliases, history, completions         |
| `starship/`              | [Starship](https://starship.rs) prompt with Nerd Font icons       |
| `ghostty/`               | [Ghostty](https://ghostty.org) terminal — Github Dark theme, blur |
| `atuin/`                 | [Atuin](https://atuin.sh) shell history on Ctrl-R, local only, credential filter |
| `bin/`                   | `dots` helper for status, sync, adding configs, health checks     |

## Tools & packages

**Shell**

- [Zap](https://github.com/zap-zsh/zap) — zsh plugin manager
- [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)
- [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting)
- [zsh-history-substring-search](https://github.com/zsh-users/zsh-history-substring-search)
- [fzf-tab](https://github.com/Aloxaf/fzf-tab) — fuzzy tab completion

**CLI utilities**

- [eza](https://github.com/eza-community/eza) — better `ls`
- [bat](https://github.com/sharkdp/bat) — better `cat`
- [fzf](https://github.com/junegunn/fzf) — fuzzy finder
- [zoxide](https://github.com/ajeetdsouza/zoxide) — smarter `cd`
- [atuin](https://atuin.sh) — searchable shell history (Ctrl-R)
- [starship](https://starship.rs) — cross-shell prompt

**Version managers**

- [fnm](https://github.com/Schniz/fnm) — Node.js
- [rbenv](https://github.com/rbenv/rbenv) — Ruby

## Setup on a new machine

```zsh
git clone https://github.com/premdasvm/dotfiles ~/dotfiles
~/dotfiles/install.sh
```

`install.sh` is safe to run again. It:

1. installs Homebrew if missing, then everything in `Brewfile`
2. installs Zap if missing
3. backs up any real files that would block a link to `~/.dotfiles-backup/<date>/`
4. stows every package
5. turns on the gitleaks secret scan for commits
6. starts the background sync (skip with `--no-agent`)

## Layout

Each top-level folder is a stow package, mirroring `$HOME`:

```
zsh/       .zshrc, .config/zsh/*.zsh
starship/  .config/starship.toml
ghostty/   .config/ghostty/config
atuin/     .atuin/config.toml
bin/       .local/bin/dots
```

`.stowrc` sets `--target=~ --no-folding`, so `cd ~/dotfiles && stow zsh` just works and folders like `~/.config/zsh` stay real folders. Repo files (`README.md`, `Brewfile`, `install.sh`) are not packages and never get linked.

## Day-to-day: `dots`

Files in `$HOME` are links into this repo, so edit them in place as usual.

| Command | What it does |
| --- | --- |
| `dots` / `dots status` | What changed and isn't pushed yet |
| `dots sync` | Secret-scan, commit, `pull --rebase`, push |
| `dots add <path> <package>` | Start tracking a config: moves it into the package and links it back |
| `dots restow [package...]` | Re-link packages (all by default) |
| `dots doctor` | Find files that aren't linked, were replaced by an app, or broken links |
| `dots agent install\|uninstall\|status` | Background sync on or off |

The background agent (launchd, `local.dotfiles.sync`) runs `dots sync` every 15 minutes and at login. The log is at `~/Library/Logs/dotfiles-sync.log`. Problems show up as macOS notifications.

## Secrets

This repo is public.

- Put secrets and machine-only settings in `~/.zshrc.local`. `.zshrc` sources it, and it lives outside the repo.
- Every commit, automatic or manual, runs `gitleaks` through `.githooks/pre-commit`. If it finds something, the commit is refused and the sync stops with a notification.
