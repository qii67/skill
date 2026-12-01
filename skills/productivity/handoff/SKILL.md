---
name: handoff
description: "ONLY load when the user explicitly invokes /handoff or $handoff. Compact the current conversation into a handoff document for another agent or session to pick up."
argument-hint: "What will the next session be used for?"
disable-model-invocation: true
---

Write a handoff document summarising the current conversation so a fresh agent session can continue the work seamlessly.

## Where to save

- Inside a project repository: save to `.scratch/handoffs/<YYYYMMDD-HHMM>-<slug>.md` (create the directory if needed; if `.scratch/` is not yet ignored by git, add `.scratch/` to `.git/info/exclude` so temporary handoffs never pollute commits).
- Outside a project repository (or if the user prefers OS temp): save to `$TMPDIR` (else `/tmp`; `%TEMP%` on Windows).
- Report the exact saved file path at the end so the user can paste it into the next session.

## Rules

- Include a "Suggested next skills" section naming which manual skills the user may want to invoke next (for example `/grill`, `/to-spec`, `/implement`, `/interrogate`, `/deslop`, `/unslop`).
- Include settled decisions, dead ends already ruled out, and the exact next entry point.
- Do not duplicate content already captured in other artifacts (specs in `.scratch/specs/`, plans, ADRs, commits, diffs). Reference them by path instead.
- Redact any sensitive information, such as API keys, passwords, or personally identifiable information.
- If the user passed arguments, treat them as a description of what the next session will focus on and tailor the doc accordingly.
