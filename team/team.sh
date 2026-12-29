#!/usr/bin/env bash
# team.sh: finds projects for one agent profile and leaves notes between them.
# Part of agent-first-dev-kit (team module). See team/README.md.
#
# Usage: bash team/team.sh [--home DIR] --profile NAME COMMAND
#   list                          projects this profile may use
#   show PROJECT                  folder, start files, private flag, new notes
#   note PROJECT --title "..." [--from "..."]   text on stdin -> one inbox file
#   folders                       existing project folders, one per line
#   check                         problems in this profile's project list
# Without a profile:
#   profiles                      the profiles in agents.conf
#
# Only "note" writes, and only one new file in the project's inbox.
# Setup folder: --home, else $AGENT_TEAM_HOME, else ~/.config/ai/team.

set -eu
TEAM_HOME="${AGENT_TEAM_HOME:-$HOME/.config/ai/team}"
PROFILE=""
die() { echo "team.sh: $1" >&2; exit 2; }
usage() { sed -n '5,15p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }

while [ $# -gt 0 ]; do
  case "$1" in
    --home) [ $# -ge 2 ] || usage; TEAM_HOME="$2"; shift 2 ;;
    --profile) [ $# -ge 2 ] || usage; PROFILE="$2"; shift 2 ;;
    -*) usage ;;
    *) break ;;
  esac
done
[ $# -ge 1 ] || usage
CMD="$1"; shift
AGENTS="$TEAM_HOME/agents.conf"
[ -f "$AGENTS" ] || die "no agents.conf in $TEAM_HOME. Run team/install.sh first."

# Config files are simple: [section], key=value, # comments on their own line.
sections() { sed -n -E 's/^[[:space:]]*\[([^]]+)\][[:space:]]*$/\1/p' "$1"; }
get() { # get <file> <section> <key>
  awk -v s="$2" -v k="$3" '
    { sub(/\r$/, "") }
    /^[[:space:]]*#/ { next }
    /^[[:space:]]*\[/ { x=$0; gsub(/^[[:space:]]*\[|\][[:space:]]*$/, "", x); on=(x==s); next }
    on && index($0,"=") { i=index($0,"="); key=substr($0,1,i-1); v=substr($0,i+1)
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", key); gsub(/^[[:space:]]+|[[:space:]]+$/, "", v)
      if (key==k) { print v; exit } }' "$1"
}
valid_name() { case "$1" in ''|*[!a-z0-9_-]*|-*) return 1 ;; esac; }
expand() { case "$1" in "~") printf '%s' "$HOME" ;; "~/"*) printf '%s' "$HOME/${1#\~/}" ;; *) printf '%s' "$1" ;; esac; }

if [ "$CMD" = "profiles" ]; then sections "$AGENTS"; exit 0; fi

[ -n "$PROFILE" ] || die "--profile is required"
sections "$AGENTS" | grep -Fxq -- "$PROFILE" || die "no profile '$PROFILE' in $AGENTS"
LIST=$(get "$AGENTS" "$PROFILE" projects)
[ -n "$LIST" ] || die "profile '$PROFILE' has no 'projects=' line"
LIST=$(expand "$LIST"); case "$LIST" in /*) ;; *) LIST="$TEAM_HOME/$LIST" ;; esac
[ -f "$LIST" ] || die "project list not found: $LIST"
MACHINE="$TEAM_HOME/machine.conf"

path_of() { # absolute folder of a project on this computer
  local p root=""
  if [ -f "$MACHINE" ]; then
    p=$(get "$MACHINE" paths "$1"); [ -n "$p" ] && { expand "$p"; return 0; }
    root=$(expand "$(get "$MACHINE" machine projects_root)")
  fi
  p=$(expand "$(get "$LIST" "$1" path)")
  case "$p" in ''|/*) printf '%s' "$p" ;; *) printf '%s' "${root:-/projects_root-not-set}/$p" ;; esac
}
inbox_of() {
  local p i; p=$(path_of "$1"); i=$(get "$LIST" "$1" inbox)
  [ -n "$i" ] || { if [ -f "$p/docs/STATUS.md" ]; then i=docs/inbox; else i=inbox; fi; }
  case "$i" in /*|..|../*|*/../*|*/..) die "inbox of '$1' must be a folder inside the project" ;; esac
  printf '%s' "$p/$i"
}
need_project() {
  valid_name "${1:-}" || die "give a project name from: team.sh list"
  sections "$LIST" | grep -Fxq -- "$1" || die "'$1' is not in the project list of profile '$PROFILE'"
}
new_notes() { [ -d "$1" ] && find "$1" -maxdepth 1 -type f -name '*.md' ! -name README.md | LC_ALL=C sort || true; }

case "$CMD" in
  list)
    sections "$LIST" | while IFS= read -r n; do
      p=$(path_of "$n"); flag=""
      [ -d "$p" ] || flag=" [MISSING ON THIS COMPUTER]"
      [ "$(get "$LIST" "$n" private)" = "yes" ] && flag="$flag [private: only when the user names it]"
      echo "$n: $(get "$LIST" "$n" owns)$flag"
    done ;;
  show)
    need_project "${1:-}"; p=$(path_of "$1"); box=$(inbox_of "$1")
    echo "project: $1"
    echo "owns: $(get "$LIST" "$1" owns)"
    echo "private: $(get "$LIST" "$1" private | grep . || echo no)"
    echo "folder: $p"
    [ -d "$p" ] || { echo "status: MISSING on this computer"; exit 1; }
    echo "start files: $(get "$LIST" "$1" start | grep . || echo 'AGENTS.md, docs/STATUS.md')"
    echo "inbox: $box"
    notes=$(new_notes "$box")
    if [ -n "$notes" ]; then echo "new notes:"; printf '%s\n' "$notes" | sed 's/^/  /'; else echo "new notes: none"; fi ;;
  note)
    need_project "${1:-}"; name="$1"; shift; title=""; from="not given"
    while [ $# -gt 0 ]; do
      [ $# -ge 2 ] || usage
      case "$1" in --title) title="$2" ;; --from) from="$2" ;; *) usage ;; esac; shift 2
    done
    title=$(printf '%s' "$title" | tr '\r\n' '  '); from=$(printf '%s' "$from" | tr '\r\n' '  ')
    [ -n "$title" ] || die "--title is required"
    p=$(path_of "$name"); [ -d "$p" ] || die "project folder is missing on this computer: $p"
    body=$(cat); [ -n "$body" ] || die "the note is empty (give the text on stdin)"
    box=$(inbox_of "$name"); mkdir -p "$box"
    slug=$(printf '%s' "$title" | LC_ALL=C tr '[:upper:]' '[:lower:]' | LC_ALL=C sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//' | cut -c1-50)
    file="$box/$(date +%Y-%m-%d-%H%M%S)-${slug:-note}-$$.md"
    set -C   # never write over an existing file
    { echo "# $title"; echo; echo "- Date: $(date '+%Y-%m-%d %H:%M %Z')"; echo "- From: $from (profile $PROFILE)"; echo; printf '%s\n' "$body"; } > "$file"
    echo "$file" ;;
  folders)
    sections "$LIST" | while IFS= read -r n; do
      p=$(path_of "$n"); [ -d "$p" ] && (cd "$p" && pwd -P) || true
    done ;;
  check)
    bad=0
    [ -f "$MACHINE" ] || { echo "machine.conf is missing: run team/install.sh --projects-root DIR --apply"; bad=1; }
    dup=$(sections "$LIST" | LC_ALL=C sort | uniq -d); [ -z "$dup" ] || { echo "listed twice: $dup"; bad=1; }
    while IFS= read -r n; do
      [ -n "$n" ] || continue
      valid_name "$n" || { echo "$n: bad name (use a-z, 0-9, - and _)"; bad=1; continue; }
      p=$(path_of "$n")
      [ -n "$(get "$LIST" "$n" owns)" ] || { echo "$n: no 'owns=' line"; bad=1; }
      [ -d "$p" ] || { echo "$n: folder missing: $p"; bad=1; continue; }
      while IFS= read -r f; do
        f=$(printf '%s' "$f" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')
        [ -z "$f" ] || [ -e "$p/$f" ] || { echo "$n: start file missing: $f"; bad=1; }
      done <<S
$(get "$LIST" "$n" start | tr ',' '\n')
S
    done <<L
$(sections "$LIST")
L
    [ "$bad" -eq 0 ] && echo "profile $PROFILE: all projects found"
    exit "$bad" ;;
  *) usage ;;
esac
