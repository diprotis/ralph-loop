# Swarm Dispatch — fanning work out to subagents

The manager's primary context is precious. The Ralph principle: "your primary context window should operate as a scheduler." Everything heavy goes to a subagent via the Agent tool.

## When to dispatch

Dispatch to a subagent when the task involves:

- **Reading more than ~300 lines of source** — Explore subagent
- **Reading many files to answer one question** — Explore subagent, "very thorough" breadth
- **Designing a slice's implementation plan** — Plan subagent
- **Running a QA review under a specific persona** — see [../ralph-qa/SKILL.md](../ralph-qa/SKILL.md)
- **Test runs that produce >100 lines of output** — sandbox in a subagent, have it return only the pass/fail summary + the failing assertion
- **Web research / external doc lookups** — general-purpose subagent

Do NOT dispatch when the task is:

- Updating a state file under `docs/ralph-state/` — manager only
- Posting to Linear — manager only
- Asking the user a question — manager only
- Reading a single file ≤ 200 lines — just use Read directly

## How to dispatch

Use the Agent tool with `subagent_type` selected for the task:

- `Explore` for "find / locate / check whether X exists in the codebase"
- `Plan` for "design an implementation strategy for slice Y"
- `general-purpose` for everything else, including persona-based QA reviews

Always include in the prompt:

1. The slice spec excerpt (so the subagent isn't operating blind)
2. The relevant snippet of `CONTEXT.md` if domain vocabulary matters
3. An explicit word/line budget for the report
4. An instruction not to write to any file under `docs/ralph-state/`

## Parallelism

Following the Ralph principle of "many subagents for read, few for write":

- **Read-heavy fan-outs** (Explore searches in multiple keyword spaces, parallel persona reviews, parallel issue summaries): up to **5 in parallel** in one tool-call message.
- **Build / test runs**: **one at a time**. Parallel test runs cause back-pressure on the shared dev environment and produce flaky signals.
- **Anything that writes**: serialize. The manager processes write-effects one at a time.

## Returning to the manager

Each subagent returns a single message summarizing what it did. The manager must:

1. Read the summary
2. Spot-verify load-bearing claims (open the cited files, re-run the failing test) — trust but verify
3. Integrate the verified findings into the state files
4. Discard the rest of the report from working context (do not paste full subagent reports into chat)

This last step is what keeps the loop sustainable across many iterations.

## Anti-patterns

- **"Just ask the subagent to also commit the change."** No. The subagent has the context to plan or to find, not to commit. Commits affect state outside the loop.
- **"Run all 6 slice implementations in parallel."** No. One slice per iteration. The whole point is that the manager can react to each slice before the next starts.
- **"Pass the full state directory to every subagent."** No. Pass only the spec excerpt and history entry directly relevant to the task. Over-allocating context to subagents wastes tokens and degrades their output.

## Example dispatch (Explore for a new slice)

The manager's tool-call argument might look like:

```
description: "Find idempotency-key handling sites"
subagent_type: "Explore"
prompt: """
Slice 5 of ENG-1234: 'Reject duplicate idempotency keys with 409'.

Spec excerpt:
> Server must reject a POST /checkout call that uses an idempotency-key
> already seen in the past 24h with HTTP 409 and the original response body.

Search the codebase for:
1. Existing idempotency or de-dup logic (any module, any spelling)
2. The current POST /checkout handler and its surrounding tests
3. Any cache or short-TTL store we already use that could hold the keys

Report under 250 words:
- (a) file paths and the symbol names involved
- (b) test files that cover the checkout handler
- (c) any prior idempotency-key attempts (look for TODO/FIXME)

Do NOT modify any files. Do NOT write under docs/ralph-state/.
"""
```

The Plan subagent gets a similar shape, just asking for design instead of discovery.
