#!/bin/sh
# Purpose: selftest case — CALL-COST K17, K19 (part 7): a team move reaching three tickets goes out in one ticket-writer pass, one
# scoped read and one save. On the form fixture's toy (fixtures/form.sh) in GitHub manual, S03 and S05 posted, S05 holding ROW-017
# alone, and a second open ticket of S05 on record (a follow-up, its log line and writing as S05's). The team adds ROW-017 to S03's
# issue; a call lists it; the next call names `team-change "#<S03's>" ROW-017 yes "<words>"`. The yes takes ROW-017 out of S05,
# which is left with no test: both of S05's tickets are withdrawn and S03's amended, each with the owner's words, withdrawals and
# the amendment in one `github.sh tw-hand` pass. In the move, read from the fake GitHub's logs: one sync of the open tickets, two
# reads of the pull requests (the pass's scoped read of the three tickets, and the move's read back of them; before: one pass
# and one read a ticket, four reads), one push of the records (before: four, one a ticket and the move's) and one of the lock
# (the move's renewal; before: one a ticket). Env: CHECKS.
# selftest-reads: the files checks/team-change.sh — the script it reads by name
set -eu
unset VID_CALLER VID_MOVE_LOCK 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "team-change-one-pass: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
fm_toy "$T/toy" || fail 'the toy could not be made'
HOME=$T/home; export HOME; mkdir -p "$HOME"
fm_post S03 || { cp "$T/post" "$T/out"; fail 'S03 was not posted'; }; N3=$FM_N
fm_post S05 || { cp "$T/post" "$T/out"; fail 'S05 was not posted'; }; N5=$FM_N
# a second open ticket of S05 on record, as a follow-up of the step would be
gh issue view "$N5" -R owner/code --json body --jq .body > "$T/b5"; K=$(gh_issue 'S05, a follow-up' "$T/b5")
awk -v n="$N5" -v k="$K" '$1 == "published" && $2 == n { $2 = k; print }' .vid/tw/log > "$T/pl"; cat "$T/pl" >> .vid/tw/log
cp ".vid/tw/out/issue-$N5.md" ".vid/tw/out/issue-$K.md"; for d in form body; do [ ! -f ".vid/tw/$d/issue-$N5" ] || cp ".vid/tw/$d/issue-$N5" ".vid/tw/$d/issue-$K"; done
CLAUDE_CODE_SESSION_ID=team-change-one-pass-case; export CLAUDE_CODE_SESSION_ID
sh "$CHECKS/github.sh" lock-take > "$T/out" 2>&1 || fail 'the lock could not be taken'
call() { sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; L0=$(grep -c '' "$FAKEGH/log"); W0=$(grep -c '' "$FAKEGH/writes" || :); RC=0
  sh "$CHECKS/next-move.sh" call "$@" > "$T/out" 2>&1 || RC=$?; sed -n "$(( L0 + 1 )),\$p" "$FAKEGH/log" > "$T/mlog"; sed -n "$(( W0 + 1 )),\$p" "$FAKEGH/writes" > "$T/mw"; }
fm_team_edit "$N3" 's/^The toy team.s own checklist line\.$/&\
- ROW-017, the team takes it on here/'
call; [ "$RC" = 0 ] || fail "the listing call exited $RC"
grep -q "^move	team-change	#$N3 ROW-017	" .vid/next/lines || fail 'the team change is not listed'
call team-change "#$N3" ROW-017 yes 'Yes, S03 takes ROW-017'
[ "$RC" = 0 ] || fail "the call naming the move exited $RC"
grep -q "^done team-change #$N3 ROW-017: yes" "$T/out" || fail 'the team change is not done'
for n in "$N5" "$K"; do grep -q "^withdrawn $n .*words=\"Yes, S03 takes ROW-017\"" .vid/tw/log || fail "#$n is not withdrawn in the owner's words"; done
grep -q "^amended $N3 .*added=ROW-017.*words=\"Yes, S03 takes ROW-017\"" .vid/tw/log || fail "#$N3 is not amended in the owner's words"
grep -q "	yes	.*	Yes, S03 takes ROW-017\$" .vid/next/team-answers || fail "the yes is not recorded in the owner's words, with no first-shown mark (a move the last call listed)"
c() { grep -c "$1" "$2" || :; }
[ "$(c 'issue list -R owner/code --label ticket --state open' "$T/mlog")" = 1 ] || { cp "$T/mlog" "$T/out"; fail "the three tickets were not written in one pass (one sync): $(c 'issue list -R owner/code --label ticket --state open' "$T/mlog") syncs"; }
[ "$(c 'pr list -R owner/code --state merged' "$T/mlog")" = 2 ] || { cp "$T/mlog" "$T/out"; fail "the move did not read GitHub twice (the pass's scoped read and the read back): $(c 'pr list -R owner/code --state merged' "$T/mlog") reads"; }
[ "$(c '^owner/vid-state push refs/heads/vid-state/records' "$T/mw")" = 1 ] || { cp "$T/mw" "$T/out"; fail "the move did not save the records once: $(c '^owner/vid-state push refs/heads/vid-state/records' "$T/mw") saves"; }
[ "$(c '^owner/vid-state push refs/heads/vid-state/lock' "$T/mw")" = 1 ] || { cp "$T/mw" "$T/out"; fail "the move did not renew the lock once: $(c '^owner/vid-state push refs/heads/vid-state/lock' "$T/mw") renewals"; }
echo 'team-change-one-pass: ok'
