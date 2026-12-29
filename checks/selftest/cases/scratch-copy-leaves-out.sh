#!/bin/sh
# Purpose: selftest case — the scratch copies of .vid/ leave out what no dry run reads (FP-P2 F-052). One list in checks/lib.sh, vid_scratch <dest>
# [<one more name pattern>]: a made-up .vid/ holding each left-out name (code, spec.git, results, tmp, shares, landing, replaced, a *.lock and a
# *.lock.steal) and two records; the copy takes the two records and none of the rest, and the extra pattern leaves its names out too. land.sh's dry run and
# replan.sh's scratch copies, all made by its scratch_, call it and keep no list of their own. Env: CHECKS.
# selftest-reads: the files checks/land.sh, checks/replan.sh — the scripts it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"
fail() { echo "scratch-copy-leaves-out: $*" >&2; exit 1; }
# the three places keep no list of their own: each names the shared one, and none spells out code|spec.git|results
for f in land.sh replan.sh; do
  ! grep -n 'code|spec\.git|results' "$CHECKS/$f" > "$T/own" || fail "$f keeps its own list of what a scratch copy of .vid/ leaves out, so the share bundles are copied: $(cut -c1-160 "$T/own" | head -n 1)"
done
[ "$(grep -c 'vid_scratch ' "$CHECKS/land.sh")" -ge 1 ] || fail 'land.sh does not use the shared list'
# SP-F72: replan.sh makes every scratch copy in one place, scratch_, which calls it: the apply's dry run, the new steps' warnings, the plan change's try
[ "$(grep -c 'vid_scratch "\$SC"' "$CHECKS/replan.sh")" -ge 1 ] && [ "$(grep -v '^#' "$CHECKS/replan.sh" | grep -c 'scratch_ ["'"'"']')" -ge 3 ] && [ "$(grep -c 'git clone ' "$CHECKS/replan.sh")" = 1 ] || fail 'replan.sh does not use the shared list in all its scratch copies'
HERE=$CHECKS; . "$CHECKS/lib.sh"
command -v vid_scratch > /dev/null 2>&1 || fail 'lib.sh has no vid_scratch'
P=$T/p; mkdir -p "$P/.vid/code/x" "$P/.vid/spec.git/objects" "$P/.vid/results/r" "$P/.vid/tmp/a1" "$P/.vid/shares/s1" "$P/.vid/landing" "$P/.vid/replaced/2026-12-01T00-00-00Z" \
  "$P/.vid/run-state.lock" "$P/.vid/state.lock.steal" "$P/.vid/decide" "$P/.vid/.proposal.1"
echo bundle > "$P/.vid/shares/s1/bundle"; echo ready > "$P/.vid/landing/ready"; echo old > "$P/.vid/replaced/2026-12-01T00-00-00Z/note"
echo 'stage: STAGE-1' > "$P/.vid/RUN-STATE.md"; echo 'ask 1' > "$P/.vid/decide/asks"; echo 'a hidden record' > "$P/.vid/.hidden"
( cd "$P" && vid_scratch "$T/sc" ) || fail 'vid_scratch failed'
[ -f "$T/sc/.vid/RUN-STATE.md" ] && [ "$(cat "$T/sc/.vid/decide/asks")" = 'ask 1' ] && [ -f "$T/sc/.vid/.hidden" ] || fail 'the copy lacks a record it needs (RUN-STATE.md, decide/asks or a dot file)'
for n in code spec.git results tmp shares landing replaced run-state.lock state.lock.steal; do [ ! -e "$T/sc/.vid/$n" ] || fail "the scratch copy holds .vid/$n"; done
[ -e "$T/sc/.vid/.proposal.1" ] || fail 'with no extra pattern, .proposal.1 should be copied'
( cd "$P" && vid_scratch "$T/sc2" '.proposal.*' ) || fail 'vid_scratch with an extra pattern failed'
[ ! -e "$T/sc2/.vid/.proposal.1" ] && [ -f "$T/sc2/.vid/RUN-STATE.md" ] && [ ! -e "$T/sc2/.vid/shares" ] || fail 'the extra pattern was not left out, or the rest of the list was not kept'
exit 0
