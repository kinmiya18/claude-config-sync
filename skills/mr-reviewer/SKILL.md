---
name: mr-reviewer
description: Automated code review for GitLab merge requests using glab. Use when asked to review an MR, check an MR, inspect a GitLab merge request URL, fetch diffs, analyze changes against project standards, score the work, or post structured MR feedback.
---

# MR Reviewer Skill

Use this skill to review GitLab merge requests by fetching the diff, analyzing code quality and project-specific standards, then posting structured feedback back to GitLab when requested.

## Workflow

When triggered by a request such as "review MR 1" or a GitLab merge request URL:

1. Extract MR details: identify the MR ID and repository path. If details are missing, use `glab mr list` or local repository context to find the active MR.
2. Resolve the branch range: run `glab mr view <id> -R <repo> --json sourceBranch,targetBranch` to get the source and target branch names. Ensure both are fetched locally (`git fetch origin <targetBranch> <sourceBranch>`) so `ocr`/`git diff` can see the full range.
3. Run OCR as the review engine (this is the analysis core — do not hand-review from scratch):
   - Check availability first; if `ocr` is not found, install it with `npm i -g @alibaba-group/open-code-review`.
   - Run: `ocr review --audience agent --from <targetBranch> --to <sourceBranch>`. Capture full stdout, 5-minute timeout.
   - Treat OCR's comments as the primary finding set. Note each comment's file, line, and severity as OCR reports it.
4. Supplement with project-specific checks OCR's generic engine may miss:
   - Read `references/standards.md` for FSS-specific criteria.
   - Check whether existing tests were deleted without replacement.
   - Look for hardcoded secrets, unsafe SSL/TLS config, improper PEM parsing (missing header/footer handling) — OCR may flag these generically, but verify against the PEM/SSL specifics in `standards.md`.
   - Check dependency files such as `pom.xml` for unstable SNAPSHOT versions in release-ready changes — this is a project-specific rule OCR does not know.
5. Merge and structure feedback using the existing rubric:
   - Assign a score from 1 to 10 per `references/standards.md`.
   - Separate findings into Critical, Minor/Improvements, and Positive Points, merging OCR's findings with the supplemental checks (dedupe overlapping items; keep OCR's file/line references).
   - Lead with actionable findings and include file or diff references when available.
6. Post the review only when requested or when the user has clearly asked for automated posting: use `glab mr note <id> -R <repo> -m "<formatted_comment>"`.

## Review Criteria

Read `references/standards.md` before scoring or posting a review. OCR's own rule engine (invoked in step 3) covers general correctness/security/performance; `standards.md` covers FSS-specific conventions on top of that — both are required, neither replaces the other.
