---
description: Show a compact status summary of the current ralph run from docs/ralph-state/. Useful when resuming a session or checking progress.
---

You are being invoked to report the current state of an in-flight ralph run.

Read the state directory and produce a one-screen summary:

1. **Active target.** Read `docs/ralph-state/ROADMAP.md` and identify the current Linear issue.
2. **Slices.** Show the slice table: count of `done`, `in-progress`, `blocked`, `pending`.
3. **Last activity.** Show the most recent ROADMAP entry's timestamp and notes.
4. **Decisions made.** Count entries in `docs/ralph-state/DECISION-LOG.md` from this run.
5. **Reviews.** List any persona review files in `docs/ralph-state/reviews/` and their verdicts.
6. **Flags.** If `RESUME-AT.md` or `STUCK-AT.md` exist, surface them at the top.

Format as a compact table; aim for under 30 lines of chat output. Do not read source code. Do not dispatch subagents. This is purely a read of the state directory.

After the summary, ask: "Resume the run with /ralph, or want to look at a specific slice?"
