# Follow-up — PR #47

Merged on 2026-12-30 at the maintainer's request, before the core release that carries `ModuleChain`. The findings are those of `CLAUDE_REVIEW.md`; the fixes are in the commit after the merge.

| Finding | Resolution |
|---|---|
| BUG - HIGH: the template calls a module no released core has | **Open until core releases.** `migrations.ex`, the README and AGENTS.md now say the template needs a core newer than 3.14.1, and what happens on an older one. `test/migration_template_test.exs` requires that note while the floor lacks `ModuleChain`, and fails once the floor has it until the note is removed. Still to do then: raise the floor in `mix.exs`, `mix.lock` and the docs |
| IMPROVEMENT - MEDIUM: AGENTS.md teaches the private reader | Fixed: the rule now points at `ModuleChain`, with both marker formats |
| IMPROVEMENT - MEDIUM: the audit task's query has no test | Fixed: `test/audit_migrations_read_comment_test.exs` |
| NITPICK: the template test's cut runs into `up_v1/1` | Fixed: it ends at the next blank line and asserts it holds the reader |
| NITPICK: README lacks `marker_prefix:` for an adopted table | Fixed, in Phase 0 |
| NITPICK: `ModuleChain` does not trim the comment, the audit does | Left: the chain never writes spaces, and modules with their own reader may trim |
