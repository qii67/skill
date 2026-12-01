---
name: deslop
description: "ONLY load when the user explicitly invokes /deslop or $deslop. Remove AI-generated code slop and clean up code style in the current diff."
disable-model-invocation: true
---

# Remove AI code slop

Check the diff against the base branch (or uncommitted working tree changes if on the base branch) and remove AI-generated slop introduced in the change.

## Focus Areas

- Extra comments that are unnecessary or inconsistent with local style
- Defensive checks or try/catch blocks that are abnormal for trusted code paths
- Casts to `any` (or equivalent type escapes) used only to bypass type issues
- Deeply nested code that should be simplified with early returns
- Dead wrappers, unused helpers, or patterns inconsistent with the surrounding codebase

## Guardrails

- Keep behavior unchanged unless fixing a clear bug.
- Prefer minimal, focused edits over broad rewrites.
- Keep the final summary concise (1-3 sentences).
