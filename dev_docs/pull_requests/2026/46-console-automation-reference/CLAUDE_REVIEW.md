# Claude review — PR #46

"Add reference console items, a demo notice and an automation node, and fix the demo pages", by Max Don (`mdon`). Reviewed 2026-12-28 at `f86ae53`, merged locally onto `main` (`2e8d8d6`), which had since raised the core floor from 3.13.0 to 3.14.1.

Checked against the consumers' source, not only the PR text: `phoenix_kit_console` 0.2.0 (`Agent.Items`, `Agent.Notices`), `phoenix_kit_automation` (`Node.from_map/2`) and `phoenix_kit` 3.14.1 (`Migrations.Modules.describe/2`, `Notifications.Render`, `PhoenixKit.Module`).

## Findings

### BUG - MEDIUM — the two demo-notice actions could not be filtered on the Events page (fixed)

`send_demo_notice/2` and `resolve_demo_notice/1` log `hello_world.demo_notice_sent` and `hello_world.demo_notice_resolved`, but neither was in `EventsLive`'s `@action_types`. They appeared in the feed and were missing from the filter; `?action=…` for them was silently treated as no filter. AGENTS.md requires the entry, and the test meant to catch this did not press the new buttons.

Fix: both actions added. The test now drives both buttons through an accepting fake console; it failed before the fix.

### BUG - MEDIUM — the callback table was wrong at the merged floor (fixed)

The PR removes the README's callback table and makes the moduledoc table the only copy, stating "that is every callback of core 3.13.0, this module's floor". `main` is at 3.14.1, whose `PhoenixKit.Module` also has `sign_in_credentials/2` and `encrypted_columns/0`.

Fix: both rows added, floor mentions updated. A new test compares the table with `PhoenixKit.Module.behaviour_info(:callbacks)`, name and arity, so the next floor raise cannot leave it behind. It makes no assertion under `PHOENIX_KIT_PATH`, where core may be newer than the floor.

### IMPROVEMENT - MEDIUM — a fault inside the console package read as "not installed" (fixed)

`notice/2` rescued every `UndefinedFunctionError`. One raised inside an installed console package would tell the admin to install a package they have, and hide the real fault. This is code meant to be copied.

Fix: ask first with `Code.ensure_loaded?/1` and `function_exported?/3`; no rescue. Tested both ways.

### IMPROVEMENT - MEDIUM — hand-written `<select>` in the notice form (fixed)

AGENTS.md asks for core's form primitives in every form. The level picker was raw markup with its own label wiring. It is now `<.select>`, and Send has `phx-disable-with` like the page's other submit buttons.

### NITPICK (fixed)

- "a level the page doesn't offer is ignored" only tested the function raising. It now also pushes the bad payloads at the page.
- The design-decisions doc cited four commits that no longer exist after the branch was rewritten. It now cites the PR's real commits.
- A garbled sentence in the README's CSP section.

### NITPICK (left)

- `test_helper.exs` excludes a `:needs_unreleased_core` tag no test carries. Harmless, and its comment says so.
- The README explains the boot-time `children/0` gate twice, once beside each example. Each example is read on its own.

## Checked and found right

- Removing `Web.CSP`: `PhoenixKitWeb.CSP` is below the floor, and the embedded tab still restores its nonces.
- Letting `migrated_version_runtime/1` raise: core's `describe/2` rescues and catches exits, and reports the module as an error.
- Row links on the Notifications page: `Render` only returns links that pass `Routes.local_path?/1`, so `navigate` cannot get an external URL.
- Both catalogs match what their readers accept, and both buttons check the permission on the server.

## Merge

Conflicts were in AGENTS.md and README.md only (floor text against rewritten text): the PR's text was kept, with the floor at 3.14.1.

## Verification

- `mix precommit` passes.
- `mix test` on the locked core 3.14.1, with Postgres: 275 tests, 0 failures, 2 excluded (they need the console package).
- The console tests with `PHOENIX_KIT_CONSOLE_PATH` set to a local 0.2.0: 14 tests, 0 failures, 1 excluded (the "package absent" one).
- Not done: no browser check on a host linked to a real console.
