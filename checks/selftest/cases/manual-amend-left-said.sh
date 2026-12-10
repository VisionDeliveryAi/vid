#!/bin/sh
# Purpose: selftest case — what an amendment leaves in a ticket's body is said, on the issue and to the owner (FP-P1 F-39; its case
# manual-amend-left-said). On the form fixture's toy (fixtures/form.sh): S03, a step with no difference test, is posted in the
# form, so its {tests:difference} line is empty and left out of the body. DIF-001 moves from S04 into S03 (both of stage 1) by a
# recorded plan change and S03 is amended: the notice names {tests:difference} alone, on a line of its own under
# `Not in the body, which had none of these tests at its first post:`, and nothing as left as the team changed it; the output says
# `left #<n> {tests:difference}`; no body line is DIF-001 alone, and the form record keeps {tests:difference} empty. S02, posted
# and taken over from its comments (fixtures/amend.sh's am_take_over), its body the team's own text, gains ROW-002 and is amended: the notice says its body is left
# as it stands and that its tests are those of its part comments; the output says `left #<n> body`; the body stands byte for byte.
# Convicts: a taken-over ticket's amendment that adds a test saying nothing of its body, or printing no `left #<n> body`; an
# empty-at-first-post placeholder filled now not named in the notice or in a `left` line; {parent}, empty at the first post and
# filled at the amendment, named under words about tests; a second amendment of S03 that adds and takes out no test naming
# anything as not in the body, or printing a `left` line. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "manual-amend-left-said: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
fm_toy "$T/toy" || fail 'the toy could not be made'
# S03: no difference test at its first post
fm_post S03 || { cp "$T/post" "$T/out"; fail 'S03 was not posted in manual'; }; N5=$FM_N; D5=$FAKEGH/issues/$N5
[ -z "$(awk -F'\t' '$1 == "{tests:difference}" { print $2 }' ".vid/tw/form/issue-$N5")" ] || fail "S03's {tests:difference} was not empty at its first post"
printf 'issue-parent: %s\n' "$FM_P" >> .vid/tw/settings   # {parent}, empty at the first post, is filled from now on: no test placeholder
am_move DIF-001 S04 S03; am_change "$N5" 'S03 takes DIF-001, the owner says' || { cp "$T/chg" "$T/out"; fail 'the plan change was refused'; }
am_amend "$N5" "Yes, amend #$N5" || { cp "$T/post" "$T/out"; fail "#$N5 was not amended in manual"; }
cp "$T/post" "$T/o5"; am_comment "$N5" 'vid: amended' > "$T/am"; cp "$T/am" "$T/out"
grep -q '^- added: DIF-001 ' "$T/am" || fail 'the notice does not name DIF-001 as added'
awk '/^Not in the body, which had none of these tests at its first post:$/ { f = 1; next } f && /^$/ { exit } f' "$T/am" > "$T/ne"
[ "$(cat "$T/ne")" = '- {tests:difference}' ] || fail "the notice does not name {tests:difference} alone as not in the body: $(cat "$T/ne")"
! grep -q 'Left as the team changed it' "$T/am" || fail 'the notice names a line the team changed, though none was'
grep -qx "left #$N5 {tests:difference}" "$T/o5" || { cp "$T/o5" "$T/out"; fail "the amend's output does not say left #$N5 {tests:difference}"; }
! grep -qx 'DIF-001' "$D5/body" || fail 'a line of the body is DIF-001 alone: an empty-at-first-post line was put in'
[ -z "$(awk -F'\t' '$1 == "{tests:difference}" { print $2 }' ".vid/tw/form/issue-$N5")" ] || fail 'the form record does not keep the empty filling'
# S03 amended again, adding and taking out no test (ROW-007 reworded and applied, so restated): its notice and output name nothing as
# not in the body
A0=$(sed -n 1p .vid/tw/applied); sed 's/opens the unsubscribe page with no sign-in/opens the unsubscribe page at once, with no sign-in/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
g commit -qam 'ROW-007 reworded'; A1=$(git rev-parse HEAD)
printf '%s\t2000-01-01T00:00:00Z\tseed\n%s\t2099-01-01T00:00:00Z\tapply\n' "$A0" "$A1" > .vid/tw/applied.log; echo "$A1" > .vid/tw/applied   # as an apply leaves them
tw_ratify 'Yes, the reworded row' || fail 'the plan was not ratified again'
am_amend "$N5" "Yes, amend #$N5 again" || { cp "$T/post" "$T/out"; fail "#$N5 was not amended again in manual"; }
cp "$T/post" "$T/o5b"; am_comment "$N5" 'vid: amended' > "$T/am"; cp "$T/am" "$T/out"
! grep -q '^Not in the body' "$T/am" || fail 'an amendment that adds and takes out no test names what is not in the body'
! grep -q "^left #$N5 " "$T/o5b" || { cp "$T/o5b" "$T/out"; fail "an amendment that adds and takes out no test prints a left #$N5 line"; }
grep -v '^issue-parent: ' .vid/tw/settings > "$T/st"; cat "$T/st" > .vid/tw/settings
# S02, taken over from its comments, gains ROW-002
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N2=$FM_N; D2=$FAKEGH/issues/$N2
am_take_over "$N2"; printf 'The toy team rewrote this ticket in its own words: new jobs, each listed once.\n' > "$D2/body"; cp "$D2/body" "$T/b0"
am_move ROW-002 S04 S02; am_change "$N2" 'S02 takes ROW-002, the owner says' || { cp "$T/chg" "$T/out"; fail 'the plan change for S02 was refused'; }
am_amend "$N2" "Yes, amend #$N2" || { cp "$T/post" "$T/out"; fail "#$N2 was not amended in manual"; }
cp "$T/post" "$T/o2"; am_comment "$N2" 'vid: amended' > "$T/am2"; cp "$T/am2" "$T/out"
grep -qxF "This issue's body is left as it stands: ViD keeps no record of what it wrote there, so its test lists can be older than this amendment. The ticket's tests are those of its part comments." "$T/am2" || fail "the taken-over ticket's notice does not say its body is left as it stands"
grep -qx "left #$N2 body" "$T/o2" || { cp "$T/o2" "$T/out"; fail "the amend's output does not say left #$N2 body"; }
cmp -s "$T/b0" "$D2/body" || { diff "$T/b0" "$D2/body" > "$T/out" || :; fail 'the body of the taken-over ticket changed'; }
exit 0
