# Changelog

All notable changes to the kit. Projects read this when `agent-check.sh`
reports a newer version. Format based on Keep a Changelog; versions follow
Semantic Versioning.

## Unreleased

### Added
- Claude Code skills for the session edges. `/continue` (read-only) runs
  `agent-check.sh`, reads `STATUS.md`, and shows next steps plus open items:
  security (expiring approvals, threat-model items, hard rule 8), blocked
  work, human-only actions waiting, open issues and P1 setup gaps.
  `/save-progress` routes what changed in the session through "Where does it
  go?", always updates `STATUS.md`, moves project rules out of tool memory,
  names stranded work, and says when it is safe to close. Both follow
  `guides/WORKFLOW.md`, which now points to them.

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
