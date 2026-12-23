#!/bin/sh
# Purpose: selftest case — in GitHub manual a row an earlier step's ticket held, moved by a plan change to a step whose tickets are all
# closed, goes out in that step's follow-up (SP-F85), by the one rule of amendset and the re-plan's top-up: held means held by a ticket of
# the step. Moved while the earlier step's ticket is open: that ticket's amendment and the follow-up are owed, and still the follow-up once
# it is amended, the stage naming the row until a ticket of its step holds it; the follow-up holds that row alone and is owed no more once
# posted. Moved after the earlier step's ticket closed: owed the same. One accepted before it moved is owed nothing. Env: CHECKS.
# selftest-reads: its fixture alone — GitHub manual's toy, built in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "manual-moved-row-owed: $*" >&2; tail -n 8 "$T/post" "$T/out" >&2 2>/dev/null; exit 1; }
WR=$CHECKS/writer.sh
due() { sh "$CHECKS/github.sh" spec-export > "$T/post" 2>&1 && sh "$CHECKS/github.sh" tw-sync >> "$T/post" 2>&1 || fail 'the export or the sync failed'; sh "$WR" due --why > "$T/out" 2>&1 || fail 'writer.sh due failed'; }
newest() { awk -v s="$1" '($1 == "published" || $1 == "amended") && index($0, " step=" s " ") { l = $0 } END { print l }' .vid/tw/log | tr ' ' '\n' | sed -n 's/^rows=//p'; }
stage() { sh "$CHECKS/close.sh" stage 1 > "$T/out" 2>&1 || :; }
move() { am_move "$1" S03 S02; sh "$CHECKS/plan.sh" change rows "S02 takes $1" --trigger scope-change --evidence "commit:$(git rev-parse --short HEAD)" --expect 'the same rows' > "$T/out" 2>&1 && tw_ratify 'Yes, move it' || fail "$1 was not moved"; }
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || fail 'S02 was not posted'; N2=$FM_N; fm_post S03 || fail 'S03 was not posted'; N3=$FM_N
set -- $(newest S03 | tr , ' '); [ $# -ge 4 ] || fail "S03's ticket holds too few rows: $*"; A=$1; B=$2; C=$3
echo CLOSED > "$FAKEGH/issues/$N2/state"
# the earlier step's ticket open
move "$A"; due; grep -qx "amend $N3" "$T/out" || fail 'the ticket the row left is owed no amendment'
grep -qx "followup S02 $A" "$T/out" && grep -qx 'new step S02' "$T/out" || fail 'the moved row is owed no follow-up while its earlier ticket is open'
am_amend "$N3" "Yes, amend #$N3" || fail 'the earlier ticket was not amended'; due; grep -qx "followup S02 $A" "$T/out" || fail 'the row that left its earlier ticket is owed no follow-up'
stage; grep -qF "row $A is in no ticket yet, not decided" "$T/out" || fail 'the stage does not name the moved row'
fm_prep S02 || fail 'the follow-up was refused'
sh "$CHECKS/github.sh" tw-post --words 'Yes, publish it' "$FM_F" > "$T/post" 2>&1 || fail 'the follow-up was not posted'; [ "$(newest S02)" = "$A" ] || fail "the follow-up holds $(newest S02)"
due; ! grep -q 'S02' "$T/out" || fail 'the follow-up is owed again'; stage; ! grep -qF "row $A is in no ticket" "$T/out" || fail 'the stage still names the row'
# the earlier step's ticket closed; C accepted before it moved
echo CLOSED > "$FAKEGH/issues/$N3/state"; echo CLOSED > "$FAKEGH/issues/$(awk '$1 == "published" && / step=S02 / { n = $2 } END { print n }' .vid/tw/log)/state"
tw_hand "row $C accepted"; move "$B"; move "$C"
due; grep -qx "followup S02 $B" "$T/out" || fail 'the follow-up owed is not the row its earlier ticket held, alone'
echo 'manual-moved-row-owed: ok'
