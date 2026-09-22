# dotfiles

Personal config for an Arch / Omarchy (Hyprland) machine, managed with
[GNU stow](https://www.gnu.org/software/stow/). Each top-level directory is a
*stow package*: the paths inside it mirror `$HOME`, and stow symlinks them into
place.

```
nvim/.config/nvim/init.lua   ->   ~/.config/nvim/init.lua
```

## First run on a new machine

```sh
sudo pacman -S stow
git clone <this repo> ~/code/dotfiles
cd ~/code/dotfiles
./bootstrap.sh
```

`bootstrap.sh` stows every package listed in `packages.txt`. It uses
`stow --restow`, so it is safe to re-run after pulling — new files get linked and
removed ones get unlinked.

Stow refuses to clobber a real file that already exists in `$HOME`. On a machine
that already has config in place, either delete the conflicting file first or run
`stow --adopt <pkg>` to pull it into the repo (then `git diff` to see what it
changed).

## Adding config to the repo

1. Add a `package<TAB>path-under-$HOME` line to `manifest.txt`.
2. Run `./adopt.sh` — it moves the live file into the repo.
3. Add the package name to `packages.txt` if it is new.
4. Run `./bootstrap.sh` and commit.

## Packages

| Package | Contents |
| --- | --- |
| `bash` | `.bashrc`, `.bash_profile` |
| `input` | `.XCompose` |
| `git` | `~/.config/git/config` |
| `mise` | `~/.config/mise` |
| `starship` | `~/.config/starship.toml` |
| `nvim` | `~/.config/nvim` |
| `tmux` | `~/.config/tmux` |
| `alacritty` `ghostty` `kitty` `foot` | terminal emulators, one package each |
| `hypr` | Hyprland config |
| `omarchy` | Omarchy shell/theme/hook config |
| `claude` | `~/.claude/settings.json`, `CLAUDE.md` (imports the global `AGENTS.md`) |
| `agents` | `~/.agents/AGENTS.md` (the global agent instructions) and `~/.agents/skills` (shared skills; `~/.claude/skills` symlinks into it) |
| `codex` | `~/.codex/config.toml`, `AGENTS.md` (symlink into `agents`) |
| `pi` | `~/.pi/agent/AGENTS.md` (symlink into `agents`) |
| `opencode` | `~/.config/opencode/{opencode,tui}.json`, `AGENTS.md` (symlink into `agents`) |

Agent tooling is cherry-picked on purpose: `~/.claude`, `~/.codex` and
`~/.config/opencode` also hold credentials, session databases and
`node_modules`, none of which belong in git. See `.gitignore`.

## Removing a package

```sh
stow --delete --target="$HOME" <pkg>
```
