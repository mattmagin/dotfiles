#!/usr/bin/env bash
# Move live config files listed in manifest.txt into this repo, preserving the
# path they have under $HOME. Run once; afterwards use ./bootstrap.sh to stow.
set -euo pipefail

cd "$(dirname "$0")"
repo=$PWD

while IFS=$'\t' read -r pkg path; do
  [[ -z ${pkg:-} || $pkg == \#* ]] && continue
  src="$HOME/$path"
  dest="$repo/$pkg/$path"

  if [[ -L $src ]]; then
    echo "skip (already a symlink): ~/$path"
    continue
  fi
  if [[ ! -e $src ]]; then
    echo "skip (missing): ~/$path"
    continue
  fi
  if [[ -e $dest ]]; then
    echo "skip (already in repo): $pkg/$path"
    continue
  fi

  mkdir -p "$(dirname "$dest")"
  mv "$src" "$dest"
  echo "adopted: ~/$path -> $pkg/$path"
done < manifest.txt
