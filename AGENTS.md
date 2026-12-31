# AGENTS.md

## Project

switchblade-plugins holds plugins for the [Switchblade](https://github.com/anomalyco/switchblade) launcher. Each plugin is a sandboxed WebAssembly module (`schema = 2`) written in Blood, in its own folder under `plugins/<name>/`. Plans live in `docs/plans/`.

The Switchblade plugin docs are the reference for the API: [PLUGINS.md](https://github.com/anomalyco/switchblade/blob/dev/docs/PLUGINS.md). The types are in `libs/plugin/` of that repo.

## Build and test

Run these from any directory, in this order on a fresh clone. The build needs `wasm-ld` (`brew install lld`).

- `scripts/setup.sh` gets the Switchblade commit in `SWITCHBLADE_REF` and its Blood compiler into the ignored `.toolchain/`. A second run does nothing.
- `scripts/build.sh [plugin]` builds `plugins/<plugin>/plugin.wasm`, or every plugin when no name is given.
- `scripts/test.sh` is the done-gate. It runs the pure tests, the build and the whole-plugin tests, and exits non-zero when any part fails. It must pass before each commit and each merge. It needs no token and no network. The tests run as a release build, because the large replies take minutes in a debug build.
- `scripts/install.sh <plugin>` builds one plugin and installs it into Switchblade on this machine.

Put a pure test in a `*_tests.blood` file beside the source. Put a whole-plugin test in `tests/<plugin>/`. It runs the built module in Switchblade's own `libs/plugin-host` with the real fuel limits, through the launcher model in `tests/harness/`.

## Rules for agents

- Keep `plugin.blood` at the root of a plugin folder. The Switchblade builder reads the entry namespace from it. Other source files can sit in subfolders.
- Do not name a `pub fn` `init`, `on`, `draw`, `run`, `search` or `on_action` outside `plugin.blood`. The builder finds the entry functions by name in every source file.
- Do not edit or build inside `.toolchain/`. `scripts/test.sh` stages copies in `.build/test/`.
- Do not run Switchblade's `scripts/bootstrap.sh`. It can add a code-signing certificate to the login Keychain. `scripts/install-toolchain.sh` installs only the compiler.
- Keep the Switchblade notice in `plugins/bladetick/dates/`: `civil.blood` and `words.blood` are adapted from its source, and their headers name the commit.
- Test each new screen, reply and store write with its largest input in `tests/<plugin>/`. A plugin that uses more than 5,000,000 fuel in one event, or 2,000,000 in one view, stops with an error. A store write and a view cost about 30 fuel for each byte, and one look at the remaining fuel costs about 8,000.
- Never commit a token, a `.env` file or a built `.wasm` file.
- Keep a secret in `plugin.Secrets` and send it through the `secret_header` fields of a request. Never put a secret in `plugin.Store` or a log line.
- This repo is public. Do not put personal task data in a fixture, a test or a doc.

## Docs artifact naming

- An artifact under `docs/<type>/` (a plan, a QA plan, a review, research) is named `NNNN-<type>-<slug>-YYYY-MM-DD.md`.
- `NNNN` is a four-digit serial, per directory, assigned in creation order and never reused. To get it, take the highest serial in that directory across this worktree, every other worktree that `git worktree list` names, and `origin/main` (`git ls-tree --name-only origin/main <dir>` after `git fetch origin main`), and add one. Scan all three, because parallel worktrees otherwise take the same serial. Skip a source that fails, such as no remote, and without git list the directory only. An empty directory starts at `0001`.
- `YYYY-MM-DD` is the creation date. The whole name stays fixed after edits.
- An ADR uses its decision number as the serial: `docs/adr/NNNN-adr-<slug>-YYYY-MM-DD.md`.
- Reader-facing pages (`docs/wiki/`, how-to guides, runbooks) stay unnumbered.
