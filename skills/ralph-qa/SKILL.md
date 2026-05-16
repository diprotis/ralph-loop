---
name: ralph-qa
description: Persona-driven QA review of an in-flight or just-completed ralph run. Each named persona (principal-sde, staff-sre, quant, or any ad-hoc persona the user supplies) is run as an independent subagent that reads the diff plus the spec, writes a structured review to docs/ralph-state/reviews/, and tags every finding with a severity. The manager then walks the user through triage. Use when invoked as /ralph-qa, when the ralph loop reaches Phase 5, or when the user wants a "principal review" / "SRE review" / "quant review" of a specific diff.
---

# Ralph QA

Multi-persona review pass. Each persona is an independent subagent; the manager aggregates findings, presents them, and lets the user triage.

## Invocation

- From inside `/ralph` Phase 5: invoked automatically with the default persona set.
- Standalone: `/ralph-qa principal-sde,staff-sre` or `/ralph-qa quant` — any subset of the persona library, comma-separated.
- Ad-hoc persona: `/ralph-qa "review this as a database-internals expert who hates surprise IOPs"` — a free-text persona description is also valid, and gets the same review template applied.

If no persona is named, ask the user which to use and show the library.

## Default persona set

For ralph loop Phase 5, the default is **principal-sde + staff-sre**. The user picked these three at setup (principal-sde, staff-sre, quant); the runtime default is the first two because they apply to almost any change. `quant` should be requested explicitly when the change touches numerical or statistical correctness.

## Persona library

The shipped personas live in `personas/`:

- [principal-sde](personas/principal-sde.md) — architecture, design, deep modules, blast radius
- [staff-sre](personas/staff-sre.md) — reliability, observability, rollback, idempotency
- [quant](personas/quant.md) — numerical correctness, statistical validity, reproducibility

Adding a persona: drop a new `personas/<name>.md` file following the template at the top of [PERSONA-LIBRARY.md](PERSONA-LIBRARY.md). The manager will pick it up next run.

## Process

### 1. Gather

Read:

- `docs/ralph-state/specs/<issue-id>.md` (the spec)
- `git diff main..HEAD` (the change)
- `docs/ralph-state/DECISION-LOG.md` (what was already decided)
- `CONTEXT.md` and any ADRs whose filename matches the modules touched

### 2. Fan out

Spawn one subagent per selected persona, in parallel (single message, multiple Agent tool calls). Each subagent's prompt is constructed from:

1. The persona file (`personas/<name>.md`)
2. The spec excerpt
3. The diff (or a pointer to it if it's large)
4. The COMMON-REVIEW-TEMPLATE from [PERSONA-LIBRARY.md](PERSONA-LIBRARY.md)

### 3. Each persona writes

Each persona writes its findings to `docs/ralph-state/reviews/<issue-id>-<persona>.md` following [COMPLETENESS-RUBRIC.md](COMPLETENESS-RUBRIC.md). Every finding is tagged with one of three severities:

- `fix-it-now` — the run should not close until this is resolved. Triggers the auto-checkpoint in [../ralph-loop/HITL-CHECKPOINTS.md](../ralph-loop/HITL-CHECKPOINTS.md).
- `defer` — real, but can be a follow-up Linear issue.
- `nit` — style or polish; user can dismiss freely.

### 4. Aggregate and present

Manager reads all review files and presents a single compact table to the user:

```
QA review — ENG-1234

Reviewer       | fix-it-now | defer | nit
principal-sde  |     0      |   2   |  1
staff-sre      |     1      |   3   |  0

🔴 staff-sre — fix-it-now:
  "Missing observability on idempotency cache hit-rate. Without it,
   debugging a stuck client is a blind exercise."

🟡 principal-sde — defer:
  "Idempotency key formatter is duplicated in 2 modules. Should be
   a deep module, but not blocking."
  "Some test setup is non-trivial; consider extracting a builder."

🟡 staff-sre — defer:
  (3 items, see docs/ralph-state/reviews/ENG-1234-staff-sre.md)

Options:
  (1) Fix the staff-sre fix-it-now now (returns to Phase 4)
  (2) Show me the full report for any reviewer
  (3) Triage the defers (which become Linear issues?)
  (4) Dismiss everything and continue to Phase 6
```

### 5. Triage outcomes

For each finding, record outcome in the review file:

- `resolved` — fixed in this run; note the commit/slice
- `deferred` — Linear issue ID
- `dismissed` — rationale (auto-copied to `DECISION-LOG.md`)

A `fix-it-now` finding cannot be dismissed without a written rationale.

## Why personas as subagents, not as inline LLM voices

Three reasons:

1. **Independent context.** A subagent doesn't see the conversation history, the spec discussion, or the implementation justifications. It sees only the diff and the persona. That's the same independence you'd get from a real second-pair-of-eyes review.
2. **Parallelism.** Three personas run concurrently in one tool-call message. Sequential inline would be 3x slower.
3. **Token discipline.** Persona reports are written to disk, not pasted into chat. The manager surfaces only summaries.

## Calling QA outside the ralph loop

`/ralph-qa` is useful as a standalone command on any branch, not just ralph runs. If invoked outside a ralph run:

- Skip the state-file integration; write reviews to `/tmp/ralph-qa-<timestamp>/`
- Still produce the same persona report format
- Surface findings to the user the same way

## See also

- [PERSONA-LIBRARY.md](PERSONA-LIBRARY.md) — full template and rules for adding personas
- [COMPLETENESS-RUBRIC.md](COMPLETENESS-RUBRIC.md) — what each persona's checklist evaluates
