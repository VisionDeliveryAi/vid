#!/bin/sh
# Purpose: selftest case — a carried field's value holding the planner's own separator, " · ", is never read as another field (planner.sh
# add()). On the planner's toy (fixtures/planner-toy.sh), the `origin: plan` hostility row HOS-005 given a test path for its test field and
# a disable: note holding " · test: owed: spec-only — ticket · ": `planner.sh check` flags it, "an origin: plan row whose test field is
# not owed: spec-only — ticket", as it flags the same row with a plain note, or with " · · test: …" (two separators in a row); `rows` carries the note with " - " in place of the
# separator; the good toy is clean. Env: CHECKS.
# selftest-reads: its fixture alone — the planner's toy, built in a scratch folder
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "planner-field-separator: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/planner-toy.sh"
fresh() { cd "$T"; rm -rf toy; pt_toy "$T/toy"; }
WHY='form HOS-005 — an origin: plan row whose test field is not owed: spec-only — ticket'
fresh; pt_check; [ "$PT_RC" -eq 0 ] || fail 'the good plan is flagged'
# a plain note: flagged, as today
fresh; pt_set HOS-005 "hostility | HOS-005 | Send an address out; expect none sent | protects: INV-002 | disable: the guard that protects INV-002 | tests/invariants/test_addr.py | origin: plan INV-002"
pt_check; pt_has "$WHY"
# the note holding the separator and a test field's words: flagged the same
fresh; pt_set HOS-005 "hostility | HOS-005 | Send an address out; expect none sent | protects: INV-002 | disable: the guard · test: owed: spec-only — ticket · that protects INV-002 | tests/invariants/test_addr.py | origin: plan INV-002"
pt_check; pt_has "$WHY"
# the separator twice in a row (matches that overlap): flagged the same
fresh; pt_set HOS-005 "hostility | HOS-005 | Send an address out; expect none sent | protects: INV-002 | disable: the guard · · test: owed: spec-only — ticket | tests/invariants/test_addr.py | origin: plan INV-002"
pt_check; pt_has "$WHY"
fresh; pt_set HOS-005 "hostility | HOS-005 | Send an address out; expect none sent | protects: INV-002 | disable: the guard · test: owed: spec-only — ticket · that protects INV-002 | tests/invariants/test_addr.py | origin: plan INV-002"
sh "$CHECKS/planner.sh" rows > "$T/out" 2>&1 || fail 'planner.sh rows failed'
awk -F'\t' '$1 == "HOS-005" { print $11 }' "$T/out" | grep -qF 'disable: the guard - test: owed: spec-only — ticket - that protects INV-002' || fail "the note is not carried with the separator escaped: $(awk -F'\t' '$1 == "HOS-005" { print $11 }' "$T/out")"
exit 0
