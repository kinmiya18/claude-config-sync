---
name: dev-lifecycle-agy-test
description: Variant of dev-lifecycle-agy that adds a dedicated tester. Claude is the brain; the Antigravity CLI `agy` is the hands for implementation AND for test design and test verification, each in its own fresh agy conversation so contexts never mix. Use when the user wants a task with agy plus test-first design and independent verification, e.g. "Start task with agy-test: <task>" or "Bat dau task agy-test: <task>".
---

# Development Lifecycle — agy implements, a separate agy tester designs tests first and verifies after

Same as `dev-lifecycle-agy` (Claude = brain, agy = hands), plus a tester role. Three agy conversations exist per task and **never share a conversation**:

| Role | When | Conversation |
|---|---|---|
| Tester (design) | Phase 3, before any product code | new, call it `tester-design` |
| Implementer | Phase 4, one per plan task | new per task (resumed only for that task's fix rounds) |
| Tester (verify) | Phase 5, after all code | new, call it `tester-verify` |

Context passes between them through **files** (spec, plan, test case table, diff, report), not through conversation history. That is what keeps each context small and the verifier independent of the author.

Pause at each checkpoint and ask for explicit user confirmation before moving on. Where a superpowers skill ends with its own approval question, that question IS the checkpoint; do not add a second one. Use whichever skill names the skill list shows (`superpowers:<name>` for the plugin, bare names for a manual copy).

## Phase 1: Brainstorming
Same as `dev-lifecycle-agy` Phase 1 (spike ends the workflow; bounded skips Phase 2; architectural goes to Phase 2). Checkpoint: brainstorming's HARD-GATE approval.
Make sure the approved design states acceptance criteria and the real environment facts (DB, Kafka, third-party APIs and where test versions live). Without them the tester has nothing to derive tests from: ask the user now.

## Phase 2: Planning (architectural only)
Same as `dev-lifecycle-agy` Phase 2 (agy delegation, every task has Files and Interfaces). Checkpoint: the user approves the saved plan.

## Setup (once, before Phase 3)
1. Branch and worktree with `superpowers:using-git-worktrees`. Commit the spec and plan on that branch (agy only sees committed files).
2. `agy --version`. Missing or broken → stop and offer `dev-lifecycle` (Claude implements) instead.
3. Create the ledger directory `<worktree>/.superpowers/agy/` (add `.superpowers/` to `.git/info/exclude` if it is not ignored) and the ledger `<plan-name>.md`: one line per event (role, conversation_id, BASE sha, status, verdict).
4. Copy the tester role file into the worktree so agy can read it: `cp "$USERPROFILE/.claude/agents/tester.md" <ledger-dir>/tester-role.md`. If it does not exist, stop and tell the user.
5. Confirm the test environment from CLAUDE.md or the user: DB/Kafka are dev or test instances (never production), connection comes from the project's test config file, third-party calls go to mocks or a sandbox. Unknown → ask. Never paste secrets into a brief.

## Phase 3: Test design by the tester (before any product code)
1. Run a **new** agy conversation from the worktree (background, wait for the notification):

   ```bash
   agy -p "<design brief>" --model gemini-3.8-flash-high --mode accept-edits --output-format json --json-schema '<TEST_SCHEMA>' --print-timeout 1800s
   ```

   `TEST_SCHEMA` (inline, one line):
   `{"type":"object","properties":{"status":{"type":"string","enum":["DONE","BLOCKED"]},"testcases_file":{"type":"string"},"test_files":{"type":"array","items":{"type":"string"}},"test_command":{"type":"string"},"red_result":{"type":"string"},"assumptions":{"type":"string"},"notes":{"type":"string"}},"required":["status","testcases_file","test_files","test_command","red_result","assumptions","notes"]}`

   Save `conversation_id` as `tester-design` in the ledger.

2. Design brief:
   ```text
   You are the Tester. Read <ledger-dir>/tester-role.md and follow it. You are in PHASE 1 (design, before code).
   Inputs: <spec path> and <plan path>  (or the approved design pasted verbatim for bounded work). Project rules: CLAUDE.md at the repo root.
   Derive test cases from the requirements and the planned interfaces, not from implementation. Cover everything in the role file's checklist that applies.
   Write the tests in the project's normal test directories and follow its framework and style. Write the full test case table to <ledger-dir>/testcases.md (ID, scenario, level unit or integration, input, expected result, where the test lives).
   Run the tests. They must fail for the RIGHT reason: missing behaviour, or for compiled languages a compile error that names only symbols the plan says will be created. Syntax mistakes or environment errors do not count; fix them.
   Do NOT write or edit production code. Do NOT push, merge, rebase or switch branches. Commit only the test files, with message "test: add acceptance tests for <task>" (testcases.md lives in the ignored ledger directory and is not committed).
   If the spec is ambiguous, do not guess: report BLOCKED with the question in notes.
   End with the JSON report (status, testcases_file, test_files, test_command, red_result, assumptions, notes).
   ```

3. **Claude reviews the test design, not just the report:**
   - Read `testcases.md` against the spec's acceptance criteria: any criterion with no test? Any test that asserts something the spec never said?
   - Check the checklist categories were considered (boundaries, errors, third-party failure, Kafka duplicates, rollback, regression of callers). Missing ones → one fix round to the same conversation with the concrete gaps (`--conversation <tester-design id>`), max 2 rounds.
   - Run the test command yourself and read the summary: red for the right reason.
   - `git diff $BASE..HEAD --stat` must show test files only.
   - Optionally launch a fresh reviewer subagent to hunt for missing cases, passing only the spec and `testcases.md`.
4. Checkpoint: show the user the test case table summary and the assumptions list. Ask, "These tests are the acceptance criteria for the implementation (the implementer may not edit them). Approve?" If the user wants fewer stops, this is the one place worth keeping.

## Phase 4: Implementation by agy (implementer)
Same as `dev-lifecycle-agy` Phase 3 per-task loop (BASE sha, brief, background run, review the diff, run the tests yourself, at most 2 fix rounds, ledger), with these changes:
- Every implementer conversation is **new**; never use the `tester-design` or `tester-verify` conversation.
- Add to the brief: "The tests in <test files> and <ledger-dir>/testcases.md are the acceptance criteria. Make them pass by changing production code only. Do NOT edit, delete, skip or weaken these tests. If a test looks wrong, stop with status BLOCKED and explain why in notes."
- Claude checks each task diff touches no file listed in the tester's `test_files` (other than adding new test files for the task's own TDD steps). Touching them is a review finding.
- BLOCKED because a test looks wrong → Claude rules. If the test is wrong, send the change back to a **new tester conversation** (or resume `tester-design`) with a concrete change request, then record the ruling in the ledger. Never let the implementer fix its own acceptance test.
- Final review: same as `dev-lifecycle-agy` (fresh reviewer subagent, whole branch). Findings go to agy as one fix brief in a new conversation.

Checkpoint: "agy finished all tasks and the acceptance tests pass locally (final review: <clean / findings fixed>). Can I proceed to independent verification?"

## Phase 5: Verification by a fresh tester
1. Claude first runs the **whole project test suite** itself and reads only the summary (write output to a file, grep `Tests run`, `BUILD`, `ERROR`, `FAIL`). CLAUDE.md rules win: anything it forbids is skipped and reported as not verified, with the exact command.
1b. **Full-flow check (required when the change crosses components):** also run the real built artifacts chained together (test DB, third-party services mocked by a server, entry point called from outside with real-format requests, captured production payloads when available). Mocking the next component does not count. Reproduce the bug on the old build first (red), then verify on the fixed build (green). Report separately what ran for real, what is unit-only, and what was not verified. Never run against production.
2. Run a **new** agy conversation (not `tester-design`, not any implementer), from the worktree, background:

   ```bash
   agy -p "<verify brief>" --model gemini-3.8-flash-high --mode accept-edits --output-format json --json-schema '<VERIFY_SCHEMA>' --print-timeout 1800s
   ```

   `VERIFY_SCHEMA` (inline): `{"type":"object","properties":{"status":{"type":"string","enum":["DONE","BLOCKED"]},"report_file":{"type":"string"},"passed":{"type":"integer"},"failed":{"type":"integer"},"bugs_found":{"type":"array","items":{"type":"string"}},"tests_added":{"type":"array","items":{"type":"string"}},"notes":{"type":"string"}},"required":["status","report_file","passed","failed","bugs_found","tests_added","notes"]}`

   Save the id as `tester-verify` in the ledger.

3. Verify brief:
   ```text
   You are the Tester. Read <ledger-dir>/tester-role.md and follow it. You are in PHASE 2 (verify, after code).
   Inputs: the spec <path>, the test case table <ledger-dir>/testcases.md, and the change under test: run `git diff <BASE>..HEAD` yourself. Project rules: CLAUDE.md.
   1. Re-run every test from the table with the project's command; report real output, never assume.
   2. Read the production diff and find branches, error paths and callers that no test covers (use the project's coverage tool if it is already configured). Add tests for them, mark each "added after seeing the code" in testcases.md.
   3. Check test quality: would each key test fail if the code were wrong there? Fix weak assertions.
   4. Write <ledger-dir>/verify-report.md in the role file's report format, including Assumptions and Not verified.
   Do NOT edit production code (report bugs instead). Do NOT delete or weaken existing tests. Commit only new/changed test files ("test: add verification tests for <task>"). Never push, merge, rebase or switch branches.
   End with the JSON report.
   ```

4. **Claude verifies the verifier:** re-run the test command yourself, read `verify-report.md`, confirm numbers match, confirm only test files changed, and read the "Assumptions" and "Not verified" sections.
5. `bugs_found` non-empty or any failure → send each bug to agy as a fix brief in a **new implementer conversation**, then repeat steps 1-4 with a **new** `tester-verify` conversation (a verifier that has seen the first round is no longer fresh). At most 2 verify rounds, then stop and ask the user.
6. Produce the **evidence package** for the user: pass/fail table, files changed, assumptions, not verified, and 1-2 commands the user can run to re-check in a minute.

Checkpoint: "Verification <succeeded / skipped per project rules: ...>. Evidence is above. Should I proceed to finishing the branch?"

## Phase 6: Completion
Same as `dev-lifecycle-agy` Phase 5 (`superpowers:finishing-a-development-branch`, push or MR only when the user picks it). Keep the ledger directory until Phase 7 is done; delete it when the branch is finished.

Checkpoint (MR created): "The merge request has been created. Should I run automated MR review?"

## Phase 7: Automated Review (in a NEW conversation)
Same as `dev-lifecycle-agy` Phase 6: `mr-reviewer` procedure, reviewer is a brand-new agy conversation in `--mode plan` (read-only), never a conversation that implemented or tested anything. Claude verifies every finding before reporting. Fixes go to agy as a normal implementer task, then review again in a new reviewer conversation.

## Rules for Claude in this workflow
- Never edit product code or tests yourself while an agy conversation owns them; route changes through agy so the ledger stays true. Exception: the user chose "Claude fixes it" at a fix-round stop.
- Never use `--dangerously-skip-permissions` outside a worktree.
- Never run tester or implementer against production DB/Kafka. If any config looks like production, stop and ask.
- A report from agy is a claim. Re-run tests and read the diff yourself.
- Tasks run sequentially unless the user asks for parallel and the tasks touch disjoint files.

## Usage Instructions
When the user says "Start task with agy-test: <task>" or "Bat dau task agy-test: <task>":
1. Initialize this workflow; track the active phase, the Phase 1 path, the ledger path and the three conversation ids across turns.
2. Never skip a checkpoint; require explicit confirmation ("y", "yes", "dong y", or equivalent).
3. If a referenced skill is unavailable, run that phase manually and say so briefly.
4. If the session goes wrong (repeated work, ignored plan, unexpected cost), suggest `superpowers:diagnosing-superpowers`.
