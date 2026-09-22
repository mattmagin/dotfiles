# AGENTS.md

Arch Linux with Omarchy (Hyprland). Personal config lives in `~/code/dotfiles`
and is stowed into `$HOME` with GNU stow, so most files under `~/.config` are
symlinks into that repo. Landing a config change means committing in the repo,
not only editing through the link.

## Symlinks under a stowed config

A relative symlink resolves from its **real** path, not the path you reached it
by. `~/.config/nvim` is a link into `~/code/dotfiles/nvim/.config/nvim`, so a
link inside it written relative to `$HOME` climbs out into the repo instead and
dangles — silently, until the tool that reads it fails.

- A target outside the repo (omarchy writes several, such as the current theme's
  `neovim.lua`) gets an **absolute** path.
- A target inside the repo gets a **relative** path, so it survives a clone to a
  different location.

An absolute target carries a `/home/<user>` path and usually points at generated
machine state, so gitignore that link rather than committing it.

After touching anything symlinked, confirm nothing dangles:

```sh
find ~/code/dotfiles -type l -exec sh -c 'test -e "$1" || echo "BROKEN: $1 -> $(readlink "$1")"' _ {} \;
```
