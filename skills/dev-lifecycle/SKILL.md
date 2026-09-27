---
name: dev-lifecycle
description: Master orchestrator for the full software development lifecycle (SDLC). Use to start a new feature or bugfix task. Coordinates brainstorming, planning, TDD implementation, verification, completion, and automated merge request review.
---

# Development Lifecycle Master Skill

Use this skill as a conductor for a structured 6-phase development workflow. Pause at each checkpoint and ask for explicit user confirmation before moving to the next phase.

## Workflow

### Phase 1: Brainstorming
- Invoke the `brainstorming` skill when available.
- Clarify requirements, edge cases, constraints, and architectural impact.
- Checkpoint: Ask, "Do you agree with this design/approach so I can proceed with detailed planning?"

### Phase 2: Planning
- Invoke the `writing-plans` skill when available.
- Create or update a plan that lists expected file changes and test strategy.
- Checkpoint: Ask, "The plan is ready. Should I start implementation using TDD?"

### Phase 3: Implementation with TDD
- Invoke the `test-driven-development` skill when available.
- Write failing tests first, then implement until tests pass.
- Checkpoint: Ask, "Implementation is finished and local tests pass. Can I proceed to full verification?"

### Phase 4: Verification
- Invoke the `verification-before-completion` skill when available.
- Run the relevant test suite, linters, type checks, and build commands.
- Checkpoint: Ask, "Verification succeeded. Should I proceed to commit the changes and create a merge request?"

### Phase 5: Completion
- Invoke the `finishing-a-development-branch` skill when available.
- Prepare commits, push the branch, and create a merge request using the repository's hosting tools.
- Checkpoint: Ask, "The merge request has been created. Should I run automated MR review?"

### Phase 6: Automated Review
- Invoke the `mr-reviewer` skill.
- Analyze the merge request, assign a score, and post structured feedback.
- Final report: tell the user the task is complete and provide the merge request link when available.

## Usage Instructions

When the user says "Start task: <task>" or "Bat dau task: <task>":

1. Initialize this workflow.
2. Track the active phase across turns.
3. Never skip a checkpoint. Require explicit confirmation such as "y", "yes", "dong y", or equivalent before moving forward.
4. If a referenced skill is unavailable, continue with the same phase manually and state the fallback briefly.
