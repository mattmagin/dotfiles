#!/usr/bin/env bash
# Symlink every package in packages.txt into $HOME with GNU stow.
# Safe to re-run: stow restows, so new files are picked up and stale links drop.
set -euo pipefail

cd "$(dirname "$0")"

command -v stow >/dev/null || { echo "GNU stow is not installed (sudo pacman -S stow)" >&2; exit 1; }

mapfile -t pkgs < <(grep -v '^\s*\(#\|$\)' packages.txt)
stow --restow --target="$HOME" --verbose=1 "${pkgs[@]}"
