# Design decisions (2026-12-26)

Leftovers from the review rounds of PR #46, settled with the external AI panel.
Panel: codex (GPT-6.3-Astra), grok (Grok 4.7), agy (Gemini 4 Neon, told to use no tools), vibe (Mistral Large 4), kimi (K3.1 Pro). Each seat gave a verdict per item on a brief with file:line context; decisions below follow the arguments, not the vote count. Items marked **Max** are not built: they are data-model, hard-to-undo, money/pricing or visible privacy/security calls.

| # | Question | Decision | Why |
|---|---|---|---|
| HW1/HW3 | Reference console `:status` item is a constant | Replaced with a status that varies while the module is on, from a cheap query of the module's own demo data (plain status words, no stored text in the title): "Demo activity in the last 24 hours" / warning otherwise; item key now `hello_world.demo_activity` (unreleased, so no console holds the old key). Built in 9669498 | Codex: the greeting is not a module-wide setting, so a settings-based status would lie. A template should teach a meaningful status. |
| HW2 | README callback table stale | README keeps the heading, a pointer to the moduledoc table (authoritative at the 3.13.0 floor; the installed `PhoenixKit.Module` is the real list) and the duck-typed integrations note; the duplicated table goes. Built in 1d21bca | Two copies already drifted. |
| HW4 | `Web.CSP` wrapper stale at the 3.13.0 floor | Wrapper deleted; callers, test, README and AGENTS.md name `PhoenixKitWeb.CSP` directly; the lint test now fails on a feature-detected `PhoenixKitWeb.CSP`. Built in 424be0d | Its own moduledoc's deletion condition is met; workspace rule: no forward-compat shims. |
| HW5 | Template `migrated_version_runtime/1` answers 0 on failure | Template lets read failures raise (no catch-all rescue); 0 stays only for a confirmed absent table; README copy, the `parse_version/1` comment and the AGENTS.md rule updated; `test/migration_template_test.exs` checks both copies. Built in ff94ed5 | Core 3.13.0's `describe/2` reports a raising coordinator as unreadable and `phoenix_kit.update` writes nothing for it, so no destructive V00→V01 file can come from a transient failure. |

No item was escalated to Max; nothing needed a migration.
