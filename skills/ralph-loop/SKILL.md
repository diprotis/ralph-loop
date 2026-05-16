---
name: ralph-loop
description: Recursive manager-loop that drives a Linear issue from spec to merged code via spec-driven development, TDD, and human-in-the-loop checkpoints. The main session is the manager — it loads the goal plus context from the last 5-6 issues, fans research and implementation out to subagents, persists state to docs/ralph-state/, and iterates until the issue is verifiably done. Use when the user wants to "ralph this issue", "run the ralph loop", "spec-drive this", or hand the manager a Linear issue and let it close it out with periodic checkpoints. Composes with /to-prd, /to-issues, /tdd, /grill-with-docs, /diagnose, /ralph-qa, /handoff.
---

# Ralph Loop

A recursive manager-loop pattern: the main session schedules subagents, persists everything load-bearing to `docs/ralph-state/`, and iterates against a roadmap until the goal is met. The manager **never** does deep code reading itself — it dispatches Explore/Plan subagents and reads their reports. This keeps the primary context lean across many loop iterations.

The pattern is grounded in Geoffrey Huntley's Ralph loop ("one task per loop; primary context as scheduler") combined with Matt Pocock's engineering skills (vertical slices, red-green-refactor, deep modules, ADR/CONTEXT vocabulary, HITL/AFK distinction).

## Prerequisites

Before the first run on a repo, `/setup-ralph` must have been invoked. It records the Linear team/project, confirms `docs/ralph-state/` exists, and verifies `CONTEXT.md` + `docs/adr/` are in place. If any of those is missing when this skill runs, stop and tell the user to run `/setup-ralph` first.

## Invocation

The maintainer invokes `/ralph <linear-issue-id-or-url>`. If no argument is passed, ask which issue to ralph and offer the three most-recently-updated assigned-to-me issues from Linear.

## The seven phases

The manager runs through seven phases. Phases 2, 3, 4 (per slice), 5, 6 each have explicit human-in-the-loop checkpoints — never skip a checkpoint without the user typing `skip`. See [HITL-CHECKPOINTS.md](HITL-CHECKPOINTS.md) for the full rubric of what triggers an extra checkpoint mid-phase.

1. **Context load** — pull the target issue plus the last 5-6 related Linear issues, summarize each via Explore subagents, write to `docs/ralph-state/issue-history.md`. See [CONTEXT-LOADING.md](CONTEXT-LOADING.md).
2. **Spec** — run a `/grill-with-docs`-style grilling session against the issue, write `docs/ralph-state/specs/<issue-id>.md`. HITL checkpoint: user approves the spec.
3. **Slice breakdown** — apply `/to-issues` vertical-slice rules. Each slice tagged AFK or HITL. HITL checkpoint: user approves slices and dependency order.
4. **Implement (the loop)** — for each slice, one iteration: Explore→Plan→HITL-if-needed→`/tdd`→test→update state. One slice per iteration. See [MANAGER-LOOP.md](MANAGER-LOOP.md) for the exact step-by-step.
5. **Persona QA** — invoke `/ralph-qa` with the user's chosen reviewer personas. Default: principal-sde, staff-sre. Findings go to `docs/ralph-state/reviews/`. HITL checkpoint: triage findings.
6. **Completeness probes** — run the checks in [COMPLETENESS-PROBES.md](COMPLETENESS-PROBES.md): tests vs acceptance criteria, spec vs code, no placeholders, no orphaned TODOs. HITL checkpoint: user signs off.
7. **Close out** — update Linear (comment + status), archive the state directory entry, run `/handoff` if context is heavy.

## Stack allocation per iteration (the Ralph principle)

Every loop iteration in Phase 4 **deterministically loads the same files into the manager's working set** before fanning out — so the context window stays predictable:

- `docs/ralph-state/specs/<issue-id>.md` — the spec
- `docs/ralph-state/ROADMAP.md` — what's done, what's next, what's blocked
- `docs/ralph-state/issue-history.md` — last 5-6 issue summaries (compressed)
- `docs/ralph-state/DECISION-LOG.md` — running list of architectural decisions made this run
- `CONTEXT.md` (domain glossary) — for vocabulary
- Relevant `docs/adr/*.md` files

Anything heavier (codebase reads, test runs, dependency analysis) gets dispatched to a subagent via the Agent tool. See [SWARM-DISPATCH.md](SWARM-DISPATCH.md).

## State file

Everything load-bearing for the loop lives under `docs/ralph-state/` so a fresh session can resume the work without re-context-loading. The schema is in [STATE-FILE.md](STATE-FILE.md). Treat the state directory as the durable memory of the manager — Geoffrey Huntley's `fix_plan.md`, expanded.

## Anti-patterns

- **Manager reading the codebase itself.** Always dispatch to a subagent. The manager's job is orchestration, not analysis.
- **Multiple slices per loop iteration.** One slice per iteration in Phase 4. If a slice is too big, split it before starting.
- **Skipping the HITL checkpoint silently.** If the user is AFK, halt and write a `RESUME-AT.md` note rather than guessing.
- **Letting `docs/ralph-state/ROADMAP.md` drift.** Update it after every slice — it's the only durable signal of progress.
- **Placeholder implementations.** If a slice can't be fully implemented, mark it blocked in the roadmap and move on — don't ship stubs.

## Resuming

If `docs/ralph-state/RESUME-AT.md` exists when this skill is invoked, read it first and ask the user whether to continue the in-flight run or start a new one. Don't silently restart.

## Checklist per iteration

```
[ ] Stack files loaded (spec, ROADMAP, issue-history, DECISION-LOG, CONTEXT.md)
[ ] One slice in flight, not more
[ ] Code reading delegated to subagent
[ ] HITL checkpoint resolved (or "skip" recorded)
[ ] /tdd actually ran (red→green per behavior, not horizontal)
[ ] ROADMAP and DECISION-LOG updated before exiting iteration
```
