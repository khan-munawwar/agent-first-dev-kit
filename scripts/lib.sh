#!/usr/bin/env bash
# lib.sh: helpers shared by adopt.sh and upgrade.sh. Source it; do not run it.
# Expects KIT (the kit checkout) and TEMPLATE to be set. Works with bash 3.2.

LOCK_NAME=".agent-kit.lock"

sha_of() {
  if command -v shasum >/dev/null 2>&1; then shasum -a 256 < "$1" | cut -d' ' -f1
  else sha256sum < "$1" | cut -d' ' -f1; fi
}

# is_kit_owned <relative path>: does kit-files.txt list it?
is_kit_owned() {
  local pat
  while IFS= read -r pat || [ -n "$pat" ]; do
    case "$pat" in ''|\#*) continue ;; esac
    # shellcheck disable=SC2254
    case "$1" in $pat) return 0 ;; esac
  done < "$TEMPLATE/scripts/kit-files.txt"
  return 1
}

# is_kept <project> <relative path>: did the project replace this kit file on
# purpose? .agent-kit-keep lists such paths, one per line, # for the reason.
is_kept() {
  [ -f "$1/.agent-kit-keep" ] && sed -E 's/[[:space:]]*#.*$//; s/[[:space:]]+$//' "$1/.agent-kit-keep" | grep -Fxq -- "$2"
}

template_files() {
  (cd "$TEMPLATE" && find . -type f ! -name .DS_Store -print | sed 's|^\./||' | LC_ALL=C sort)
}

# write_lock <project>: record the kit version and the fingerprint of every
# template file. "kit" lines are kit-owned files. "tpl" lines are the template
# version a project-owned file started from, so upgrade.sh can say when that
# template changed. "own" lines are kit files the project replaced on purpose.
write_lock() {
  local tmp rel kind
  tmp="$1/$LOCK_NAME.tmp.$$"
  {
    echo "# Written by agent-first-dev-kit (adopt.sh, upgrade.sh). Commit it. Do not edit."
    echo "version=$(tr -d '[:space:]' < "$KIT/VERSION")"
    template_files | while IFS= read -r rel; do
      kind=tpl; is_kit_owned "$rel" && kind=kit
      [ "$kind" = kit ] && is_kept "$1" "$rel" && kind=own
      echo "$kind $(sha_of "$TEMPLATE/$rel") $rel"
    done
  } > "$tmp"
  mv "$tmp" "$1/$LOCK_NAME"
}

# lock_hash <project> <kit|tpl> <relative path>
lock_hash() {
  [ -f "$1/$LOCK_NAME" ] || return 0
  awk -v k="$2" -v p="$3" '$1==k { h=$2; sub(/^[^ ]+ [^ ]+ /, ""); if ($0==p) { print h; exit } }' "$1/$LOCK_NAME"
}
