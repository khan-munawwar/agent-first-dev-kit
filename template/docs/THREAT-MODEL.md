# THREAT-MODEL

Where untrusted input enters this system, what protects it, and which files
sit on each line. Rules: `guides/SECURITY.md`, "Threat model". In short: a
spec names the boundaries it touches; a commit that changes a file matching a
boundary pattern carries a `Threat model:` note (`guides/GIT.md`); the
`threat-model-critic` role (`agents/threat-model-critic.md`) challenges that
note before the commit.

Keep this file short and current. A stale threat model is worse than none.

## Trust boundaries

One row per line where data crosses from less trusted to more trusted. File
patterns are globs relative to the code repository; the pre-commit reviewer
matches changed files against them.

| Boundary | File patterns | What enters here | Who sends it |
|---|---|---|---|
<!-- SETUP(P2): One row per boundary. Usual ones: public endpoints (before login), authenticated endpoints, file uploads, webhooks and callbacks from vendors, background jobs that read external data, admin tools, the build pipeline (dependencies, scripts), AI prompts and tool results. Example: "Public API | `server/src/routes/public/**` | JSON bodies, query strings, headers | anyone on the internet". -->

## Assets

What an attacker would want, one line each: data, access, money, reputation.

<!-- SETUP(P2): For example: customer records, payment details, admin sessions, signing keys, the production database. -->

## Main threats and mitigations

| Threat | Boundary | Mitigation (with file:line) | Gap or follow-up |
|---|---|---|---|
<!-- SETUP(P3): The threats that matter here: injection, broken access control, oversized input (memory or CPU exhaustion), open redirect, server-side request forgery, secrets in bundles, supply chain (dependencies, build), prompt injection through data the AI reads. Point each mitigation at code. A known gap gets a line in ISSUES.md. -->

## Out of scope

<!-- SETUP(P3): Threats this project accepts or does not defend against, and why. For example: a malicious administrator, physical access to a user's device. -->

## Change log

Date and one line for every change to this file.
