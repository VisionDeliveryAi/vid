#!/bin/sh
# Purpose: selftest case — a change to the spec somebody handed in never holds up the run (docs/specs/SPEC-ON-GITHUB-2-SPEC.md, R15). checks/round.sh in
# GitHub auto on the toy and the fake gh, change.sh a stand-in (change-stub.sh). With no home named no process of it starts and nothing is said. With one,
# a change due is named by the step, and by a wait at its end, which prints `new`. Its check runs beside the round: while it runs, a step decides a ticket and
# records its merge, a draft of ViD's lands on the owner's yes, the next tickets go out, and the change is not named again;
# one killed is named again at the next step. A change asked holds nothing and wakes no wait; it is the owner's question once. A read of the changes that
# fails, or dies, is said once and stops nothing, and ends no wait. A wait that stands when the check ends, or when a fresh agent's review of
# a change is written, ends then, whatever its tick; one begun after the end is seen by no step ends at once; and a review not written ends none early.
# A check that crashes, or fails itself, ends the wait that stands, once, and is named at its end; so does the agent at a review that stops with none. Env: CHECKS.
# selftest-limit: 1800 s
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_WAIT_TICK VID_WAIT_MAX 2>/dev/null || true
T=$(mktemp -d); CP=''; trap '[ -z "$CP" ] || kill "$CP" 2>/dev/null || true; rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/results-reports.sh"; . "$CHECKS/selftest/fixtures/change-stub.sh"
fail() { echo "round-change: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
ch_stub; tw_toy "$T/toy"; R=owner/code
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
wt() { rm -f .vid/decide/queue/unsaid; VID_WAIT_TICK=1 VID_WAIT_MAX=1 rd wait; [ "$RC" = 0 ] || fail 'the wait failed'; }
sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$CHECKS/github.sh" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_hand 'candidate 1'; tw_ready || fail 'the steps were not made ready'; rd next; [ "$RC" = 0 ] || fail 'next failed'; ok '^published 1$'
# no home named: no call, no line, no question
ch_open 7 aaaa1111; echo 'mia: the digest at eight. It changes 1 row.' > "$T/ch/ask"
rd step; [ "$RC" = 0 ] || fail 'the step failed'; no 'change'; wt; no 'change'; [ ! -e "$T/ch/calls" ] || fail 'change.sh was started with no home named'
[ ! -e .vid/tw/changes ] || fail 'a file of the changes with no home named'
# a home: named by the step and by a wait's end, which is `new`
echo 'spec-home: owner/shop-vid-home' >> .vid/tw/settings   # not in use yet by .vid/tw/log, so no save goes there
rd step; [ "$RC" = 0 ] || fail 'the step failed with a change'; ok '^change-due 7$'; no '^idle'; no '^nothing-left'
wt; ok '^change-due 7$'; [ "$(tail -n 1 "$T/out")" = new ] || fail 'a wait that found a change did not end new'
[ "$(ch_calls '^check')" = 0 ] || fail 'the round ran the check itself'
# the check beside the round
: > "$T/ch/hold"; sh "$CHECKS/change.sh" check 7 > "$T/ck1" 2>&1 & CP=$!
i=0; while [ ! -f "$T/ch/running" ] && [ "$i" -lt 600 ]; do sleep 0.1; i=$((i + 1)); done; [ -f "$T/ch/running" ] || fail 'the check did not start'
W=$T/w; git clone -q "$T/code.git" "$W" 2>/dev/null; git -C "$W" checkout -q -B ticket-1 origin/main; git -C "$W" commit -q --allow-empty -m t; git -C "$W" push -q origin ticket-1; H=$(git -C "$W" rev-parse HEAD); h=$(printf %.12s "$H")
P=$(gh pr create -R $R --head ticket-1 --base main --title t --body "$(printf 'ticket: #1\n\nDecisions: none')" | sed 's/.*\///')
send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; git -C "$T/x" commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
Q=pr-$P-$h-1; rr_put "$Q" faults/ROW-003/cases-alpha.xml "$(rr_cases ROW-003=fail:gone)"; rr_put "$Q" results.txt "$(printf 'by: TM\ncommit: %s\nengines: alpha\nenvironments: 2' "$H")"
rr_put "$Q" cases-alpha.xml "$(rr_cases ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass)"; send "$Q"; rr_put "grade-$Q" grade.txt "$(printf 'by: GR\ncommit: %s\nROW-003 kept — a\nROW-004-T1 kept — b' "$H")"; send "grade-$Q"
printf 'vid: decide %s\nby: MR\n' "$H" > "$T/c"; gh pr comment "$P" -R $R --body-file "$T/c" > /dev/null
rd step; [ "$RC" = 0 ] || fail 'the step failed beside the check'; ok "^decided $P $h ticket: accepted"; no '^change-due'; no '^nothing-left'
gh pr ready "$P" -R $R; gh pr merge "$P" -R $R --merge --match-head-commit "$H" --body 'Role: MR' > /dev/null; rd step; [ "$RC" = 0 ] || fail 'the step failed beside the check'; ok "^merged $P"
# a landing beside it: a draft of ViD's own, on the owner's yes
sed 's/^| web | the pages |/| web | the pages and the operator pages |/' ARCHITECTURE.md > "$T/a"; cp "$T/a" ARCHITECTURE.md; printf 'none\n' > "$T/rv"
sh "$CHECKS/land.sh" draft --review "$T/rv" --why 'the operator pages' > "$T/out" 2>&1 || fail 'the draft failed'; D=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out")
sh "$CHECKS/queue.sh" ask draft "$D" > "$T/out" 2>&1 || fail 'the draft was not asked'; sh "$CHECKS/queue.sh" answer "draft:$D" yes 'Yes, the operator pages' > "$T/out" 2>&1 || fail 'the draft did not land beside the check'; ok "^landed $D at "
rd next; [ "$RC" = 0 ] || fail 'next failed beside the check'
[ -f "$T/ch/running" ] && kill -0 "$CP" 2>/dev/null || fail 'the check ended before the round did its work'
wt; no '^change-due'
# one killed is named again
[ "$(ch_calls '^check')" = 1 ] || fail 'the round started a check itself'; kill -9 "$CP"; wait "$CP" 2>/dev/null || :; CP=''; rm -f "$T/ch/hold"; rd step; ok '^change-due 7$'
RC=0; sh "$CHECKS/change.sh" check 7 > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail 'the check failed'; ok '^asked 7$'
rd step; no '^change-due'; QN=$(sed -n 's/^- \(Q[0-9]*\) .* gates nothing · change #7 .*mia: the digest at eight.*/\1/p' .vid/RUN-STATE.md); [ -n "$QN" ] || { cat .vid/RUN-STATE.md >&2; fail 'the change is not the owner'"'"'s question'; }
ok "^say to the owner now, as text: $QN: change #7 "; rd step; no '^say to the owner'; no 'change-'; wt; no 'change-'; [ "$(tail -n 1 "$T/out")" = timeout ] || fail 'a change that waits on the owner ended a wait'
# a read that fails: once, nothing stopped, no wait ended
echo 'GitHub did not answer' > "$T/ch/fail"; wt; ok '^changes unread — GitHub did not answer$'; [ "$(tail -n 1 "$T/out")" = timeout ] || fail 'a failed read ended a wait new'
rd step; [ "$RC" = 0 ] || fail 'a failed read of the changes failed the step'; no 'changes unread'; rm "$T/ch/fail"; rd step; : > "$T/ch/crash"; rd step; [ "$RC" = 0 ] || fail 'a read that died failed the step'; ok '^changes unread — the stand-in died$'
# the end of what runs beside a wait ends it, though its tick is two minutes; TK: how long the wait took
wl() { rm -f .vid/decide/queue/unsaid; t0=$(date +%s); VID_WAIT_MAX=${1:-240} VID_WAIT_TICK=${2:-120} rd wait; TK=$(($(date +%s) - t0)); [ "$RC" = 0 ] || fail 'the wait failed'; }
rm "$T/ch/crash"; ch_open 9 cccc3333; rd step; ok '^change-due 9$'; : > "$T/ch/hold"; sh "$CHECKS/change.sh" check 9 > "$T/ck1" 2>&1 & CP=$!
( sleep 8; rm -f "$T/ch/hold" ) & wl; wait "$CP" || fail 'the check failed'; CP=''; [ "$TK" -lt 60 ] && [ "$(tail -n 1 "$T/out")" = new ] || fail "the wait went on past the end of the check ($TK s)"
rd step; ok '^wait their turn (1): Q[0-9]*$'; no '^say to the owner now'; wl 8 1; [ "$TK" -ge 6 ] && [ "$(tail -n 1 "$T/out")" = timeout ] || fail "the same end ended a second wait ($TK s)"
sleep 1; ch_state yes 9 cccc3333; wl; [ "$TK" -lt 60 ] && [ "$(tail -n 1 "$T/out")" = new ] || fail "a wait begun after the end of a check waited ($TK s)"; ch_state in 9 cccc3333
ch_open 10 dddd4444; rd step; ch_state 'review' 10 dddd4444; rd step; ok '^change-review 10 '; K=.vid/tw/changes/10/dddd4444; mkdir -p "$K"; wl 8 1; [ "$TK" -ge 6 ] || fail "a review not written ended a wait ($TK s)"
rd step; ( sleep 8; echo none > "$K/answer" ) & wl; [ "$TK" -lt 60 ] && [ "$(tail -n 1 "$T/out")" = new ] || fail "the wait went on past the end of the review ($TK s)"; wl 8 1; [ "$TK" -ge 6 ] || fail "one review ended two waits ($TK s)"
# a check that is killed, one that fails itself, each while a wait stands: ended, and named by it, once. The lock is what lib.sh makes of one
ch_state back 10 dddd4444; ch_open 11 eeee5555; rd step; ok '^change-due 11$'; : > "$T/ch/hold"
sh -c '. "$1/lib.sh"; lock_take .vid/change-11.lock 1; exec sh "$1/change.sh" check 11' k "$CHECKS" > "$T/ck1" 2>&1 & CP=$!
i=0; while [ ! -f "$T/ch/running" ] && [ "$i" -lt 600 ]; do sleep 0.1; i=$((i + 1)); done; [ -d .vid/change-11.lock ] || fail 'the check holds no lock'; rd step; no '^change-due'
( sleep 8; kill -9 "$CP" ) & wl; wait "$CP" 2>/dev/null || :; CP=''; [ "$TK" -lt 60 ] && [ "$(tail -n 1 "$T/out")" = new ] || fail "the wait went on past a check that was killed ($TK s)"; ok '^change-due 11$'; [ ! -e .vid/change-11.lock ] || fail 'the sign stays'
rd step; ( sleep 8; : > .vid/change-11.failed.lock ) & wl; [ "$TK" -lt 60 ] || fail "the wait went on past a check that failed itself ($TK s)"; ok '^change-due 11$'; [ ! -e .vid/change-11.failed.lock ] || fail 'the sign stays'
ch_state asked 11 eeee5555; rd step; wl 8 1; [ "$TK" -ge 6 ] && [ "$(tail -n 1 "$T/out")" = timeout ] || fail "one crash ended two waits ($TK s)"
# the agent at a review stops and leaves nothing: the wait ends, once; an agent of another session, or one started since, ends none
ag() { echo "agent-$1 session=$2 agent=$3 type=general-purpose transcript=- at=2026-12-20T10:00:00Z" >> .vid/metrics-events; }
ch_open 12 ffff6666; rd step; ch_state 'review' 12 ffff6666; mkdir -p .vid/tw/changes/12/ffff6666; CLAUDE_CODE_SESSION_ID=t; export CLAUDE_CODE_SESSION_ID; ag start t agent-x; ag start u agent-z; rd step; ok '^change-review 12 '
( sleep 4; ag stop u agent-z; ag start t agent-y; ag stop t agent-y ) & wl 12 1; [ "$TK" -ge 10 ] || fail "another's agent, or one begun since, ended the wait ($TK s)"; wait
( sleep 8; ag stop t agent-x ) & wl; [ "$TK" -lt 60 ] && [ "$(tail -n 1 "$T/out")" = new ] || fail "the wait went on past an agent that left nothing ($TK s)"; ok '^change-review 12 '; wl 8 1; [ "$TK" -ge 6 ] || fail "one agent ended two waits ($TK s)"
echo 'round-change: ok'
