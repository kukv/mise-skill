# Contributing

Thanks for taking the time to improve mise-skill.

## How contributions work

This repository does not accept pull requests from outside; opening one is limited to
the maintainer. There is not enough time to review them. Contributions come in through
issues instead:

1. **Open an issue** from the templates: a bug report, an enhancement request or a feature
   request. A security issue does not belong there — see [SECURITY.md](SECURITY.md).
   A useful issue has steps to reproduce, the actual output, and, if you found it, the
   cause traced to the code.
2. **Propose a fix, if you have one.** Describe it in the issue, or link a commit or
   branch in your fork. A linked fork is read as a reference only: it is never merged or
   cherry-picked. The maintainer writes the change.
3. **The maintainer opens the pull request** if the issue is taken up, links it to the
   issue, and credits whoever supplied the analysis or fix that went in — the reporter or
   someone who commented — with a `Co-authored-by:` trailer on the commit, using their
   GitHub noreply address. Proposals that were not adopted are not credited.

Not every issue is taken up, and a fix may go in differently from the one proposed.

## Trying a fix in your fork

mise-skill is a [mise](https://mise.jdx.dev) backend plugin: Lua 5.1 hooks (`metadata.lua`,
`hooks/`, `lib/`) that mise runs, and black-box tests written in POSIX sh (`tests/`). You
need mise; it installs everything else pinned in `mise.toml` (hk, pkl, stylua,
lua-language-server, actionlint, shellcheck).

```bash
mise install          # the dev tools pinned in mise.toml
mise run ci           # everything CI checks: lint + test
mise run lint         # hk: lua-language-server, stylua, shellcheck, actionlint
mise run lint-fix     # let hk fix what it can (stylua formatting)
mise run test         # every tests/*.test.sh, stopping at the first failure
```

The tests run mise in a throwaway `HOME` with this checkout linked as the `skill` plugin, and
install real GitHub repositories. They authenticate with the gh CLI's login (or
`GITHUB_TOKEN`) to avoid API rate limits.

To try a change by hand, link the checkout as the plugin:

```bash
mise plugins link --force skill .
```

Before you link a fix from an issue, `mise run ci` should pass. Say in the issue which
commands you ran and what they printed.

## Before you change code

The design lives in
[docs/superpowers/specs/2026-10-16-mise-skill-plugin-design.md](docs/superpowers/specs/2026-10-16-mise-skill-plugin-design.md):
what is in and out of scope, the options, and the rules for which links mise-skill may
create, replace or remove. Read it first. A change that goes beyond it — a new option, a
new agent, a different linking rule — needs the design agreed in the issue before code.

- Designs: `docs/superpowers/specs/`
- Plans: `docs/superpowers/plans/`

Both are written with the [superpowers](https://github.com/obra/superpowers) plugin for
Claude Code: its `brainstorming` skill produces the design and its `writing-plans` skill
the plan. You do not need the plugin to contribute — the documents are plain Markdown —
but new ones should follow the same format and locations.

## Checking an install or link change

Passing tests are not enough for a change to what ends up on disk. Run it and look:

- `mise install` with the `[tools]` entry you changed, then `ls -l ~/.claude/skills`
  (and `~/.agents/skills` for codex, and any `dirs`);
- `mise install -f skill:owner/repo` after changing `skills` / `agents` / `dirs`;
- removing the entry and running `mise prune` — only the links mise-skill made go away;
- on macOS as well as Linux if you can. CI runs the tests on both.

Put what you ran and what ended up in the skills directories in the issue.

## Use of AI

AI assistance is fine. Submitting what an AI produced without understanding it is not.

Generating a submission takes seconds; verifying one takes a person's time. Sending
unverified output moves that cost onto the maintainer and takes time away from the work
this project actually needs.

Before you open an issue or propose a fix, you are expected to have read the output,
verified it against this repository, and be able to explain and defend it. You are the
author of what you submit, whatever tool helped you write it.

Issues that appear to be unreviewed AI output — invented options, files or APIs that do
not exist, a proposed fix that does not follow from the description, boilerplate that does
not engage with this project — are **closed without notice and without individual
explanation**. That judgment is the maintainer's, and there is no appeal process; you are
welcome to open a new issue that shows your own reasoning.

Closing one does not mean the underlying point was worthless. If a closed issue contains
something useful, the maintainer may take it up as an issue raised by the maintainer,
without notice and without credit to the original submitter; the credit described in
[How contributions work](#how-contributions-work) applies to issues that are taken up, not
to ones closed under this section. Anything you submit, including a fix you describe or
link to, is licensed under the [MIT License](LICENSE), and opening an issue here means you
accept this handling.

## Maintainer notes

- CI runs on every pull request: `ci.yaml` (lint, and the tests on Linux and macOS) and
  `security.yml` (hidden-content scan, gitleaks, zizmor). All of them must pass.
- Pin any GitHub Action to a full commit SHA with a `# vX.Y.Z` comment. Renovate follows
  them, and the tools in `mise.toml`.
- Commit messages use a `feat:` / `fix:` / `docs:` / `refactor:` / `test:` / `build:` /
  `ci:` / `chore:` prefix.
- Every merge to `main` reaches users on their next `mise plugins update`. Release notes
  are generated from pull request labels per `.github/release.yaml` (`Impact: Breaking`,
  `Kind: Feature`, `Kind: Enhancement`, `Kind: Bug Fix`, `Kind: Dependencies`;
  `Meta: Release note ignored` to leave one out). Tags are never moved or reused.

By contributing you agree that your contributions are licensed under the
[MIT License](LICENSE). Everyone taking part is expected to follow the
[Code of Conduct](CODE_OF_CONDUCT.md).
