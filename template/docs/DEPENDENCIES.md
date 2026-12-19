# DEPENDENCIES: project settings

Rules and reasons live in `guides/DEPENDENCIES.md` (kit-managed). This file
fills that guide's slots and is owned by the project. Two kinds of HTML
comment mark the state of a slot:

- A SETUP comment is a required slot with no default. The agent asks for it
  before the task that needs it and never guesses.
- A comment holding only the word "default" marks a value still on the kit
  default. The agent uses it and says so once per session. Delete that
  comment to confirm the value, or replace the value with your own.

`bash scripts/settings-check.sh DEPENDENCIES` lists both.

## Gate

- **Gate command:** <!-- SETUP(P2): The command that runs the advisory and package-age gate, for example `node scripts/advisory-gate.mjs`, one per package if the repository has several. Write "none" if the project has no gate yet. -->
- **Approvals file:** <!-- SETUP(P2): Path of the approvals file relative to the code repository, in backticks. Several files: list them all, each in backticks, separated by commas. Write "none" if the project has no gate. scripts/agent-check.sh reads this line. -->
- **Expiry field:** `expires` <!-- default -->
- **Severity floor:** moderate. Lower severities are listed, never block. <!-- default -->

## Time limits

- **Grace period for a decision on a new advisory:** 7 days from publication; 2 days for a critical advisory in production code. <!-- default -->
- **Maximum approval length:** 30 days. Longer needs a fresh triage. <!-- default -->
- **Minimum package age:** 14 days. Fixed-version exception: at least 3 days old, with a passing signature and provenance check (`guides/DEPENDENCIES.md`). <!-- default -->

## People

- **Who may approve:** any pull request reviewer, by approving the pull request that adds the entry. <!-- default -->

## Existing overrides and pins

Accepted as they are on the date recorded. New ones get the same tracking as
an approval: reason, expiry, ticket.

<!-- SETUP(P2): List every version override, resolution or exact pin in the manifests today, one line each: package, version, why, date recorded. Write "none" if there are none. -->

## Overrides

None. An override names the kit rule it replaces and the reason, for example:
"Overrides `guides/DEPENDENCIES.md` 'severity floor': this system handles
payments, low advisories block too."
