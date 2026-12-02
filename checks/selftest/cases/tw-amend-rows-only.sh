#!/bin/sh
# Purpose: selftest case — an amendment only when a row changes (FP-P3 R3.1, R3.4), GitHub auto, on TW's toy and the fake gh with
# S02's ticket (#2) open. Published with its sent lines, it owes nothing; its rows reordered in the plan,
# the set unchanged, owe no amendment. A new decision on ingest, a module of S02, owes no
# amendment. A decision named for S02 (writer.sh name) owes one, which quotes it in full, its notice saying earlier results stand.
# A changed Fail-if of ROW-001 owes one, whose notice resets ROW-001 alone. A ruling reaching ROW-005, then a second ruling reaching
# it again, owe one each. At the upgrade, its newest writing logged as the earlier writer wrote it (a decision in full the writer now
# gives an index line): due owes `note 2`, which names nothing, so tw-act note posts nothing, logs `noted 2`, and due is quiet. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "tw-amend-rows-only: $*" >&2; cat "$T/out" "$T/werr" "$T/due" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; W=$CHECKS/writer.sh; GS=$CHECKS/github.sh
sec() { awk -v s="## $2" '$0 == s { on = 1; next } on && /^## / { exit } on' "$1"; }
due() { sh "$GS" spec-export > /dev/null 2>&1; sh "$GS" tw-sync > /dev/null 2>&1; sh "$W" due > "$T/due" 2>&1 || fail 'due failed'; }
owes() { grep -qx -- "$1" "$T/due" || fail "due does not owe '$1': $(paste -sd ';' "$T/due")"; }
last() { d=$T/gh/issues/$1/comments; k=$(ls "$d" 2>/dev/null | sort -n | tail -n 1); [ -n "$k" ] && cat "$d/$k"; }
tw_skel || fail 'the skeleton round failed'
tw_start S02 && tw_post step S02 || fail "S02's ticket failed"; [ "$TW_N" = 2 ] || fail "S02's ticket is #$TW_N"
due; [ ! -s "$T/due" ] || fail "a ticket published with its sent lines owes something: $(paste -sd ';' "$T/due")"
# its rows reordered in the plan, the set unchanged: no amendment
pt_rs 's/^\(step S02 .*rows: \)ROW-001 ROW-005 /\1ROW-005 ROW-001 /'; grep -q '^step S02 .*rows: ROW-005 ROW-001 ' .vid/RUN-STATE.md || fail 'the fixture could not reorder S02'"'"'s rows'
sh "$CHECKS/plan.sh" change other 'S02 lists ROW-005 first' --trigger scope-change --evidence step:S02 --expect 'nothing else moves' > "$T/out" 2>&1 || fail 'the reorder was refused'
due; ! grep -q '^amend 2$' "$T/due" || fail 'its rows reordered, the set unchanged, owes an amendment'
# a new decision on a module of its step: no amendment
printf -- '- **D-005** the ingest module keeps each raw page for a week | why: replays | enforced: convention | applies-to: ingest\n' >> DECISIONS.md
g commit -qam 'a module decision'; due; ! grep -q '^amend 2$' "$T/due" || fail 'a new decision on a module of its step owes an amendment'
# a decision named for its step: amended in, in full
printf -- '- **D-006** the digest lists at most fifty jobs a page | why: one screen | enforced: convention | applies-to: ROW-999\n' >> DECISIONS.md
g commit -qam 'a decision to name'; sh "$W" name S02 D-006 > "$T/out" 2>&1 || fail 'D-006 could not be named'
due; owes 'amend 2'; tw_post amend 2 || fail 'the amendment for the named decision was refused'
sec "$TW_F" Decisions | grep -q '^> - \*\*D-006\*\* the digest lists' || fail 'the amendment does not quote D-006 in full'
last 2 | head -n 1 | grep -q 'Earlier results stand: no row was added or changed\.$' || fail "the named decision's notice does not say earlier results stand: $(last 2 | head -n 1)"
due; ! grep -q '^amend 2$' "$T/due" || fail 'the amendment is owed again once posted'
# a changed Fail-if: amended, its notice resetting that row alone
sed "s/Fails if a job from one day's digest appears again/Fails if any job from one day's digest appears again/" INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
grep -q "Fails if any job from one day" INVENTORY.md || fail 'the fixture could not change the Fail-if'
g commit -qam 'ROW-001 Fail-if'; tw_ratify 'Yes, ROW-001 changed' || fail 'the change was not ratified'
due; owes 'amend 2'; tw_post amend 2 || fail "the amendment for ROW-001's Fail-if was refused"
last 2 | head -n 1 | grep -q 'Earlier results for ROW-001 do not count; the others stand\.$' || fail "the notice does not reset ROW-001 alone: $(last 2 | head -n 1)"
last 2 | grep -q '^- changed: ROW-001 ' || fail 'the notice does not name ROW-001 changed'
# a ruling reaching a listed row, then a second ruling reaching it again
tw_hand 'reached ROW-005 REQ-001'; due; owes 'amend 2'; tw_post amend 2 || fail "the first ruling's amendment was refused"
due; ! grep -q '^amend 2$' "$T/due" || fail "the first ruling's amendment is owed again once posted"
tw_hand 'reached ROW-005 REQ-001'; due; owes 'amend 2'; tw_post amend 2 || fail "the second ruling's amendment was refused"
due; [ ! -s "$T/due" ] || fail "the second ruling's amendment posted, due still owes: $(paste -sd ';' "$T/due")"
# the upgrade (R3.1): its newest writing as the earlier writer wrote it, D-005 quoted in full, and logged with that writing's qhash.
# due owes `note 2` for the form alone; the note names nothing, so nothing is posted: `noted 2` logged, the writing kept, due quiet
B=.vid/tw/out/issue-2.md; grep -q '^> - D-005: ' "$B" || fail 'the fixture has no index line for D-005'
awk '/^> - D-005: / { sub(/^> - D-005: /, "> - **D-005** ") } { print }' "$B" > "$T/b" && cat "$T/b" > "$B"
QH=$(awk '/^## / { s = substr($0, 4); next } s == "Header" && /^- (kind|step|rows|earlier work):/ { print; next } s ~ /^(The step|Rows|Requirements|Decisions|Rules that bear on these rows|Laws|Non-goals|Rows a ruling reached|Grading checklist and records|Golden sets|The stack and hosting)$/' "$B" | git hash-object --stdin | cut -c1-12)
awk -v q="$QH" '{ l[NR] = $0 } $1 == "amended" && $2 == 2 { k = NR } END { for (i = 1; i <= NR; i++) { if (i == k) sub(/ qhash=[0-9a-f]* /, " qhash=" q " ", l[i]); print l[i] } }' .vid/tw/log > "$T/lg" && cat "$T/lg" > .vid/tw/log
due; owes 'note 2'; c0=$(ls "$T/gh/issues/2/comments" | wc -l | tr -d ' ')
! grep -qx 'amend 2' "$T/due" || fail "the upgrade owes an amendment of its own: $(paste -sd ';' "$T/due")"
sh "$GS" tw-act note 2 > "$T/out" 2>&1 || fail 'tw-act note 2 failed at the upgrade'
[ "$(ls "$T/gh/issues/2/comments" | wc -l | tr -d ' ')" = "$c0" ] || fail "a note naming nothing was posted at the upgrade: $(last 2 | head -n 3 | paste -sd ' ' -)"
grep -q '^noted 2 qhash=[0-9a-f]* export=[0-9a-f]* at=' .vid/tw/log || fail 'the upgrade note is not logged noted'
[ -s .vid/tw/out/noted-2.md ] || fail 'the upgrade writing is not kept as noted-2.md'
due; [ ! -s "$T/due" ] || fail "due owes something after the upgrade: $(paste -sd ';' "$T/due")"
echo 'tw-amend-rows-only: ok'
