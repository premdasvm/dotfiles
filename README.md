# dotfiles

My personal dotfiles for macOS, managed with [chezmoi](https://www.chezmoi.io).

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
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply premdasvm
```

This clones the repo to `~/.local/share/chezmoi`, copies the dotfiles into `$HOME`, and runs the scripts in `home/.chezmoiscripts/`:

- install Homebrew if it's missing
- `brew bundle` from `home/Brewfile`, again whenever the Brewfile changes
- install Zap if it's missing

## Layout

`.chezmoiroot` points chezmoi at `home/`, so only files under `home/` end up in `$HOME`. Names use chezmoi's prefixes: `dot_zshrc` becomes `~/.zshrc`, `dot_config/` becomes `~/.config/`.

## Day-to-day

Files in `$HOME` are copies, not symlinks. Changes go through chezmoi:

| To | Run |
| --- | --- |
| Edit a dotfile | `chezmoi edit ~/.zshrc`, then `chezmoi apply` |
| Save a file edited directly in `$HOME` | `chezmoi re-add` |
| Start tracking a new file | `chezmoi add ~/.config/foo/config` |
| See what would change | `chezmoi diff` |
| Pull and apply updates | `chezmoi update` |
| Commit and push | `chezmoi cd`, then `git commit` and `git push` |
