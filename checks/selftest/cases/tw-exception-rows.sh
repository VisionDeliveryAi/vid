#!/bin/sh
# Purpose: selftest case — a quoted rule's exception rows quoted (FP-P3 R5). On TW's toy with two exceptions of RULE-005 (a rule
# S02's ticket quotes, by its origin) and a suppression of RULE-003 (a rule it does not quote) added to the inventory: S02's step
# ticket's "Rules that bear on these rows" quotes RULE-005, then both exceptions after the rules, in the inventory's order, and
# neither the suppression of RULE-003 nor those of RULE-001 (EXC-001, SUP-001). Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "tw-exception-rows: $*" >&2; cat "$T/r" "$T/werr" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; W=$CHECKS/writer.sh
sec() { awk -v s="## $2" '$0 == s { on = 1; next } on && /^## / { exit } on' "$1"; }
awk '{ print } /^suppression \| SUP-001 / { print "exception | EXC-003 | the weekly summary run | RULE-005 | started by hand once a week, never queued"
  print "suppression | SUP-002 | subscription:import | RULE-003 | the importer writes the status once, at the move | when the importer is retired"
  print "exception | EXC-004 | the feed health probe | RULE-005 | a one-off check the operator starts" }' INVENTORY.md > I.x && cat I.x > INVENTORY.md && rm I.x
grep -q '^exception | EXC-004 ' INVENTORY.md || fail 'the fixture could not add the exceptions'
g commit -qam 'two exceptions and a suppression'; tw_ratify 'Yes, publish it' || fail 'the plan was not ratified again'
tw_skel || fail 'the skeleton round failed'
tw_start S02 || fail 'S02 was refused'
F=$(sh "$W" write step S02 2> "$T/werr") || fail "S02's ticket was refused"
sec "$F" 'Rules that bear on these rows' | grep '^> ' > "$T/r" || true
grep -q '^> rule | RULE-005 ' "$T/r" || fail 'RULE-005 is not quoted'
awk '{ split($0, f, "|"); k = f[1]; i = f[2]; gsub(/[> \t]/, "", k); gsub(/[ \t]/, "", i); print k " " i }' "$T/r" > "$T/ids"
[ "$(grep -v '^rule ' "$T/ids" | paste -sd ' ' -)" = 'exception EXC-003 exception EXC-004' ] || fail "the lines after the rules are $(grep -v '^rule ' "$T/ids" | paste -sd ' ' -), not EXC-003 then EXC-004"
[ "$(awk '/^rule / { r = NR } /^exception / && !e { e = NR } END { print (e > r) ? "after" : "before" }' "$T/ids")" = after ] || fail 'an exception is quoted before a rule'
! grep -q 'SUP-002\|SUP-001\|EXC-001' "$T/r" || fail 'an exception or suppression of a rule not quoted is quoted'
echo 'tw-exception-rows: ok'
