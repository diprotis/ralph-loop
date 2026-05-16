---
description: Run a multi-persona QA review of the current diff. Each named persona becomes an independent reviewer subagent. Can be invoked standalone on any branch, or automatically by /ralph at Phase 5.
argument-hint: <persona1,persona2,...> | "<ad-hoc-persona-description>"
---

You are being invoked to run a persona-driven QA review.

Load and follow the `ralph-qa` skill (`skills/ralph-qa/SKILL.md` in this plugin). Read `skills/ralph-qa/PERSONA-LIBRARY.md` and `skills/ralph-qa/COMPLETENESS-RUBRIC.md` on demand.

Parse the argument:

- A comma-separated list of persona names (e.g., `principal-sde,staff-sre,quant`) — use those personas from `skills/ralph-qa/personas/`.
- A quoted free-text description (e.g., `"review this as a database-internals expert who hates surprise IOPs"`) — treat as an ad-hoc persona; combine with the common review template.
- No argument — list available personas and ask the user which to use. If the user is mid-ralph-run (state file present), default to the panel recorded in `docs/agents/issue-tracker.md` `[ralph]` section.

If invoked outside a ralph run (no `docs/ralph-state/` or the run isn't in Phase 5), write review files to `/tmp/ralph-qa-<timestamp>/` instead. The user still gets the same persona report format and triage flow.

Spawn one subagent per persona, in parallel (single message, multiple Agent tool calls). Each subagent's prompt is built from its persona file plus the common review template plus the spec excerpt plus the diff. Subagents must not write to `docs/ralph-state/` directly — they return reports as tool output, and the manager writes them.

Aggregate, present the compact table per `skills/ralph-qa/SKILL.md`, and walk the user through triage.
