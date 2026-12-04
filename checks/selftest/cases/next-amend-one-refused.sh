#!/bin/sh
# Purpose: selftest case — two amend moves in one /vid next call, one ticket refused at the ticket path, each said as it was, the
# refused one with its own reason (BL-B1 R6.1, R6.3: next-move.sh mv_amends). On the form fixture's toy (fixtures/form.sh) in GitHub
# manual, S02 posted as #A and S03 as #B; a recorded plan change moves ROW-007 from S03 into S02, so the listing shows `amend #A`
# and `amend #B`. #B's comments then fail on the fake. `/vid next amend "#A" "<words>" -- amend "#B" "<words>"` amends both in one
# tw-hand amend call: it says `done amend #A` (the log holds #A's amendment) and `refused amend #B at the ticket path: ` with the
# reason the ticket path gave for #B (tw-hand prints it indented, under its refusal), never the refusal's last line. Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "next-amend-one-refused: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'
HOME=$T/home; export HOME; mkdir -p "$HOME"
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; A=$FM_N
fm_post S03 || { cp "$T/post" "$T/out"; fail 'S03 was not posted in manual'; }; B=$FM_N
am_move ROW-007 S03 S02
am_change "$A" 'S02 takes ROW-007' || { cp "$T/chg" "$T/out"; fail 'the plan change was refused'; }
CLAUDE_CODE_SESSION_ID=amend-one-refused; export CLAUDE_CODE_SESSION_ID
sh "$CHECKS/github.sh" lock-take > "$T/out" 2>&1 || fail 'the lock could not be taken'
call() { sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; RC=0; sh "$CHECKS/next-move.sh" call "$@" > "$T/out" 2>&1 || RC=$?; }
call; [ "$RC" = 0 ] || fail "the call with no move exited $RC"
for m in "amend${TB}#$A" "amend${TB}#$B"; do grep -q "^move${TB}$m${TB}" .vid/next/lines || { grep '^move\|^unread' .vid/next/lines > "$T/out"; fail "the listing holds no move $m"; }; done
# #B's comments fail on the fake, as a ticket path that cannot post
mv "$T/bin/gh" "$T/bin/gh.real"
printf '#!/bin/sh\nif [ "$1 $2" = "issue comment" ] && [ "$3" = "%s" ]; then echo "the comment could not be written" >&2; exit 1; fi\nexec "%s/bin/gh.real" "$@"\n' "$B" "$T" > "$T/bin/gh"; chmod +x "$T/bin/gh"
call amend "#$A" "Yes, amend #$A" -- amend "#$B" "Yes, amend #$B"
grep -q "^amended $A " .vid/tw/log && ! grep -q "^amended $B " .vid/tw/log || fail "the log does not hold #$A's amendment alone"
grep -q "^done amend #$A: " "$T/out" || fail "the call does not say #$A's amendment is done"
! grep -q "^refused amend #$A " "$T/out" || fail "the call says #$A's amendment was refused, though the log holds it"
grep -q "^refused amend #$B at the ticket path: .*could not be posted" "$T/out" || fail "the call does not give #$B's own reason, in the ticket path's words"
exit 0
