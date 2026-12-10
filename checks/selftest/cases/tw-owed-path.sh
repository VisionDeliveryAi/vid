#!/bin/sh
# Purpose: selftest case — a test path inside a row's `owed:` test field never reaches the ticket (writer.sh rowsec). On TW's toy,
# ROW-006's test field made `owed: tests/a.test.ts after stage 2`; the skeleton round done and S03 admitted, S03's step ticket
# quotes ROW-006 with the field less the path (`owed: after stage 2`), and nowhere names tests/a.test.ts; ROW-010's gate field,
# `owed: paid by /vid deploy gate 2 — …`, is quoted whole; `writer.sh check` passes the ticket. Env: CHECKS.
# selftest-reads: its fixture alone — TW's toy, built in a scratch folder
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "tw-owed-path: $*" >&2; cat "$T/out" "$T/werr" "$T/sk" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; W=$CHECKS/writer.sh
sed 's#^\(ROW-006 | .*| REQ-012 | \)owed: spec-only — first stage |#\1owed: tests/a.test.ts after stage 2 |#' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
grep -q '^ROW-006 .*| owed: tests/a.test.ts after stage 2 |' INVENTORY.md || fail 'the path was not planted in ROW-006'
g commit -qam 'ROW-006 owed, naming a test path'; tw_ratify 'Yes, publish it' || fail 'the plan was not ratified again'
tw_skel || fail 'the skeleton round failed'
tw_start S03 || fail 'S03 was refused'
F=$(sh "$W" write step S03 2> "$T/werr") || fail "S03's ticket was refused"
rows() { awk '$0 == "## Rows" { on = 1; next } on && /^## / { exit } on' "$F"; }
! grep -qF 'tests/a.test.ts' "$F" || fail "the ticket names the test path: $(grep -F 'tests/a.test.ts' "$F" | head -n 1)"
rows | grep -q '^> ROW-006 | .*| owed: after stage 2 | origin: ' || fail "ROW-006's owed: field is not quoted less the path: $(rows | grep '^> ROW-006 ')"
rows | grep -qF "| owed: paid by /vid deploy gate 2 — staging's real mail provider delivers the digests |" || fail "ROW-010's gate field is not quoted whole: $(rows | grep '^> ROW-010 ')"
sh "$W" check "$F" > "$T/out" 2>&1 || fail 'writer.sh check refuses the ticket'
exit 0
