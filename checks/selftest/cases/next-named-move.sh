#!/bin/sh
# Purpose: selftest case — CALL-COST §7 (part 7; SP-F67, K10): a team change the call's own read found, named with its kind in that
# call, is taken there on the owner's words; any other is shown for the next call. On the form fixture's toy (fixtures/form.sh) in
# GitHub manual, S03 and S05 posted (S05 holding ROW-017 alone), a call with nothing new first. The team takes ROW-014 and
# ROW-019 off S03's issue; the next call names `team-change "#<S03's>" ROW-014 dropped yes "<words>" -- … ROW-019 dropped yes …`:
# each is said `first shown in this call, taken on your words: team-change #<n> <id>` with its move line, and done; the two yeses
# recorded in the owner's words, each record ending with the same mark (before: both `again … the listing the owner saw did not show it`). Then, in one call, each shown
# again and not done: a kind that differs from the read's (ROW-010 dropped, named added); the same change with no kind; a test the
# read found no change of (ROW-006: `not done … it is no move of the call's lines now`); a test the team added that S05's ticket
# holds (its yes reaches another ticket); S05's last test dropped (its yes withdraws S05's ticket); each of these four kept in the
# owner's queue for the next call. Then a line an earlier move of the same call changed: ROW-007 dropped from S03 and added to S05,
# the drop named first and taken, the addition (which no longer takes it out of S03's ticket) refused, and a `done` of the raised
# ROW-010 named after them done (the kind of a move before it not applied to it). Then, listed by that call, the
# addition reworded by the team: named with its kind at the next call it is still refused, `what it would do, or its warnings,
# changed since the listing`. Env: CHECKS.
# selftest-reads: the files checks/next-move.sh — the script it reads by name
set -eu
unset VID_CALLER VID_MOVE_LOCK 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "next-named-move: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'
HOME=$T/home; export HOME; mkdir -p "$HOME"
fm_post S03 || { cp "$T/post" "$T/out"; fail 'S03 was not posted'; }; N3=$FM_N
fm_post S05 || { cp "$T/post" "$T/out"; fail 'S05 was not posted'; }; N5=$FM_N
CLAUDE_CODE_SESSION_ID=next-named-move-case; export CLAUDE_CODE_SESSION_ID
sh "$CHECKS/github.sh" lock-take > "$T/out" 2>&1 || fail 'the lock could not be taken'
call() { sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; RC=0; sh "$CHECKS/next-move.sh" call "$@" > "$T/out" 2>&1 || RC=$?; }
drop() { fm_team_edit "$1" "s/, $2\$//; s/, $2,/,/; s/^$2, //; /^$2\$/d"; }
call; [ "$RC" = 0 ] || fail "the call with nothing new exited $RC"

# SP-F67: two tests the team took off a ticket, found by this call's read, named with their kind in this call
drop "$N3" ROW-014; drop "$N3" ROW-019
call team-change "#$N3" ROW-014 dropped yes 'Yes, they leave' -- team-change "#$N3" ROW-019 dropped yes 'Yes, they leave'
[ "$RC" = 0 ] || fail "the call naming the two drops exited $RC"
! grep -q '^again \|^not done ' "$T/out" || fail 'a drop the call just found was shown again, not done'
for id in ROW-014 ROW-019; do
  awk -v a="first shown in this call, taken on your words: team-change #$N3 $id" -v m="move${TB}team-change${TB}#$N3 $id${TB}" '$0 == a { f = NR } f && NR == f + 1 && index($0, m) == 1 { ok = 1 } END { exit !ok }' "$T/out" || fail "$id is not said first shown in this call, its move line after it"
  grep -q "^done team-change #$N3 $id: yes" "$T/out" || fail "the drop of $id is not done in the call that found it"
  grep -q "^$N3${TB}dropped${TB}$id${TB}[0-9a-f]*${TB}yes${TB}.*${TB}Yes, they leave${TB}first shown in this call, taken on your words\$" .vid/next/team-answers || fail "the yes to $id is not recorded in the owner's words, marked first shown"; done

# each shown again, not done, and kept for the next call
drop "$N3" ROW-010
fm_team_edit "$N3" 's/^The toy team.s own checklist line\.$/&\
- ROW-017, the team takes it on here/'
drop "$N5" ROW-017
cp .vid/next/team-answers "$T/ta0"
call team-change "#$N3" ROW-010 added yes 'Yes' -- team-change "#$N3" ROW-010 yes 'Yes' -- team-change "#$N3" ROW-006 dropped yes 'Yes' \
  -- team-change "#$N3" ROW-017 added yes 'Yes' -- team-change "#$N5" ROW-017 dropped yes 'Yes'
[ "$RC" = 0 ] || fail "the call of the moves shown again exited $RC"
! grep -q '^first shown\|^done ' "$T/out" || fail 'a move not exactly as the read found it was taken'
cmp -s "$T/ta0" .vid/next/team-answers || fail 'a move shown again recorded an answer'
grep -q "^again team-change #$N3 ROW-010: the read found dropped ROW-010 on #$N3, not added; shown again, not done\$" "$T/out" || fail 'the kind that differs from the read is not shown again with why'
grep -q "^again team-change #$N3 ROW-010: the listing the owner saw did not show it; shown again, not done\$" "$T/out" || fail 'the change named with no kind is not shown again as before'
grep -q "^not done team-change #$N3 ROW-006: it is no move of the call's lines now\$" "$T/out" || fail 'a change the read did not find is not refused'
grep -q "^again team-change #$N3 ROW-017: the listing the owner saw did not show it, and its yes reaches another ticket (#$N5); shown again, not done\$" "$T/out" || fail 'the change reaching another ticket is not shown again with why'
grep -q "^again team-change #$N5 ROW-017: the listing the owner saw did not show it, and its yes withdraws #$N5; shown again, not done\$" "$T/out" || fail 'the drop that withdraws the ticket is not shown again with why'
grep -q "^move${TB}team-change${TB}#$N5 ROW-017${TB}" "$T/out" && grep -q "^warning${TB}team-change${TB}#$N5 ROW-017${TB}withdraw${TB}" "$T/out" || fail "the withdrawing drop's move and warning lines are not shown again"
for s in "#$N3 ROW-010" "#$N3 ROW-017" "#$N5 ROW-017"; do grep -q "^move:team-change:[0-9a-f]*:$s${TB}" .vid/decide/queue/raised || fail "$s is not kept in the owner's queue for the next call"; done

# a line an earlier move of the same call changed: refused
drop "$N3" ROW-007
fm_team_edit "$N5" 's/^The toy team.s own checklist line\.$/&\
- ROW-007, the team takes it on here/'
call team-change "#$N3" ROW-007 dropped yes 'Yes, it leaves S03' -- team-change "#$N5" ROW-007 added yes 'Yes, S05 takes it' -- done "team-change #$N3 ROW-010" 'Done by hand'
[ "$RC" = 0 ] || fail "the call of the changed line exited $RC"
grep -q "^first shown in this call, taken on your words: team-change #$N3 ROW-007\$" "$T/out" && grep -q "^done team-change #$N3 ROW-007: yes" "$T/out" || fail 'the first move, the drop of ROW-007, is not done'
grep -q "^again team-change #$N5 ROW-007: the listing the owner saw did not show it, and it changed since this call's listing showed it: an earlier move of this call changed what it would do, or its warnings; shown again, not done\$" "$T/out" || fail 'the line the earlier move changed is not refused'
! grep -q "^$N5${TB}added${TB}ROW-007${TB}" .vid/next/team-answers || fail 'the changed line was answered'
# a to-do the last call raised, after a move named with a kind: checked as its own move, the kind named before it not applied
grep -q "^done done team-change #$N3 ROW-010: off the to-do list" "$T/out" || fail 'the raised to-do after a move named with a kind is not done'

# listed, then changed by the team: still refused, its kind named or not
fm_team_edit "$N5" 's/^- ROW-007, the team takes it on here$/- ROW-007, the team takes it on here, reworded/'
call team-change "#$N5" ROW-007 added yes 'Yes, S05 takes it'
[ "$RC" = 0 ] || fail "the call of the changed listed move exited $RC"
grep -q "^again team-change #$N5 ROW-007: what it would do, or its warnings, changed since the listing; shown again, not done\$" "$T/out" || fail 'a changed listed move named with its kind is not refused'
! grep -q "^$N5${TB}added${TB}ROW-007${TB}" .vid/next/team-answers || fail 'the changed listed move was answered'
echo 'next-named-move: ok'
