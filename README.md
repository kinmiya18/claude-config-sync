# Claude Code config sync

Personal config for syncing Claude Code setup between machines (home PC / work PC).

## What's here
- `skills/` — custom skills ported from Codex (superpowers set, mr-reviewer, dev-lifecycle). Not on any marketplace, must be copied directly.
- `agents/` — custom subagents (tester).
- `CLAUDE.md` — global instructions (Karpathy guidelines, CodeGraph usage notes).
- `settings.snippet.json` — plugin marketplace + enabled-plugin config only. No secrets, no tokens, no machine IDs.

## What's deliberately NOT here
- API tokens / auth config — machine-specific, set up fresh per machine.
- `projects/` (session history) — never synced.
- Plugin cache/marketplace clones — refetched fresh by Claude Code itself from the public marketplace URLs in `settings.snippet.json`.

## Install on a new machine
1. Install and open Claude Code at least once (creates `~/.claude`).
2. Clone this repo.
3. `powershell -File install.ps1`
4. Restart Claude Code.
5. Per project: `cd <project>` then `codegraph init`.
