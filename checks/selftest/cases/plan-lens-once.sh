#!/bin/sh
# Purpose: selftest case — weak criteria are not read again in the plan (the testing strategy, part L). `inventory.sh lens` on the planner's toy
# (fixtures/planner-toy.sh): with no record every row, rule, hostility and other row of the list and every checklist line is still to read;
# `--read <report>` keeps the ones its first line names, and then none is. A test path, a proof's commit or an `owed:` written in a row is no change of it; a word of its
# promise, its cases, an added row, a checklist line and an item of PRD.md it names are, each alone bringing back what it touches and nothing
# else. A report that names one row keeps that row alone. With no INVENTORY.md, or a PRD.md that cannot be read, it fails. Where skills/ is there: the
# planner's sitting reads what it lists, and the list's own sitting keeps what it read. Env: CHECKS.
# selftest-reads: the files skills/vid-plan/SKILL.md, skills/vid-test-inventory/SKILL.md — the two sittings' texts
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME="$T/home"; mkdir -p "$HOME"; export HOME
fail() { echo "plan-lens-once: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/planner-toy.sh"
pt_toy "$T/toy"
lens() { RC=0; sh "$CHECKS/inventory.sh" lens "$@" > "$T/out" 2>&1 || RC=$?; }
is() { lens; [ "$RC" = 0 ] && [ "$(paste -sd ' ' - < "$T/out")" = "$1" ] || fail "$2: not '$1'"; }
ed() { cp INVENTORY.md "$T/inv"; sed "$1" "$T/inv" > "$T/i"; ! cmp -s "$T/i" "$T/inv" || fail "the edit changed nothing: $1"; cat "$T/i" > INVENTORY.md; }
back() { cat "$T/inv" > INVENTORY.md; }
awk '/^```vid-inventory/ { b = 1; next } /^```/ { b = 0 } b && !/^grammar:/ && NF' INVENTORY.md | awk -F' *[|] *' '{ print ($1 ~ /^[A-Z]+-[0-9]+$/ ? $1 : $2) }' > "$T/all"; grep '^- ' GRADING-CHECKLIST.md | sed 's/^- /checklist: /' >> "$T/all"
grep -qx HOS-001 "$T/all" && grep -qx RULE-001 "$T/all" && grep -q '^checklist: ' "$T/all" || fail 'the toy list'
lens; [ "$RC" = 0 ] && cmp -s "$T/out" "$T/all" || fail 'a list never read is not listed whole'
[ ! -f .vid/reviews/strength-read ] || fail 'the listing recorded something'
# rd <id> …: one more report, whose reader read those, kept
K=0; rd() { K=$((K + 1)); printf 'read: %s\nnone\n' "$*" > "$T/strength-$K.md"; lens --read "$T/strength-$K.md"; }
rd $(grep '^ROW-' "$T/all" | paste -sd ' ' -); lens; grep -q '^DIF-001$' "$T/out" || fail 'a difference no report names was kept'
rd $(grep -v '^checklist' "$T/all" | paste -sd ' ' -) checklist; [ "$RC" = 0 ] || fail 'not kept'; is '' 'a list read and unchanged'
ed '/^ROW-005 /s/owed: spec-only — first stage/tests\/invariants\/test_row5.py | proved-red: 0a1b2c3/'; is '' 'a test written'; back
ed '/^ROW-012 /s/Fails if/Fails at once if/'; is ROW-012 'a word of its fail-if'; rd ROW-001; is ROW-012 'another row kept'; rd ROW-012; is '' 'the row kept'; back; is ROW-012 'the old words are another reading'; rd ROW-012
ed '/^ROW-003 /s/| S01\/saved |/| S01\/empty |/'; is ROW-003 'the state a row is drawn in, with a / in it'; back; ed '/^rule | RULE-002 /s/invariant.unsubscribe.sh/invariant.leave.sh/'; is RULE-002 'the list a rule reads, a path'; back
ed '/^ROW-006 /s/$/ | cases: [1] one; [2] two/'; is ROW-006 'cases added'; back
ed '/^hostility | HOS-002 /s/Click an/Open an/'; is HOS-002 'a hostility row'; back
cp GRADING-CHECKLIST.md "$T/gc"; echo '- **New.** Look at the footer.' >> GRADING-CHECKLIST.md; is 'checklist: **New.** Look at the footer.' 'a checklist line'; cat "$T/gc" > GRADING-CHECKLIST.md
# an item's words: the rows that name it, no other
cp PRD.md "$T/prd"; L=$(grep -n '^REQ-003 ' PRD.md | head -n 1); L=${L%%:*}; [ -n "$L" ] || fail 'the toy PRD has no REQ-003 line'; awk -v n="$L" 'NR == n { sub(/Search returns/, "Search always returns") } { print }' "$T/prd" > PRD.md; ! cmp -s PRD.md "$T/prd" || fail 'the edit of PRD.md changed nothing'
lens; [ "$RC" = 0 ] && [ -s "$T/out" ] && grep -qx ROW-017 "$T/out" && ! grep -qx ROW-001 "$T/out" || fail "an item's words"; cat "$T/prd" > PRD.md; is '' 'the item as it was'
mv PRD.md "$T/p"; lens; [ "$RC" = 1 ] && grep -q 'refused' "$T/out" || fail 'no PRD.md'; mv "$T/p" PRD.md; mv INVENTORY.md "$T/p"; lens; [ "$RC" = 2 ] || fail 'no INVENTORY.md'; mv "$T/p" INVENTORY.md
K=$CHECKS/../skills; [ -d "$K/vid-plan" ] || { echo 'plan-lens-once: the texts need skills/'; exit 0; }
sect() { awk -v h="$2" 'index($0, h) == 1 { on = 1 } on && /^## / { exit } on' "$1" | tr '\n' ' '; }
sect "$K/vid-plan/SKILL.md" '**How strong the tests are**' > "$T/s"; grep -qF 'checks/inventory.sh" lens`' "$T/s" && grep -qF 'nothing listed, no reader runs' "$T/s" && grep -qF 'lens --read <those reports>' "$T/s" && ! grep -qF 'every row, rule, hostility row and checklist line of the inventory' "$T/s" || { cp "$T/s" "$T/out"; fail 'the planner reads every row again'; }
tr '\n' ' ' < "$K/vid-test-inventory/SKILL.md" | grep -qF 'checks/inventory.sh" lens --read <' || fail "the list's own sitting keeps nothing"
exit 0
