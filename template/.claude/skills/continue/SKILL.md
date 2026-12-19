---
name: continue
description: Pick up where the last session stopped. Read-only. Shows what to do next and the important open items (security reminders, blockers, open issues, human-only actions, setup gaps). Use when the user says "continue", "where were we", "what's next", or types /continue.
---

# Continue (session start)

This runs the "Session start" steps in `docs/guides/WORKFLOW.md` and shows
the result. It is **read-only**: no edits, no commands that change state.
Show the picture, then wait for the user to choose.

## Steps

1. **Run `bash scripts/agent-check.sh`.** Keep its output: phase, SETUP
   gaps, STATUS age, active changes, open issues, expiring dependency
   approvals, git state.

2. **Read** `docs/STATUS.md` ("Resume here" first). Then, only as needed for
   the summary: the active change folders it names, `docs/ISSUES.md`,
   `docs/DEPENDENCIES.md` (approvals and open advisories),
   `docs/THREAT-MODEL.md` (open items), and the "Human-only actions" in
   `docs/guides/AUTONOMY.md`.

3. **Check dates.** Compare today with "Last updated" and any due dates.
   Flag anything overdue or due within 7 days. If STATUS looks older than
   the git log or the working tree, say so and suggest `/save-progress`.

4. **Show the result**, brief:

   **Last session:** date, one line, branch, uncommitted work.

   **Next to do** (numbered, most urgent first, at most 7): from "Resume
   here", "In progress" and "Next up". Each with owner and due date if
   known. Mark items that need the user's go-ahead.

   **Important open items**
   - *Security:* expiring or missing dependency approvals, open threat-model
     items, any secret or data concern in STATUS or ISSUES. Always add the
     reminder: nothing leaves the project without an explicit yes
     (AGENTS.md hard rule 8).
   - *Blocked:* what, what is missing, who owns the next step.
   - *Waiting on a human:* human-only actions prepared but not run,
     decisions or ADRs waiting for approval.
   - *Open issues:* the most important from `docs/ISSUES.md`.
   - *Setup gaps:* P1 SETUP items from agent-check.

   End with one question: which item to start on.

5. If agent-check reports P1 SETUP items, say that `docs/SETUP.md` comes
   first unless the user picks something urgent.
