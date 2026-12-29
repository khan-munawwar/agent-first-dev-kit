# OVERRIDES: where this project differs from the kit

Project-owned. An upgrade never touches it. An entry here wins over the kit
file it names. Agents read this file whenever `agent-check.sh` counts entries.

If the guide has a partner file (`GIT.md`, `UI.md`, `DEPENDENCIES.md`), write
the override there instead. Use this file for every other kit file.

One entry per line, always with the reason, in this shape:

    - Overrides `guides/TESTING.md` "the rule in a few words": what we do here. Reason: why. (YYYY-MM-DD)

Delete an entry when its reason is gone. The same entry in two projects means
the kit should change.

## Entries
