#!/bin/sh
# Purpose: selftest case — each ask decided reads GitHub in one github.sh process (call-cost part 8, CALL-COST §8.2 "Each ask
# decided"), checks/round.sh and checks/decide.sh on the toy and the fake gh, counted by call-cost.sh's shims. A pull request's ask at
# its head, with its head report and grade: the round decides and posts it as before (`decided <p> …`, one decision comment), and the
# ask's reads (its description, the blocked labels) are one github.sh ask-reads process, so one sign-in: no pr-body or decide-blocked
# process, the description and each label list read once though the ask is decided more than once (its stand-in pass and the post).
# Env: CHECKS.
# selftest-reads: its fixture alone — it runs the scripts and reads only what they write, the fake gh's log and the shims' counts
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/results-reports.sh"; . "$CHECKS/selftest/fixtures/call-cost.sh"
fail() { echo "round-ask-reads: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; R=owner/code; mkdir -p "$T/r"
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $* failed ($RC)"; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_ready || fail 'the steps were not made ready for the round'
rd next; grep -q '^published 1$' "$T/out" || fail 'the skeleton ticket was not published'
W=$T/w; git clone -q "$T/code.git" "$W" 2>/dev/null
br() { git -C "$W" checkout -q -B "$1" origin/main 2>/dev/null; git -C "$W" -c user.name=a -c user.email=a@b commit -q --allow-empty -m "$1"; git -C "$W" push -q -f origin "$1"; git -C "$W" rev-parse HEAD; }
send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; git -C "$T/x" -c user.name=a -c user.email=a@b commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
H=$(br ta); P=$(gh pr create -R $R --head ta --base main --title t --body "$(printf 'ticket: #1\n\nDecisions: none')" | sed 's/.*\///'); h=$(printf %s "$H" | cut -c1-12)
rr_put "pr-$P-$h-1" faults/ROW-003/cases-alpha.xml "$(rr_cases ROW-003=fail:gone)"
rr_put "pr-$P-$h-1" results.txt "$(printf 'by: TM\ncommit: %s\nengines: alpha\nenvironments: 2' "$H")"; rr_put "pr-$P-$h-1" cases-alpha.xml "$(rr_cases ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass)"; send "pr-$P-$h-1"
rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\nROW-003 kept — a\nROW-004-T1 kept — b' "$H")"; send "grade-pr-$P-$h-1"
printf 'vid: decide %s\nby: MR\n' "$H" > "$T/c"; gh pr comment "$P" -R $R --body-file "$T/c" > /dev/null
c0=$(ls "$T/gh/prs/$P/comments" | grep -c .); g0=$(grep -c . "$FAKEGH/log")
cc_shims "$T/shims"; cc_run step sh "$CHECKS/round.sh" step > /dev/null; cat "$T/cc.out" "$T/cc.err" > "$T/out"; [ "$CC_RC" = 0 ] || fail "round.sh step exited $CC_RC"
sed -n "$((g0 + 1)),\$p" "$FAKEGH/log" > "$T/g"
grep -q "^decided $P " "$T/cc.out" || fail 'the ask was not decided'
[ "$(ls "$T/gh/prs/$P/comments" | grep -c .)" = $((c0 + 1)) ] || fail 'the decision was not posted once'
x() { grep -c "^x	github.sh	$1	" "$T/cc.log" || true; }
[ "$(x ask-reads)" = 1 ] || fail "the ask's reads took $(x ask-reads) ask-reads processes, not 1"
[ "$(x pr-body)" = 0 ] && [ "$(x decide-blocked)" = 0 ] || fail "the ask's reads took $(x pr-body) pr-body and $(x decide-blocked) decide-blocked processes besides"
b=$(grep -c "^gh pr view $P -R $R --json body " "$T/g" || true); [ "$b" = 1 ] || fail "the description was read $b times, not once"
l=$(grep -c "^gh pr view $P -R $R --json labels " "$T/g" || true); [ "$l" = 1 ] || fail "the pull request's labels were read $l times, not once"
echo "the ask: $(x ask-reads) ask-reads process (one sign-in), $(x pr-body) pr-body, $(x decide-blocked) decide-blocked; the description read $b time, the labels $l"
exit 0
