#!/bin/sh
# Purpose: selftest case — a sign-off nobody signed holds its stage's close and the end (docs/specs/R12-SMALL-SPEC.md, P8-4), checks/close.sh conds, owed and endconds and
# inventory.sh signoffs, on stage 1's toy and the fake gh, in GitHub auto. `stage 1` unsigned: the close conditions name who signs what, no close is owed; signed: it is. A
# sign-off of stage 0's close holds stage 1's too; one of stage 2's does not, and holds the end. `/vid deploy gate 2` holds the end and no close; gates 1 and 3 hold neither.
# The end's other conditions are the same with and without it, and its item on the owner's list is no open question of theirs. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}"' EXIT
fail() { echo "sign-off-close: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/sign-off.sh"
ok_cl; mkdir -p "$K/d1" "$K/cs" "$K/w1"; : > "$K/d1/passed"; : > "$K/cs/passed"; : > "$K/cs/done"; echo 'no screens' > "$K/w1/none"; so_paid 1
W='ROW-099 waits for the records owner to sign the signed release form'
hold() { cs conds 1; [ "$(cat "$T/out")" = "6 $W" ] || fail "the close conditions ($1)"; cs owed; no '^close-stage 1$'; cs stage 1; [ "$RC" = 1 ] && grep -qxF "refused stage 1: $W" "$T/out" || fail "close.sh stage ($1)"; }
free() { cs conds 1; [ ! -s "$T/out" ] || fail "a condition left ($1)"; cs owed; ok '^close-stage 1$'; }
free 'no sign-off asked'; cs endconds; cp "$T/out" "$T/e0"; ! grep -q 'ROW-099' "$T/e0" || fail 'the fixture'
# the end's conditions are the ones it had, and this one
ends() { cs endconds; [ "$RC" = 1 ] || fail "the end passes ($1)"; [ "$(grep -c 'ROW-099' "$T/out")" = 1 ] && grep -qxF "6 $W" "$T/out" || fail "the end does not wait for it once ($1)"; grep -v 'ROW-099' "$T/out" | cmp -s - "$T/e0" || fail "the end's other conditions changed ($1)"; }
noend() { cs endconds; cmp -s "$T/out" "$T/e0" || fail "the end's conditions changed ($1)"; }
so_row ROW-099 'stage 1'; hold 'stage 1'; so_item ROW-099; [ -s "$T/out" ] || fail 'no item'; ends 'stage 1'
so_row ROW-099 'stage 1' 2026-12-10; free 'signed'; noend 'signed'
so_row ROW-099 'stage 0'; hold 'stage 0'; ends 'stage 0'
so_row ROW-099 'stage 2'; free 'stage 2'; ends 'stage 2'
so_row ROW-099 '/vid deploy gate 2'; free 'gate 2'; ends 'gate 2'
for n in 1 3; do so_row ROW-099 "/vid deploy gate $n"; free "gate $n"; noend "gate $n"; done
# the reading itself: one line a row, its parts split by tabs; another class of owed row, and a row that is no ROW, none
so_row ROW-098 'stage 2' 2026-12-11; sh "$CHECKS/inventory.sh" signoffs > "$T/out" 2>&1 || fail 'signoffs failed'
printf 'ROW-098\tthe records owner\tthe signed release form\tstage 2\tsigned\nROW-099\tthe records owner\tthe signed release form\t/vid deploy gate 3\tunsigned\n' > "$T/want"; sort "$T/out" | cmp -s - "$T/want" || fail 'the reading'
cp INVENTORY.md "$T/other"; so_drop ROW-098; so_drop ROW-099; sh "$CHECKS/inventory.sh" signoffs > "$T/out" 2>&1 && [ ! -s "$T/out" ] || fail 'a line with no sign-off'
sh "$CHECKS/inventory.sh" signoffs "$T/other" > "$T/out" 2>&1; sort "$T/out" | cmp -s - "$T/want" || fail 'the reading of a file named'
echo 'sign-off-close: ok'
