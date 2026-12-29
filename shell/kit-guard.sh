# kit-guard.sh: setup-first for agents without Claude Code's hooks.
# Add to ~/.zshrc or ~/.bashrc, after your own agent functions and aliases:
#   source /path/to/agent-first-dev-kit/shell/kit-guard.sh
# Commands you already define yourself are left alone. Claude Code is not
# wrapped: its hooks in each project do the same job.

if [ -n "${ZSH_VERSION:-}" ]; then _kit_guard_file="${(%):-%x}"; else _kit_guard_file="${BASH_SOURCE[0]}"; fi
KIT_GUARD_DIR="$(cd "$(dirname "$_kit_guard_file")" && pwd)"
for _kit_c in codex gemini cursor-agent copilot opencode aider; do
  case "$(type "$_kit_c" 2>/dev/null)" in
    *function*|*alias*|*"not found"*|"") ;;
    *) eval "$_kit_c() { bash \"\$KIT_GUARD_DIR/kit-run.sh\" $_kit_c \"\$@\"; }" ;;
  esac
done
unset _kit_c _kit_guard_file
