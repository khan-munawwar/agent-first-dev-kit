# Agent roles

<!-- Managed by agent-first-dev-kit. -->

Plain-Markdown role playbooks. Any tool or model can load one as its task
prompt. Each role assumes the agent has already read `AGENTS.md`.

| Role | Use when |
|---|---|
| `pre-commit-reviewer.md` | Before every commit: "commit", "verify and commit", "review my changes" |
| `planner.md` | Turning an accepted intent into a spec, or a spec into a plan and STATUS tasks |
| `qa.md` | Walking acceptance criteria by hand, or a regression pass before a release |
| `resource-scout.md` | A task leans on a reference or an external system, before anything is called blocked |
| `advisory-triage.md` | The gate reports a dependency advisory, or an approval is expiring: fill the triage table from the code |
| `threat-model-critic.md` | A commit touches a trust boundary in `docs/THREAT-MODEL.md`: challenge its threat-model note |

Claude Code runs the pre-commit reviewer, the advisory triage and the
threat-model critic as subagents (`.claude/agents/`) and the commit flow as a
skill (`.claude/skills/commit/`). All point back to these files. Other tools
read these files directly.
