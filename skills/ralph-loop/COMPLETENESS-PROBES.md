# Completeness Probes — Phase 6

After QA in Phase 5 and before close-out in Phase 7, the manager runs a set of mechanical probes to verify the issue is actually done. These catch the "looks done but isn't" failure mode — the most expensive bug class in ralph runs.

## Probes (run in this order)

### Probe 1 — Acceptance criteria coverage

For each acceptance criterion in `docs/ralph-state/specs/<issue-id>.md`:

- Find a test that asserts it (Explore subagent)
- If no test asserts it, that's a finding

Pass if: every acceptance criterion has at least one test that demonstrably fails when the criterion is violated.

### Probe 2 — Placeholder / TODO sweep

Dispatch an Explore subagent: "Find any new TODO, FIXME, XXX, or `unimplemented!()` markers added during this run. Compare against `git diff main..HEAD`."

Pass if: zero new placeholders OR every new placeholder has a corresponding entry in `docs/ralph-state/ROADMAP.md` marked `deferred` with a Linear issue ID for follow-up.

### Probe 3 — Spec/code drift

Dispatch an Explore subagent: "Compare the spec at `docs/ralph-state/specs/<issue-id>.md` against the diff in `git diff main..HEAD`. Flag spec items not implemented, and flag code changes not anticipated by the spec."

Pass if: no unexplained code changes AND no missing spec items. If there are unexplained changes, that's not automatically bad — but they must be added to `DECISION-LOG.md` before sign-off.

### Probe 4 — Test seam quality

For each new test file, the manager dispatches a Plan subagent to read it and answer:

- Does this test verify behavior through a public interface, or does it inspect internals?
- Would this test break under a reasonable refactor of the same behavior?

Pass if: no test was flagged as testing implementation rather than behavior. (Per `/tdd` philosophy.)

### Probe 5 — Regression sweep

Run the full test suite (one subagent, sequential). All tests must pass, including ones unrelated to this issue. Following the Ralph principle: "if tests unrelated to your work fail then it's your job to resolve these tests as part of the increment."

Pass if: full suite green.

### Probe 6 — Static analysis / lint clean

Run whatever static analysis the project has (`tsc`, `mypy`, `cargo check`, `eslint`, `ruff`, etc.) via one subagent. Project setup file (`docs/agents/issue-tracker.md`) records the commands.

Pass if: no new warnings or errors compared to `main`.

### Probe 7 — Persona findings closed

Walk `docs/ralph-state/reviews/<issue-id>-*.md`. Every finding must be one of:

- `resolved` — fixed in this run, with the commit/slice noted
- `deferred` — accepted as-is, with a Linear follow-up issue ID
- `dismissed` — explicit rationale recorded in `DECISION-LOG.md`

Pass if: nothing remains in `open` state.

## What a probe failure looks like

The manager surfaces probe failures in a compact table and asks the user to resolve before moving to Phase 7:

```
⛔  Completeness probes failed

| Probe | Status | Detail |
|---|---|---|
| 1. Acceptance criteria | ❌ | "Replays original response on duplicate key" — no test asserts the response body |
| 2. Placeholders | ✅ | clean |
| 3. Spec/code drift | ⚠ | `src/orders/idempotency_cache.rs` not in spec |
| 4. Test seams | ✅ | clean |
| 5. Regression | ✅ | 247 passed |
| 6. Static analysis | ✅ | clean |
| 7. Persona findings | ❌ | 1 open (staff-sre, severity: defer) |

Options:
  (1) Fix probe 1 now (spawn a TDD iteration for the missing assertion)
  (2) Defer probe 1 (create Linear follow-up, accept the gap)
  (3) Explain probe 3 (add to DECISION-LOG)
  (4) Show me probe 7's open finding

Your call?
```

## When all probes pass

The manager presents a one-screen summary: spec excerpt, list of slices shipped, tests added, files touched, and an explicit "Sign off as done?" prompt. Do NOT auto-advance to Phase 7 without the user signing off — even all-green probes can miss something the user knows.

## Why probes, not "ask the LLM if it's done"

Probes are deterministic. Asking an LLM "is this done?" produces an autoregressive answer that's biased toward "yes" — the LLM has been chasing its reward function (compiling code, passing tests) and would prefer to declare victory. Probes are checklists with explicit pass/fail criteria; they don't fall to the same bias.
