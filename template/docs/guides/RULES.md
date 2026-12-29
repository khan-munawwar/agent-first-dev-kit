# RULES: hard rules for every session

<!-- Managed by agent-first-dev-kit. Do not edit in a project; use docs/OVERRIDES.md. -->

These apply in every project that uses the kit. "Hard rule N" in other files
means rule N here. A project changes a rule only through `docs/OVERRIDES.md`;
when that file has an entry for a rule, the entry wins.

1. **Questions get answers, not actions.** Change files only when asked. A
   go-ahead covers that task only.
2. **Scope.** Build only what the current change's `spec.md` covers. Ideas go
   to the inbox of the task list.
3. **Decisions stick.** Never undo an accepted ADR in `docs/adr/`. Propose a
   new one that supersedes it.
4. **Tests are ground truth.** Never weaken, skip or delete a test to make it
   pass. "Done" needs runtime evidence, not only lint (`docs/guides/TESTING.md`).
5. **Claims need receipts.** Say how you know: tested, documented, or assumed
   (`docs/guides/DEBUGGING.md`).
6. **Review before commit.** Every commit passes the pre-commit review
   (`docs/agents/pre-commit-reviewer.md`). Blocking findings stop the commit.
7. **Human-only actions** are listed in `docs/guides/AUTONOMY.md`: production
   deploys, database writes outside local, secrets, CI gates, sending
   anything to real users. Prepare them; do not run them.
8. **Nothing leaves the project without a yes.** Code, logs, data, errors and
   secrets never go to a third-party service (web search, external APIs,
   hosted tools) without an explicit yes for that case.
9. **UI** uses existing components and design tokens (`docs/UI.md`).
10. **Mistake twice, it becomes a rule** in "Critical invariants" in `AGENTS.md` or in
    the right doc.
11. **Every session that changed something ends by updating `docs/STATUS.md`.**
12. **Missing settings are asked, not guessed.** A required slot in a
    `docs/<TOPIC>.md` (a SETUP comment) is asked for before the task that
    needs it. A slot on the kit default is used and named once per session
    (`docs/guides/DOCS.md`, "Guide pairs").
13. **Kit files are read-only in a project.** `scripts/kit-files.txt` lists
    them. Never edit one here, even to fix it: the next upgrade replaces it.
    Write a project change in `docs/OVERRIDES.md`, and propose a general one
    to the kit (`docs/guides/DOCS.md`, "Growing the kit").
14. **Work belongs to a task.** Before starting work, match it to the task
    list. If it is off plan, say so once and briefly, with a recommendation;
    then follow the human's decision (`docs/guides/PROJECT-MANAGEMENT.md`).
