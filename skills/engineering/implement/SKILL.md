---
name: implement
description: "ONLY load when the user explicitly invokes /implement or $implement. Implement a piece of work based on a local spec or the current conversation."
disable-model-invocation: true
---

Implement the work already decided upstream in a spec file or in the current conversation. Do NOT reopen or re-interview settled design decisions.

## Process

1. **Locate the source of truth**:
   - If the user passed a spec path (e.g. `.scratch/specs/<slug>.md`), read it and state its title/goal before starting.
   - Otherwise, check `.scratch/specs/` for a matching spec or use the settled agreements in the current conversation thread. If the target is ambiguous, ask briefly.

2. **Choose the verification loop (pragmatic TDD)**:
   - For testable domain/service/module logic in projects with a test runner: read `../tdd/SKILL.md` directly using your file-reading tool and follow its red → green loop at pre-agreed seams.
   - For pure UI/styling work, glue scripts, prompts/configs, or projects without an automated test harness: do NOT write artificial or implementation-coupled unit tests. Confirm with the user and verify via build/typecheck plus a real execution run (CLI command, local server/browser check, or native app run).

3. **Execute cleanly**:
   - Prefer subtraction and reuse of existing codebase patterns before adding new abstractions.
   - Run typechecking/linting and relevant single test files regularly during implementation, and run the full verification suite once at the end.

4. **Commit and review**:
   - Once green, commit your work to the current branch.
   - Read `../code-review/SKILL.md` directly using your file-reading tool and run the two-axis review against the pre-implementation commit/merge-base. Commit any fixes on top.
