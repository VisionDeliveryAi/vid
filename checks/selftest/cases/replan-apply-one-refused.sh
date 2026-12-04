#!/bin/sh
# Purpose: selftest case — an apply whose one amendment call amends one ticket and is refused on another says each as it was
# (BL-B1 R6.1, R6.3). On the form fixture's toy (fixtures/form.sh), S02 posted as #N and S03 as #N3; ROW-013 (#N's) and ROW-007
# (#N3's) reworded and committed; the apply's own proposal made (`replan.sh own`), then #N3's comments made to fail on the fake.
# `replan.sh apply` amends both in one tw-hand call: it exits 3, says `done amend #<N>` (the log holds #N's amendment), and says
# `owed amend #<N3>: ` with the reason the ticket path gave for #N3, never `owed amend #<N>`. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
TB=$(printf '\t')
fail() { echo "replan-apply-one-refused: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
fm_toy "$T/toy" || fail 'the toy could not be made'
printf 'none\n' > "$T/none"   # the fresh agent's review of the rows ViD adds, as the apply's skill step makes it
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N=$FM_N
fm_post S03 || { cp "$T/post" "$T/out"; fail 'S03 was not posted in manual'; }; N3=$FM_N
sed -e 's/Reading the same feed twice leaves/Reading one feed twice leaves/' -e 's/opens the unsubscribe page with no sign-in/opens the unsubscribe page at once, with no sign-in/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
g commit -qam 'ROW-013 and ROW-007 reworded'
am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail 'next.sh read or changes failed'; }
sh "$CHECKS/replan.sh" own > "$T/out" 2>&1 || fail "the apply's own proposal could not be made"
grep -q "^$N${TB}" .vid/next/proposal/amend && grep -q "^$N3${TB}" .vid/next/proposal/amend || { cp .vid/next/proposal/amend "$T/out"; fail "the own proposal does not amend both #$N and #$N3"; }
mv "$T/bin/gh" "$T/bin/gh.real"
printf '#!/bin/sh\nif [ "$1 $2" = "issue comment" ] && [ "$3" = "%s" ]; then echo "the comment could not be written" >&2; exit 1; fi\nexec "%s/bin/gh.real" "$@"\n' "$N3" "$T" > "$T/bin/gh"; chmod +x "$T/bin/gh"
RC=0; sh "$CHECKS/replan.sh" apply --review "$T/none" --words 'Yes, apply the two reworded rows' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 3 ] || fail "the apply with one refused amendment exited $RC, not 3"
grep -q "^amended $N " .vid/tw/log && ! grep -q "^amended $N3 " .vid/tw/log || fail "the log does not hold #$N's amendment alone"
grep -qx "done amend #$N" "$T/out" || fail "the apply does not say #$N's amendment is done"
! grep -q "^owed amend #$N:" "$T/out" || fail "the apply says #$N's amendment is owed, though the log holds it"
grep -q "^owed amend #$N3: .*could not be posted" "$T/out" || fail "the apply does not say why #$N3's amendment is owed, in the ticket path's words"
exit 0
