---
name: dev-lifecycle
description: Master orchestrator for the full software development lifecycle (SDLC). Use to start a new feature or bugfix task. Coordinates brainstorming, planning, plan execution (subagent-driven or native, TDD inside), verification, completion, and automated merge request review. Built for superpowers v6.4.2+ (compatible with v7).
---

# Development Lifecycle Master Skill

Use this skill as a conductor for a structured 6-phase development workflow built on superpowers v6.4.2+ (also v7). Pause at each checkpoint and ask for explicit user confirmation before moving to the next phase.

Several superpowers skills already end with their own approval question (brainstorming's design approval, writing-plans' plan review + execution choice, finishing-a-development-branch's options menu). At those phases the sub-skill's question IS the checkpoint: ask it once, do not add a second "should I continue?" on top.

Skill names are written as `superpowers:<name>` (plugin install). When superpowers is copied into `~/.claude/skills`, the same skills are listed without the prefix (e.g. `brainstorming`); use whichever name the skill list shows.

## Workflow

### Phase 1: Brainstorming
- Invoke `superpowers:brainstorming`.
- Let it run its own conversation and classify the work. Do not force a design doc onto a task it classified as lighter.
- Track the path it picks, because it decides the route (v6.4.x names first, v7 names in brackets):
  - **Spike** (feasibility question, output is an answer) → report the recommendation; the workflow ends there. Keeping spike code is a new task.
  - [v7 only] **Quick, clear task** → brainstorming does it directly. Skip to Phase 4.
  - **Bounded** [v7: small change] (short design approved in chat) → skip Phase 2; go to Phase 3 with the small-change route.
  - **Architectural** [v7: project] (written spec in `docs/superpowers/specs/`) → Phase 2.
- If the work grows mid-task, step up to the heavier path. Nothing downgrades mid-task.
- Checkpoint: brainstorming's HARD-GATE approval (the chat design for bounded work, the written spec for architectural work). Nothing gets built before this approval.

### Phase 2: Planning (architectural only)
- Invoke `superpowers:writing-plans`. Plans go to `docs/superpowers/plans/` and record decisions (files, signatures, test assertions, spec values, Review Focus), not full code.
- Checkpoint: writing-plans' own handoff. The user reviews the saved plan AND picks an execution method:
  - **Subagent-driven** → `superpowers:subagent-driven-development` (fresh implementer + reviewer per task; most thorough).
  - **Native** → `superpowers:executing-plans` (I implement every task in this session; cheapest).
  - If the user already named a method when starting the task, keep it and only ask for the plan review.

### Phase 3: Implementation
- **Architectural route:** run the skill chosen in Phase 2. Set up isolation with `superpowers:using-git-worktrees` if the skill asks for it. Both skills apply TDD per task and end with a whole-branch review on the most capable model.
  - These skills run the whole plan without stopping between tasks. Do NOT insert per-task checkpoints. They stop only for destructive/irreversible actions, security-sensitive actions, external side effects (push, merge, publish), or a plan too broken to continue.
  - Both skills hand off to `superpowers:finishing-a-development-branch` at the end. Intercept that handoff: run Phase 4 first, then Phase 5.
- **Small-change route (bounded):** invoke `superpowers:test-driven-development` directly. Write failing tests first, then implement until they pass.
- On a bug or unexpected test failure, use `superpowers:systematic-debugging` before changing code.
- Checkpoint: Ask, "Implementation is finished (final review: <clean / findings fixed>). Can I proceed to full verification?"

### Phase 4: Verification
- Invoke `superpowers:verification-before-completion`.
- Run the **project's whole test suite** (not just the new test file), plus linters, type checks, and build. Report every failing test by name, including ones not caused by this change.
- **Full-flow check (required when the change touches a path that crosses components, e.g. gateway → core → DB → bank):** unit tests alone are not enough. Run the real built artifacts chained together against a test DB with third-party services replaced by a mock server, and call the entry point from outside with requests in the real format (use captured production logs or payloads when available). Mocking the next component in the chain does not count as full-flow. Prefer reproducing the bug on the old build first (red), then re-run on the fixed build (green). Never run against production.
- In the report, state separately what ran for real (full-flow), what is unit-test only, and what was not verified.
- Project instructions (CLAUDE.md) override this: if they forbid running build/test commands, do not run them. Say explicitly what was not verified and give the user the exact commands to run.
- Checkpoint: Ask, "Verification <succeeded / was skipped per project rules: ...>. Should I proceed to finishing the branch?"

### Phase 5: Completion
- Invoke `superpowers:finishing-a-development-branch`. Present its options menu exactly as written (merge locally / push and create a PR or MR / keep as-is).
- Push or create a merge request only when the user picks that option. Use the repository's hosting tools (`glab` for GitLab).
- Checkpoint: if an MR was created, ask, "The merge request has been created. Should I run automated MR review?" If the user picked another option, the workflow ends here.

### Phase 6: Automated Review
- Invoke the `mr-reviewer` skill.
- Analyze the merge request, assign a score, and post structured feedback.
- To act on review feedback afterward, use `superpowers:receiving-code-review`.
- Final report: tell the user the task is complete and provide the merge request link when available.

## Usage Instructions

When the user says "Start task: <task>" or "Bat dau task: <task>":

1. Initialize this workflow.
2. Track the active phase, the work size from Phase 1, and the execution method from Phase 2 across turns.
3. Never skip a checkpoint. Require explicit confirmation such as "y", "yes", "dong y", or equivalent before moving forward. Skipping a whole phase because of the Phase 1 path is not skipping a checkpoint.
4. If a referenced skill is unavailable, continue with the same phase manually and state the fallback briefly.
5. If the session goes wrong (repeated work, an ignored plan, a skill that did not fire, unexpected cost), suggest `superpowers:diagnosing-superpowers`.
