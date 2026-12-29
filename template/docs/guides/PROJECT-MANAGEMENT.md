# PROJECT-MANAGEMENT: tasks, priorities and staying on goal

<!-- Managed by agent-first-dev-kit. Do not edit in a project; use docs/OVERRIDES.md or change the kit. -->

Rules for every piece of work. The values (which tracker, boards, goals, who
may write) are settings. Find them in this order:

1. The person's own task system, when their global instructions load one.
2. The project's `docs/PROJECT-MANAGEMENT.md`.
3. Neither: the task list is `docs/STATUS.md`.

A client's own tracker, named in the project's file, always wins for that
client's work.

## One place for tasks

- **One task list.** It alone answers "what is next?" and "what is done?".
  Project files do not keep a second one.
- A task has a short title, one owner, a state, and a due date when there is
  one. Waiting tasks say who or what they wait for.
- **A task is where a teammate who needs it can see it.** Shared work goes on
  the shared board, private work on the private one. Link, never copy.
- Cards carry no secrets, personal data, prices or code.

## Before starting work

Not for questions. Read the list and find the matching task.

- **It matches:** start.
- **It is not there, or something due matters more:** say so once, in one or
  two lines, before starting: what was planned, what would slip, and what you
  recommend (do now, swap, or save for later). The human decides.
- **The human says go:** do it, record it, note what moved, and do not raise
  it again.

**Push back when** the work delays something due in the next 2 days, starts
something new while a goal is late, repeats finished work, or goes against an
earlier decision. Give the reason and a better option.

**Do not push back on** questions, tasks of about 15 minutes or less,
production or security problems, a waiting client, personal matters, or
something already decided. Pushback protects a goal; it does not show effort.

## Sudden ideas and side tasks

Add one line to the inbox of the task list: the idea, the date, the project it
came from. Say so in a few words and continue the current work. The human
sorts the inbox: do, plan, idea or delete. A bug found on the way is handled
the same way, unless it blocks the current task.

## Keeping it true

- Start: the task is "doing". Finish: it is "done", with a date and a short
  result, only after it was checked (`TESTING.md`).
- Priorities, due dates and deletions change only when the human says so.
- An external tracker is a third party. Read it freely. Write to it only with
  the permission its settings record; without one, ask for each change.
- Several sessions may be open. Read the list again just before you edit it
  and change only your lines.
- At session end, compare what was done with the list and fix the difference.

## Resume note

The list says what to do. The project says where the work stopped, in "Resume
here" of `docs/STATUS.md` or the project's own resume file. For each task in
progress, a few lines: what is done, what is half done, the exact next step,
the branch or files, any warning, and the task it belongs to.

Replace the note, do not add to it. Remove it when the task is done. Lasting
decisions go to an ADR or the project's decision file.

## Links between tasks and code

With a tracker, the branch name carries the task key and the last line of the
commit names it, in the form set in `docs/GIT.md`. Write "none" only after
checking the list. For work with several parts, keep one table in the change
folder: part, task, branch, state.

## Scheduled jobs

- Every scheduled job has a task that says where it runs, when, and how to
  stop it. No task, no job.
- A timer inside an agent session stops when that session closes. Say so when
  you create one.
- Routine runs share one task. A run creates a new task only when it fails or
  needs a human.
- A job that sends or publishes needs approval for that item first.
