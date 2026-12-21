#!/bin/sh
# Purpose: selftest case — the scoped read (CALL-COST §5.3, part 2). On the form fixture's toy (fixtures/form.sh, fixtures/amend.sh)
# in GitHub manual, S02, S04 and S05 posted; S04 leaves the plan and ROW-012 moves out of S02 (an amend of S02's ticket and a
# withdraw of S04's owed). A /vid next call reads whole (its read's check settled), then names `amend "#<S02's>"` and `withdraw
# "#<S04's>"`: each move's reads, tw-hand's before its act and next-move.sh's after it, are scoped — the pull-request lists and the
# tickets the move touches, not the read's list of open issues, no assigned issues, no reviews asked — and the call's read after them
# is the read a whole read gives, line for line (times set aside). S05's issue closed by the team, then reopened by tw-hand inside a
# /vid next call (VID_CALLER=next) and read back scoped as next-move.sh does: the read again the whole read's, S05 open with its issue
# line in place. An issue line the scoped read cannot read again is kept, with an `unread issue` line saying so. A direct
# /vid:vid-tickets call (tw-hand, no caller: S05 closed again and reopened) reads whole. The records saved and restored into an empty
# folder keep .vid/tw/read-form, so the restored folder's read is batched, with no check. Env: CHECKS.
# selftest-reads: its fixture alone — it runs the scripts and reads only what they write and the fake gh logs
set -eu
unset VID_CALLER VID_READ_TICKETS 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "read-scoped: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'
HOME=$T/home; export HOME; mkdir -p "$HOME"
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted'; }; N2=$FM_N
fm_post S04 || { cp "$T/post" "$T/out"; fail 'S04 was not posted'; }; N4=$FM_N
fm_post S05 || { cp "$T/post" "$T/out"; fail 'S05 was not posted'; }; N5=$FM_N
for n in $N2 $N4 $N5; do gh_attr "$n" created "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"; done
grep -v '^step S04 \|^needs ROW-002 ' .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md
am_move ROW-012 S02 S03
for r in ROW-002 ROW-009 ROW-011 ROW-018 HOS-003 DIF-001 RULE-004; do printf '%s\tno-step\t2026-11-19T11:00:00Z\tthe limits wait, the owner says\n' "$r"; done > .vid/tw/to-place
am_change "$N4" 'S04 waits; S03 takes ROW-012' || { cp "$T/chg" "$T/out"; fail 'the plan change was refused'; }
CLAUDE_CODE_SESSION_ID=read-scoped-case; export CLAUDE_CODE_SESSION_ID
sh "$CHECKS/github.sh" lock-take > "$T/out" 2>&1 || fail 'the lock could not be taken'
# mark: the fake's log so far; since <file>: the calls after the mark; whole <file>: a calls file holds a whole read's lists, or the
# list of what changed of a read of what changed (READ-DELTA), which a scoped read never makes
mark() { L0=$(grep -c . "$FAKEGH/log" || true); }; since() { sed -n "$((L0 + 1)),\$p" "$FAKEGH/log" > "$1"; }
whole() { grep -c -e '--assignee @me' -e 'issues?state=all&sort=updated&direction=desc&since=' "$1" || true; }   # READ-DELTA: or the read of what changed
call() { sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; mark; RC=0; sh "$CHECKS/next-move.sh" call "$@" > "$T/out" 2>&1 || RC=$?; since "$T/mlog"; }
# same <what>: the call's read is what a whole read gives now, line for line, the times and gh's words set aside
nt() { sed -E 's/[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z/<t>/g' "$1" | awk -F'\t' -v OFS='\t' '$1 == "unread" { $4 = "-" } { print }'; }
same() { sh "$CHECKS/github.sh" round-read --bodies > "$T/whole" 2> "$T/out" || fail "the whole read failed ($1)"; nt "$T/whole" > "$T/w"; nt .vid/round/read > "$T/r"
  cmp -s "$T/w" "$T/r" || { diff "$T/w" "$T/r" > "$T/out" || :; fail "the call's read is not the whole read's ($1)"; }; }
call; [ "$RC" = 0 ] || fail "the call with no move exited $RC"
[ "$(awk '{ print $2 }' .vid/tw/read-form)" = same ] || fail "the first call's read did not settle its check: $(cat .vid/tw/read-form)"
call amend "#$N2" "Yes, amend #$N2" -- withdraw "#$N4" "Yes, withdraw #$N4"; [ "$RC" = 0 ] || fail "the call exited $RC"
grep -q "^done amend #$N2" "$T/out" && grep -q "^done withdraw #$N4" "$T/out" || fail 'the amend and the withdraw are not done'
[ "$(whole "$T/mlog")" = 0 ] && ! grep -q 'review-requested:@me' "$T/mlog" || { grep -e '--assignee @me' -e 'review-requested' "$T/mlog" > "$T/out"; fail 'a move read whole'; }
! grep -q -e '--state open --limit 1000 --search' "$T/mlog" || { grep -e '--state open --limit 1000 --search' "$T/mlog" > "$T/out"; fail 'a move read the open issues again'; }
[ "$(grep -c -e '--state merged ' "$T/mlog")" -ge 4 ] || fail "the moves' reads are fewer than four (tw-hand's and the read back, each move)"
! grep -q '/sub_issues' "$T/mlog" && [ "$(grep -c '^gh api graphql ' "$T/mlog")" -ge 4 ] || fail 'a move read the tickets one by one, its form settled same'
same 'after the amend and the withdraw'
! grep -q "^ticket${TB}$N4${TB}" .vid/round/read || fail "the withdrawn #$N4 is still in the call's read"
# S05 closed by the team, then reopened inside a /vid next call and read back as next-move.sh reads it
echo CLOSED > "$FAKEGH/issues/$N5/state"; sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'
grep -q "^ticket${TB}$N5${TB}CLOSED${TB}" .vid/round/read || fail "the call's read does not hold #$N5 closed"
mark; RC=0; VID_CALLER=next sh "$CHECKS/github.sh" tw-hand reopen "$N5" --words "Yes, reopen #$N5" > "$T/out" 2>&1 || RC=$?; since "$T/hlog"
[ "$RC" = 0 ] && grep -q "^reopened $N5 " .vid/tw/log || fail "#$N5 was not reopened ($RC)"
[ "$(whole "$T/hlog")" = 0 ] || fail "tw-hand's read inside a /vid next call was whole"
mark; VID_READ_TICKETS=$N5 sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'the read back failed'; since "$T/blog"
[ "$(whole "$T/blog")" = 0 ] || fail 'the read back after the reopen was whole'
grep -q "^ticket${TB}$N5${TB}OPEN${TB}" .vid/round/read && grep -q "^issue${TB}$N5${TB}" .vid/round/read || fail "the read back does not hold #$N5 open, with its issue line"
same 'after the reopen'
# an open ticket whose issue line the scoped read cannot read again: its kept line, and an `unread issue` line saying so
echo 'HTTP 502: the read the case makes fail' > "$FAKEGH/issues/$N2/view-fail"
VID_READ_TICKETS=$N2 sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'the scoped read with a failing issue failed'
grep -q "^unread${TB}issue${TB}$N2${TB}.*HTTP 502" .vid/round/read && grep -q "^issue${TB}$N2${TB}" .vid/round/read || fail "the scoped read lost #$N2's failed issue line, or its kept one"
rm -f "$FAKEGH/issues/$N2/view-fail"; grep -q "^main${TB}" .vid/round/read || fail 'the call'"'"'s read holds no main line (the next test proves nothing)'
# a scoped read of another ticket after it: the failure kept, and the round read's lines after it; then #N2's read again, the failure gone
VID_READ_TICKETS=$N5 sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'the scoped read after the failed one failed'
grep -q "^main${TB}" .vid/round/read && grep -q "^unread${TB}issue${TB}$N2${TB}" .vid/round/read || fail 'a scoped read after the failed one lost the round read'"'"'s lines, or the failure'
VID_READ_TICKETS=$N2 sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail "#$N2's read again failed"
grep -q "^main${TB}" .vid/round/read && ! grep -q "^unread${TB}issue${TB}$N2${TB}" .vid/round/read || fail "#$N2's issue line read again still says it failed"
# a direct call: tw-hand reads whole (S05 closed by the team again, reopened by a direct call)
echo CLOSED > "$FAKEGH/issues/$N5/state"; sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'
mark; RC=0; sh "$CHECKS/github.sh" tw-hand reopen "$N5" --words "Yes, reopen #$N5" > "$T/out" 2>&1 || RC=$?; since "$T/dlog"
[ "$RC" = 0 ] || fail "the direct reopen exited $RC"
[ "$(whole "$T/dlog")" = 1 ] || fail "a direct call's read is not whole ($(whole "$T/dlog") assigned lists)"
# the records restored into an empty folder: the read's form kept, its read batched with no check
F0=$(cat .vid/tw/read-form); sh "$CHECKS/github.sh" state-save > "$T/out" 2>&1 || fail 'the records could not be saved'
mkdir "$T/new"; cd "$T/new"; sh "$CHECKS/github.sh" state-restore owner/vid-state > "$T/out" 2>&1 || fail 'the restore failed'
[ "$(cat .vid/tw/read-form 2>/dev/null)" = "$F0" ] || fail "the restored folder does not keep .vid/tw/read-form"
mark; sh "$CHECKS/github.sh" round-read --bodies > "$T/rr" 2> "$T/out" || fail 'the read in the restored folder failed'; since "$T/nlog"
grep -q '^gh api graphql ' "$T/nlog" && ! grep -qE '^gh issue view |/sub_issues' "$T/nlog" || fail 'the restored folder checked its read again, or read today'"'"'s way'
echo 'read-scoped: ok'
