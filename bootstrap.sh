#!/usr/bin/env bash
# Finish machine setup after mise links the dotfiles.
set -euo pipefail

cd "$(dirname "$0")"

case "$(uname -s)" in
  Linux|Darwin) ;;
  *) echo "Unsupported operating system: $(uname -s)" >&2; exit 1 ;;
esac

# The shared global mise config is linked only now on a new machine.
# Install its tools during this first bootstrap run as well.
mise install

# Skills live in their own repo (git.magin.tech/mmagin/skills) rather than in a
# dotfile source, so editing a skill is one commit instead of two. Re-runs pull.
skills_repo="https://git.magin.tech/mmagin/skills"
skills_dir="$HOME/.agents/skills"

# An older layout linked this path; drop the stale link before cloning.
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

# keyd and its system file apply only to the Omarchy machine.
if [ "$(uname -s)" = Linux ]; then
  keyd_src="system/etc/keyd/default.conf"
  keyd_dest="/etc/keyd/default.conf"

  if ! command -v keyd >/dev/null; then
    echo "keyd is not installed. Run mise bootstrap first." >&2
    exit 1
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
fi
