# WORKFLOW: sessions, changes and done

<!-- Managed by agent-first-dev-kit. Do not edit in a project; use docs/OVERRIDES.md or change the kit. -->

## Session start

1. `bash scripts/agent-check.sh`. If it says SETUP REQUIRED, do
   `docs/SETUP.md` first; no other work until P1 is done.
2. If agent-check counts inbox notes, read them (`docs/inbox/README.md`). Then
   read `docs/STATUS.md`, "Resume here" first.
3. Identify the one task for this session and match it to the task list
   (`guides/PROJECT-MANAGEMENT.md`). Off plan: say so once, then the user
   decides.
4. Read only the docs the task needs (`docs/README.md`, "Read when").
5. Say in one line what you will do. If the message was a question, answer it
   and wait.

In Claude Code, `/continue` runs steps 1 to 2 and shows next steps and open
items (`.claude/skills/continue/`).

## The life of a change

Based on Anthropic's AI-native SDLC playbook. Each step writes a file, and the
next step starts by reading it.

| Step | Output | Who approves |
|---|---|---|
| Capture | `changes/NNNN-name/intent.md` | Requester |
| Specify | `spec.md` | Requester or product owner |
| Plan | `plan.md` (in plan mode, no code yet) | Developer |
| Build | Code and tests on a branch | Tests and self-checks |
| Review | Pre-commit review, then pull request review (`REVIEW.md`) | Reviewer, then code owner |
| Ship | Deploy (`guides/CI-CD.md`) | Human |
| Learn | Outcome in `spec.md`; issue, incident or invariant if something went wrong | Developer |

Small fixes skip the folder: a line in the task list and a clear commit are enough.

## During work

- Work on a branch. Never on the default branch.
- Stay inside the task. Do not search or edit unrelated folders. Ideas go to
  the inbox of the task list.
- **Ask before changing a working feature** that the task did not name.
- Write tests with the code, not after.
- Hit a lasting decision? Write an ADR and ask before continuing.
- Found a bug you will not fix now? Add it to `ISSUES.md`.
- Before touching state outside git (env files, generated folders, servers),
  write a checkpoint in `OPERATIONS.md`.
- A manual step failed twice for a reason that is not the product? Ask the
  human instead of trying again.

## Session end

1. Tests pass, or STATUS says exactly what fails and why.
2. Update the task list, then "Resume here" in `STATUS.md`
   (`guides/PROJECT-MANAGEMENT.md`).
3. Update the change folder, and any doc the work made stale.
4. Uncommitted work is either committed (through the review) or named in
   "Resume here" with the branch.
5. Lesson learned? Decide: project doc or kit (`guides/DOCS.md`).
6. Did this session change something another project must know? Leave a note in
   that project's inbox (`/handoff`, when the team module is installed).
7. Recap in a few lines: what changed, what was verified and how, what is next.

In Claude Code, `/save-progress` runs steps 2 to 7 and says when it is safe
to close (`.claude/skills/save-progress/`).

## Definition of done

- [ ] Every acceptance criterion passes, with evidence (`guides/TESTING.md`).
- [ ] Every entry point and consumer in the spec was checked.
- [ ] No existing behaviour was lost without a yes.
- [ ] UI matches the reference screen and uses tokens and shared components.
- [ ] Pre-commit review passed.
- [ ] The task list, STATUS, the change folder, and affected docs are updated.
- [ ] Human steps are written down, with their state.
