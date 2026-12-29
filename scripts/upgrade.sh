#!/usr/bin/env bash
# upgrade.sh: bring a project's kit-owned files to this kit's version.
# Part of agent-first-dev-kit. Think "composer update": kit files are replaced,
# project files are never touched. It never deletes: edited or dropped kit files
# are moved to .agent-kit-backup/<time>/ in the project.
#
# Usage: bash scripts/upgrade.sh /path/to/project [--apply] [--replace-edited]
#
#   (no flag)          Preview. Prints the plan and changes nothing.
#   --apply            Do it. Stops before any change when a kit-owned file was
#                      edited in the project.
#   --replace-edited   With --apply: replace edited kit files too, after moving
#                      your copies to the backup folder.
#
# Exit: 0 done or preview, 1 stopped because of local edits, 2 usage error.

set -eu
KIT="$(cd "$(dirname "$0")/.." && pwd)"
TEMPLATE="$KIT/template"
. "$KIT/scripts/lib.sh"

TARGET=""; APPLY=0; REPLACE=0
usage() { echo "usage: bash scripts/upgrade.sh /path/to/project [--apply] [--replace-edited]" >&2; exit 2; }
while [ $# -gt 0 ]; do
  case "$1" in
    --apply) APPLY=1 ;;
    --replace-edited) REPLACE=1 ;;
    -*) usage ;;
    *) [ -z "$TARGET" ] || usage; TARGET="$1" ;;
  esac
  shift
done
[ -n "$TARGET" ] && [ -d "$TARGET" ] || usage
TARGET="$(cd "$TARGET" && pwd)"
LOCK="$TARGET/$LOCK_NAME"

if [ ! -f "$LOCK" ] && ! { [ -f "$TARGET/AGENTS.md" ] && [ -f "$TARGET/scripts/agent-check.sh" ]; }; then
  echo "upgrade.sh: $TARGET does not use the kit yet. Run scripts/adopt.sh first." >&2
  exit 2
fi

new_ver=$(tr -d '[:space:]' < "$KIT/VERSION")
if [ -f "$LOCK" ]; then
  old_ver=$(sed -n 's/^version=//p' "$LOCK" | head -n1)
else
  old_ver=$(grep -m1 -oE 'agent-first-dev-kit v[0-9]+\.[0-9]+\.[0-9]+' "$TARGET/AGENTS.md" | sed 's/.* v//' || true)
fi
old_ver=${old_ver:-unknown}

older() { # older A B: is version A lower than B?
  awk -v a="$1" -v b="$2" 'BEGIN { split(a,x,"."); split(b,y,"."); for(i=1;i<=3;i++){ if(x[i]+0<y[i]+0) exit 0; if(x[i]+0>y[i]+0) exit 1 } exit 1 }'
}
if [ "$old_ver" != "unknown" ] && older "$new_ver" "$old_ver"; then
  echo "upgrade.sh: the project is on $old_ver and this kit is $new_ver. Update your kit checkout first." >&2
  exit 2
fi

# A project adopted before the lock file existed has no fingerprints. A file is
# then "unedited" when it equals any version of it in the kit's git history.
was_released() { # was_released <relative path> <file>
  local blob
  blob=$(git hash-object --no-filters "$2" 2>/dev/null) || return 1
  git -C "$KIT" log --format= --raw --no-abbrev --no-renames -- "template/$1" 2>/dev/null \
    | awk -v b="$blob" '$4==b {f=1} END {exit !f}'
}

work=$(mktemp -d "${TMPDIR:-/tmp}/kit-upgrade.XXXXXX")
trap 'rm -rf "${work:?}"' EXIT
for l in kept add update edited dropped orphan newproj review; do : > "$work/$l"; done
same=0

while IFS= read -r rel; do
  src="$TEMPLATE/$rel"; dest="$TARGET/$rel"
  if is_kit_owned "$rel" && is_kept "$TARGET" "$rel" && [ -f "$dest" ]; then
    seen=$(lock_hash "$TARGET" own "$rel")
    if [ "$seen" = "$(sha_of "$src")" ]; then echo "$rel" >> "$work/kept"
    else echo "$rel  (the kit's version changed: compare)" >> "$work/kept"; fi
  elif is_kit_owned "$rel"; then
    if [ -L "$dest" ]; then echo "$rel" >> "$work/edited"
    elif [ ! -e "$dest" ]; then echo "$rel" >> "$work/add"
    elif cmp -s "$src" "$dest"; then same=$((same + 1))
    elif [ -f "$LOCK" ]; then
      base=$(lock_hash "$TARGET" kit "$rel")
      if [ -n "$base" ] && [ "$(sha_of "$dest")" = "$base" ]; then echo "$rel" >> "$work/update"
      else echo "$rel" >> "$work/edited"; fi
    elif was_released "$rel" "$dest"; then echo "$rel" >> "$work/update"
    else echo "$rel" >> "$work/edited"; fi
  else
    seen=$(lock_hash "$TARGET" tpl "$rel")
    if [ ! -e "$dest" ]; then
      # In the lock but gone from disk: the project deleted it on purpose.
      [ -n "$seen" ] || echo "$rel" >> "$work/newproj"
    elif ! cmp -s "$src" "$dest"; then
      # No lock: the starting template is unknown, so always list it.
      if [ -z "$seen" ] || [ "$seen" != "$(sha_of "$src")" ]; then echo "$rel" >> "$work/review"; fi
    fi
  fi
done <<LIST
$(template_files)
LIST

# Files the kit used to own and has dropped.
if [ -f "$LOCK" ]; then
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    base=${line#kit }; rel=${base#* }; base=${base%% *}
    case "$rel" in ''|/*|..|../*|*/../*|*/..) echo "upgrade.sh: unsafe path in $LOCK_NAME: $rel" >&2; exit 2 ;; esac
    if [ -f "$TEMPLATE/$rel" ] && is_kit_owned "$rel"; then continue; fi
    [ -f "$TARGET/$rel" ] || continue
    if [ ! -f "$TEMPLATE/$rel" ] && [ "$(sha_of "$TARGET/$rel")" = "$base" ]; then echo "$rel" >> "$work/dropped"
    else echo "$rel" >> "$work/orphan"; fi
  done <<LIST
$(grep '^kit ' "$LOCK" || true)
LIST
fi

show() { # show <list> <title>
  [ -s "$work/$1" ] || return 0
  echo; echo "$2"; sed 's/^/  /' "$work/$1"
}
echo "agent-first-dev-kit: $old_ver -> $new_ver in $TARGET"
echo "kit files already current: $same"
show update  "Kit files to update:"
show add     "Kit files to add:"
show dropped "Dropped by the kit, to move to the backup folder:"
show newproj "New project files to add (yours after this):"
show edited  "KIT FILES EDITED IN THIS PROJECT:"
show kept    "Kept, this project has its own version (.agent-kit-keep):"
show orphan  "No longer kit files, left in place (yours now):"
show review  "Project files whose template may have changed. Never touched; compare by hand:"
[ -s "$work/review" ] && echo "  Compare one with: diff <project>/FILE $TEMPLATE/FILE"

if [ -s "$work/edited" ] && [ "$REPLACE" -eq 0 ]; then
  echo
  echo "Edited kit files stop the upgrade. Compare each one with the kit's copy, then:"
  echo "  - only this project needs the edit: write it in docs/OVERRIDES.md (or the guide's partner file)"
  echo "  - every project needs it: change the kit first"
  echo "  - the project replaced the whole file on purpose: list it in .agent-kit-keep, then upgrade normally"
  echo "Then run again with --apply --replace-edited. Your copies are backed up first."
  [ "$APPLY" -eq 1 ] && { echo "Nothing was changed."; exit 1; }
fi
if [ "$APPLY" -eq 0 ]; then
  echo; echo "Preview only. Nothing was changed. Read $KIT/CHANGELOG.md, then run again with --apply."
  exit 0
fi

backup=".agent-kit-backup/$(date +%Y%m%d-%H%M%S)-$$"
if [ -s "$work/edited" ] || [ -s "$work/dropped" ]; then
  cat "$work/edited" "$work/dropped" | while IFS= read -r rel; do
    mkdir -p "$(dirname "$TARGET/$backup/$rel")"
    mv "$TARGET/$rel" "$TARGET/$backup/$rel"
  done
  echo; echo "Moved your edited or dropped kit files to $backup/. Do not commit that folder."
fi
cat "$work/update" "$work/add" "$work/newproj" "$work/edited" | while IFS= read -r rel; do
  mkdir -p "$(dirname "$TARGET/$rel")"
  cp "$TEMPLATE/$rel" "$TARGET/$rel"
  case "$rel" in *.sh) chmod +x "$TARGET/$rel" ;; esac
done
write_lock "$TARGET"

echo
echo "Done. The project is on kit $new_ver. Next:"
echo "  1. Review the diff in the project, then commit it with $LOCK_NAME."
echo "  2. Handle the project files listed above, if any, using CHANGELOG.md 'Upgrading'."
echo "  3. Run: bash scripts/agent-check.sh"
