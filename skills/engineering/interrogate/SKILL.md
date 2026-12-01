---
name: interrogate
description: "ONLY load when the user explicitly invokes /interrogate or $interrogate. Adversarial review where adversaries try to break a change or design, and only findings proven by a real run survive."
disable-model-invocation: true
---

# Interrogate

Adversaries try to break a change or a design. A finding survives only when a run proves it. Report the findings. Do not apply fixes.

## Frame

The scope is what the user names. Otherwise it is the branch diff from its merge base with the base branch, through the working tree. Restate in your own words what the user's goals are and what problem this change or design is trying to solve (from the user's message, local `.scratch/specs/`, commits, and PR description). Ask the user when the intent is unclear.

## Fan out

Spawn 2 to 3 parallel general-purpose sub-agents (using isolated git worktrees or temporary directories such as `/tmp/interrogate-<slug>/adversary-<n>/` with any uncommitted changes copied in, so repro scripts never dirty the user's working tree). If a model config exists (such as `~/.agents/pstack-models.md`, `~/.claude/rules/pstack-models.md`, or `~/.cursor/rules/pstack-models.mdc`), honor its `interrogate reviewers` line; otherwise omit explicit model overrides and run on the current session's default sub-agent model. (If the harness cannot spawn sub-agents, run two independent adversarial passes yourself using `/tmp/interrogate-<slug>/` for repros.)

Give each adversary the scope, the restated intent, its isolated scratch/worktree path, and this exact brief:

> Break this change. Prove each finding with a run against the real code, such as a failing test, a repro script, or command output that shows the wrong behavior. For a design or plan, run a prototype or probe the current tree. Keep repros in your own worktree or scratch directory, never modifying the main workspace. Report each finding with a title, the exact command, the output it printed, and the output the intent requires. Leave out anything you did not run. That covers style, naming, structure, and risks that need a future change to matter. No findings is a valid result.

## Verify

Verify each candidate finding yourself by rerunning its exact command (cleaning up any temporary repro files afterward so `git status` in the main workspace stays clean). Keep a finding ONLY when the rerun output reproduces the failure and the failure genuinely breaks the stated intent. Drop the rest. Merge findings that share a root cause.

Adversaries find different failures, so the final verdict keeps every verified finding across all adversaries.

## Output

- **Intent**: the restatement.
- **Findings**: for each verified finding, the command, its output, how it breaks the intent, and which adversary pass found it. Say "no verified findings" when none survive.
- **Dropped**: for each adversary pass, the count of dropped findings and why.
