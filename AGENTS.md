# AGENTS.md

Dotfiles managed with GNU stow. Each top-level directory is a stow package, and
the paths inside it mirror `$HOME`. See `README.md` for the layout, the package
table, and the commands.

`scripts/` and `system/` are the exceptions. They are not stow packages, so keep
them out of `packages.txt`. `system/` mirrors `/`, and `bootstrap.sh` installs
its files with `sudo`.

## Skills live in another repo

Skills are not in this repo. They live in
<https://git.magin.tech/mmagin/skills>, which `bootstrap.sh` clones to
`~/.agents/skills`.

Commit and push a skill edit in `~/.agents/skills`. Running `git status` here
never shows it, so a skill change can look committed when nothing has been.

Work that touches a skill and a config file needs a commit in each repo. Say so
in the report, and name both.

## Editing config

`~/.config/<app>` is a symlink into this repo, so both paths are the same file.
Commit in the repo.

Run `./bootstrap.sh` after adding a file to a package. It restows every package
and pulls the skills repo. It is safe to re-run.
