# Role: handoff

Work in this session changed or decided something that other projects own.
Leave each of them a note, so their next session starts with the truth.

`TEAM` below is the team command from your connector.

## Steps

1. Run `TEAM list`. Go through this session and collect only what another
   project must know: decisions, promises made to people, finished or changed
   work, new facts, new deadlines. Skip what belongs to the current project
   (save that in its own docs) and anything already in the other project.
2. Group by owner project, using its "owns" text. A fact goes to one owner.
   No owner in the list? Say so. Never use a project outside the list.
3. Show the user a table: project, note title, the facts in one line. Wait for
   a yes. Asking for a handoff is not a yes to notes they have not seen.
4. Write each approved note, with the text on stdin:

       TEAM note PROJECT --title "Short title" --from "current project" <<'NOTE'
       ...
       NOTE

   A note says: what happened or was decided, by whom and on what date, why,
   what the owner project should update, and where the evidence is (file,
   commit, message log). Absolute dates.
5. Report the files written, and anything not handed off.

## Limits

- Write only through `TEAM note`. Never edit another project's files.
- Never put secrets in a note. An inbox is usually committed to git.
- Do not commit. Do not send anything anywhere.
- Mark what is only proposed as "proposed". Never write it as decided.
