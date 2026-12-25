#!/bin/sh
# Purpose: selftest case — both sides know the number before theirs (THREE-LAYERS-3, R2). A spec folder of ViD at number 1 opens a home whose planner is at 2, is shown no request, and hands in a change
# with neither `tool:` nor `answers:`, which the planner reads, asks and takes in as before. A spec folder at 2 opens a home whose planner is at 1, writes 1 in its change, and says plainly that
# there is no request. One two apart does not open. Env: CHECKS.
# selftest-reads: the files checks/lib.sh — copied into its scratch folder with the number before
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "ask-home-numbers: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask-home.sh"
CK2=$CHECKS; mkdir "$T/ck"; cp -R "$CHECKS/." "$T/ck/"; N=$(sed -n 's/^SPECCONTRACT=//p' "$CHECKS/lib.sh"); [ "$N" = 2 ] || fail "the number is $N"; num_() { sed "s/^SPECCONTRACT=[0-9]*/SPECCONTRACT=$1/" "$CK2/lib.sh" > "$T0/ck/lib.sh"; CHECKS=$T0/ck; export CHECKS; }; new_() { CHECKS=$CK2; export CHECKS; }
ah_toy auto; ah_ask fix a; git --git-dir="$HOMR" show vid/in-charge:in-charge | grep -qx 'spec-contract: 2' || fail 'the planner writes another number'
# the spec side at 1, the change as that ViD wrote it: no line of number 2
num_ 1; ah_w a ben; ch_row 'with no sign-in' 'at once, with no sign-in'; ch_draft "$W"; CH hand-in "$DN"; [ "$RC" = 0 ] || fail "the spec side at 1 cannot hand in (exit $RC)"; C=$(sed -n 's/^change #\([0-9]*\) .*/\1/p' "$T/out"); B=$HH/prs/$C/body; grep -qx 'spec-contract: 1' "$B" || fail 'it does not write 1'
grep -v '^tool: ' "$B" > "$T/bd"; cat "$T/bd" > "$B"; new_; ch_p; CH read; CH check "$C"; [ "$(cat "$T/out")" = "asked $C" ] || fail 'a change from 1 is not asked by 2'; CH land "$C" --words yes; [ "$RC" = 0 ] || fail "a change from 1 is not taken in by 2 (exit $RC)"; [ "$(as_st 1)" = out ] || fail 'the request moved'
# the planner at 1
git --git-dir="$HOMR" show vid/in-charge:in-charge | sed 's/^spec-contract: .*/spec-contract: 1/' > "$T/f"; rm -rf "$T/o"; git init -q "$T/o"; cp "$T/f" "$T/o/in-charge"; ( cd "$T/o"; git add in-charge; git commit -qm x; git push -qf "$HOMR" HEAD:vid/in-charge ); echo CLOSED > "$HH/issues/$I/state"
ah_w b eva; CH requests; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail "requests of a planner at 1 (exit $RC)"; ch_row 'at once' 'soon'; ch_draft "$W"; CH hand-in "$DN"; [ "$RC" = 0 ] || fail "to a planner at 1 (exit $RC)"; C=$(sed -n 's/^change #\([0-9]*\) .*/\1/p' "$T/out"); grep -qx 'spec-contract: 1' "$HH/prs/$C/body" || fail 'it does not write 1 to a planner at 1'
num_ 3; rm -rf "$T/e"; mkdir "$T/e"; cd "$T/e"; G change-open "$HOM"; [ "$RC" = 1 ] && [ -z "$(ls -A)" ] || fail 'two apart opens'
echo 'ask-home-numbers: ok'
