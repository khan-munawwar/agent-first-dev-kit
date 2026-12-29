#!/usr/bin/env bash
# agent-check.sh: session-start check for AI coding agents and humans.
# Part of agent-first-dev-kit. Read-only: it prints, it never changes anything.
#
# Reports: kit version, edited kit files, inbox notes, project phase, missing files, open SETUP items,
# STATUS.md age, active changes, open issues, expiring dependency approvals,
# and git state.
# Usage: bash scripts/agent-check.sh [--all]   (--all lists every SETUP item)

set -u
SHOW_ALL=0
[ "${1:-}" = "--all" ] && SHOW_ALL=1

. "$(cd "$(dirname "$0")" && pwd)/kit-env.sh"
cd "$KIT_ROOT" || exit 0

echo "== agent-check: $(basename "$KIT_ROOT")"

# ---- Layout ----------------------------------------------------------------
if [ "$KIT_LAYOUT" = "workspace" ]; then
  echo "layout: workspace (repo: $KIT_REPO/)"
  if [ ! -d "$REPO_ROOT" ]; then
    echo "  repo folder $KIT_REPO/ not found. Clone the code repository there (README, 'Two layouts')."
  fi
  outer=$(git -C "$KIT_ROOT" rev-parse --show-toplevel 2>/dev/null || true)
  if [ "$outer" = "$KIT_ROOT" ] && ! git -C "$KIT_ROOT" check-ignore -q "$KIT_REPO" 2>/dev/null; then
    echo "  warning: the kit root is a git repository that does not ignore $KIT_REPO/. Add '$KIT_REPO/' to its .gitignore so the two repositories stay separate."
  fi
else
  echo "layout: in-repo"
fi

# ---- Kit version -----------------------------------------------------------
kit_ver=$(sed -n 's/^version=//p' .agent-kit.lock 2>/dev/null | head -n1)
[ -n "$kit_ver" ] || kit_ver=$(grep -m1 -oE 'agent-first-dev-kit v[0-9]+\.[0-9]+\.[0-9]+' AGENTS.md 2>/dev/null | sed 's/.* v//')
echo "kit version: ${kit_ver:-unknown}"
if [ -n "${AGENT_KIT_PATH:-}" ] && [ -f "$AGENT_KIT_PATH/VERSION" ]; then
  latest=$(tr -d '[:space:]' < "$AGENT_KIT_PATH/VERSION")
  if [ -n "$latest" ] && [ "$latest" != "${kit_ver:-}" ]; then
    echo "  kit differs: project ${kit_ver:-unknown}, your kit checkout $latest. Preview: bash $AGENT_KIT_PATH/scripts/upgrade.sh $KIT_ROOT"
  fi
fi

# ---- Kit files edited here -------------------------------------------------
if [ -f .agent-kit.lock ]; then
  if command -v shasum >/dev/null 2>&1; then sha_check="shasum -a 256 -c"; else sha_check="sha256sum -c"; fi
  edited=$(sed -n -E 's/^kit ([0-9a-f]{64}) (.*)$/\1  \2/p' .agent-kit.lock | $sha_check 2>/dev/null | grep -v ': OK$' | sed -E 's/: FAILED.*$//' || true)
  if [ -n "$edited" ]; then
    echo "  warning: kit files changed or missing in this project. An upgrade stops on edits. Move them to docs/OVERRIDES.md or to the kit:"
    printf '%s\n' "$edited" | sed 's/^/    /'
  fi
fi
if [ -f docs/OVERRIDES.md ]; then
  n_over=$(grep -cE '^- Overrides ' docs/OVERRIDES.md || true)
  [ "${n_over:-0}" -gt 0 ] && echo "kit overrides: $n_over. Read docs/OVERRIDES.md now."
fi

# ---- Inbox -----------------------------------------------------------------
for box in docs/inbox inbox; do
  [ -d "$box" ] || continue
  n_notes=$(find "$box" -maxdepth 1 -type f -name '*.md' ! -name README.md | wc -l | tr -d ' ')
  [ "$n_notes" -gt 0 ] && echo "inbox: $n_notes new notes from other projects in $box/. Read them before STATUS.md."
done

# ---- Phase -----------------------------------------------------------------
phase_line=$(grep -m1 -E '^Phase:' AGENTS.md 2>/dev/null || true)
case "$phase_line" in
  *SETUP*|"") phase="NOT SET" ;;
  *) phase=$(echo "$phase_line" | sed -E 's/^Phase:[[:space:]]*//; s/[[:space:]]*$//') ;;
esac
echo "phase: $phase"

# ---- Required files --------------------------------------------------------
required="AGENTS.md REVIEW.md docs/README.md docs/SETUP.md docs/PROJECT.md docs/STATUS.md docs/ISSUES.md docs/ARCHITECTURE.md docs/CONVENTIONS.md docs/ENVIRONMENTS.md docs/GIT.md docs/UI.md docs/RESOURCES.md docs/DEPENDENCIES.md docs/THREAT-MODEL.md"
missing=""
for f in $required; do
  [ -f "$f" ] || missing="$missing $f"
done
if [ -n "$missing" ]; then
  echo "missing files:$missing"
fi

# ---- SETUP items -----------------------------------------------------------
# Placeholders look like: <!-- SETUP(P1): question -->
# P1 = needed before any code, P2 = before the first feature ships,
# P3 = before production. Guides and templates never carry SETUP markers.
setup_list=$(grep -rnoE 'SETUP\(P[123]\):[^>]*' \
  --include='*.md' AGENTS.md REVIEW.md docs 2>/dev/null \
  | grep -vE '^docs/(guides|changes/_template|adr/0000|meetings/_template|incidents/_template)' \
  | sed -E 's/-->.*$//; s/[[:space:]]*-+$//; s/[[:space:]]+$//' || true)
if [ -n "$setup_list" ]; then
  total=$(printf '%s\n' "$setup_list" | wc -l | tr -d ' ')
  p1=$(printf '%s\n' "$setup_list" | grep -c 'SETUP(P1)' || true)
  p2=$(printf '%s\n' "$setup_list" | grep -c 'SETUP(P2)' || true)
  p3=$(printf '%s\n' "$setup_list" | grep -c 'SETUP(P3)' || true)
  echo "setup items open: $total (P1: $p1, P2: $p2, P3: $p3). Follow docs/SETUP.md."
  limit=12
  [ "$SHOW_ALL" -eq 1 ] && limit=100000
  for pr in P1 P2 P3; do
    printf '%s\n' "$setup_list" | grep "SETUP($pr)" || true
  done | head -n "$limit" | sed -E 's/^([^:]+):([0-9]+):SETUP\((P[123])\):[[:space:]]*/  \3 \1:\2  /'
  if [ "$SHOW_ALL" -eq 0 ] && [ "$total" -gt "$limit" ]; then
    echo "  ... $((total - limit)) more (run with --all)"
  fi
else
  echo "setup items open: 0"
fi

if [ -f scripts/setup-gate.sh ] && ! bash scripts/setup-gate.sh check >/dev/null 2>&1; then
  echo "SETUP REQUIRED: do docs/SETUP.md with the human now. No project work until every P1 item is answered."
fi

if [ -f .claude/settings.json ] && ! grep -q 'setup-gate.sh' .claude/settings.json; then
  echo "warning: .claude/settings.json does not run the setup gate. Add the hooks from the kit's template/.claude/settings.json."
fi

# ---- Kit defaults in use -----------------------------------------------------
# A "default" comment marks a project setting still on the kit default. It never
# blocks; the agent names it once when it applies (docs/guides/DOCS.md, "Guide pairs").
defaults_total=0
defaults_files=""
for f in docs/*.md; do
  [ -f "$f" ] || continue
  c=$(grep -cE '<!--[[:space:]]*default[[:space:]]*-->' "$f" 2>/dev/null || true)
  if [ "${c:-0}" -gt 0 ]; then
    defaults_total=$((defaults_total + c))
    defaults_files="$defaults_files $(basename "$f" .md):$c"
  fi
done
if [ "$defaults_total" -gt 0 ]; then
  echo "kit defaults in use: $defaults_total ($(echo "$defaults_files" | sed 's/^ //')). Run scripts/settings-check.sh <TOPIC> for the list."
fi

# ---- STATUS.md age ---------------------------------------------------------
if [ -f docs/STATUS.md ]; then
  last=$(grep -m1 -oE 'Last updated:[[:space:]]*[0-9]{4}-[0-9]{2}-[0-9]{2}' docs/STATUS.md | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' || true)
  if [ -n "$last" ]; then
    then_s=$(date -j -f '%Y-%m-%d' "$last" +%s 2>/dev/null || date -d "$last" +%s 2>/dev/null || echo "")
    if [ -n "$then_s" ]; then
      days=$(( ( $(date +%s) - then_s ) / 86400 ))
      echo "STATUS.md last updated: $last ($days days ago)"
    else
      echo "STATUS.md last updated: $last"
    fi
  else
    echo "STATUS.md last updated: never"
  fi
fi

# ---- Active changes --------------------------------------------------------
if [ -d docs/changes ]; then
  active=""
  for d in docs/changes/*/; do
    case "$d" in *_template*) continue ;; esac
    [ -f "$d/intent.md" ] || continue
    st=$(grep -m1 -E '^status:' "$d/intent.md" | sed -E 's/^status:[[:space:]]*//')
    case "$st" in
      done|dropped|superseded) ;;
      *) active="$active $(basename "$d")(${st:-unknown})" ;;
    esac
  done
  echo "active changes:${active:- none}"
fi

# ---- Open issues -----------------------------------------------------------
if [ -f docs/ISSUES.md ]; then
  open_issues=$(awk '/^## Open/{f=1;next} /^## /{f=0} f && /^- ISS-/' docs/ISSUES.md | wc -l | tr -d ' ')
  echo "open issues: $open_issues"
fi

# ---- Dependency approvals --------------------------------------------------
# docs/DEPENDENCIES.md names the approvals file(s) on its "Approvals file" line
# (guides/DEPENDENCIES.md, "Temporary approvals"). Lists approvals that have
# expired or expire within 7 days, and entries with no expiry. Quiet when the
# slot is still open or says none. Paths are relative to the code repository.
if [ -f docs/DEPENDENCIES.md ]; then
  appr_files=$(grep -m1 -E '^[[:space:]]*-[[:space:]]*\*\*Approvals file' docs/DEPENDENCIES.md \
    | sed -E 's/<!--.*-->//g' | grep -oE '`[^`]+`' | tr -d '`' | grep -vx 'none' || true)
  exp_key=$(grep -m1 -E '^[[:space:]]*-[[:space:]]*\*\*Expiry field' docs/DEPENDENCIES.md \
    | sed -E 's/<!--.*-->//g' | grep -oE '`[^`]+`' | head -n1 | tr -d '`' || true)
  exp_key=${exp_key:-expires}
  if [ -n "$appr_files" ]; then
    today=$(date +%F)
    soon=$(date -v+7d +%F 2>/dev/null || date -d '+7 days' +%F 2>/dev/null || true)
    for f in $appr_files; do
      p="$REPO_ROOT/$f"
      [ -f "$p" ] || p="$KIT_ROOT/$f"
      if [ ! -f "$p" ]; then
        echo "approvals ($f): file not found. docs/DEPENDENCIES.md names it; fix the path or write none."
        continue
      fi
      # Rows: "<expiry>\t<id>\t<package>" for every object that has an "id",
      # then "COUNT\t<objects>\t<without expiry>". python3 parses the JSON
      # exactly; without it, awk splits on "}" and picks the keys from each
      # piece (fine for pretty-printed and minified files; a "}" inside a
      # string value can split an entry).
      approx=""
      if command -v python3 >/dev/null 2>&1; then
        rows=$(python3 -I - "$p" "$exp_key" <<'PY'
import json, sys
path, key = sys.argv[1], sys.argv[2]
def walk(o):
    if isinstance(o, dict):
        if isinstance(o.get("id"), str):
            yield o
        for v in o.values():
            yield from walk(v)
    elif isinstance(o, list):
        for v in o:
            yield from walk(v)
try:
    with open(path, encoding="utf-8") as fh:
        data = json.load(fh)
except Exception as e:
    print("ERROR\t" + str(e).replace("\t", " ").replace("\n", " "))
    sys.exit(0)
n = noexp = 0
for o in walk(data):
    n += 1
    ex = o.get(key)
    if not isinstance(ex, str) or not ex:
        noexp += 1
        continue
    print(ex + "\t" + o["id"] + "\t" + str(o.get("package", "")))
print("COUNT\t%d\t%d" % (n, noexp))
PY
)
      else
        approx=" (python3 not found: approximate parse, open the file to be sure)"
        rows=$(tr '\r\n' '  ' < "$p" | tr '}' '\n' | awk -v key="$exp_key" '
          function field(s, k,   re, v) {
            re = "\"" k "\"[[:space:]]*:[[:space:]]*\"[^\"]*\""
            if (match(s, re)) { v = substr(s, RSTART, RLENGTH); sub(/^[^:]*:[[:space:]]*"/, "", v); sub(/"$/, "", v); return v }
            return ""
          }
          { id = field($0, "id"); if (id == "") next
            n++; pkg = field($0, "package"); ex = field($0, key)
            if (ex == "") { noexp++; next }
            print ex "\t" id "\t" pkg }
          END { print "COUNT\t" n+0 "\t" noexp+0 }')
      fi
      err=$(printf '%s\n' "$rows" | awk -F'\t' '$1=="ERROR"{print $2}')
      if [ -n "$err" ]; then
        echo "approvals ($f): not valid JSON ($err)"
        continue
      fi
      total=$(printf '%s\n' "$rows" | awk -F'\t' '$1=="COUNT"{print $2}')
      noexp=$(printf '%s\n' "$rows" | awk -F'\t' '$1=="COUNT"{print $3}')
      # An expiry that is not YYYY-MM-DD (such as "TBD") counts as no expiry.
      isdate='^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$'
      n_bad=$(printf '%s\n' "$rows" | grep -v '^COUNT' | awk -F'\t' -v d="$isdate" '$1!="" && $1 !~ d' | grep -c . || true)
      noexp=$(( ${noexp:-0} + n_bad ))
      dated=$(printf '%s\n' "$rows" | grep -v '^COUNT' | awk -F'\t' -v d="$isdate" '$1 ~ d' | sort)
      expired=$(printf '%s\n' "$dated" | awk -F'\t' -v t="$today" '$1!="" && $1<t')
      due=""
      [ -n "$soon" ] && due=$(printf '%s\n' "$dated" | awk -F'\t' -v t="$today" -v s="$soon" '$1!="" && $1>=t && $1<=s')
      n_exp=$(printf '%s' "$expired" | grep -c . || true)
      n_due=$(printf '%s' "$due" | grep -c . || true)
      if [ "${total:-0}" -eq 0 ]; then
        echo "approvals ($f): none recorded"
        continue
      fi
      summary="approvals ($f): $total recorded"
      [ "$n_exp" -gt 0 ] && summary="$summary, $n_exp expired"
      [ "$n_due" -gt 0 ] && summary="$summary, $n_due expire within 7 days"
      [ "$n_exp" -eq 0 ] && [ "$n_due" -eq 0 ] && summary="$summary, none expire within 7 days"
      [ "${noexp:-0}" -gt 0 ] && summary="$summary, $noexp without a valid expiry (every approval needs YYYY-MM-DD)"
      [ -z "$soon" ] && summary="$summary (could not compute the 7-day window on this system)"
      echo "$summary$approx"
      [ -n "$expired" ] && printf '%s\n' "$expired" | awk -F'\t' '{print "  EXPIRED " $1 "  " $2 "  " $3}'
      [ -n "$due" ] && printf '%s\n' "$due" | awk -F'\t' '{print "  " $1 "  " $2 "  " $3}'
    done
  fi
fi

# ---- Git state -------------------------------------------------------------
if [ -d "$REPO_ROOT" ] && git -C "$REPO_ROOT" rev-parse --git-dir >/dev/null 2>&1; then
  branch=$(git -C "$REPO_ROOT" branch --show-current 2>/dev/null)
  changed=$(git -C "$REPO_ROOT" status --porcelain 2>/dev/null | wc -l | tr -d ' ')
  staged=$(git -C "$REPO_ROOT" diff --cached --name-only 2>/dev/null | wc -l | tr -d ' ')
  echo "git: branch ${branch:-detached}, $changed changed files ($staged staged)"
  echo "git identity: $(git -C "$REPO_ROOT" config user.name 2>/dev/null) <$(git -C "$REPO_ROOT" config user.email 2>/dev/null)>"
  case "$branch" in
    main|master|trunk|production)
      [ "$changed" -gt 0 ] && echo "  warning: uncommitted changes on the default branch. Create a branch before committing."
      ;;
  esac
else
  echo "git: not a repository${KIT_REPO:+ ($KIT_REPO/)}"
fi

exit 0
