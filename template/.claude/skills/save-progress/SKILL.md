---
name: save-progress
description: Save this session's progress into the project docs so the session can be closed safely. Use when the user says "save progress", "wrap up", "save and close", "end the session", or types /save-progress. Updates docs/STATUS.md and every doc the session made stale, then says whether it is safe to close.
---

# Save progress (session end)

This runs the "Session end" steps in `docs/guides/WORKFLOW.md`. The user
asking for it is the go-ahead to update project docs for this save only. It
is not a go-ahead to commit, push, deploy, or send anything anywhere.

## Rules

- Write only what happened or was decided in this session. Never invent
  progress. "Verified" needs runtime evidence (`docs/guides/TESTING.md`).
- Do not edit kit-managed files (listed in `scripts/kit-files.txt`). A generic lesson for the kit goes to
  STATUS "Ideas" as "kit:" and is named in the report.
- Secrets and personal or commercial details go nowhere in the repo.
- Dates are absolute (YYYY-MM-DD), never "today".

## Steps

1. **List what changed this session.** From the conversation and
   `git status` / `git diff --stat` (in the workspace layout, inside the
   repo folder `.agent-kit` names): work done, files changed, decisions,
   new bugs, things learned, items finished, and what waits on a human.

2. **Route each item** with the "Where does it go?" table in
   `docs/guides/DOCS.md`. Read each target file before editing it, and only
   touch files that need a change. In short:
   - Task, blocker, idea: the task list (`docs/guides/PROJECT-MANAGEMENT.md`
     says which one; `docs/STATUS.md` when no other is set). An external
     tracker needs its own permission to write
   - Bug not fixed now: `docs/ISSUES.md`
   - Lasting decision: a new ADR in `docs/adr/` (ask first if not yet agreed)
   - Work on a change: its `docs/changes/NNNN-name/` files
   - Meeting: `docs/meetings/`; outside knowledge: `docs/learnings/`
   - Server, deploy, state outside git: `docs/OPERATIONS.md`
   - A coding rule: `docs/CONVENTIONS.md`
   - Any doc the work made stale (for example `ARCHITECTURE.md`): fix it

3. **Update `docs/STATUS.md`** (always):
   - "Last updated": date, who, one line on what happened.
   - "Resume here": the first thing the next session should do, the branch,
     and any uncommitted work.
   - When STATUS is the task list: "In progress" (with states), "Next up",
     "Blocked", "Done". Otherwise compare this session with the task list and
     fix the difference there.

4. **Tool memory is a cache.** If this session put a project rule only in
   the agent's own memory, move it into the right repo doc and say so.

5. **Clear the inbox.** Notes in `docs/inbox/` that this session handled:
   check their facts are in the right doc, then move them to `docs/inbox/done/`.
   If this session changed something another project must know, say so and
   suggest `/handoff`.

6. **Check nothing is stranded.** Work that exists only in chat, a temp or
   scratch folder, or an uncommitted file not named in "Resume here".
   Name it. Ask before copying anything into the repo.

7. **Report**, briefly:
   - A table: file, what changed.
   - Anything not saved, and why. Uncommitted files, with the branch.
   - Last line: "Safe to close." or what still blocks closing.
