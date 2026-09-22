# AGENTS.md

Arch Linux with Omarchy (Hyprland). Personal config lives in `~/code/dotfiles`.
GNU stow links it into `$HOME`, so most files under `~/.config` are symlinks
into that repo. Commit a config change in the repo, not only through the link.

## Symlinks under a stowed config

A relative symlink resolves from its **real** path. The path you reached it by
does not count. `~/.config/nvim` links into `~/code/dotfiles/nvim/.config/nvim`.
A link inside it written relative to `$HOME` climbs into the repo and dangles.
Nothing reports the break until the tool that reads the link fails.

- Give a target outside the repo an **absolute** path. Omarchy writes several,
  such as the current theme's `neovim.lua`.
- Give a target inside the repo a **relative** path. It then survives a clone
  to another location.

An absolute target carries a `/home/<user>` path. It usually points at generated
machine state. Gitignore that link rather than committing it.

Check for dangling links after you touch anything symlinked:

```sh
find ~/code/dotfiles -type l -exec sh -c 'test -e "$1" || echo "BROKEN: $1 -> $(readlink "$1")"' _ {} \;
```

## Writing

Write plain English. Follow the spirit of ASD-STE100 Simplified Technical English.

Treat the rules below as guidelines. Bend one where bending lands the point
better. Keep a longer sentence when cutting it costs the reader more than it
saves.

Reproduce code, identifiers, commands, file paths, quoted errors, product names
and facts exactly as they are.

**Docs, READMEs, runbooks, error messages, release notes, reports, commits**

- Instructions: imperative mood, one instruction per sentence, around 20 words.
- Explanations: simple tenses, around 25 words. Keep one topic per paragraph
  and roughly six sentences at most.

**Chat and spoken replies**

- State the facts and let them carry the weight. Drop the booster adjectives:
  *crucial*, *robust*, *uniquely*, *not just X, it's Y*.
- Give a specification where an opinion would do less work. "No method over 30
  lines" beats "structure the code clearly".
