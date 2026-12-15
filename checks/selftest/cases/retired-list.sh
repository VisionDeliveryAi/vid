#!/bin/sh
# Purpose: selftest case — no case ViD ever published is left for a project to run (0.26.12.10.1). Every case of every published version (the
# tags v*) and of the last two release commits is in checks/selftest/shipped now, or checks/selftest/retired names it with the form that version
# held; so a release that removes a case and does not list it is red here, shown by a list with one line taken out. No name is in both
# lists, and no retired name is in cases/. Then the newest published version that held a case now removed: a project with its real files,
# and a case of its own, refreshed through the real hook, ends in a commit with none of ViD's cases left, the own one kept and run, and is
# then current. Skips where no published version is at hand (a project's layout, a clone without tags, an installed plugin, also one inside another repository that has tags of its own). Env: CHECKS.
# selftest-reads: the whole tree — every case, the two lists, and the cases of every published version
set -eu
unset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE CLAUDE_CODE_SESSION_ID 2>/dev/null || true
R=$(cd "$CHECKS/.." && pwd -P); [ -f "$R/.claude-plugin/plugin.json" ] && [ "$(git -C "$R" rev-parse --show-toplevel 2>/dev/null)" = "$R" ] && [ -n "$(git -C "$R" tag -l 'v[0-9]*' 2>/dev/null)" ] || { echo 'needs the published versions (the tags v*)'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "retired-list: $*" >&2; exit 1; }
S=$CHECKS/selftest; D=checks/selftest/cases
B=$(grep -v '^#' "$S/retired" | grep -vxE '[A-Za-z0-9_-]+\.sh [0-9a-f]{40}' || :); [ -z "$B" ] || fail "not '<file name> <blob id>': $B"
grep -v '^#' "$S/retired" | while read -r n _; do ! grep -qxF "$n" "$S/shipped" || echo "$n is in shipped and in retired"; [ ! -e "$S/cases/$n" ] || echo "$n is retired and in cases/"; done > "$T/b"; [ ! -s "$T/b" ] || fail "$(cat "$T/b")"
# every case published: <file name> <blob id> <version>, oldest version first
{ git -C "$R" log --format=%H -n 2 --grep='^Release [0-9]' HEAD; git -C "$R" tag -l 'v[0-9]*' --sort=version:refname; } | while read -r v; do
  git -C "$R" ls-tree -r "$v" -- $D/ | awk -v v="$v" '{ sub(/.*\//, "", $4); print $4, $3, v }'; done > "$T/pub"
[ -s "$T/pub" ] || fail 'the published versions hold no case'
# unlisted <retired list>: each published case in neither list, once a form
unlisted() { awk -v s="$S/shipped" -v r="$1" 'BEGIN { while ((getline x < s) > 0) S[x] = 1; while ((getline x < r) > 0) L[x] = 1 } !($1 in S) && !(($1 " " $2) in L) && !(($1 $2) in Z) { Z[$1 $2] = 1; print $1, $2, "(" $3 ")" }' "$T/pub"; }
U=$(unlisted "$S/retired"); [ -z "$U" ] || { printf '%s\n' "$U" >&2; fail 'the cases above were published and are in neither list: add each to checks/selftest/retired as `<file name> <blob id>`'; }
X=$(grep -v '^#' "$S/retired" | tail -n 1); grep -vxF "$X" "$S/retired" > "$T/short"; case "$(unlisted "$T/short")" in "$X ("*) ;; *) fail "a list without '$X' is not refused" ;; esac
# the real refresh from the newest published version that held one
V=$(awk -v r="$S/retired" 'BEGIN { while ((getline x < r) > 0) L[x] = 1 } (($1 " " $2) in L) { v = $3 } END { print v }' "$T/pub")
[ -n "$V" ] || { echo 'retired-list: ok (no published version at hand held a removed case)'; exit 0; }
export GIT_AUTHOR_NAME=a GIT_AUTHOR_EMAIL=a@b GIT_COMMITTER_NAME=a GIT_COMMITTER_EMAIL=a@b GIT_CONFIG_GLOBAL=/dev/null
. "$S/fixtures/spec-only.sh"; so_tree "$T/p"; rm -rf "$T/p/checks"; git -C "$R" archive "$V" checks | tar xf - -C "$T/p"
printf '#!/bin/sh\n# Purpose: a case of the project\necho ran >> "%s/ran"\n' "$T" > $D/zz-own.sh
git add -A; git -c core.hooksPath=/dev/null commit -qm "Refresh checks/ to VID ${V#v}"
RC=0; sh "$CHECKS/refresh.sh" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && grep -q '^refresh: refreshed ' "$T/out" || { tail -n 20 "$T/out" >&2; fail "from $V: exit $RC"; }
[ "$(git ls-files $D)" = "$D/zz-own.sh" ] && [ "$(ls $D)" = zz-own.sh ] || fail "from $V: not the project's own case alone: $(ls $D | head -n 5 | tr '\n' ' ')"
[ -s "$T/ran" ] || fail "from $V: the project's own case was not run"
sh "$CHECKS/refresh.sh" > "$T/out" 2>&1; grep -qx 'refresh: current' "$T/out" || fail "from $V: then not current"
echo "retired-list: ok (refreshed from $V)"
