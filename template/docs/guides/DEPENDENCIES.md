# DEPENDENCIES: advisories, approvals and package age

<!-- Managed by agent-first-dev-kit v0.4.0. Project settings (gate command, approvals file, grace period, maximum approval length, minimum package age, approver, existing pins) live in docs/DEPENDENCIES.md. -->

Security advisories arrive on their own schedule. Without a policy, a new
advisory in any package fails every pull request, including the one that
fixes it, and the question "does this affect us?" is answered only when
someone remembers to ask. These rules keep the gate strict where it matters
(what ships) and out of the way where it does not (unrelated pull requests).

## Project settings

This guide holds the rules. The values live in `docs/DEPENDENCIES.md`, which
the kit never replaces (`DOCS.md`, "Guide pairs"). Slots:

| Slot | Required | Kit default |
|---|---|---|
| Gate command | yes (P2) | none: "none" is a valid answer |
| Approvals file(s) | yes (P2) | none: "none" is a valid answer |
| Expiry field name | no | `expires` |
| Severity floor | no | moderate |
| Grace period for a decision | no | 7 days; 2 days for a critical advisory in production code |
| Maximum approval length | no | 30 days |
| Minimum package age | no | 14 days; fixed-version exception at 3 days |
| Who may approve | no | any pull request reviewer |
| Existing overrides and pins | yes (P2) | accepted as they are on the date recorded |

`bash scripts/settings-check.sh DEPENDENCIES` prints what is open and which
defaults are in use.

## Which advisories block what

- **A pull request is blocked only by advisories it introduces**: a new
  package or a changed version, compared with the merge base of the base
  branch. An advisory that already exists on the base branch never blocks a
  pull request, even a critical one. Otherwise an urgent fix cannot ship
  because of an advisory it did not cause.
- **Every existing advisory needs a recorded decision** within the grace
  period after it is published: a fix (a version bump) or a temporary
  approval. **Releases block** when a decision is missing or expired. The
  default branch and release builds are where the strictness lives.
- **Severity floor:** advisories at or above the floor block. Lower ones are
  listed, never blocked.

## Temporary approvals

An approval accepts one advisory on one package for a short time. It is a
decision with a date, not a silence. Every approval records:

| Field | Meaning |
|---|---|
| `id` | the advisory id (GHSA, CVE) |
| `package` | the vulnerable package |
| `via` | the direct dependencies in the project's own manifest that bring it in. A new direct dependency that reaches the same package is not covered. |
| `reason` | the written triage: the table below, in prose or as a list |
| `expires` | `YYYY-MM-DD`, at most the maximum approval length after the day it is written |
| `ticket` | where the fix is tracked |

Rules:
- Approvals live in the approvals file named in `docs/DEPENDENCIES.md`, in
  the code repository, so they travel with the lockfile.
- Who may approve is a project setting. Approval happens by approving the
  pull request that adds the entry.
- An expired approval blocks releases until the advisory is fixed or the
  approval is renewed with a fresh triage. Renewal is a new decision, not a
  date change.
- `scripts/agent-check.sh` lists approvals that have expired or expire
  within 7 days at every session start.
- The pre-commit reviewer checks that every new approval has every field.

## Fixed-version exception to the minimum package age

New package versions wait for the minimum package age before the project
uses them, so a poisoned release is found by others first. One exception: a
version younger than the minimum may be used when it fixes an open advisory,
if all of these hold:

- it is at least 3 days old;
- its signature and provenance check pass (for npm: `npm audit signatures`,
  and provenance that points to the package's own repository);
- the entry names the advisory it fixes and the result of the signature and
  provenance check.

Record it as an explicit, short entry in a file named under "Approvals file"
in `docs/DEPENDENCIES.md`, with `reason`, `expires` and `ticket`, so it is
listed at session start and removed once the version is old enough.

## Version overrides and pins

A version override or pin (`overrides`, `resolutions`, an exact version)
changes what the lockfile resolves and can hide an advisory. Overrides and
pins that exist when this guide is adopted are accepted as they are; record
them once in `docs/DEPENDENCIES.md`. Every new one gets the same tracking as
an approval: reason, expiry, ticket.

## The triage table

Every advisory that is not fixed at once gets one row. The gate or a script
fills the mechanical columns; the `advisory-triage` role
(`docs/agents/advisory-triage.md`) fills the rest from the code; the
reviewer checks it.

| Column | Filled by | Content |
|---|---|---|
| Advisory | gate | id, package, severity |
| Dependency path | gate | direct dependency -> ... -> vulnerable package |
| Where it runs | gate, then agent | production, build only, or test only: from the dependency kind and how the production artifact is built |
| Fixed version | gate | the fixed version, its publish date, and the date it passes the minimum package age |
| Reachability | agent | can a user's input reach the vulnerable code? Before or after login? Through which route or file? |
| Mitigations | agent | what already limits it, with `file:line` |
| Decision | human | fix now, approve until `YYYY-MM-DD` (ticket), or not affected (and why) |

A row that says "no fix available" still gets a decision and an expiry.

## What a gate must do

The kit does not ship a gate script; package managers differ. A project's
gate (named in `docs/DEPENDENCIES.md`) should:

1. Run the package manager's audit and fail closed when the audit itself
   fails (no network, an error object instead of a report).
2. In pull request mode, compare with the merge base of the base branch and
   block only advisories the branch introduces.
3. In release mode, block on any advisory above the floor without a valid,
   unexpired approval.
4. Scope approvals to `id`, `package` and `via`, and refuse entries that
   miss a required field.
5. Check the minimum package age of every direct dependency against the
   registry's publish date, honouring the package-age exception entries.
6. Print the mechanical columns of the triage table for every blocking
   advisory, and list approvals that match nothing (stale) or have expired.
7. Have tests: dependency chains, cycles, a missing advisory url, scoped
   `via`, an expired entry, pull request mode against a base.

A reference gate for npm (audit, 14-day age check, approvals scoped by `via`,
base-branch compare through `git merge-base`) exists in a project that uses
the kit. Ask the kit maintainer for it.
