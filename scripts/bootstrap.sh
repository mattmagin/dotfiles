#!/usr/bin/env bash
set -euo pipefail

# Mason sometimes unpacks a tool without the execute bit. Nothing reports it:
# conform.nvim just drops the formatter and Neovim falls back to the language
# server, so Lua gets formatted by lua_ls instead of stylua and ignores
# stylua.toml. Fix it here, before the Docker check, which can exit early.

mason_bin="${HOME}/.local/share/nvim/mason/bin"

if [ -d "$mason_bin" ]; then
  echo "Checking Mason tools..."
  fixed=0
  for link in "$mason_bin"/*; do
    [ -e "$link" ] || continue
    target=$(readlink -f "$link")
    if [ -f "$target" ] && [ ! -x "$target" ]; then
      chmod +x "$target"
      echo "  Added the execute bit to $(basename "$link")"
      fixed=$((fixed + 1))
    fi
  done
  if [ "$fixed" -eq 0 ]; then
    echo "All Mason tools are executable."
  fi
  echo
fi

echo "Checking Docker access..."

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker is not installed or not on PATH."
  echo "Install Docker before continuing."
  exit 1
fi

if docker ps >/dev/null 2>&1; then
  echo "Docker is accessible for user: $USER"
else
  echo "Docker is not accessible for user: $USER"
  echo
  echo "If Docker is installed, add your user to the docker group:"
  echo
  echo "  sudo usermod -aG docker \"$USER\""
  echo
  echo "Then log out and log back in."
  echo
  echo "Do not run 'sudo mise ...'. That can create root-owned mise files."
  exit 1
fi

MISE_LOCK="${HOME}/.config/mise/mise.lock"

if [ -e "$MISE_LOCK" ] && [ ! -r "$MISE_LOCK" ]; then
  echo
  echo "mise lockfile exists but is not readable:"
  echo "  $MISE_LOCK"
  echo
  echo "This can happen after running mise with sudo."
  echo "Fix it with:"
  echo
  echo "  sudo chown \"$USER:$USER\" \"$MISE_LOCK\""
  exit 1
fi

echo "Bootstrap checks passed."
