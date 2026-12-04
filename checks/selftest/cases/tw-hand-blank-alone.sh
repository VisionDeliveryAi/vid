#!/bin/sh
# Purpose: selftest case — in one amendment call, a ticket given no words is refused alone (BL-B1 R6.4). On the form fixture's toy
# (fixtures/form.sh), S02 posted as #A and S03 as #B; a recorded plan change moves ROW-007 from S03 into S02, so both are owed an
# amendment. `github.sh tw-hand amend <A> --words " " #<B> --words <w>` in GitHub manual amends #B with its words, leaves #A
# unamended, exits 1 and names #A as not amended for want of the owner's words. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "tw-hand-blank-alone: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; A=$FM_N
fm_post S03 || { cp "$T/post" "$T/out"; fail 'S03 was not posted in manual'; }; B=$FM_N
printf 'stage name=replan state=start session=call records=29 at=%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/metrics-events
am_move ROW-007 S03 S02
am_change "$A" 'S02 takes ROW-007' || { cp "$T/chg" "$T/out"; fail 'the plan change was refused'; }
RC=0; CLAUDE_CODE_SESSION_ID=blank-alone sh "$CHECKS/github.sh" tw-hand amend "$A" --words ' ' "#$B" --words 'Yes, amend B' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] || fail "tw-hand amend $A #$B, #$A given no words, exited $RC, not 1"
grep -q "^amended $B .* words=\"Yes, amend B\"\$" .vid/tw/log || fail "#$B, given its words, was not amended"
! grep -q "^amended $A " .vid/tw/log || fail "#$A, given no words, was amended"
grep -q "#$A not amended: .*owner's words" "$T/out" || fail "the refusal does not name #$A as not amended for want of the owner's words"
exit 0
