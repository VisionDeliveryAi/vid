#!/bin/sh
# Purpose: selftest case — once a call (BL2-2 R3, its case next-once). On the re-plan toy (fixtures/manual.sh's mn_replan_toy:
# pending changes, open tickets, a proposal due), on the fake gh, one /vid next call as the skill runs it: connect.sh start, next.sh
# read, vid-triggers' run (next.sh triggers --short), next-move.sh call (its own next.sh triggers, and replan.sh ready beneath
# both), connect.sh end. In the call's note (the kept folder's call.last) each kept part is worked out at most once for one key,
# whichever run asks for it, and the parts of the toy are there: pending, impact, arows, the planner's tables, prd, due, owed,
# changes and differ; the second run reuses. Then the same call with --full (next.sh full right after the connect): every part is
# worked out again, none reused, none differing, and both runs' lines are byte for byte the first call's: the project and its
# GitHub put back as they stood before the first call, so both calls start alike. Env: CHECKS.
# selftest-limit: 1800 s
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "next-once: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
mn_replan_toy "$T/toy" || { cp "$T/mr" "$T/out"; fail 'the re-plan toy could not be made'; }
HOME=$T/home; export HOME; mkdir -p "$HOME"
CLAUDE_CODE_SESSION_ID=next-once-case; export CLAUDE_CODE_SESSION_ID
K=$(cd "$(git rev-parse --git-dir)" && pwd -P)/vid-cache
# call <n> [full]: the call, its lines in $T/tr<n> and $T/mv<n>, its note in $T/n<n>
call() { sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || fail "call $1: connect.sh start failed"
  [ -z "${2:-}" ] || sh "$CHECKS/next.sh" full > "$T/out" 2>&1 || fail "call $1: next.sh full failed"
  sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail "call $1: next.sh read failed"
  sh "$CHECKS/next.sh" triggers --short > "$T/tr$1" 2> "$T/out" || fail "call $1: next.sh triggers --short failed"
  RC=0; sh "$CHECKS/next-move.sh" call > "$T/mv$1" 2>&1 || RC=$?; echo "rc $RC" >> "$T/mv$1"
  sh "$CHECKS/connect.sh" end > "$T/out" 2>&1 || fail "call $1: connect.sh end failed"
  [ -f "$K/call.last" ] || fail "call $1: nothing was counted (no note in the kept folder)"; cp "$K/call.last" "$T/n$1"; }
# the project and its GitHub as they stand before the call, so the --full call starts where the first did
mkdir -p "$T/s0"; cp -R .vid "$T/s0/vid"; cp -R "$T/gh" "$T/s0/gh"; cp -R "$T/code.git" "$T/s0/code.git"
call 1
grep -q "^move${TB}planning-analysis${TB}" "$T/tr1" || { cp "$T/tr1" "$T/out"; fail 'the toy has no proposal due (no planning-analysis listed)'; }
awk -F'\t' '$1 == "worked" { k = $2 FS $3 FS $4; if (k in W) print "worked twice: " $2 " " $3; W[k] = 1 }' "$T/n1" > "$T/out"
[ ! -s "$T/out" ] || fail 'a part was worked out more than once for one key in the call (above)'
for p in pending impact arows planner prd due owed changes differ; do
  grep -q "^worked${TB}$p${TB}" "$T/n1" || { cp "$T/n1" "$T/out"; fail "the part $p was not worked out in the call"; }; done
grep -q "^reused${TB}" "$T/n1" || { cp "$T/n1" "$T/out"; fail 'the call reused nothing'; }
rm -rf .vid "$T/gh" "$T/code.git"; cp -R "$T/s0/vid" .vid; cp -R "$T/s0/gh" "$T/gh"; cp -R "$T/s0/code.git" "$T/code.git"
call 2 full
! grep -q "^differed${TB}" "$T/n2" || { cp "$T/n2" "$T/out"; fail 'a kept result differed from the --full call'"'"'s'; }
! grep -q "^reused${TB}" "$T/n2" || { cp "$T/n2" "$T/out"; fail 'the --full call reused a kept part'; }
grep -qx full "$T/n2" || fail 'the --full call is not marked full in its note'
cmp -s "$T/tr1" "$T/tr2" || { diff "$T/tr1" "$T/tr2" > "$T/out" || :; fail "vid-triggers' lines differ from the --full call's (above)"; }
cmp -s "$T/mv1" "$T/mv2" || { diff "$T/mv1" "$T/mv2" > "$T/out" || :; fail "the call's lines (next-move.sh call) differ from the --full call's (above)"; }
echo 'next-once: ok'
