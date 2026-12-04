---
name: dev-lifecycle-kiro
description: Variant of dev-lifecycle where Claude is the brain (brainstorm, plan, review, verify) and the Kiro CLI `kiro-cli` is the hands that writes the code. Use when the user wants to start a feature or bugfix task with implementation delegated to kiro, e.g. "Start task with kiro: <task>" or "Bat dau task kiro: <task>".
---

# Development Lifecycle — kiro-cli as implementer

Same 6-phase workflow and checkpoints as `dev-lifecycle`, with one difference: in Phase 3, Claude does not write product code. It hands each task to `kiro-cli` in headless mode, reviews what kiro produced, and sends fixes back to kiro. Claude keeps everything that needs judgment: design, plan, review, verification, finishing.

Pause at each checkpoint and ask for explicit user confirmation before moving on. Where a superpowers skill ends with its own approval question, that question IS the checkpoint; do not add a second one. Use whichever skill names the skill list shows (`superpowers:<name>` for the plugin, bare names for a manual copy).

## Phase 1: Brainstorming
Same as `dev-lifecycle` Phase 1: invoke `superpowers:brainstorming` and track the path it picks.
- **Spike** → report the recommendation; the workflow ends.
- **Bounded** → skip Phase 2. In Phase 3 the brief carries the approved in-chat design instead of a plan path.
- **Architectural** → Phase 2.
- Checkpoint: brainstorming's HARD-GATE approval.

## Phase 2: Planning (architectural only)
- Invoke `superpowers:writing-plans`. The execution method is already decided: **kiro delegation**. Tell the skill so it only asks the user to review the plan, not to pick Subagent-driven/Native.
- Make sure every task has an exact Files list and Interfaces block: kiro sees only its own task.
- Checkpoint: the user approves the saved plan.

## Phase 3: Implementation by kiro

### Setup
1. Create the feature branch and worktree with `superpowers:using-git-worktrees`.
2. **Commit the spec and plan on that branch before calling kiro.** A worktree only contains committed files; an uncommitted plan does not exist for kiro.
3. Check kiro works: `kiro-cli --version` and `kiro-cli whoami` (must show a logged-in profile). If kiro is missing or not logged in, stop and offer to continue with `dev-lifecycle` (Claude implements) or ask the user to run `kiro-cli login`.
4. Create a ledger at `<worktree>/.superpowers/kiro/<plan-name>.md` (add `.superpowers/` to `.git/info/exclude` if it is not ignored). One line per event: task, BASE sha, kiro `sessionId`, status, review verdict. The ledger is what survives context compaction; read it first when resuming.

### Per task (in plan order, one at a time)
1. Record `BASE=$(git rev-parse HEAD)` in the ledger.
2. Write the brief (template below). Point to files; do not paste the plan or project rules into it.
3. Run kiro **from the worktree directory**, in the background for anything non-trivial (Bash `run_in_background`, redirect stdout to a file), and wait for the completion notification instead of polling:

   ```bash
   kiro-cli chat --no-interactive --trust-all-tools --model claude-sonnet-5.5 --output-format stream-json "<brief>" > <ledger-dir>/task-<N>.jsonl
   ```

   `--trust-all-tools` lets kiro run the test commands without asking; use it **only inside the worktree**. Always pass `--model claude-sonnet-5.5` (the user's chosen model); do not switch to `auto` or another model unless the user says so.

   Output is JSON Lines. The last line is the result:
   `{"type":"runFinished","data":{"sessionId":"sess_...","status":"success","stopReason":"end_turn","finalText":"..."}}`.
   Read only that line (e.g. `tail -n 1 <file>`), not the whole stream. Save `sessionId` to the ledger. `status` other than `success` or no `runFinished` line → treat as BLOCKED and read the stderr / stream tail.

   Kiro has no JSON-schema flag, so the brief makes kiro end its final message with one fenced ```json block `{"status":"DONE|BLOCKED","files_changed":[...],"tests":"<command and result>","notes":"..."}`. Parse it from `finalText`.
4. **Review, do not trust the report.** Check `git log $BASE..HEAD` and `git diff $BASE..HEAD` yourself:
   - Spec compliance: does the diff do exactly this task (files, signatures, test assertions, spec values), nothing missing, nothing extra?
   - Quality: project conventions from CLAUDE.md, no unrelated edits, tests really exercise the behavior.
   - Run the task's tests yourself (targeted command, module-scoped) and read the output; kiro's `tests` field is a claim, not evidence.
   - `BLOCKED` or no commit → read `notes`; answer the question in a resume call, or rule on it yourself and record the ruling.
5. Findings → resume the same kiro session with concrete feedback (file:line, what is wrong, what is expected):

   ```bash
   kiro-cli chat --no-interactive --trust-all-tools --model claude-sonnet-5.5 --resume-id <sessionId> --output-format stream-json "<feedback>" > <ledger-dir>/task-<N>-fix<K>.jsonl
   ```

   At most **2 fix rounds** per task. Still wrong after that → stop and ask the user: fix it yourself (Claude), re-brief kiro from scratch, or change the plan.
6. Task approved → mark it done in the ledger and in the plan checkbox, then the next task.

### Brief template (architectural)
```text
You are implementing one task of an approved plan in this repository.
Read: <plan path> and the spec it links to.
Do ONLY "Task <N>: <title>". Do not start other tasks, refactor unrelated code, or change the plan/spec.
Follow the project rules in CLAUDE.md at the repo root (they override your defaults).
Follow the task's steps in order (TDD: failing test first). Run the task's tests with the test commands CLAUDE.md gives.
When done, commit with the message the plan gives. Never push, merge, rebase, or switch branches.
If something in the plan is wrong or ambiguous, do not guess on interfaces: stop and report status BLOCKED with the question in notes.
End your final message with exactly one fenced json block: {"status":"DONE or BLOCKED","files_changed":["..."],"tests":"exact test command and its result","notes":"..."}
```
For **bounded** work replace the first three lines with the approved in-chat design pasted verbatim and "Implement exactly this design."

### Rules for Claude in this phase
- Do not edit product code yourself while kiro owns a task; send the fix through kiro so the ledger stays true. Exception: the user chose "Claude fixes it" at a fix-round stop.
- Never use `--trust-all-tools` outside a worktree.
- Run tasks in parallel only when the user asks and the tasks touch disjoint files with no Interfaces dependency; give each its own worktree branched from the feature branch and merge them back one by one, reviewing each merge.
- Kiro runs on credits (claude-sonnet-5.5 costs 1.3x): record the model per task in the ledger.

### Final review
After the last task, run one whole-branch review with a fresh reviewer subagent (most capable model) using `superpowers:requesting-code-review`'s `code-reviewer.md`, passing the plan, spec, the plan's Review Focus section, and the range `$(git merge-base <base-branch> HEAD)..HEAD`. Send Critical/Important findings to kiro as one fix brief (new session, list every finding). Minor findings go in the ledger.

Checkpoint: Ask, "kiro finished all tasks (final review: <clean / findings fixed>). Can I proceed to full verification?"

## Phase 4: Verification
Same as `dev-lifecycle` Phase 4: `superpowers:verification-before-completion`, whole project suite, report every failure by name. CLAUDE.md rules win: anything it forbids is skipped and reported as not verified, with the exact command. Verification is Claude's job, never kiro's report.

Includes the **full-flow check** from `dev-lifecycle` Phase 4: when the change crosses components, run the real built artifacts chained together (test DB, third-party services mocked by a server, entry point called from outside with real-format requests); reproduce the bug on the old build first, then verify on the fixed build. Unit tests with a mocked next component do not count. Report what ran for real, what is unit-only, and what was not verified.

Checkpoint: Ask, "Verification <succeeded / was skipped per project rules: ...>. Should I proceed to finishing the branch?"

## Phase 5: Completion
Same as `dev-lifecycle` Phase 5: `superpowers:finishing-a-development-branch`, present its options exactly; push or create an MR (`glab` for GitLab) only when the user picks it. Keep the `.superpowers/kiro/` ledger until Phase 6 is done (it holds the review inputs); delete it when the branch is finished.

Checkpoint (MR created): "The merge request has been created. Should I run automated MR review?"

## Phase 6: Automated Review (kiro reviews, in a NEW session)
The review follows the `mr-reviewer` procedure, but the reviewer is **kiro**, the same AI agent as this workflow, in a **brand-new session**. Never reuse a session that implemented any task (no `--resume-id`, no `--resume`): a session that wrote the code reviews it too generously.

1. Claude prepares the inputs from `mr-reviewer` (steps 1 to 5 and the project standards) as files in `<worktree>/.superpowers/kiro/`: MR description, `git diff origin/<target>...origin/<source>` saved as a file, a copy of the `mr-reviewer` SKILL.md and `references/standards.md`.
2. Write a review brief that points to those files (read the procedure and standards, review only added lines, verify each finding against the real code, Vietnamese with diacritics, the finding format and verdict, do not modify any file, do not post anything). Run kiro read-only (it can only read files), from the worktree, in the background:

   ```bash
   kiro-cli chat --no-interactive --trust-tools=fs_read --model claude-sonnet-5.5 --output-format stream-json "<review brief>" > <ledger-dir>/review.jsonl
   ```

   Read the result from the last line (`runFinished`, field `finalText`). Record the new `sessionId` in the ledger as `reviewer` so it is never confused with an implementer session.
3. **Claude verifies every finding** against the code (`mr-reviewer` step 8) before reporting: drop what the code disproves, mark what kiro could not prove. Report the review to the user in the `mr-reviewer` format with the verdict. Post to the MR (`glab mr note`) only if the user asks.
4. Then report the task complete with the MR link. To act on the review feedback, use `superpowers:receiving-code-review` and delegate the fixes to kiro as a normal fix task (an implementer session), then review the fix again with a new reviewer session.

## Usage Instructions
When the user says "Start task with kiro: <task>" or "Bat dau task kiro: <task>":
1. Initialize this workflow; track the active phase, the Phase 1 path, and the ledger path across turns.
2. Never skip a checkpoint; require explicit confirmation ("y", "yes", "dong y", or equivalent). Skipping a phase because of the Phase 1 path is not skipping a checkpoint.
3. If a referenced skill is unavailable, run that phase manually and say so briefly.
4. If the session goes wrong (repeated work, ignored plan, a skill that did not fire, unexpected cost), suggest `superpowers:diagnosing-superpowers`.
