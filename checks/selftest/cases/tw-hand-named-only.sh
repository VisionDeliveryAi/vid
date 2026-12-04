#!/bin/sh
# Purpose: selftest case — one amendment computes only the tickets it names (BL-B1 R6, F-54). On the form fixture's toy
# (fixtures/form.sh), S02 posted as #A, S03 as #B and S04 as #C. A recorded plan change moves ROW-007 from S03 into S02 (#A gains it,
# #B loses it) and ROW-002 from S04 into S03 (#B gains it, #C, named by no call, loses it and is owed an amendment of its own).
# `writer.sh handovers` names #B's and #C's lost rows; `writer.sh handovers <A>` names #B's alone (it holds the row #A gains),
# never #C's; `writer.sh handovers <A> <B>` equals the full one (#C holds the row #B gains). `github.sh tw-hand amend <A> --words <w1> #<B> --words <w2>` makes
# its preparation once (one sync line in the log), says first what it should take, amends #A and #B in that order, each with its
# own words on its log line, keeps one `amend` line each in .vid/tw/took, exits 0 and leaves #C alone. BL-B1 line check (R6.2): the
# handovers are those of the named tickets alone. #C, still owed its own amendment, then gets an open pull request naming it, and a
# second recorded change moves a row of #B's into S02. `github.sh tw-hand amend <A>` alone logs no `handover <C>` line (#C holds no
# row #A gains), though the full computation, `github.sh tw-handovers` with no ticket named, then logs one. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "tw-hand-named-only: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; A=$FM_N
fm_post S03 || { cp "$T/post" "$T/out"; fail 'S03 was not posted in manual'; }; B=$FM_N
fm_post S04 || { cp "$T/post" "$T/out"; fail 'S04 was not posted in manual'; }; C=$FM_N
printf 'stage name=replan state=start session=call records=29 at=%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/metrics-events
am_move ROW-007 S03 S02; am_move ROW-002 S04 S03
am_change "$A" 'S02 takes ROW-007; S03 takes ROW-002' || { cp "$T/chg" "$T/out"; fail 'the plan change was refused'; }
sh "$CHECKS/writer.sh" handovers > "$T/full" 2> "$T/out" || fail 'writer.sh handovers failed'
grep -qx "$B${TB}a${TB}ROW-007" "$T/full" && grep -qx "$C${TB}a${TB}ROW-002" "$T/full" || { cp "$T/full" "$T/out"; fail "the full handovers do not name #$B's and #$C's lost rows"; }
sh "$CHECKS/writer.sh" handovers "$A" > "$T/one" 2> "$T/out" || fail "writer.sh handovers $A failed"
[ "$(cat "$T/one")" = "$B${TB}a${TB}ROW-007" ] || { cp "$T/one" "$T/out"; fail "the handovers of #$A alone are not #$B's line alone (#$B holds the row #$A gains)"; }
sh "$CHECKS/writer.sh" handovers "$A" "$B" > "$T/two" 2> "$T/out" || fail "writer.sh handovers $A $B failed"
[ "$(sort "$T/two")" = "$(sort "$T/full")" ] || { diff "$T/full" "$T/two" > "$T/out" || :; fail "the handovers of #$A and #$B are not the full ones for them"; }
S0=$(grep -c '^sync ' .vid/tw/log); rm -f .vid/tw/took
RC=0; CLAUDE_CODE_SESSION_ID=named-only sh "$CHECKS/github.sh" tw-hand amend "$A" --words 'Yes, amend A' "#$B" --words 'Yes, amend B' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] || fail "tw-hand amend $A #$B exited $RC"
[ "$(sed -n 1p "$T/out")" = 'expected: no earlier one to go by' ] || fail 'tw-hand amend does not say first that it has no earlier one to go by'
[ "$(grep -c '^sync ' .vid/tw/log)" = $((S0 + 1)) ] || fail "the two amendments did not share one preparation ($(($(grep -c '^sync ' .vid/tw/log) - S0)) syncs)"
grep -q "^amended $A .* words=\"Yes, amend A\"\$" .vid/tw/log && grep -q "^amended $B .* words=\"Yes, amend B\"\$" .vid/tw/log || fail 'each ticket is not amended with its own words'
[ "$(grep -n "^amended $A " .vid/tw/log | cut -d: -f1)" -lt "$(grep -n "^amended $B " .vid/tw/log | cut -d: -f1)" ] || fail "#$A was not amended before #$B"
! grep -q "^amended $C " .vid/tw/log || fail "#$C, not named, was amended"
[ "$(grep -c "^amend$TB[0-9][0-9]*$TB" .vid/tw/took 2>/dev/null)" = 2 ] || { cat .vid/tw/took > "$T/out" 2>/dev/null; fail '.vid/tw/took does not hold one amend line for each ticket'; }
# R6.2: #C, owed, gets an open pull request naming it; a row of #B's (not ROW-002) moves into S02; #A's amendment alone hands over none of #C's
! grep -q "^handover $C " .vid/tw/log || fail "#$C's handover was logged before any pull request named it"
PC=$(gh pr create -R owner/code --head main --base main --title c --body "$(printf 'ticket: #%s\n\nDecisions: none' "$C")" | sed 's#.*/##') && [ -n "$PC" ] || fail "#$C's pull request could not be made on the fake"
RB=$(awk '$1 == "step" && $2 == "S03" { n = split($0, a, /[^A-Z0-9-]+/); for (i = 1; i <= n; i++) if (a[i] ~ /^ROW-[0-9]+$/ && a[i] != "ROW-002") { print a[i]; exit } }' .vid/RUN-STATE.md)
[ -n "$RB" ] || fail "S03 holds no row but ROW-002"
am_move "$RB" S03 S02
am_change "$A" "S02 takes $RB" || { cp "$T/chg" "$T/out"; fail "the second plan change was refused"; }
RC=0; CLAUDE_CODE_SESSION_ID=named-only sh "$CHECKS/github.sh" tw-hand amend "$A" --words 'Yes, amend A again' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] || fail "tw-hand amend $A alone exited $RC"
grep -q "^amended $A .* words=\"Yes, amend A again\"\$" .vid/tw/log || fail "#$A was not amended alone"
! grep -q "^handover $C " .vid/tw/log || { grep '^handover ' .vid/tw/log > "$T/out"; fail "#$A's amendment alone logged #$C's handover (#$C holds no row #$A gains)"; }
CLAUDE_CODE_SESSION_ID=named-only sh "$CHECKS/github.sh" tw-handovers > "$T/out" 2>&1 || fail 'github.sh tw-handovers failed'
grep -q "^handover $C pr=$PC rows=ROW-002 " .vid/tw/log || { grep '^handover ' .vid/tw/log > "$T/out"; fail "the full handovers do not log #$C's, so the case shows nothing"; }
exit 0
