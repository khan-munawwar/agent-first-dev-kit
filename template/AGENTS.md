# AGENTS.md

<!-- Project-owned. The kit version is in .agent-kit.lock. -->
Entry point for every AI coding agent (Claude Code, Codex, Cursor, Gemini CLI,
Copilot and others). Keep this file under one page. Detail lives in `docs/`.

## Session start (every session)

1. Run `bash scripts/agent-check.sh`. It reports missing context, stale status
   and git state. It changes nothing.
2. If it says `SETUP REQUIRED`, do `docs/SETUP.md` with the user now, whatever
   they asked for. No project work until every P1 item is answered.
3. Read `docs/guides/RULES.md` (unless your tool already loaded it), then
   `docs/STATUS.md`. Then read only what the task needs, using the
   "Read when" column in `docs/README.md`.
4. Say in one line what you will do before you do it.

## Project

<!-- SETUP(P1): What is this product, who uses it, what problem does it solve? 2 to 4 sentences. Full detail goes in docs/PROJECT.md. -->

Phase: <!-- SETUP(P1): prototype | pre-launch | production. Rules in docs/guides tighten by phase. -->

## Stack and commands

<!-- SETUP(P1): Languages, frameworks, database, hosting. One line each. -->

```
<!-- SETUP(P1): Exact commands for install, run, test, lint, typecheck, build. One per line with a short comment. Note any toolchain that is missing locally and the workaround. -->
```

## Hard rules

The kit's rules are in `docs/guides/RULES.md`. They apply in full. Read that
file every session (tools that support imports load it from the next line).

@docs/guides/RULES.md

Changes to a kit rule for this project are in `docs/OVERRIDES.md`. Rules that
exist only here:

<!-- SETUP(P2): Project-specific hard rules, at most 5. One line each, with the reason in brackets. Delete this comment if there are none. -->

## Critical invariants

Rules promoted from real incidents. One line each, linking to the incident or
doc with the detail. The pre-commit reviewer checks every one.

<!-- SETUP(P2): Start empty. Add a line when a bug repeats or an incident happens. Example shape: "Never X, because Y broke (docs/incidents/2026-01-01-y.md)." -->

## Git

Rules: `docs/guides/GIT.md`. This project's values (identity, who commits,
ticket pattern, branch naming, examples, overrides): `docs/GIT.md`. Run
`bash scripts/settings-check.sh GIT` before the first commit of a session.

## Where things are

| Need | File |
|---|---|
| Hard rules (kit) and this project's changes to them | `docs/guides/RULES.md`, `docs/OVERRIDES.md` |
| Index of all docs, with "read when" | `docs/README.md` |
| Missing context and how to fill it | `docs/SETUP.md` |
| Current work, next steps, blockers | `docs/STATUS.md` |
| Which task list, boards and goals apply | `docs/PROJECT-MANAGEMENT.md` |
| Notes other projects left for this one | `docs/inbox/` |
| Goals, users, principles, non-goals | `docs/PROJECT.md` |
| Known bugs and sharp edges | `docs/ISSUES.md` |
| Code layout and main flows | `docs/ARCHITECTURE.md` |
| Project coding rules | `docs/CONVENTIONS.md` |
| Environments, test accounts, config | `docs/ENVIRONMENTS.md` |
| Git identity, who commits, ticket pattern, examples | `docs/GIT.md` |
| Dependency advisories, approvals, package age | `docs/DEPENDENCIES.md` |
| Trust boundaries, threats, mitigations | `docs/THREAT-MODEL.md` |
| Deploy, logs, server facts, ledgers | `docs/OPERATIONS.md` |
| Design tokens, components, reference screens | `docs/UI.md` |
| References and external systems | `docs/RESOURCES.md` |
| Domain words | `docs/GLOSSARY.md` |
| One folder per change: intent, spec, plan | `docs/changes/` |
| Decisions | `docs/adr/` |
| Meetings, incidents | `docs/meetings/`, `docs/incidents/` |
| How we work (kit guides) | `docs/guides/` |
| Agent roles | `docs/agents/` |
| Review policy | `REVIEW.md` |

<!-- SETUP(P2): Private material kept outside the repo (contracts, pricing, recordings)? Give the path and the rule "read when X, never copy into the repo", or write "none". -->
