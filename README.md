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
removed ones get unlinked. It also installs the `system/` files, which asks for
a password the first time (see *Files outside `$HOME`* below).

Stow refuses to clobber a real file that already exists in `$HOME`. On a machine
that already has config in place, either delete the conflicting file first or run
`stow --adopt <pkg>` to pull it into the repo (then `git diff` to see what it
changed).

## Bootstrap checks

Run:

```sh
~/code/dotfiles/scripts/bootstrap.sh
```

The script fixes machine state that nothing else reports:

- **Mason tools without the execute bit.** Mason sometimes unpacks a formatter
  or language server as a plain file. Neovim says nothing — conform.nvim drops
  the formatter and format-on-save quietly falls back to the language server,
  so Lua gets formatted by `lua_ls` instead of stylua, ignoring `stylua.toml`.
  The script adds the bit back.
- **Docker user access**, and a warning if mise files were made root-owned.
  Do not run `sudo mise ...`; fix Docker group access instead.

It is safe to re-run and needs no password.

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
| `agents` | `~/.agents/AGENTS.md` (the global agent instructions) |
| `codex` | `~/.codex/config.toml`, `AGENTS.md` (symlink into `agents`) |
| `herdr` | `~/.config/herdr/config.toml` (the rest of that directory is sockets and logs) |
| `pi` | `~/.pi/agent/AGENTS.md` (symlink into `agents`) |
| `opencode` | `~/.config/opencode/{opencode,tui}.json`, `AGENTS.md` (symlink into `agents`) |

Skills are not a stow package. They live in their own repo,
<https://git.magin.tech/mmagin/skills>, and `bootstrap.sh` clones it to
`~/.agents/skills` (and pulls on re-run). Editing a skill is then one commit in
that repo instead of a commit there plus a pointer commit here. `~/.claude/skills`
holds per-skill symlinks into it. The `omarchy` and `diagnose-crash` skills are
symlinks into `/usr/share/omarchy`, owned by Omarchy, so the skills repo ignores
them and `bootstrap.sh` recreates them.

## Files outside `$HOME`

Stow only writes under `$HOME`, so anything under `/etc` lives in `system/`,
which mirrors `/` and is **not** a stow package. Keep it out of `packages.txt`.
`bootstrap.sh` installs these with `sudo`, and only when the installed copy
differs, so a re-run on an up-to-date machine asks for nothing.

| Path | Purpose |
| --- | --- |
| `system/etc/keyd/default.conf` | Remaps Caps Lock to F13, which herdr binds as its prefix |

`bootstrap.sh` also installs the `keyd` package and enables its service if they
are missing. Caps Lock is remapped at the evdev layer because a terminal program
never receives Caps Lock itself. Hyprland's `shift:both_capslock_cancel` keeps
Caps Lock reachable with both Shift keys together.

Agent tooling is cherry-picked on purpose: `~/.claude`, `~/.codex` and
`~/.config/opencode` also hold credentials, session databases and
`node_modules`, none of which belong in git. See `.gitignore`.

## Removing a package

```sh
stow --delete --target="$HOME" <pkg>
```
