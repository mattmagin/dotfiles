# dotfiles

Personal config for Arch Linux with Omarchy and an Apple Silicon Mac. [mise](https://mise.jdx.dev/dotfiles/managed.html) links the shared files in `mise.toml`. `.miserc.toml` enables platform config selection: Arch loads `mise.linux.toml`, and macOS loads `mise.macos.toml`.

The repository keeps application paths under their former package directories. For example, `nvim/.config/nvim` links to `~/.config/nvim`. Neovim uses a directory link. Agent tools use file links so credentials and application state can share their directories.

## First run: Arch Linux with Omarchy

Install Git and mise 2026.10.3 or newer. Upgrade an older mise installation before applying links. Then run:

```sh
git clone https://github.com/mattmagin/dotfiles.git ~/code/dotfiles
cd ~/code/dotfiles
mise trust --all
mise dot apply --dry-run
mise bootstrap
mise dot status
```

On a machine with the old Stow links, follow the one-time cutover below before `mise bootstrap`. The Linux bootstrap installs `keyd`, installs the files in `system/`, and enables its service.

## First run: Apple Silicon macOS

Install Git and mise 2026.10.3 or newer. Then run:

```sh
git clone https://github.com/mattmagin/dotfiles.git ~/code/dotfiles
cd ~/code/dotfiles
mise trust --all
mise dot apply --dry-run
mise bootstrap
mise dot status
```

The Mac loads `mise.toml` and `mise.macos.toml`. Mise installs the shared software with `brew` and `brew-cask`, plus Raycast and Docker Desktop from the Mac file. It does not require the Homebrew CLI or Stow. `bootstrap.sh` installs tools from the linked global mise config and clones or updates the skills repository. It does not configure keyd on macOS.

## One-time cutover from Stow on Arch

Preview `mise dot status` and inspect each target. A Stow-linked parent directory can appear as a conflict for a file entry. Back up any real file that conflicts with a managed target. From this repository, remove the old Stow links once:

```sh
stow --delete --target="$HOME" bash input git mise starship nvim tmux alacritty ghostty kitty foot hypr omarchy claude agents codex herdr pi opencode
mise bootstrap
mise dot status
mise dot apply --dry-run
```

Check the link targets and run `mise bootstrap` a second time. The second run should report no link changes. Then remove the installed `stow` package with `sudo pacman -R stow`.

## Managed config

| Both systems | Arch only |
| --- | --- |
| mise, starship, Neovim | Bash, XCompose, Git |
| Claude settings and instructions | Ghostty, Hyprland, Omarchy |
| Global agent instructions, Pi | Codex, herdr |

Shared software uses paired Arch and macOS package entries in `mise.toml`.
Arch uses `pacman` for repository packages and `aur` for Zen and Yubico
Authenticator. The latter needs `yay` or `paru` on a new Arch machine.
Raycast and Docker Desktop are Mac-only packages in `mise.macos.toml`.

`AGENTS.md` at the repository root is the single source for agent instructions.
The global, Codex, and Pi files link to it. Claude imports the global file.

The Git config uses Linux credential helpers. The Codex config contains Linux paths. Keep both on Arch until those settings are made portable.

Skills live in [their own repository](https://git.magin.tech/mmagin/skills). `bootstrap.sh` clones or updates it at `~/.agents/skills`. Omarchy supplies the `omarchy` and `diagnose-crash` skills on Arch.

`system/` mirrors `/` and is not a dotfile source. `bootstrap.sh` installs `system/etc/keyd/default.conf` with `sudo` when its content changes. That file maps Caps Lock to F13 for herdr. `scripts/bootstrap.sh` checks Linux machine state separately and needs no password.

## Linux bootstrap checks

Run `scripts/bootstrap.sh` on Arch when checking machine state. It restores execute bits on Mason tools that unpack without them. A missing bit can make conform.nvim skip a formatter, so Lua formatting falls back to `lua_ls` instead of stylua. The script also checks Docker user access and warns about root-owned mise files. Do not run `sudo mise ...`; fix Docker group access instead. The script is safe to re-run and needs no password.

## Change or add config

Edit a linked file in this repository. For a new target, add an explicit `source` and `mode = "symlink"` entry to the shared, Linux, or macOS mise file. Use a whole-directory link only when the application keeps no credentials or state beside the tracked files. Run `mise dot apply --dry-run`, then `mise bootstrap` and `mise dot status`.

The repository contains some links to other repository files. Use relative targets for those. Use absolute targets for generated files outside the repository, and ignore them in Git. Check for broken links after changing symlinked config:

```sh
find ~/code/dotfiles -type l -exec sh -c 'test -e "$1" || echo "BROKEN: $1 -> $(readlink "$1")"' _ {} \;
```

To stop managing a target, run `mise dot unapply` while its entry is still present, then remove the entry.
