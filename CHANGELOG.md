# Changelog

All notable changes to the kit. Projects read this when `agent-check.sh`
reports a newer version. Format based on Keep a Changelog; versions follow
Semantic Versioning.

## 0.5.0 (not released yet)

### Upgrading
- Projects on 0.4.0 or older have no lock file. `upgrade.sh` recognises
  unedited kit files from the kit's git history, so use a full clone.
- `AGENTS.md` is yours, so change it by hand: replace the kit's rules 1 to 12
  with the new "Hard rules" section from `template/AGENTS.md`, keep your own
  rules, remove the version comment, add step 3 of "Session start".
- Move overrides written in `AGENTS.md` to `docs/OVERRIDES.md`.
- A project with open P1 setup items is now blocked until they are answered.
  Add the two new hooks from `template/.claude/settings.json` to yours.
- Add `.agent-kit-backup/` to the project's `.gitignore`.

### Added
- Project management: `docs/guides/PROJECT-MANAGEMENT.md` (one task list,
  matching work to it, short pushback, inbox for ideas, resume notes, task
  keys in commits, scheduled jobs), its project partner
  `docs/PROJECT-MANAGEMENT.md`, and rule 14. `STATUS.md` stays the task list
  only when no other is set.
- Team module: `tasks=` in `agents.conf` loads those rules and your private
  task list into an agent setup, also for projects without the kit.
- Team folder rules: `folders=only` or `folders=others` in `agents.conf`.
  `install.sh` generates the shell commands from it.
- Setup gate: `scripts/setup-gate.sh`. While a P1 setup item is open, Claude
  Code may only read and write the setup documents. `shell/kit-run.sh` and
  `shell/kit-guard.sh` start other agents on the setup first.
- `AGENTS.md` for the kit's own repository.
- `scripts/upgrade.sh`: brings a project to this kit's version. Preview by
  default. Replaces only kit-owned files, stops before any change when one was
  edited in the project, never deletes (edited and dropped files move to a
  backup folder), lists project files whose template changed.
- `template/scripts/kit-files.txt`: the list of kit-owned files.
- `.agent-kit.lock` in each project: kit version and file fingerprints,
  written by `adopt.sh` and `upgrade.sh`. `agent-check.sh` warns when a kit
  file was edited in a project.
- `.agent-kit-keep`: kit files a project replaced on purpose. Upgrades skip them.
- `docs/OVERRIDES.md`: one project-owned place to override any kit rule.
- `docs/guides/RULES.md`: the hard rules, moved out of `AGENTS.md` so an
  upgrade can improve them. New rule 13: kit files are read-only in a project.
- `docs/inbox/`: notes from other projects. `agent-check.sh` counts them,
  `/continue` lists them, `/save-progress` files them.
- Team module (`team/`): a project rep that answers for another project, a
  handoff that leaves notes in its inbox, `agents.conf` with one profile and
  one project list per agent setup, and `install.sh` for a new computer.
- `docs/learnings/`: a store for knowledge from outside sources (talks,
  articles, threads, calls), used to analyze problems and requirements and to
  find ideas. One note per source from `_template.md`, with a confidence tag
  on every point (evidence, practice, opinion). The folder README holds the
  index; raw text goes in `sources/`. Tier is On demand: agents read the
  index only when analyzing or brainstorming, never every session.
  `docs/README.md` and `guides/DOCS.md` ("Where does it go?") route to it.
- Claude Code skills for the session edges. `/continue` (read-only) runs
  `agent-check.sh`, reads `STATUS.md`, and shows next steps plus open items:
  security (expiring approvals, threat-model items, hard rule 8), blocked
  work, human-only actions waiting, open issues and P1 setup gaps.
  `/save-progress` routes what changed in the session through "Where does it
  go?", always updates `STATUS.md`, moves project rules out of tool memory,
  names stranded work, and says when it is safe to close. Both follow
  `guides/WORKFLOW.md`, which now points to them.

### Changed
- `adopt.sh --repo` accepts a deeper folder, for example `web/site`.
- `adopt.sh` refuses a project that already uses the kit and points to
  `upgrade.sh`.
- Guides no longer carry a version number; `.agent-kit.lock` does.

## 0.4.0 (2026-10-28)

### Added
- Dependency advisory policy as a guide pair: `guides/DEPENDENCIES.md` holds
  the rules, `docs/DEPENDENCIES.md` the project's values (gate command,
  approvals file, expiry field, severity floor, grace period, maximum
  approval length, minimum package age, who may approve, existing overrides
  and pins). A pull request is blocked only by advisories it introduces,
  compared with the base branch; every existing advisory gets a dated
  decision within the grace period; releases block when a decision is
  missing or expired. A temporary approval carries id, package, via, reason,
  expiry and ticket. A fixed-version exception lets a version younger than
  the minimum package age in when it fixes an open advisory, is at least 3
  days old and passes the signature and provenance check. The guide says
  what a gate must do; the kit does not ship one.
- The advisory triage table: severity, dependency path, where it runs, fixed
  version and the date it passes the minimum age, reachability, mitigations
  with `file:line`, decision. The gate fills the mechanical columns, the new
  `advisory-triage` role (`docs/agents/`) fills the rest from the code, the
  reviewer checks it.
- `docs/THREAT-MODEL.md` template: trust boundaries with file patterns, what
  enters at each, assets, main threats and mitigations. A spec names the
  boundaries it touches. A commit that changes a file on a boundary carries
  a `Threat model:` note, a new long-form label in `guides/GIT.md`. The new
  `threat-model-critic` role challenges that note in its own context;
  `DOES NOT HOLD` blocks.
- `agent-check.sh` lists approvals that have expired or expire within 7 days,
  and entries without an expiry, from the approvals file(s) named in
  `docs/DEPENDENCIES.md`. Quiet when the project has none.
- Claude Code subagents for the two new roles (`.claude/agents/`).

### Changed
- Pre-commit reviewer: new "Dependencies" and "Trust boundaries" checks
  (every new approval complete, package-age exceptions recorded, new pins
  tracked, threat-model note present and challenged). `REVIEW.md` pass 4
  names both.
- `guides/SECURITY.md` gains "Dependencies" and "Threat model" sections.
- Commit skill: runs `settings-check.sh DEPENDENCIES` when a manifest,
  lockfile or the approvals file changed, and the threat-model critic when a
  staged file sits on a boundary.
- `agent-check.sh` lists `docs/DEPENDENCIES.md` and `docs/THREAT-MODEL.md`
  as required files. The docs index, the `AGENTS.md` map, `SETUP.md` areas
  and the spec template point to them.

### Sync
- `docs/DEPENDENCIES.md` and `docs/THREAT-MODEL.md` are project partner
  files, so sync never copies them: copy both from the kit template by hand,
  then fill their SETUP slots. `docs/GIT.md` "Long form labels" gains
  "Threat model when a trust boundary is touched"; add it by hand too.

## 0.3.0 (2026-10-13)

### Added
- Guide pairs: a kit guide `docs/guides/<TOPIC>.md` holds rules and reasons,
  its project partner `docs/<TOPIC>.md` holds the values. Slots are either
  required (a SETUP comment: the agent asks, never guesses) or on a kit
  default (a `default` comment: used, named once, confirmed by deleting the
  comment). Described in `docs/guides/DOCS.md`, "Guide pairs".
- `docs/GIT.md` project partner for `guides/GIT.md`: identity, who commits,
  attribution, branch naming, tracker and ticket pattern, examples, overrides.
- `scripts/settings-check.sh TOPIC`: lists required slots still open and kit
  defaults in use. First step of the commit skill.
- `agent-check.sh` reports kit defaults in use across `docs/`.
- Claude Code guard hook rule 7: no commit while a required Git slot is open.
- `AGENTS.md` hard rule 12: missing settings are asked, not guessed.

### Changed
- `guides/GIT.md` "Commit messages" is now a structure rule: imperative
  subject under 72 characters with the ticket key first when one exists, a
  short form and a long form with labels (Why, What, Verified, Touches,
  Ticket), and a `Ticket:` line always last.
- The Git section of `AGENTS.md` is a pointer to `docs/GIT.md`. `REVIEW.md`,
  `AUTONOMY.md`, the pre-commit reviewer and the commit skill point there too.

### Follow-up
- `TESTING.md` commands and `AUTONOMY.md` overrides still live in `AGENTS.md`;
  they get their own partners in a later version.

## 0.2.0 (2026-10-13)

### Added
- Workspace layout: the kit can live in a wrapper folder with the code
  repository in a sub-folder, so client repositories stay free of kit files.
  `adopt.sh --repo <subfolder>` selects it and writes `.agent-kit`.
- `scripts/kit-env.sh`: finds the kit root and the code repository for both
  layouts. `agent-check.sh`, `review-gate.sh` and the Claude Code guard hook
  use it, so git state, review markers and branch checks come from the code
  repository.
- `agent-check.sh` reports the layout, a missing repo folder, and a wrapper
  repository that does not ignore the code sub-folder.

### Changed
- Git guide, commit skill and pre-commit reviewer say where git commands run
  in the workspace layout.

### Fixed
- The Claude Code guard hook now also catches `git -C <dir> commit` and
  `git -C <dir> push`. Before, only the plain `git commit` and `git push`
  forms were checked.

## 0.1.0 (2026-09-29)

First version.

### Added
- `AGENTS.md` entry template with session start, hard rules, critical
  invariants, Git section and a docs map. Pointers for Claude Code, Gemini CLI,
  Cursor and GitHub Copilot.
- Project docs with SETUP markers: `PROJECT`, `STATUS`, `ISSUES`,
  `ARCHITECTURE`, `CONVENTIONS`, `ENVIRONMENTS`, `OPERATIONS`, `UI`,
  `RESOURCES`, `GLOSSARY`, and a docs index with reading tiers.
- `docs/SETUP.md` onboarding flow and `scripts/agent-check.sh` session check.
- Per-change chain from Anthropic's AI-native SDLC playbook: `intent.md`,
  `spec.md`, `plan.md`. `REVIEW.md` review policy.
- ADR, meeting and incident templates.
- Kit guides: `DOCS`, `WORKFLOW`, `AUTONOMY`, `GIT`, `TESTING`, `DEBUGGING`,
  `CI-CD`, `SECURITY`, `ENGINEERING`, `UI`, `BROWSER`.
- Agent roles: pre-commit reviewer, planner, QA, resource scout.
- Claude Code extras: session-start hook, Bash guard hook, review gate,
  pre-commit-reviewer subagent, commit skill.
- Optional files: mobile release guide, API map, comms ledger, handoff template.
- `scripts/adopt.sh` to copy the template into a project without overwriting.
