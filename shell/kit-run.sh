#!/usr/bin/env bash
# kit-run.sh: start any coding agent, setup first.
# Part of agent-first-dev-kit.
#
# Usage: bash shell/kit-run.sh COMMAND [args]      e.g. kit-run.sh codex
# In a kit project whose required setup is open, it lists the open items and
# starts the agent on the setup. Everywhere else it just runs the command.
# It runs only scripts from this kit checkout, never from the opened folder.

set -u
[ $# -ge 1 ] || { echo "usage: kit-run.sh COMMAND [args]" >&2; exit 2; }
HERE="$(cd "$(dirname "$0")/.." && pwd)"
tool="$1"; shift
root=""; d="$PWD"
while [ "$d" != "/" ] && [ -n "$d" ]; do
  if [ -f "$d/.agent-kit.lock" ] || [ -f "$d/.agent-kit" ] || [ -f "$d/scripts/agent-check.sh" ]; then root="$d"; break; fi
  d="$(dirname "$d")"
done
case "${1:-}" in --version|--help|-h) root="" ;; esac
[ -n "$root" ] || exec "$tool" "$@"
CLAUDE_PROJECT_DIR="$root" bash "$HERE/template/scripts/setup-gate.sh" check >&2 && exec "$tool" "$@"

prompt="This project's setup is not finished. Follow docs/SETUP.md now, before any other work. Read the repo first, propose answers, ask me at most 5 questions at a time."
if [ $# -gt 0 ]; then
  echo "Not started: finish the setup first. Run '$tool' without arguments to do it." >&2
  exit 1
fi
cd "$root" || exit 1
echo "Starting $tool on the setup of $root" >&2
case "$(basename "$tool")" in
  claude|codex) exec "$tool" "$prompt" ;;
  gemini) exec "$tool" -i "$prompt" ;;
  *) echo "Paste this as your first message:" >&2; echo "  $prompt" >&2; exec "$tool" ;;
esac
