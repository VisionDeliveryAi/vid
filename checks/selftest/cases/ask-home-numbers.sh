#!/bin/sh
# Purpose: selftest case — both sides know the number before theirs (THREE-LAYERS-3, R2; docs/specs/SPEC-DETAIL-SPEC.md, R12 and R13). With a spec whose header holds no `detail:`, a spec folder at number 2
# opens a home whose planner is at 3, is shown its request, and hands in a change that writes 2, which the planner reads, asks and takes in as before; one at 3 opens a home whose planner is at 2, is shown the request too, and
# writes 2. Two apart, 1 and 3, does not open, either way. Once the home's main holds `detail:`, one apart does not open either, nor does a folder that is open already go on: it says which side is to be updated, and the folder stays empty; with the same number it opens.
# There a draft refused ends with one line more, on a ViD here older than the delivery's; without the header, or in the planner's own folder, it does not. Env: CHECKS.
# selftest-reads: the whole tree — checks/lib.sh, copied into its scratch folder with the number before; the contract checks run in every self-test
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "ask-home-numbers: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask-home.sh"
CK2=$CHECKS; mkdir "$T/ck"; cp -R "$CHECKS/." "$T/ck/"; N=$(sed -n 's/^SPECCONTRACT=//p' "$CHECKS/lib.sh"); [ "$N" = 3 ] || fail "the number is $N"; num_() { sed "s/^SPECCONTRACT=[0-9]*/SPECCONTRACT=$1/" "$CK2/lib.sh" > "$T0/ck/lib.sh"; CHECKS=$T0/ck; export CHECKS; }; new_() { CHECKS=$CK2; export CHECKS; }
# is_ <n>: the planner's number in the home; no_ <its words> <what>: change-open refused with them, its folder left empty; dr_: a draft with no review, refused, its last line in L
is_() { git --git-dir="$HOMR" show vid/in-charge:in-charge | sed "s/^spec-contract: .*/spec-contract: $1/" > "$T/f"; rm -rf "$T/o"; git init -q "$T/o"; cp "$T/f" "$T/o/in-charge"; ( cd "$T/o"; git add in-charge; git commit -qm x; git push -qf "$HOMR" HEAD:vid/in-charge ); }
no_() { rm -rf "$T/e"; mkdir "$T/e"; cd "$T/e"; G change-open "$HOM"; [ "$RC" = 1 ] && [ -z "$(ls -A)" ] && cat "$T/out" "$T/err" 2>/dev/null | grep -qF "$1" || fail "$2 (exit $RC)"; }
dr_() { RC=0; sh "$CHECKS/land.sh" draft --why x > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] || fail "$1: a draft with no review is not refused (exit $RC)"; L=$(tail -n 1 "$T/out"); }
NEW="this one 2): update the plugin"; OLD="the delivery's ViD is updated first: it knows contract"; LN="if the ViD here is older than the delivery's, update the plugin"
ah_toy auto; ah_ask fix a; git --git-dir="$HOMR" show vid/in-charge:in-charge | grep -qx 'spec-contract: 3' || fail 'the planner writes another number'
# the spec side at 2
num_ 2; ah_w a ben; CH requests; [ "$RC" = 0 ] && grep -q "#$I" "$T/out" || fail "a spec side at 2 is shown no request (exit $RC)"; ch_row 'with no sign-in' 'at once, with no sign-in'; ch_draft "$W"; CH hand-in "$DN"; [ "$RC" = 0 ] || fail "the spec side at 2 cannot hand in (exit $RC)"; C=$(sed -n 's/^change #\([0-9]*\) .*/\1/p' "$T/out"); grep -qx 'spec-contract: 2' "$HH/prs/$C/body" || fail 'it does not write 2'
new_; ch_p; CH read; CH check "$C"; [ "$(cat "$T/out")" = "asked $C" ] || fail 'a change from 2 is not asked by 3'; CH land "$C" --words yes; [ "$RC" = 0 ] || fail "a change from 2 is not taken in by 3 (exit $RC)"
# the planner at 2
is_ 2; ah_w b eva; CH requests; [ "$RC" = 0 ] && grep -q "#$I" "$T/out" || fail "a request of a planner at 2 is not shown (exit $RC)"; dr_ 'no header'; case $L in *"$LN"*) fail 'the line on an older ViD, with no detail: in the header' ;; esac
ch_row 'at once' 'soon'; ch_draft "$W"; CH hand-in "$DN"; [ "$RC" = 0 ] || fail "to a planner at 2 (exit $RC)"; C=$(sed -n 's/^change #\([0-9]*\) .*/\1/p' "$T/out"); grep -qx 'spec-contract: 2' "$HH/prs/$C/body" || fail 'it does not write 2 to a planner at 2'
# two apart, either way
is_ 3; num_ 1; no_ 'update the plugin' 'a spec side at 1 opens a home at 3'; new_; is_ 1; no_ "$OLD" 'a spec side at 3 opens a home at 1'
# the home's main holds `detail:`: one apart, either way, in a new folder and in the open one
is_ 3; rm -rf "$T/o"; git clone -q -b main "$HOMR" "$T/o"; ( cd "$T/o"; awk '/^```/ { b = 1 } { print } !d && /^(grammar:|# )/ { print "detail: normal\nusers: 40"; d = 1 }' PRD.md > "$T/f"; cat "$T/f" > PRD.md; git commit -qam 'the header'; git push -q "$HOMR" HEAD:main )
git --git-dir="$HOMR" show main:PRD.md | awk '/^## / { exit } /^detail: normal$/ { f = 1 } END { exit !f }' || fail 'the toy has no header'
num_ 2; no_ "$NEW" 'a spec side at 2 opens a home at 3 with detail:'; cd "$T/s-a"; FAKE_GH_LOGIN=ben; export FAKE_GH_LOGIN; G change-who; [ "$RC" = 1 ] && cat "$T/out" "$T/err" 2>/dev/null | grep -qF "$NEW" || fail "an open folder at 2 goes on (exit $RC)"
new_; is_ 2; no_ "$OLD 2" 'a spec side at 3 opens a home at 2 with detail:'; cd "$T/s-b"; FAKE_GH_LOGIN=eva; export FAKE_GH_LOGIN; G change-who; [ "$RC" = 1 ] && cat "$T/out" "$T/err" 2>/dev/null | grep -qF "$OLD 2" || fail "an open folder at 3 goes on (exit $RC)"
is_ 3; ah_w c ben; G change-who; [ "$RC" = 0 ] || fail "the same number does not go on (exit $RC)"; dr_ 'the header'; case $L in *"$LN"*) ;; *) fail 'a refused draft does not end with the line' ;; esac; [ "$(grep -cF "$LN" "$T/out")" = 1 ] || fail 'the line is not said once'
rm .vid/spec-folder; dr_ "the planner's"; case $L in *"$LN"*) fail "the line in a folder that is no spec folder" ;; esac
echo 'ask-home-numbers: ok'
