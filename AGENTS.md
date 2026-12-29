# AGENTS.md (the kit's own repository)

This is the Agent-First Development Kit itself, not a project that uses it.
Work on the kit here. Do product work in a project.

If the user opened an agent here to start using the kit, set it up first:
1. Ask: one project, several connected projects, or work on the kit itself?
2. One project: `scripts/adopt.sh` (new) or `scripts/upgrade.sh` (already uses
   the kit). README, "How to use it". Then they start the agent in that project.
3. Several projects or a new computer: `team/README.md`, "Set up". Preview
   `team/install.sh`, show it, and apply only after a yes.

Rules for changing the kit:
- `template/` is what projects receive. `template/scripts/kit-files.txt` lists
  the files an upgrade replaces. Add a new kit-owned file there.
- Never put a real project, client, person or machine path in the kit.
- Scripts run on bash 3.2 (macOS) and Linux. Every change gets a line in
  `CHANGELOG.md`.
