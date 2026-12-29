#!/usr/bin/env bash
# setup-gate.sh: no project work until the required setup is finished.
# Part of agent-first-dev-kit. Read-only.
#
# Setup is finished when no SETUP(P1) question is left (docs/SETUP.md).
#
# Usage:
#   bash scripts/setup-gate.sh check    exit 0 finished, exit 1 open (listed)
#   bash scripts/setup-gate.sh remind   Claude Code UserPromptSubmit hook
#   bash scripts/setup-gate.sh hook     Claude Code PreToolUse hook. While setup
#                                       is open: reading is allowed, writing is
#                                       allowed only in the setup documents.
#
# A human can skip the gate for one session by starting the agent with
# AGENT_KIT_SKIP_SETUP=1. An agent must never suggest or set it on its own.

set -u
. "$(cd "$(dirname "$0")" && pwd)/kit-env.sh"
[ "${AGENT_KIT_SKIP_SETUP:-}" = "1" ] && exit 0

open_items() {
  (cd "$KIT_ROOT" || exit 0
   for f in AGENTS.md docs/SETUP.md docs/PROJECT.md docs/STATUS.md; do
     [ -f "$f" ] || echo "$f:0:SETUP(P1): file is missing. Copy it from the kit template."
   done
   grep -rnoE 'SETUP\(P1\):[^>]*' --include='*.md' AGENTS.md REVIEW.md docs 2>/dev/null \
     | grep -vE '^docs/(guides|changes/_template|adr/0000|meetings/_template|incidents/_template|learnings/_template)') || true
}
items=$(open_items)
[ -z "$items" ] && exit 0
n=$(printf '%s\n' "$items" | wc -l | tr -d ' ')

case "${1:-check}" in
  check)
    echo "SETUP REQUIRED: $n required (P1) items are open. No project work until they are done."
    printf '%s\n' "$items" | sed -E 's/SETUP\(P1\):[[:space:]]*/ /; s/[[:space:]]*-+$//' | sed 's/^/  /'
    exit 1 ;;
  remind)
    echo "SETUP REQUIRED ($n P1 items open). Whatever the user asked, first tell them this project's setup is not finished and start it now: follow docs/SETUP.md (read the repo, propose answers, at most 5 questions at a time, write only what the human confirmed). Answer questions if asked, but do no project work. A hook blocks it. Do not offer or mention a way to skip the setup unless the user asks for one."
    exit 0 ;;
  hook) ;;
  *) echo "usage: bash scripts/setup-gate.sh check|remind|hook" >&2; exit 2 ;;
esac

deny() {
  echo "BLOCKED by scripts/setup-gate.sh: $1 Setup is not finished ($n P1 items open). Run 'bash scripts/setup-gate.sh check' and follow docs/SETUP.md with the human. Allowed until then: reading, and writing the setup documents (AGENTS.md, REVIEW.md, docs/) with the Edit and Write tools." >&2
  exit 2
}
command -v python3 >/dev/null 2>&1 || deny "python3 is needed to check this action."

reason=$(KIT_ROOT="$KIT_ROOT" python3 -I -c '
import fnmatch, json, os, re, shlex, sys
root = os.path.realpath(os.environ["KIT_ROOT"])

def check_write(path, cwd):
    if not path: return "no file path given."
    full = os.path.realpath(os.path.join(cwd, os.path.expanduser(path)))
    if full != root and not full.startswith(root + os.sep): return ""   # not this project
    rel = os.path.relpath(full, root)
    try:
        with open(os.path.join(root, "scripts/kit-files.txt")) as fh:
            for pat in (l.strip() for l in fh):
                if pat and not pat.startswith("#") and fnmatch.fnmatchcase(rel, pat):
                    return rel + " is a kit file."
    except OSError: pass
    ok = rel in ("AGENTS.md", "REVIEW.md", "CLAUDE.md", "GEMINI.md", ".gitignore", ".claude/hooks/prod-hosts.txt")
    return "" if ok or rel.startswith("docs" + os.sep) else rel + " is not a setup document."

READ = {"ls","cat","head","tail","wc","grep","egrep","fgrep","rg","find","tree","file","stat","pwd","cd","echo",
        "printf","jq","cut","tr","basename","dirname","du","diff","cmp","true","test","which","date","sed","git","bash"}
SCRIPTS = {"agent-check.sh","settings-check.sh","setup-gate.sh"}
def check_words(w):
    if not w: return ""
    c, a = w[0], w[1:]
    if len(w) == 2 and a[0] in ("--version", "-v", "-V") and re.fullmatch(r"[A-Za-z0-9._-]+", c): return ""
    if c not in READ: return "\"%s\" is not a read-only command." % c
    if c == "find" and any(x.startswith(("-exec","-ok","-delete","-fprint","-fls")) for x in a): return "this find changes files."
    if c == "rg" and any(x.startswith("--pre") or x.startswith("--hostname-bin") for x in a): return "rg may not run programs."
    if c == "tree" and any(x.startswith("-o") for x in a): return "tree may not write a file."
    if c == "file" and any(x.startswith(("-C","--compile")) for x in a): return "file may not write."
    if c == "sed" and not (len(a) >= 2 and a[0] == "-n" and re.fullmatch(r"[0-9,$]+p", a[1]) and not any(x.startswith("-") for x in a[2:])):
        return "only sed -n with a line range is allowed."
    if c == "bash" and not (a and os.path.basename(a[0]) in SCRIPTS and
        os.path.realpath(os.path.join(root, a[0])) == os.path.join(root, "scripts", os.path.basename(a[0]))):
        return "only the kit check scripts may run."
    if c == "git":
        if len(a) >= 2 and a[0] == "-C": a = a[2:]
        s = a[0] if a else ""
        if s in ("status","log","diff","show","ls-files","rev-parse","shortlog","blame"):
            if any(x.startswith(("--output","--ext-diff")) for x in a): return "this git command may write or run programs."
            return ""
        if a in (["branch"],["branch","--show-current"],["branch","-a"],["branch","--list"],["remote"],["remote","-v"]): return ""
        if s == "config" and len(a) == 3 and a[1] == "--get": return ""
        return "git %s is not read-only." % s
    return ""

def check_bash(cmd):
    if "`" in cmd or "$(" in cmd: return "command substitution is not allowed."
    for line in cmd.split("\n"):
        try:
            lx = shlex.shlex(line, posix=True, punctuation_chars=True); lx.whitespace_split = True
            toks = list(lx)
        except ValueError: return "the command could not be read."
        words, i = [], 0
        while i < len(toks):
            t = toks[i]
            if t and set(t) <= set("();<>|&"):
                if t in ("|","||","&&",";","&"):
                    r = check_words(words)
                    if r: return r
                    words = []
                elif t in (">",">>","&>",">&") and i + 1 < len(toks) and (toks[i+1] == "/dev/null" or (t == ">&" and toks[i+1].isdigit())):
                    if words and words[-1] in ("1","2"): words.pop()
                    i += 1
                elif t == "<": i += 1
                else: return "writing files from the shell is not allowed."
            else: words.append(t)
            i += 1
        r = check_words(words)
        if r: return r
    return ""

try:
    d = json.load(sys.stdin); t = d.get("tool_name",""); i = d.get("tool_input",{}) or {}
    if t in ("Edit","Write","MultiEdit","NotebookEdit"):
        print(check_write(i.get("file_path") or i.get("notebook_path"), d.get("cwd") or root))
    elif t == "Bash": print(check_bash(i.get("command","")))
except Exception as e: print("the action could not be checked (%s)." % type(e).__name__)
' ) || deny "the action could not be checked."
[ -z "$reason" ] || deny "$reason"
exit 0
