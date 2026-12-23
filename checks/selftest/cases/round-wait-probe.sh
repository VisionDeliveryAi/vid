#!/bin/sh
# Purpose: selftest case — the wait's change probe (CALL-COST §5.4, part 8), checks/round.sh wait and checks/github.sh probe on the ticket
# writer's toy and the fake gh, every issue and pull request at a fixed update time, as GitHub's stays while nothing changes: after a
# step, an idle wait (one tick, then the renewal) makes at most 3 GitHub calls by the call-cost counters, with no `gh auth status` and no
# round read (none of its lists or queries); a new comment, a pushed main and a new report branch (a stopped one, which the signature
# holds) each end a wait `new`, as before; a
# post of ViD's own (an `RM:` comment) is a change the probe sees, read once, and ends no wait; the ticks after it read nothing again.
# Env: CHECKS.
# selftest-reads: its fixture alone — the toy's records and the fake gh's log
set -eu
unset CLAUDE_CODE_SESSION_ID VID_WAIT_TICK VID_WAIT_MAX 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/call-cost.sh"
fail() { echo "round-wait-probe: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; R=owner/code; cc_shims "$T/shims"
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_hand 'candidate 1'; tw_ready || fail 'the steps were not made ready'
rd next; [ "$RC" = 0 ] || fail 'next failed'; N=$(sed -n 's/^published \([0-9]*\)$/\1/p' "$T/out" | head -n 1); [ -n "$N" ] || fail 'no ticket went out'
# fixed update times (the fake bumps none on a write, so each change below sets its item's, as GitHub does); the step keeps the baseline;
# the run has said the questions a step gave it, so no wait names one first (say-lines, PT-14)
fix() { for d in "$FAKEGH"/issues/* "$FAKEGH"/prs/*; do [ -d "$d" ] && [ ! -f "$d/updated" ] && echo 2026-12-01T10:00:00Z > "$d/updated"; done; rm -f .vid/decide/queue/unsaid; }
bump() { d=$FAKEGH/issues/$1; [ -d "$d" ] || d=$FAKEGH/prs/$1; echo "$2" > "$d/updated"; }
fix; rd step; [ "$RC" = 0 ] || fail 'the step failed'; fix; rd step; [ "$RC" = 0 ] || fail 'the second step failed'
[ -s .vid/round/probe ] || fail 'the step kept no baseline for the wait (.vid/round/probe)'
# an idle wait: one tick and the renewal, at most 3 GitHub calls, no sign-in check, no round read
l0=$(wc -l < "$FAKEGH/log"); VID_WAIT_TICK=1 VID_WAIT_MAX=0 cc_run idle sh "$CHECKS/round.sh" wait > "$T/cc"; cp "$T/cc.out" "$T/out"
grep -qx timeout "$T/out" || fail "the idle wait did not time out: $(cat "$T/out")"; G=$(cc_get G "$(cat "$T/cc")"); H=$(cc_get H "$(cat "$T/cc")")
[ "$G" -le 3 ] || fail "an idle tick made $G GitHub calls, over 3: $(cat "$T/cc"); $(sed -n "$((l0 + 1)),\$p" "$FAKEGH/log" | paste -sd ';' -)"
[ "$H" = 0 ] || fail "an idle tick read GitHub whole ($H round reads)"
sed -n "$((l0 + 1)),\$p" "$FAKEGH/log" > "$T/il"; ! grep -q '^gh auth status' "$T/il" || fail 'an idle tick checked the sign-in'
! grep -qE '^gh (issue list|pr list|api graphql)' "$T/il" || fail "an idle tick read a list: $(grep -E '^gh (issue list|pr list|api graphql)' "$T/il" | head -n 1)"
# changes on GitHub end a wait new: a comment (a question), a pushed main, a new report branch (a stopped report)
printf 'Question: which port does the service listen on?\n' > "$T/c"; gh issue comment "$N" -R $R --body-file "$T/c" > /dev/null; bump "$N" 2026-12-01T10:05:00Z
VID_WAIT_TICK=1 VID_WAIT_MAX=3 rd wait; grep -qx new "$T/out" || fail "a new comment did not end the wait: $(cat "$T/out")"
rd step; [ "$RC" = 0 ] || fail 'the step after the comment failed'; fix
VID_WAIT_TICK=1 VID_WAIT_MAX=0 rd wait; grep -qx timeout "$T/out" || fail "a wait after the comment's step did not time out: $(cat "$T/out")"
( cd "$T/dev" && g commit -q --allow-empty -m 'a merge' && git push -q origin main ) || fail 'main was not pushed'
VID_WAIT_TICK=1 VID_WAIT_MAX=3 rd wait; grep -qx new "$T/out" || fail "a pushed main did not end the wait: $(cat "$T/out")"
rd step; [ "$RC" = 0 ] || fail 'the step after main failed'; fix
( cd "$T/dev" && git checkout -q -b vid-results/stopped-r1 && mkdir -p stopped-r1 && echo 'stopped: the self-test stopped it' > stopped-r1/results.txt && git add stopped-r1 && g commit -q -m report && git push -q origin vid-results/stopped-r1 && git checkout -q main ) || fail 'the report was not pushed'
VID_WAIT_TICK=1 VID_WAIT_MAX=3 rd wait; grep -qx new "$T/out" || fail "a new report branch did not end the wait: $(cat "$T/out")"
rd step; [ "$RC" = 0 ] || fail 'the step after the report failed'; fix
# ViD's own post: the probe sees it, the tick reads once, and the wait times out; its later ticks read nothing
printf 'RM: the round noted it\n' > "$T/c"; gh issue comment "$N" -R $R --body-file "$T/c" > /dev/null; bump "$N" 2026-12-01T10:09:00Z
VID_WAIT_TICK=1 VID_WAIT_MAX=3 cc_run own sh "$CHECKS/round.sh" wait > "$T/cc"; cp "$T/cc.out" "$T/out"
grep -qx timeout "$T/out" || fail "ViD's own post ended the wait: $(cat "$T/out")"
[ "$(cc_get H "$(cat "$T/cc")")" = 1 ] || fail "the wait after ViD's own post did not read once: $(cat "$T/cc")"
exit 0
