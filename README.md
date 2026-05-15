# dotfiles

My personal dotfiles for macOS, managed with [GNU Stow](https://www.gnu.org/software/stow/).

## What's included

| Config                   | Description                                                       |
| ------------------------ | ----------------------------------------------------------------- |
| `.zshrc`                 | Zsh shell config — plugins, aliases, history, completions         |
| `.config/starship.toml`  | [Starship](https://starship.rs) prompt with Nerd Font icons       |
| `.config/ghostty/config` | [Ghostty](https://ghostty.org) terminal — Github Dark theme, blur |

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
- [starship](https://starship.rs) — cross-shell prompt

**Version managers**

- [fnm](https://github.com/Schniz/fnm) — Node.js
- [rbenv](https://github.com/rbenv/rbenv) — Ruby

## Setup on a new machine

```zsh
git clone https://github.com/premdasvm/dotfiles ~/dotfiles
~/dotfiles/install.sh
```

`install.sh` will install Homebrew (if missing), Stow, Zap, then symlink everything into `$HOME`.

## Adding new configs

Drop files mirroring the `$HOME` structure, then re-run stow:

```zsh
stow --target="$HOME" --dir="$HOME/dotfiles" --restow .
```
