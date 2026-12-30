# AGENTS.md

## Project

switchblade-plugins holds plugins for the [Switchblade](https://github.com/anomalyco/switchblade) launcher. Each plugin is a sandboxed WebAssembly module (`schema = 2`) written in Blood, in its own folder under `plugins/<name>/`. Plans live in `docs/plans/`.

The Switchblade plugin docs are the reference for the API: [PLUGINS.md](https://github.com/anomalyco/switchblade/blob/dev/docs/PLUGINS.md). The types are in `libs/plugin/` of that repo.

## Build and test

No plugin or build script exists yet. The first plan adds them. Replace this section with the real commands in the same change.

## Rules for agents

- Keep `plugin.blood` at the root of a plugin folder. The Switchblade builder reads the entry namespace from it. Other source files can sit in subfolders.
- Do not run Switchblade's `scripts/bootstrap.sh`. It can add a code-signing certificate to the login Keychain. `scripts/install-toolchain.sh` installs only the compiler.
- Never commit a token, a `.env` file or a built `.wasm` file.
- Keep a secret in `plugin.Secrets` and send it through the `secret_header` fields of a request. Never put a secret in `plugin.Store` or a log line.
- This repo is public. Do not put personal task data in a fixture, a test or a doc.

## Docs artifact naming

- An artifact under `docs/<type>/` (a plan, a QA plan, a review, research) is named `NNNN-<type>-<slug>-YYYY-MM-DD.md`.
- `NNNN` is a four-digit serial, per directory, assigned in creation order and never reused. To get it, take the highest serial in that directory across this worktree, every other worktree that `git worktree list` names, and `origin/main` (`git ls-tree --name-only origin/main <dir>` after `git fetch origin main`), and add one. Scan all three, because parallel worktrees otherwise take the same serial. Skip a source that fails, such as no remote, and without git list the directory only. An empty directory starts at `0001`.
- `YYYY-MM-DD` is the creation date. The whole name stays fixed after edits.
- An ADR uses its decision number as the serial: `docs/adr/NNNN-adr-<slug>-YYYY-MM-DD.md`.
- Reader-facing pages (`docs/wiki/`, how-to guides, runbooks) stay unnumbered.
