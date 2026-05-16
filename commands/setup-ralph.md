---
description: One-time per-repo setup for the ralph-loop plugin. Configures Linear scope, state directory, default persona panel. Run once before the first /ralph invocation.
---

You are being invoked to configure the ralph-loop plugin for this repository.

Load and follow the `setup-ralph-loop` skill (`skills/setup-ralph-loop/SKILL.md` in this plugin). The skill walks the user through three configuration decisions one at a time, then writes the config to `docs/agents/issue-tracker.md` under a `[ralph]` section and scaffolds `docs/ralph-state/`.

This setup is idempotent — re-running it shows the current config and asks what (if anything) to change.
