# DOCS: how this documentation system works

<!-- Managed by agent-first-dev-kit. Do not edit in a project; use docs/OVERRIDES.md or change the kit. -->

## The idea

`AGENTS.md` is the one entry file that every tool reads. It points to a small
set of project docs that carry state between sessions, a per-change trail
(intent, spec, plan), decision records, and kit guides that hold the generic
rules. Tool-specific files only point to `AGENTS.md`.

## Three layers

| Layer | Holds | Where | Changes when |
|---|---|---|---|
| Personal | One developer's own preferences | Home folder, imported by the tool's global config | That person changes them |
| Kit | Generic rules, guides, templates, scripts | The files in `scripts/kit-files.txt` | The kit is upgraded |
| Project | Everything specific to this project | `AGENTS.md`, `REVIEW.md`, other `docs/` files | Every session |

A closer layer wins. When a project overrides a guide, it says so in words:
"Overrides `guides/X.md` ...", in the guide's partner file or, when it has
none, in `docs/OVERRIDES.md`.

## Three reading tiers

| Tier | Loaded | Examples |
|---|---|---|
| Always | Every session | `AGENTS.md`, `STATUS.md` |
| On demand | When the task touches it | specs, ADRs, conventions, UI, operations |
| Background | Only when asked, or to trace a decision | meeting notes, transcripts, old analysis |

The tier of every file is in `docs/README.md`. Front matter can also carry
`status: active | background | superseded` and `absorbed_into:`.

## Where does it go?

| You have | Put it in |
|---|---|
| A task, an idea, a blocker | The task list (`guides/PROJECT-MANAGEMENT.md`; `STATUS.md` when no other is set) |
| Where the work stopped | `STATUS.md`, "Resume here" |
| A bug you will not fix now | `ISSUES.md` |
| A bug that happened twice | `ISSUES.md` and "Critical invariants" in `AGENTS.md` |
| A problem with real impact | `incidents/` |
| A lasting decision | `adr/` |
| A new piece of work | `changes/NNNN-name/` |
| A meeting | `meetings/` |
| Something learned from outside (talk, article, thread, call) | `learnings/` |
| A rule for how code is written here | `CONVENTIONS.md` |
| A fact about servers, deploys, state outside git | `OPERATIONS.md` |
| A change to a kit rule, for this project only | `OVERRIDES.md`, or the guide's partner |
| Something another project must know | A note in that project's inbox, never its `STATUS.md` |
| A generic lesson for every project | The kit (see "Growing the kit") |
| A secret, password, personal or commercial detail | Nowhere in the repo. Write where it lives. |

Do not create a new file for one bug, one task or one correction.

## Guide pairs: kit rules, project values

A kit guide `guides/<TOPIC>.md` holds the rules and the reasons. Its project
partner `docs/<TOPIC>.md` holds the values that make the rules concrete here.
The kit replaces the guide on upgrade and never touches the partner.

| | Kit guide `guides/<TOPIC>.md` | Project partner `docs/<TOPIC>.md` |
|---|---|---|
| Owner | Kit, replaced on upgrade | Project, never replaced |
| Holds | Rules, reasons, slot names, defaults | Slot values, examples, overrides |
| Test | True in your next project too | Names something only this project has |

Current pairs: `GIT.md`, `UI.md`, `DEPENDENCIES.md`, `PROJECT-MANAGEMENT.md`. Test
commands live in `AGENTS.md`. Overrides of any other guide go in
`OVERRIDES.md`.

A partner file has two kinds of content:
1. **Settings** fill a slot the guide named. Most content is this.
2. **Overrides** replace a kit rule. Rare. Each one names the rule it replaces
   and the reason: "Overrides `guides/GIT.md` 'no type prefixes': the release
   tool parses `feat:`." An override without that sentence is a mistake, and
   the pre-commit reviewer treats it as one.

Slots carry their state as HTML comments, so `scripts/settings-check.sh` and
`scripts/agent-check.sh` can read them:
- A SETUP comment (`SETUP(P1)`, `P2`, `P3`) marks a required slot that is not
  set. P1 means "before the task that needs it". The agent asks the human,
  never guesses.
- A comment holding only the word `default` marks a value still on the kit
  default. The agent uses it, says so once per session, and invites the human
  to set their own. The human confirms by deleting the comment.

The point: work never stops for a missing optional value, and never proceeds
on a guessed required one.

- **One source of truth.** Each fact lives in one place. Other places link to
  it. Never "update both".
- **One task list**, named in `docs/PROJECT-MANAGEMENT.md` (default
  `STATUS.md`). No second tracker, watchdog or TODO file.
- **Small files.** `AGENTS.md` under one page. Any section over about 30
  lines moves to its own file with a link. A living doc over about 300 lines
  is split: status, history and plan do not share a file.
- **No docs at the repo root** except `README.md`, `AGENTS.md`, `REVIEW.md`,
  tool pointer files, and standard files (`LICENSE`, `CHANGELOG.md`,
  `SECURITY.md`, `CONTRIBUTING.md`).
- **Engineering docs only.** Marketing, sales and pitch material lives
  elsewhere.
- **Tool memory is a cache, the repo is the truth.** When an agent's own
  memory holds a project rule, move the rule into the repo and delete it from
  memory. Memory may keep only personal preferences and pointers.
- **Docs are not mirrored** to hosted pages or other tools. Link instead.
- **A stale doc is worse than none**, because agents trust it.

## Pruning (at every milestone)

- Delete "Done" in `STATUS.md`. Move closed issues. Mark superseded ADRs.
- Set finished meetings and changes to background.
- Re-read `AGENTS.md`. Keep it under one page.
- Check `ARCHITECTURE.md` against the real folders.
- Remove backup folders, scratch files and old copies.

## Growing the kit

At the end of a session, when a lesson was learned, ask: is it only for this
project, or for every project?
- Only this project: `AGENTS.md` invariant, `CONVENTIONS.md`, or the right doc.
- Every project: propose a change to the kit. The kit gets a changelog line
  and a version bump.

## Kit files and project files

Like a framework and the site built on it. Kit files change only in the kit
and reach a project through an upgrade. Project files are never touched by an
upgrade. Both are committed in the project, so a fresh clone works at once.

| | Kit files | Project files |
|---|---|---|
| Which | Listed in `scripts/kit-files.txt` | Everything else |
| Change them in | The kit | The project |
| On upgrade | Replaced | Never touched |

A project that needs its own version of a whole kit file (for example its own
`/continue` skill) lists the path in `.agent-kit-keep`, one per line, with the
reason after `#`. Upgrades then leave that file alone.

`.agent-kit.lock` records the kit version and a fingerprint of every kit file.
It is written by the kit's scripts and committed.

## Upgrading the kit

1. Preview, from the kit checkout: `bash scripts/upgrade.sh /path/to/project`.
   It changes nothing.
2. Read the kit's `CHANGELOG.md` from the project's version to the latest.
   Show the human what would change. Wait for a yes.
3. Run it again with `--apply`. If a kit file was edited here, it stops before
   any change: move the edit to `docs/OVERRIDES.md` or into the kit, then use
   `--apply --replace-edited` (your copies are backed up first).
4. Apply the template changes it lists for project files by hand, keeping the
   project's content.
5. Review the diff and commit it together with `.agent-kit.lock`.
