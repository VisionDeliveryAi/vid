# Purpose: selftest fixture — a row a named person signs (`owed: sign-off — <who> · <record> · <gate>`) on the okay's toy (docs/specs/R12-SMALL-SPEC.md, P8-4).
# Sourced once $T is made (Env: CHECKS, T, fail()); it sources okay.sh.
# so_row <row> <gate> [<date>]: that row in INVENTORY.md at that gate, signed on that day when one is given, put after ROW-020 or in its own place, and committed
# so_drop <row>: the row taken out, and committed. so_apply: in GitHub manual, the applied commit moved to HEAD
# so_paid <stage>: each row its close conditions name as undecided or unpaid is on record, accepted or paid, and its one finding ruled
# so_list: the owner's list as `queue.sh list` prints it, in $T/out. so_item <row>: its line of it, in $T/out
. "$CHECKS/selftest/fixtures/okay.sh"
so_commit() { git diff --quiet HEAD -- INVENTORY.md || git -c user.name=a -c user.email=a@b commit -q -m "$1" -- INVENTORY.md; }
so_row() { _sl="$1 | behavior | REQ-001 | (process) | n/a | The records owner signs the release form. Fails if the form is not signed. | REQ-001 | owed: sign-off — the records owner · the signed release form · $2${3:+ · signed $3}"
  grep -v "^$1 |" INVENTORY.md | awk -v l="$_sl" '{ print } /^ROW-020 \|/ { print l }' > "$T/iv"; cat "$T/iv" > INVENTORY.md; grep -q "^$1 |" INVENTORY.md || fail "the fixture: no $1 in the inventory"; so_commit "$1 at $2${3:+, signed}"; }
so_drop() { grep -v "^$1 |" INVENTORY.md > "$T/iv"; cat "$T/iv" > INVENTORY.md; so_commit "$1 taken out"; }
so_apply() { git rev-parse HEAD > .vid/tw/applied; }
so_paid() { cs conds "$1"; sed -n 's/^1 \([A-Z]*-[0-9]*\) .*/\1/p' "$T/out" > "$T/sp"; while read -r _sr; do { grep -v "^row $_sr " .vid/tw/handed || true; } > "$T/sh"; cat "$T/sh" > .vid/tw/handed; tw_hand "row $_sr paid"; done < "$T/sp"
  sh "$QS" sync > /dev/null 2>&1; sh "$QS" answer "stage:$1:case:test_other" no 'not ours to fix' > "$T/out" 2>&1 || fail 'the fixture: the finding was not ruled'; }
so_list() { sh "$QS" list > "$T/out" 2>&1 || fail 'queue.sh list failed'; }
so_item() { so_list; { grep "	signoff:$1	" "$T/out" || :; } > "$T/so1"; cat "$T/so1" > "$T/out"; }
