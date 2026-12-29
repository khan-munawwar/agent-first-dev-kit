# Agent-First Development Kit

A versioned, model-agnostic and tool-agnostic framework that sets up software
projects for AI coding agents from day one.

It is based on Anthropic's
[AI-native SDLC playbook](https://claude.com/blog/the-ai-native-sdlc-playbook),
modified by nearly two years of real client work with agentic programming.

## Why this exists

AI coding agents are fast and capable. Most of the problems I have faced with
them were not about the model. They were about **missing context and missing
guardrails**:

- The agent forgets what was decided last week, and the same discussion repeats.
- A new feature looks great but does not match the rest of the app. Tables are
  the usual case.
- A visual bug is fixed, then comes back with the next similar change.
- Colours appear that do not belong in the app.
- A failing test is "fixed" by weakening the test.
- A new security advisory in any package fails every pull request, including
  the one that fixes it, and nobody has written down whether it matters.
- CI and deployment rules are clear in a team, but unclear when one person and
  one agent own a production app.
- The agent browses with a personal browser profile and can act as you on every
  site you are logged in to.
- Every project ends up with its own agent setup, and lessons from one project
  never reach the others.
- Switching between Claude Code, Codex, Cursor and Gemini CLI means rewriting
  instructions for each tool.

Anthropic's playbook gives a strong model for moving one change from idea to
production. It is written for enterprise teams, and it is built around Claude.
This kit keeps its core and fills the gaps I kept running into as a consultant
working alone or with small teams.

## Benefits

- **The agent is onboarded like a new hire.** On every session start it checks
  what context is missing and asks for it, a few questions at a time.
- **Decisions stick.** Every lasting decision is written down once and not
  undone without a new decision.
- **Every change has a trail**: why it was asked for, what was agreed, how it
  was built.
- **Small, focused context.** The agent reads what the task needs, not every
  document in the project.
- **Clear lines between agent and human** for testing, CI/CD, production and
  browser use.
- **UI stays consistent** through shared components, design tokens, lint rules
  and screenshot tests.
- **One kit, many projects.** The kit is versioned. A lesson learned in one
  project can be pulled into all of them.

## Model and tool agnostic

The kit is plain Markdown plus small shell scripts. Nothing in the core depends
on one model or one vendor.

- The entry point is `AGENTS.md`, which Claude Code, Codex, Cursor, Gemini CLI,
  GitHub Copilot and others can read.
- Tool-specific files (`CLAUDE.md`, Cursor rules, Gemini settings) only point to
  `AGENTS.md`. They never duplicate it.
- Checks that must give the same answer everywhere are scripts, not prompts.
- Tool-specific hooks and skills are optional extras on top. Without them the
  kit still works; with them some rules become guaranteed instead of requested.

Different models follow instructions with different strictness, so behaviour is
the same in logic and similar in practice. Scripts and hooks close the gap
where it matters most.

## What is taken from Anthropic's playbook, and what is changed

| Kept from the playbook | Added from real projects | Left out for now |
|---|---|---|
| Per-change chain: `intent.md`, `spec.md`, `plan.md` | Project status file that carries state between sessions | CI jobs that generate specs automatically |
| Short entry file, under one page | Decision records (ADRs) | Enterprise managed settings |
| "Mistake twice, it becomes a rule" | Meeting notes as sources, distilled into specs | Production metric "control bands" |
| `REVIEW.md` with fixed review passes | Reading tiers: always, on demand, background | |
| Skills guide, hooks enforce | Project phases: prototype, pre-launch, production | |
| | CI/CD, testing, browser and UI guides | |
| | Dependency advisory policy (pull request and release gates, dated approvals) and a threat model with trust boundaries | |
| | Tool-agnostic entry file and a versioned kit shared across projects | |

## How it works

**Three layers**

| Layer | Holds | Where |
|---|---|---|
| Personal | Your own working preferences | Your home folder, never in a project |
| Kit | Generic rules, guides, templates, scripts | This repository |
| Project | Only what is specific to the project | The project's `AGENTS.md` and `docs/` |

**Three reading tiers**

| Tier | Examples | When the agent reads it |
|---|---|---|
| Always | `AGENTS.md`, `STATUS.md` | Every session |
| On demand | Specs, decisions, active changes | When the task touches them |
| Background | Discovery meetings, raw transcripts | Only when asked, or to trace a decision |

**Guide pairs: kit rules, project values**

Every kit guide `docs/guides/<TOPIC>.md` holds the rules and reasons. Its
project partner `docs/<TOPIC>.md` holds the values that make them concrete
for one project: the ticket pattern, who commits, the real examples. The kit
replaces guides on upgrade and never touches partners. Slots in a partner are
either required (the agent asks the human before the task that needs them,
never guesses) or on a kit default (the agent uses it, says so once, and
invites the human to set their own). `scripts/settings-check.sh GIT` prints
both lists, and the Claude Code guard hook blocks a commit while a required
Git slot is open. Work never stops for a missing optional value, and never
proceeds on a guessed required one.

**Two layouts**

| Layout | Kit root | Code repository | Use when |
|---|---|---|---|
| `in-repo` (default) | the git root | same folder | You own the repository and the kit files can be committed with the code. |
| `workspace` | a wrapper folder, optionally its own private repository | a sub-folder, for example `app/` | The code repository must stay free of kit files (a client repository), or one project spans several repositories. |

The layout is set once by `adopt.sh`. In the workspace layout a `.agent-kit`
file at the kit root names the sub-folder, and every kit script runs its git
commands there (`scripts/kit-env.sh`). Agent sessions start at the kit root in
both layouts.

```
workspace layout                in-repo layout
my-project/                     my-project/        <- git root
  .agent-kit                      AGENTS.md
  AGENTS.md  docs/  scripts/      docs/  scripts/  .claude/
  .claude/                        src/ ...
  app/        <- git root
    src/ ...
```

**One folder per change**

```
docs/changes/0007-bulk-invoice-export/
  intent.md   the problem, in the requester's words
  spec.md     what will be built and how it will be checked
  plan.md     files, order of work, risks, tests
```

## How to use it

### 1. Add the kit to a project

```
git clone https://github.com/khan-munawwar/agent-first-dev-kit.git
bash agent-first-dev-kit/scripts/adopt.sh /path/to/your/project
```

`adopt.sh` copies the template into the project and **never overwrites** an
existing file. It lists anything it skipped, so you can merge by hand or ask
the agent to. Add `.claude/settings.local.json` to the project's `.gitignore`.

For the workspace layout (kit files outside the code repository), name the
sub-folder that holds the repository:

```
mkdir my-project
bash agent-first-dev-kit/scripts/adopt.sh my-project --repo app
git clone <repo-url> my-project/app
```

If `my-project` is its own git repository, add `app/` to its `.gitignore`.

### 2. Start an agent session

Open the project in Claude Code, Codex, Cursor, Gemini CLI or Copilot. The
agent reads `AGENTS.md` and runs `scripts/agent-check.sh`, which reports:

```
== agent-check: my-project
layout: in-repo
kit version: 0.5.0
phase: NOT SET
setup items open: 57 (P1: 24, P2: 25, P3: 8). Follow docs/SETUP.md.
  P1 AGENTS.md:19  What is this product, who uses it, what problem does it solve?
  ...
STATUS.md last updated: never
git: branch main, 10 changed files (0 staged)
```

### 3. Let the agent onboard itself

Following `docs/SETUP.md`, the agent reads the repo first, proposes answers,
and asks you only what it cannot find, at most five questions at a time. Each
answer replaces a `<!-- SETUP(P1): question -->` comment in the right file.
P1 items are needed before code, P2 before the first change ships, P3 before
production. In an existing project, it first maps your current docs into the
structure and asks before moving anything.

**Setup comes first.** Until every P1 item is answered, Claude Code hooks block
all work except reading and filling in the setup documents. For other agents,
add this to your shell profile, so they also start on the setup:

```
source /path/to/agent-first-dev-kit/shell/kit-guard.sh
```

Start agents at the kit root: hooks of a parent folder may not load when an
agent starts in a sub-folder. To skip the gate once, a human starts the agent
with `AGENT_KIT_SKIP_SETUP=1`.

### 4. Work in changes

Every piece of work starts as `docs/changes/NNNN-name/intent.md`, becomes a
`spec.md`, then a `plan.md`, then code. Small fixes skip the folder.

### 5. Commit through the pre-commit reviewer

Say "commit" or "verify and commit". The pre-commit reviewer looks at the git
changes on its own, works out why they were made, and checks them against
your rules, ADRs, UI rules, security and tests, like a pull request review
before the pull request exists. It returns `PASS`, `PASS WITH NOTES` or
`BLOCK`, with findings and a draft commit message. In Claude Code, a hook
blocks any commit whose staged changes did not pass the review.

### 6. Upgrade the kit in a project

Kit files and project files are kept apart, like a framework and the site
built on it. Change kit files only in the kit, bump `VERSION`, add a line to
`CHANGELOG.md`, then in each project:

```
bash agent-first-dev-kit/scripts/upgrade.sh /path/to/project           # preview
bash agent-first-dev-kit/scripts/upgrade.sh /path/to/project --apply
```

Project files are never touched. If a kit file was edited in the project, the
upgrade stops before any change. A project that needs a different rule writes
it in `docs/OVERRIDES.md`. Set `AGENT_KIT_PATH` to your kit checkout and
`agent-check.sh` tells each project when the versions differ.

### 7. Connect several projects (optional)

The team module lets a session in one project ask a "project rep" about
another, and leave notes in its inbox. Each agent setup (for example two
Claude Code accounts) gets its own project list. See
[`team/README.md`](team/README.md).

## Layout

```
template/                         copied into your project by adopt.sh
  AGENTS.md                       entry point for every tool
  REVIEW.md                       review policy (severity, passes, project checks)
  CLAUDE.md  GEMINI.md            pointers to AGENTS.md
  .cursor/rules/agents.mdc        pointer to AGENTS.md
  .github/copilot-instructions.md pointer to AGENTS.md
  .claude/                        Claude Code extras (optional, never required)
    settings.json                 session-start check, Bash guard hook
    hooks/guard-bash.sh           blocks push to main, force push, --no-verify,
                                  unreviewed commits, production hosts,
                                  commits while a required Git slot is open
    hooks/prod-hosts.txt          your production hosts
    agents/pre-commit-reviewer.md reviewer as a subagent with its own context
    agents/advisory-triage.md     advisory triage as a subagent
    agents/threat-model-critic.md threat-model critic as a subagent
    skills/commit/SKILL.md        "verify and commit" flow
    skills/continue/SKILL.md      session start: next steps and open items (read-only)
    skills/save-progress/SKILL.md session end: update STATUS and stale docs
  scripts/
    kit-env.sh                    finds the kit root and the code repository
    kit-files.txt                 the files the kit owns
    settings-check.sh             required slots open / kit defaults in use per topic
    agent-check.sh                session check: setup gaps, status, git state
    setup-gate.sh                 no project work until P1 setup is done
    review-gate.sh                ties a commit to a passed review
  docs/
    README.md                     index with reading tiers
    SETUP.md                      how the agent onboards itself
    PROJECT.md STATUS.md ISSUES.md ARCHITECTURE.md CONVENTIONS.md
    ENVIRONMENTS.md OPERATIONS.md GIT.md UI.md RESOURCES.md GLOSSARY.md
    DEPENDENCIES.md THREAT-MODEL.md
    OVERRIDES.md                  this project's changes to kit rules
    inbox/                        notes from other projects
    changes/_template/            intent.md spec.md plan.md
    adr/  meetings/  incidents/   with templates
    agents/                       pre-commit-reviewer, planner, qa, resource-scout,
                                  advisory-triage, threat-model-critic
    guides/                       RULES DOCS WORKFLOW AUTONOMY GIT TESTING DEBUGGING
                                  CI-CD SECURITY DEPENDENCIES ENGINEERING UI BROWSER
optional/                         copy when the project needs it
  docs/guides/MOBILE-RELEASE.md
  docs/API-MAP.md  docs/COMMS-LEDGER.md  docs/handoffs/_template.md
shell/                            start other agents on the setup first
team/                             project rep, handoff, profiles (own README)
scripts/upgrade.sh                bring a project to this kit version
scripts/adopt.sh                  copy the template into a project (--repo for workspace layout)
VERSION  CHANGELOG.md
```

A project in the workspace layout also has `.agent-kit` at the kit root
(project-owned, written by `adopt.sh`).

**Who owns what:** `template/scripts/kit-files.txt` lists the files managed by
the kit, replaced on upgrade. Everything else belongs to the project.

## Requirements

Bash and git. The Claude Code guard hook uses `jq` or `python3` if present.
On Windows, use Git Bash or WSL.

## Status

Version 0.5.0. Tested on macOS. Feedback from real use will shape the next
versions.

- [x] Templates, guides, agent roles
- [x] `agent-check.sh`, `review-gate.sh`, `adopt.sh`
- [x] Claude Code hooks, subagent and skill
- [x] `upgrade.sh`, lock file, overrides
- [x] Team module: project rep, handoff, profiles (Claude Code connector)
- [ ] Team connectors for other tools
- [ ] Hook examples for other tools
- [ ] Lint and screenshot-test starter configs for UI enforcement

## Contributing

Ideas and corrections are welcome through issues and pull requests.

## License

Licensed under [CC BY 4.0](LICENSE). You may use, share and adapt this kit,
including for commercial work, as long as you give credit:

> Agent-First Development Kit by Munawwar Khan,
> https://github.com/khan-munawwar/agent-first-dev-kit, licensed under CC BY 4.0.
