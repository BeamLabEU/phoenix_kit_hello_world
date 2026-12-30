# Claude review — PR #47

"Read the migration version through core's ModuleChain", by `mdon`. Reviewed 2026-12-30 at `5c8c9b7`, while the PR was open against `main` (`0fde574`).

**Verdict: the code is right; do not merge yet.** It waits for a core release that carries `PhoenixKit.Migrations.ModuleChain`, as the PR says. Nothing below is fixed: the PR is unmerged, so there is nothing on `main` to fix.

Checked against core's source: `ModuleChain` on `phoenix_kit` `main` (PR #1162, merged 2026-12-30 as `088fd8d27`). The newest core on Hex is 3.14.1, which does not have it.

## Findings

### BUG - HIGH if merged now — the template calls a module no released core has (open)

Both template copies call `ModuleChain`, while `mix.exs` and the README give 3.14.1 as the floor. An alias to a missing module only warns at compile time. A module copied from the template would then raise `UndefinedFunctionError` in `migrated_version_runtime/1`; core reports it as unreadable and `mix phoenix_kit.update` never creates its tables. This repo's suite cannot catch it, because the template is comments.

Before merging: release core, then raise the floor in the same change. That means `mix.exs`, `mix.lock` (`PHOENIX_KIT_FLOOR=1`), and every place in the README, AGENTS.md and moduledocs that names 3.14.1 as the floor.

### IMPROVEMENT - MEDIUM — AGENTS.md still teaches the private reader (open)

Its migration rules say to read the marker with `Integer.parse/1` and to "ship both readers", and never mention `ModuleChain`. An agent following them writes the reader this PR removes. Suggested replacement for the `Integer.parse/1` rule:

> **Read and write the marker through core's `PhoenixKit.Migrations.ModuleChain`, never a reader of your own.** `migrated_version/3`, `migrated_version_runtime/3` and `version_comment/3` take the marker's format: `[unmarked_version: @initial_version]` for a table your chain creates (a comment that is not a number means V1), `[marker_prefix: "<ns>_schema:"]` for one adopted from core (a foreign comment means 0, so V1 still runs).

"Ship both readers" stays true, as two one-line delegations.

### IMPROVEMENT - MEDIUM — the audit task's new query has no test (open)

`read_comment/2` is the only executable code the PR changes, and no test runs it. The existing audit tests cover parsing and the protocol check only. An `:integration` test should cover an absent table (`:no_table`), a table with no comment (`nil`) and one with a marker. The function is private; the task's other tested helpers are `@doc false def`.

### NITPICK (open)

- The older template test cuts the function body at the next `end` line. `migrated_version_runtime/1` is now a one-line `do:`, so the cut runs on into `up_v1/1`. It still passes, but an unrelated `rescue` there would fail it.
- The README copy does not show the `marker_prefix:` form for an adopted table; `migrations.ex` does. Its Phase 0 paragraph asks for a namespaced marker, so that is the place for it.
- "Returns the same for each of those" has one exception: the old reader trimmed the comment and `ModuleChain` does not, so `' 2 '` now reads as V1. The audit task still trims and would call it V02. The chain never writes spaces, so only a hand-edited comment is affected.

## Verification

- PR branch on the Hex lock: 277 tests, 0 failures (2 excluded, they need the console package). `mix precommit` passes.
- Both template copies were uncommented and compiled with core `main`'s `module_chain.ex` loaded over 3.14.1 (`Postgres.Helpers` is identical in both): no warnings. They were then run through `Ecto.Migrator` in a scratch schema, with a V2 added as the README describes. Correct for: absent table, up to V1, V1 to V2, down to V1 with the row kept, down to 0, no comment, prose, `'0'`, map opts, and an invalid prefix (raises).
- Not verified: a role with no privilege on the table. The test role may not switch to another role. By reading, `pg_class` is not filtered by privilege.
