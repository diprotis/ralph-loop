---
description: Run the ralph loop end-to-end on a Linear issue. Loads context, drives spec → slices → TDD → QA → close, with HITL checkpoints. Argument: a Linear issue id or URL.
argument-hint: <linear-issue-id-or-url>
---

You are being invoked as the manager of a ralph loop run.

Load and follow the `ralph-loop` skill. The skill's main file is `skills/ralph-loop/SKILL.md` in this plugin — read it first if you haven't loaded it yet. The supporting reference files (MANAGER-LOOP.md, CONTEXT-LOADING.md, STATE-FILE.md, HITL-CHECKPOINTS.md, SWARM-DISPATCH.md, COMPLETENESS-PROBES.md) are linked from the SKILL.md as you'd expect — read them on demand, not eagerly.

If the user passed a Linear issue id or URL as an argument, treat that as the target issue. If they passed nothing, ask which issue to ralph and offer the three most-recently-updated issues assigned to them.

Before doing anything else:

1. Check that `docs/ralph-state/` exists and `docs/agents/issue-tracker.md` has a `[ralph]` section. If either is missing, invoke `/setup-ralph` first.
2. Check whether `docs/ralph-state/RESUME-AT.md` exists. If it does, ask the user whether to resume the in-flight run or start a new one.
3. Confirm the Linear MCP is connected and can read the target issue.

Then proceed through the seven phases as described in the SKILL.md. Stop at every HITL checkpoint. Do not skip a checkpoint without the user typing `skip`.

This is a long-running task. Expect to issue many tool calls, dispatch many subagents, and have multiple user interactions. Keep the state files current after every iteration so that any session restart is recoverable.
