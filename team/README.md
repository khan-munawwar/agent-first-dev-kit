# Project team

For people with several related projects. You work in one project and need
something another one owns. Instead of mixing their context:

- a **project rep** reads the other project and brings back a short answer
- a **handoff** leaves a note in the other project's inbox when your work
  changed something there

```
 session in project A
   |  question  -> project rep (own context) -> reads project B -> short answer
   |  handoff   -> note file in project B's inbox
                     -> B's next session reads it and updates B's own docs
```

One rep serves every project. A new project is a new section in a list.

## Three places

| What | Where | How it reaches a new computer |
|---|---|---|
| The system | This kit | Clone it |
| Your setup: profiles, project lists | `~/.config/ai/team/` (private, never in the kit) | Copy it, or keep it in a private git repository |
| Project context | Each project's own files | With the project |

Keep facts in the project files. An agent's own memory is often tied to a
folder path on one computer, so it does not travel.

## Profiles

`agents.conf` has one section per agent setup, for example two Claude Code
accounts started with different commands:

```
[claude]
tool=claude-code
command=claude
config_dir=~/.claude
folders=others
projects=projects/personal.conf

[claude-work]
tool=claude-code
command=claude-work
config_dir=~/.claude-work
folders=only
projects=projects/work.conf
```

**Folder rules.** With a `folders=` line, `install.sh` writes the commands to
`shell.sh` in your setup folder. Here `claude-work` runs only inside its own
projects, and `claude` is blocked there. Add one line to `~/.zshrc` or
`~/.bashrc`: `source ~/.config/ai/team/shell.sh`.

Each profile has its own project list, and its rep and handoff know only that
list. This keeps contexts apart by instruction. It is not a security wall: an
agent with access to your files could still open another folder. When that
matters, also add read-deny rules in that tool's own settings, or use separate
computer accounts.

## One task system for every command

Tasks cross projects, so they do not belong to one project's files. With
`tasks=~/.config/ai/tasks` in a profile, `install.sh` loads three files into
that agent setup. It works in every folder, also in projects without the kit:

| File | Holds | Owner |
|---|---|---|
| `RULES.md` | The kit's project management rules | Generated, replaced on each run |
| `SETTINGS.md` | Your boards, goals, permissions, exceptions | You |
| `TASKS.md` | The task list, until a board takes over | You and your agents |

It writes one marked block in the profile's `CLAUDE.md`, keeps the version
before as `CLAUDE.md.bak-tasks`, and touches nothing outside the markers. Leave
the line out for a command whose work has another tracker. Remove the line and
run it again to take the block out.

## Set up

```
bash team/install.sh --projects-root ~/projects --apply   # creates the starter files
# edit ~/.config/ai/team/agents.conf and projects/*.conf
bash team/install.sh                                      # preview
bash team/install.sh --apply                              # connect every profile
```

For Claude Code it writes these two files, and the task system block when
`tasks=` is set, in each profile's `config_dir`:
`agents/project-rep.md` and `skills/handoff/SKILL.md`. It never replaces a
file it did not generate. Other tools: it prints the lines to add to their
global instructions; the roles are plain Markdown.

Run it again after changing a list, moving the kit, or pulling a new version.

**New computer:** clone the kit, copy the setup folder without
`machine.conf` and `shell.sh`, get the projects, then run the last two commands with
`--projects-root`. It lists missing projects and what is left to do by hand.

## Projects that do not use the kit

They work too. Name their main files in `start=`. Add one line to their
`AGENTS.md` or `CLAUDE.md`, so their sessions read the notes:

> At session start, read new notes in `inbox/`. Update the right file, then
> move each note to `inbox/done/`.

Projects on the kit get this from `agent-check.sh`.
