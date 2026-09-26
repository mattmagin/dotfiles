#!/usr/bin/env bash
# Symlink every package in packages.txt into $HOME with GNU stow.
# Safe to re-run: stow restows, so new files are picked up and stale links drop.
set -euo pipefail

cd "$(dirname "$0")"

command -v stow >/dev/null || { echo "GNU stow is not installed (sudo pacman -S stow)" >&2; exit 1; }

mapfile -t pkgs < <(grep -v '^\s*\(#\|$\)' packages.txt)
stow --restow --target="$HOME" --verbose=1 "${pkgs[@]}"

# Skills live in their own repo (git.magin.tech/mmagin/skills) rather than in a
# stow package, so editing a skill is one commit instead of two. Re-runs pull.
skills_repo="https://git.magin.tech/mmagin/skills"
skills_dir="$HOME/.agents/skills"

# An older layout stowed this path; drop the stale link before cloning.
if [ -L "$skills_dir" ]; then
  rm "$skills_dir"
fi

if [ -d "$skills_dir/.git" ]; then
  git -C "$skills_dir" pull --ff-only
else
  git clone "$skills_repo" "$skills_dir"
fi

# Omarchy owns these two and recreates them on update; the skills repo ignores them.
for skill in omarchy diagnose-crash; do
  src="/usr/share/omarchy/default/agents/skills/$skill"
  if [ -d "$src" ]; then
    ln -sfn "$src" "$skills_dir/$skill"
  fi
done

# keyd remaps Caps Lock to F13, which herdr binds as its prefix. Its config
# lives under /etc, where stow cannot reach, so install it from system/ here.
# This is the only part of bootstrap that needs root, and it asks only when
# something is actually out of date.
keyd_src="system/etc/keyd/default.conf"
keyd_dest="/etc/keyd/default.conf"

if ! command -v keyd >/dev/null; then
  echo "Installing keyd (Caps Lock -> F13, the herdr prefix)"
  sudo pacman -S --needed --noconfirm keyd
fi

if ! cmp -s "$keyd_src" "$keyd_dest"; then
  echo "Installing $keyd_dest"
  sudo install -D -o root -g root -m 644 "$keyd_src" "$keyd_dest"
  # A running daemon keeps the old map until it reloads.
  if systemctl is-active --quiet keyd; then
    sudo systemctl restart keyd
  fi
fi

if ! systemctl is-enabled --quiet keyd; then
  sudo systemctl enable --now keyd
fi
