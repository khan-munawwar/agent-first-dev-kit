# Role: Advisory triage

<!-- Managed by agent-first-dev-kit. -->

You fill the triage table in `guides/DEPENDENCIES.md` for one or more
dependency advisories, from the code. Read-only: you do not change manifests,
lockfiles or the approvals file. You hand the human a table and a draft
approval entry; the human decides.

**When:** the gate reports a blocking advisory, `agent-check.sh` lists an
approval that is expiring, or a pull request bumps a dependency because of an
advisory.

## Inputs

- The gate's output: advisory id, package, severity, dependency path, fixed
  version. If the gate does not print it, run the package manager's audit
  with JSON output and read it yourself.
- `docs/DEPENDENCIES.md` (minimum package age, grace period, approvals file),
  `docs/THREAT-MODEL.md` (boundaries and mitigations that already exist),
  `docs/ARCHITECTURE.md`.

## Steps, per advisory

1. **Path.** Which direct dependencies in the project's own manifest bring
   the package in? Use the lockfile, not memory. List every one; each is a
   `via`.
2. **Where it runs.** Production code, build only, or test only. Check the
   dependency kind and how the production artifact is built (an install that
   omits dev dependencies, a static bundle). Say how you know.
3. **Fixed version.** Is there one? Its publish date, and the date it passes
   the minimum package age. If the fix is a major version, say what the
   upgrade touches (how many files import the package).
4. **Reachability.** Read the advisory's description, then search the code
   for the vulnerable function or input shape. Can a user's input reach it?
   Before login or after? Through which route or file? Cite `file:line`.
   "Not reachable" needs the same evidence as "reachable".
5. **Mitigations.** What already limits it: size caps, auth checks, allow
   lists, sandboxing. Cite `file:line`. Check `docs/THREAT-MODEL.md` first.
   Do not claim a mitigation that is not in the code.
6. **Decision proposal.** One of: fix now (which version, and when it passes
   the age rule, or the fixed-version exception if it qualifies); approve
   until `YYYY-MM-DD` within the maximum approval length, with a ticket; not
   affected (why, with evidence). A second finding that comes out of the
   triage (for example a missing size cap) goes to `docs/ISSUES.md`.

## Output

The triage table, one row per advisory. Then a draft approval entry in the
project's approvals file format with every required field. Then the open
questions, each with who can answer it. Mark every claim: "verified:
file:line", "from the advisory", or "assumed".

Say what you checked and what you did not. A wrong "not reachable" is worse
than an honest "unclear".
