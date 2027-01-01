# Claude review — PR #48

"Use core components in place of hand-built ones", by `mdon`. Reviewed 2027-01-01 at `900339e` and merged the same day. The fixes are in the commit after the merge.

**Verdict: correct.** The events feed's copies of core helpers go, and the core floor becomes 3.15.0. The review also checked the code of the recently merged PRs (#45 to #47) against core 3.15.0; what that found is in the second section.

## Findings in the PR

### IMPROVEMENT - HIGH — the floor was raised in `mix.exs` only (fixed)

The README, AGENTS.md, the main moduledoc and the comments in `mix.exs` still said 3.14.1, in about a dozen places. Three of them are `deps` blocks that authors copy. A module that copied `>= 3.14.1` together with the migration template would call `ModuleChain` on a core that lacks it.

All are 3.15.0 now. `test/core_pin_conformance_test.exs` fails when the README or AGENTS.md states a requirement other than the one in `mix.exs`.

### IMPROVEMENT - MEDIUM — the feed's times never move (fixed)

`Date.ago/1` is the server's text, and a stream row is not rendered again, so a feed left open says "just now" for hours. The code before the PR did the same. The feed now uses core 3.15.0's `<.time_ago live>`, which keeps the text current in the page's language and has the exact time as its tooltip. The server's first text for a new row is "0s ago", until the hook mounts.

### NITPICK (fixed)

- The badge assertion took its expected class from the helper it was checking, so it passed for any colour. It names the classes now.
- The comment on the core pin named a `PhoenixKit<Module>.Migrations` that this module does not have.
- `test/migration_template_test.exs` kept a branch for a core without `ModuleChain`, which the floor rules out.

## Findings against core 3.15.0

### BUG - MEDIUM — the Components page said `time_ago` updates itself; it did not (fixed)

The text and the snippet promised live updates from the `TimeAgo` hook, but the component rendered without it. In 3.15.0 that takes `live` and an `id`, and in 3.14.1 it was not possible at all. The demo shows both forms now and the text says what each does. The README's list of hooks is corrected too.

The same demo showed "4m ago" for five minutes and "2d ago" for three days, because core counts from a clock cut to whole seconds. The demo's clock is cut the same way.

### IMPROVEMENT - MEDIUM — the sortable table had its own sort parser (fixed)

Core 3.15.0 has `PhoenixKitWeb.SortParams`. The page and its snippet use it, and AGENTS.md points to it. `sort_form` uses `field/3` and `dir/2`, not `parse/3`, which would reset the direction when only the column changes.

### IMPROVEMENT - MEDIUM — the draggable list could not be used by keyboard (fixed)

The demo sets core's new `keyboard` and `touch_delay`, and explains them.

## Checked, nothing to change

- `ModuleChain` as released has the functions and options the template uses.
- Core 3.15.0 adds no `PhoenixKit.Module` callback, so the moduledoc's table is complete.
- `bcrypt_elixir` 4.0.0 comes in through core only.

## Not done

Other 3.15.0 additions are not shown on the Components page: `stat_card`'s plain variant and `delta`, `cursor_pager`, `bar_chart` hover, `draggable_list` form mode, and the new optional fields of `notification_types/0`.

## Verification

- Hex lock, core 3.15.0: 285 tests, 0 failures, 2 excluded. Compile with warnings as errors, format, `credo --strict`, dialyzer, `hex.audit` and the gettext check all pass.
- With the local `phoenix_kit_console` checkout, in a separate copy: 286 tests, 0 failures, 1 excluded (the test for a site without the package).
- Not verified: the `TimeAgo` hook and the keyboard moves in a real browser. The tests check the attributes those hooks read.
