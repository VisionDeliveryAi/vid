#!/bin/sh
# Purpose: selftest case — GitHub manual and a change to the spec somebody handed in (docs/specs/SPEC-ON-GITHUB-2-SPEC.md, R16). After a switch on the fake gh,
# change.sh a stand-in (change-stub.sh): with no home named the call's read starts none of it. With one, `round.sh read` prints a change due and checks nothing, a scoped
# read reads none, `next.sh triggers` names each change that waits, its question with the answers it takes, and checks nothing; ViD's own work being off holds none of it.
# `next-move.sh call` shows the question, and the next call's `answer change:<n> yes|no "<words>"` takes it in or not; a yes to a question asked since is refused.
# Nothing is written to a repository of the team's, and the plan is as it was. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_READ_TICKETS 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/change-stub.sh"
fail() { echo "next-change: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
ch_stub; mn_project "$T/p"
N1=$(gh_issue 'Skeleton'); mn_ticket "$N1" S01 skeleton ROW-003 ROW-004 > "$T/t1"; gh_writing "$N1" "$T/t1" body 2; printf '%s S01\n' "$N1" > "$T/register"
mn_switch --applied "$AP" --words 'yes, ratify'; [ "$MN_RC" = 0 ] || { cp "$T/mo" "$T/out"; fail "the switch exited $MN_RC"; }
r() { RC=0; sh "$CHECKS/$1" $2 > "$T/out" 2>&1 || RC=$?; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
mv_() { RC=0; sh "$CHECKS/next-move.sh" call "$@" > "$T/out" 2>&1 || RC=$?; }
plan() { { cat .vid/RUN-STATE.md | awk '/^```vid-plan/ { o = 1 } o; /^```$/ { o = 0 }'; cat .vid/plan/ratified PLAN.md 2>/dev/null; } | cksum; }
gh_wclear; r connect.sh start; [ "$RC" = 0 ] || fail 'the start failed'; ch_open 7 aaaa; echo 'mia: the digest at eight. It changes 1 row.' > "$T/ch/ask"; PL=$(plan)
r round.sh read; [ "$RC" = 0 ] || fail 'the read failed'; no change; r next.sh triggers; no 'context	change'; [ ! -e "$T/ch/calls" ] || fail 'change.sh was started with no home named'
echo 'spec-home: owner/shop-vid-home' >> .vid/tw/settings
r round.sh read; [ "$RC" = 0 ] || fail 'the read failed with a change'; ok '^change-due 7$'
K=$(ch_calls .); VID_READ_TICKETS=$N1; export VID_READ_TICKETS; r round.sh read; unset VID_READ_TICKETS; [ "$RC" = 0 ] && [ "$(ch_calls .)" = "$K" ] || fail 'a scoped read read the changes'
r next.sh triggers; [ "$RC" = 0 ] || fail 'the triggers failed'; ok '^context	change	#7 — handed in, to be checked'; [ "$(ch_calls '^check\|^land\|^no ')" = 0 ] || fail 'the call checked a change by itself'
r next.sh own-work; ! grep -qx on "$T/out" || fail 'own work is on in the toy'
r change.sh 'check 7'; [ "$RC" = 0 ] || fail 'the check failed'; ok '^asked 7$'
r next.sh 'triggers --short'; ok '^context	change	#7 — mia: the digest at eight. It changes 1 row. · answer change:7 yes "<words>", or no "<words>"$'
# a yes before the question was shown; then shown, then asked anew, then answered
mv_ answer change:7 yes 'Yes, take it in'; ok 'asked now: change #7 '; [ "$(ch_calls '^land')" = 0 ] || fail 'a yes to a question not shown took it in'
sleep 1; ch_state asked 7 aaaa; mv_; [ "$RC" = 0 ] || fail 'the call failed'; grep -q '^- Q[0-9]* .* change #7 to the spec: mia' .vid/RUN-STATE.md || fail 'the change is not on the owner'"'"'s list'
mv_ answer change:7 yes 'Yes, take it in'; [ "$(ch_calls '^land 7 --words Yes, take it in$')" = 1 ] || fail 'the yes did not take it in'; ok 'change-in 7 '; ! grep -q 'change #7 to the spec' .vid/RUN-STATE.md || fail 'the item stays'
ch_open 8 bbbb; r round.sh read; ok '^change-due 8$'; no 'change-due 7'; r change.sh 'check 8'; mv_; mv_ answer change:8 no 'Not now'; [ "$(ch_calls '^no 8 Not now$')" = 1 ] && [ "$(ch_calls '^land 8')" = 0 ] || fail 'the no was not sent'
r next.sh triggers; no 'context	change'; [ "$(plan)" = "$PL" ] || fail 'the plan changed'
r connect.sh end; [ "$RC" = 0 ] || fail 'the end failed'
grep '^owner/code' "$FAKEGH/writes" | grep -vxE 'owner/code git (tree|commit|ref refs/heads/vid-plan|ref move refs/heads/vid-plan)' > "$T/w" && { cp "$T/w" "$T/out"; fail "the call wrote to the team's repositories"; }
echo 'next-change: ok'
