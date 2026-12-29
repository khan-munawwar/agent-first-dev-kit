# PROJECT-MANAGEMENT: project settings

Rules and reasons live in `guides/PROJECT-MANAGEMENT.md` (kit-managed). This
file fills that guide's slots and is owned by the project. A comment holding
only the word "default" marks a value still on the kit default: delete it to
confirm the value, or replace the value with your own.

`bash scripts/settings-check.sh PROJECT-MANAGEMENT` lists them.

- **Task list:** the person's own task system when they have one, otherwise `docs/STATUS.md`. <!-- default -->
- **Shared board or client tracker:** none. <!-- default -->
- **Who may write to the external tracker:** the agent asks for each change. <!-- default -->
- **Goals, in order:** see `PROJECT.md`. <!-- default -->
- **Scheduled jobs:** none. <!-- default -->

The ticket key pattern and commit form are in `GIT.md`.

## Overrides

None. An override names the kit rule it replaces and the reason.
