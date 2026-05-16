#!/usr/bin/env bash
# print-state-summary.sh — used by /ralph-status to render a compact view of docs/ralph-state/.
# This is a deterministic helper so the manager doesn't have to do markdown parsing inline.
#
# Usage: print-state-summary.sh [state-dir]
# Default state-dir: docs/ralph-state

set -euo pipefail

STATE_DIR="${1:-docs/ralph-state}"

if [[ ! -d "$STATE_DIR" ]]; then
  echo "No ralph state directory at $STATE_DIR. Run /setup-ralph."
  exit 1
fi

echo "=== Ralph state: $STATE_DIR ==="

# Flags first — these are the most attention-worthy
if [[ -f "$STATE_DIR/RESUME-AT.md" ]]; then
  echo
  echo "⏸  RESUME-AT present:"
  head -n 5 "$STATE_DIR/RESUME-AT.md"
fi

if [[ -f "$STATE_DIR/STUCK-AT.md" ]]; then
  echo
  echo "⛔ STUCK-AT present:"
  head -n 5 "$STATE_DIR/STUCK-AT.md"
fi

# Roadmap
if [[ -f "$STATE_DIR/ROADMAP.md" ]]; then
  echo
  echo "--- ROADMAP ---"
  # Show first 40 lines of ROADMAP for the active target + slice table
  head -n 40 "$STATE_DIR/ROADMAP.md"
fi

# Decision log count
if [[ -f "$STATE_DIR/DECISION-LOG.md" ]]; then
  count=$(grep -c '^## ' "$STATE_DIR/DECISION-LOG.md" || true)
  echo
  echo "--- DECISION-LOG: $count entries total ---"
fi

# Reviews
if [[ -d "$STATE_DIR/reviews" ]]; then
  echo
  echo "--- Reviews ---"
  for f in "$STATE_DIR/reviews"/*.md; do
    [[ -e "$f" ]] || continue
    verdict=$(grep -E '^## Verdict' -A 1 "$f" | tail -n 1 || echo "(no verdict)")
    echo "  $(basename "$f") — $verdict"
  done
fi

# Specs
if [[ -d "$STATE_DIR/specs" ]]; then
  echo
  echo "--- Specs in flight ---"
  for f in "$STATE_DIR/specs"/*.md; do
    [[ -e "$f" ]] || continue
    echo "  $(basename "$f")"
  done
fi
