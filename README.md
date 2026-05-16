# ralph-loop

A Claude Code plugin that drives a Linear issue from spec to merged code via a recursive manager-loop pattern. The main session acts as a manager; it fans research and implementation out to subagents, persists state to `docs/ralph-state/`, and iterates until the issue is verifiably done — with human-in-the-loop checkpoints at every big decision.

Composes with Matt Pocock's engineering skills (`/to-prd`, `/to-issues`, `/tdd`, `/grill-with-docs`, `/diagnose`, `/handoff`). The Ralph loop pattern itself is Geoffrey Huntley's; this plugin adapts it for the way Claude Code skills compose.

## Install

This repository is both a Claude Code **plugin** (manifest at `.claude-plugin/plugin.json`) and a one-plugin **marketplace** (manifest at `.claude-plugin/marketplace.json`), so it works with the native `/plugin` command.

### Native Claude Code install

```
/plugin marketplace add diprotis/ralph-loop
/plugin install ralph-loop@ralph-loop
```

The first command registers this repo as a marketplace (it clones the repo and reads `.claude-plugin/marketplace.json`). The second installs the `ralph-loop` plugin from that marketplace. The `@ralph-loop` suffix disambiguates the marketplace when multiple are registered.

### npx (via the third-party `skills` installer)

If you have `npx` and don't mind a third-party installer:

```
npx skills@latest add diprotis/ralph-loop
```

This is Matt Pocock's `skills.sh` installer; it wraps the marketplace flow above. Convenient one-liner, but it's not Anthropic-official.

### Local install (no GitHub needed)

If you want to test before pushing, point Claude Code at the local folder:

```
/plugin marketplace add /path/to/ralph-loop
/plugin install ralph-loop@ralph-loop
```

## Commands

- `/setup-ralph` — one-time per-repo configuration. Records Linear team, state-directory location, default persona panel.
- `/ralph <linear-issue-id-or-url>` — run the full ralph loop on the given issue. Stops at HITL checkpoints; resumable via the state directory.
- `/ralph-qa <persona1,persona2,...>` — standalone persona QA review of the current diff. Useful outside a ralph run too.
- `/ralph-status` — compact one-screen status of the current run.

## Skills

- `ralph-loop` — the manager loop itself. The main SKILL.md plus six reference files (manager loop algorithm, context loading, state schema, HITL checkpoints, swarm dispatch, completeness probes).
- `ralph-qa` — persona-driven QA. The default panel is principal-sde + staff-sre, with quant available on demand. Three shipped personas live in `skills/ralph-qa/personas/`. Add a new persona by dropping a file in that directory — no plumbing change needed.
- `setup-ralph-loop` — the per-repo configuration skill.

## The seven phases

A `/ralph` invocation walks through:

1. **Context load** — pulls the target issue plus the last 5-6 related Linear issues; compresses each into `docs/ralph-state/issue-history.md`.
2. **Spec** — `/grill-with-docs`-style spec authoring. **HITL checkpoint.**
3. **Slice breakdown** — vertical slices, each AFK or HITL. **HITL checkpoint.**
4. **Implement** — the actual loop. One slice per iteration: Explore → Plan → (HITL if needed) → `/tdd` → state update.
5. **Persona QA** — fans review to multiple persona subagents. **HITL checkpoint** to triage findings.
6. **Completeness probes** — mechanical checks (acceptance criteria covered, no placeholders, no spec/code drift). **HITL sign-off.**
7. **Close out** — updates Linear, archives state, optionally `/handoff`.

## Why the manager doesn't read code itself

Following Geoffrey Huntley's principle, the primary context is a scheduler. Source-file reads, test runs, and persona reviews all happen in subagents. The manager reads small state files (under `docs/ralph-state/`), holds the roadmap in its head, and dispatches.

This keeps the loop sustainable across many iterations. A run that ralphs through 10 slices uses the same manager-context footprint as a run that ralphs through 2.

## State directory

`docs/ralph-state/` is versioned with the repo — deliberately, so teammates can see the decisions made during a run in the PR. The schema is in [`skills/ralph-loop/STATE-FILE.md`](skills/ralph-loop/STATE-FILE.md).

## Reviewer personas

Three ship by default. Each is a markdown file at [`skills/ralph-qa/personas/`](skills/ralph-qa/personas/) defining the role's operating philosophy, red flags, and verdict bias:

- **principal-sde** — architecture, deep modules, blast radius
- **staff-sre** — reliability, observability, rollback
- **quant** — numerical correctness, statistical validity, reproducibility (opt-in)

The runtime panel is configurable per repo and per-invocation. Ad-hoc personas (`/ralph-qa "review as a perf engineer obsessed with cache lines"`) work too.

## Prerequisites

The plugin assumes Matt Pocock's engineering skills are installed in the same Claude Code workspace (`/to-prd`, `/to-issues`, `/tdd`, `/grill-with-docs`, `/diagnose`, `/handoff`). It calls into them by name from inside the manager loop.

It also assumes:

- A Linear MCP is connected and authenticated
- `CONTEXT.md` and `docs/adr/` exist (or `/setup-ralph` will offer to scaffold empty ones)
- The repo has a working test runner the manager can invoke

## Credits

The Ralph loop pattern is from [Geoffrey Huntley's "Ralph Wiggum as a software engineer"](https://ghuntley.com/ralph/). The engineering-skill composition vocabulary (vertical slices, deep modules, HITL/AFK, ADR/CONTEXT discipline) is from [Matt Pocock's skills](https://github.com/mattpocock/skills). This plugin sits on top of both.
