#!/bin/sh
# Purpose: selftest case — what the owner must provide, on the plan page (the testing strategy, part L). On the planner's toy
# (fixtures/planner-toy.sh): an outside service with `credentials: not-yet` is in the table with what it is and its step, one of `place: dev`
# too, at the first step that holds it; a deploy-owed row is there with its gate; one whose credentials are held, and a row that needs
# nothing, are not; a known limit is not. With every account held and no deploy-owed row there is no table, and the page is otherwise the one
# without it. Env: CHECKS.
# selftest-reads: its fixture alone — the toy
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME="$T/home"; mkdir -p "$HOME"; export HOME
fail() { echo "owner-provides: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/planner-toy.sh"
pt_toy "$T/toy"; cp INVENTORY.md "$T/inv0"; cp PLAN.md "$T/plan0"
page() { sh "$CHECKS/planner.sh" page > "$T/out" 2>&1 || fail 'page failed'; sed -n '/^### What the owner must provide$/,/^##* /p' .vid/plan/PLAN-PAGE.md > "$T/own"; cp "$T/own" "$T/out"; }
has() { grep -q -- "$1" "$T/own" || fail "not in the table: $1"; }; hasnt() { ! grep -q -- "$1" "$T/own" || fail "in the table: $1"; }
ed() { sed "$1" INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md; }
page; [ "$(grep -c '^### What the owner must provide$' .vid/plan/PLAN-PAGE.md)" = 1 ] || fail 'no section, or two'
S1=$(sed -n 's/^step \([^ ]*\) .*SEAM-001.*/\1/p' .vid/RUN-STATE.md | head -n 1); S2=$(sed -n 's/^step \([^ ]*\) .*SEAM-002.*/\1/p' .vid/RUN-STATE.md | head -n 1); [ -n "$S1" ] && [ -n "$S2" ] || fail 'the toy has no seam in a step'
has "^| an account with, or access to, the mail provider | $S1 | SEAM-001: "; has "^| an account with, or access to, the first job feed | $S2 | SEAM-002: "
has '^| what deploy gate 1 needs to show it | S04 | ROW-009: '; has '^| what deploy gate 2 needs to show it | S03 | ROW-010: '; has '^| what deploy gate 3 needs to show it | S04 | ROW-011: '; hasnt 'ROW-001:'
[ "$(grep -c '^| .*: ' "$T/own")" = 5 ] || fail 'another line in the table'
# one the developers will hold, not there yet: at its step; then held: gone, the others as they were
ed '/^seam | SEAM-001 /s/$/ | place: dev/'; page; has "^| an account with, or access to, the mail provider | $S1 | SEAM-001: "
ed '/^seam | SEAM-001 /s/credentials: not-yet/credentials: held by the developers/'; page; hasnt 'SEAM-001'; has SEAM-002; [ "$(grep -c '^| .*: ' "$T/own")" = 4 ] || fail 'another line went'
# a known limit asks for nothing
A=$(awk '/^```vid-prd-answers/ { a = 1; next } /^```/ { a = 0 } a && /^A-[0-9]+/ { print $1; exit }' PRD.md); pt_after 'standing work' "SEAM-002 | limit: $A"; page; hasnt SEAM-002; cat "$T/plan0" > PLAN.md
# nothing to provide, no section
ed 's/credentials: not-yet/credentials: held/; s/owed: paid by \/vid deploy gate [123]/owed: spec-only/'; page; [ ! -s "$T/own" ] || fail 'a section with nothing in it'
exit 0
