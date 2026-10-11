# AGENTS.md

Dotfiles and packages are managed by mise. `mise.toml` lists shared entries,
`mise.linux.toml` lists Omarchy entries, and `mise.macos.toml` holds Mac entries.
`.miserc.toml` enables automatic platform selection. See `README.md` for
first-run and cutover commands.

This file also supplies the global agent instructions through
`agents/.agents/AGENTS.md`. Keep instructions here so tools share one source.

`system/` mirrors `/`; `bootstrap.sh` installs its Linux files with `sudo`.
`scripts/` contains separate checks and is not a dotfile source.

## Skills live in another repo

Skills are not in this repo. They live in
<https://git.magin.tech/mmagin/skills>, which `bootstrap.sh` clones to
`~/.agents/skills`.

Commit and push a skill edit in `~/.agents/skills`. Running `git status` here
never shows it, so a skill change can look committed when nothing has been.

Work that touches a skill and a config file needs a commit in each repo. Say so
in the report, and name both.

## Editing config

Managed targets are symlinks into this repo. Commit changes in the repo.

Add shared links to `mise.toml`, Linux links to `mise.linux.toml`, and Mac links
to `mise.macos.toml`.
Run `mise dot apply --dry-run`, then `mise bootstrap` and `mise dot status`.
Bootstrap also pulls the skills repo and is safe to re-run.

## Symlinks under linked config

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

Check for dangling links after changing symlinked config:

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
