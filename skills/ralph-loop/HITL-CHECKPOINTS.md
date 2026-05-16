# HITL Checkpoints — when to stop and ask

The ralph loop is autonomous-with-supervision: most iterations run AFK, but the manager **must** pause for human input at the checkpoints listed here. Treat these as hard stops — the cost of a wrong call at one of these is much higher than the cost of waiting 60 seconds for the user.

## Always-checkpoint phases

These happen every run, no exceptions:

| Phase | Checkpoint | What the user is approving |
|---|---|---|
| 2 | Spec approval | The spec captures what we're building |
| 3 | Slice breakdown | Granularity is right, dependency order is right, HITL/AFK markers are right |
| 5 | Persona findings | Which findings to fix now, which to defer, which to dismiss |
| 6 | Completeness sign-off | We're actually done |

## Always-checkpoint slices

Any slice marked **HITL** in Phase 3 gets a checkpoint at Step 3 of its iteration. The marker exists because the slice involves judgment a human should make: a contract design, a user-facing copy choice, a migration with downtime risk, etc.

## Auto-triggered checkpoints (mid-iteration)

These trigger inside a single AFK slice if the manager detects one of the conditions below. When triggered, the manager halts the current iteration before invoking `/tdd` and asks the user to weigh in.

1. **Architectural change** — the planned diff would add or remove a top-level module, introduce a new layer between existing modules, or contradict an entry in `docs/adr/`. Stop. Surface the conflict. Offer a new ADR (per `/grill-with-docs` rules).

2. **New external dependency** — `npm install`, `pip install`, `cargo add` of anything not already in the lockfile. Stop. Ask which package and why. (Supply-chain risk + license risk are non-recoverable from inside the loop.)

3. **Schema change** — DDL, ORM model fields, migration files. Stop. Ask for the rollback plan and whether the migration is online-safe.

4. **API contract change** — a public HTTP endpoint changes its request or response shape, an exported function changes its signature, a Kafka/Pub-Sub message schema changes. Stop. Ask about backwards compatibility and downstream consumers.

5. **Security boundary** — anything that touches auth, authz, secrets, PII handling, or input validation at a trust boundary. Stop. Ask the user to confirm the threat model, and consider invoking `/ralph-qa security` even if security wasn't in the chosen persona list.

6. **Cost-sensitive change** — provisioning new infrastructure, increasing instance sizes, adding a paid SaaS integration, raising a quota. Stop. Surface estimated cost delta.

7. **Persona "Fix it now" finding** — if a QA persona returns a finding it tags `severity: fix-it-now`, do not continue Phase 4. Treat the finding as the next slice.

8. **Subagent reports conflicting state** — if two parallel Explore subagents return contradictory accounts of the codebase, stop. Show both reports. Ask the user to disambiguate before continuing.

## What a checkpoint looks like in chat

The manager prints a compact summary plus the explicit choices:

```
⏸  HITL checkpoint — Slice 4, Auto-trigger: SCHEMA-CHANGE

Current slice: "Persist idempotency key with order"
The plan adds a NOT NULL column to a 50M-row `orders` table.
The migration as drafted takes a brief exclusive lock during DEFAULT backfill.

Options:
  (1) Approve as drafted (you accept the brief lock)
  (2) Switch to nullable + backfill job (no lock, two-step rollout)
  (3) Show me the migration before I decide
  (4) Skip this slice; come back later

Your call?
```

Use **numbered options**, not free-text prompts. They render reliably across UIs and the user can answer with one keystroke. Always include "show me more before deciding" and "skip this slice" as options.

## What if the user is AFK

If 30 minutes pass without an answer, write `docs/ralph-state/RESUME-AT.md` (per `STATE-FILE.md` template) and exit the loop cleanly. Do NOT pick option (1) by default. The whole point of the checkpoint is that the wrong default is expensive.

## Optional checkpoints

These are off by default but can be enabled in `docs/agents/issue-tracker.md` under a `[ralph]` section:

- `checkpoint_every_slice = true` — pause after every slice completes, even AFK ones. Useful for new projects where the user wants tighter oversight.
- `checkpoint_before_commit = true` — pause before the manager would auto-commit. Useful if commits trigger CI cost or downstream automation.

## What never warrants a checkpoint

- Test refactors, even big ones. Tests are not the contract.
- Comment-only changes.
- Renaming a variable or extracting a private helper, as long as the public interface is unchanged.
- Reading code (Explore subagents) — that's free; do as much of it as needed.
