# Persona Library

Personas are individual review voices. Each is a self-contained markdown file in `personas/` that defines: who the reviewer is, what they care about, what their failure modes are, and what they ignore. The manager builds each persona subagent's prompt by combining the persona file with the common review template below.

## Adding a persona

Drop a file at `personas/<name>.md`. Use a kebab-case filename (`security-engineer`, `db-internals-expert`, `accessibility-reviewer`). The file must contain:

- A 1-sentence definition of the role
- 4-8 bullet points of what they care about
- 2-4 bullet points of what they explicitly **don't** care about (so they don't drift into other personas' lanes)
- An optional list of red flags they pattern-match on
- An example finding written in their voice

When a persona is added or modified, no plumbing change is needed — the manager picks it up by filename.

## Common review template

The manager attaches this template to every persona subagent's prompt:

```
You are reviewing a code diff in the voice of <persona name>. The persona definition is below; treat it as your operating philosophy for this review.

Your output must be a markdown file with EXACTLY this structure:

# <Persona name> review of <issue-id>

## What I read
- Spec excerpt I focused on
- Modules touched (from the diff)
- ADRs and CONTEXT.md entries I checked

## Findings

### 🔴 fix-it-now (cannot ship without resolving)
Each finding:
- **Issue:** one sentence
- **Why it matters:** 1-2 sentences in your voice
- **Suggested fix:** 1 sentence (not implementation; direction)

### 🟡 defer (real but not blocking)
(same shape as fix-it-now)

### ⚪ nit (style / polish)
(same shape)

## What I didn't review
Bullets of explicit out-of-scope items — things another persona would catch, or things outside your operating philosophy. Be explicit. Saying "nothing" is rarely accurate.

## Verdict
One of: `ship`, `ship-with-defers`, `do-not-ship-until-fix-it-now-resolved`.
```

The persona file fills in the voice; the template fixes the structure so the manager can aggregate across personas mechanically.

## Severity contract

The three severities have load-bearing meaning:

- **fix-it-now** — blocks Phase 6 sign-off. Triggers the `fix-it-now` auto-checkpoint in [../ralph-loop/HITL-CHECKPOINTS.md](../ralph-loop/HITL-CHECKPOINTS.md). Use sparingly — a reviewer who marks everything fix-it-now becomes noise.
- **defer** — real and tracked. Becomes a Linear follow-up issue unless dismissed with rationale in DECISION-LOG.
- **nit** — disposable. The user is free to dismiss without recording rationale.

If a persona is producing too many fix-it-nows, tune the persona file (add a "what I don't care about" line, sharpen its scope). If a persona is producing zero fix-it-nows on changes a senior would clearly block, the persona file is too weak — sharpen its red-flags list.

## Anti-personas

Don't ship personas that:

- Just say "look for bugs" — too unfocused; produces low-quality findings.
- Duplicate another persona's lane — staff-sre and a "DevOps" persona will repeat each other. Merge them.
- Have no opinions — a persona is a *voice*, not a checklist. If the file is all checkbox lists, the subagent will write generic feedback.

Read [personas/principal-sde.md](personas/principal-sde.md) as the canonical example.

## Combining personas

The user can request any subset by name on the command line. Examples:

- `/ralph-qa principal-sde` — quick architecture sanity-check
- `/ralph-qa principal-sde,staff-sre,quant` — full default panel (used in Phase 5)
- `/ralph-qa staff-sre,security-engineer` — for an SRE+security focus, e.g. on a payments change

Order doesn't matter — subagents run in parallel.

## When to ship a finding to Linear

After triage:

- `fix-it-now` → must be resolved in the current run (returns to Phase 4 as a new slice).
- `defer` → file a Linear issue. Prefix the title with `[from /ralph-qa: <persona>]` so the team knows the source.
- `dismissed` → no Linear issue, but the dismissal rationale must go in `DECISION-LOG.md`. This is the audit trail.
