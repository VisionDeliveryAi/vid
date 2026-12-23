#!/bin/sh
# Purpose: selftest case — a waiver covers only what it names (the testing strategy, part K). On the planner's toy (fixtures/planner-toy.sh),
# ROW-001 with two numbered failures and two cases: `limit: A-001` makes the whole row a known limit, in no step, as today; `limit: A-001 (2)`,
# and `[1]`, `(2)[1]` the same, leave the row its class and its step, its class text and its field `waived:` naming the part and the answer; a
# number the row has not, a part out of form and an answer PRD.md has not are flagged, whole row and part alike; beside `moved:` the part is no
# second class, the whole row is. The other rows read the same throughout. Env: CHECKS.
# selftest-reads: its fixture alone — the toy
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME="$T/home"; mkdir -p "$HOME"; export HOME
fail() { echo "limit-part: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/planner-toy.sh"
TB=$(printf '\t'); pt_toy "$T/toy"; cp PLAN.md "$T/plan"; A=$(awk '/^```vid-prd-answers/ { a = 1; next } /^```/ { a = 0 } a && /^A-[0-9]+/ { print $1; exit }' PRD.md); [ -n "$A" ] || fail 'the toy has no answer'
cat > "$T/ed" <<'E'
$1 == "ROW-001 " { $6 = " Each saved search gets one digest a day. Fails if (1) a job appears again in a later digest for the same search; (2) one search gets two digests on the same day. "; $0 = $0 " | cases: [1] two days in a row; [2] a job held over a day" } { print }
E
awk -F'|' -v OFS='|' -f "$T/ed" INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
rows() { sh "$CHECKS/planner.sh" rows > "$T/rows" 2> "$T/out" || fail 'rows failed'; R=$(grep "^ROW-001$TB" "$T/rows"); grep -v "^ROW-001\($TB\|-\)" "$T/rows" > "$T/others"; }
col() { printf '%s\n' "$R" | cut -f"$1"; }
with() { cat "$T/plan" > PLAN.md; pt_after 'standing work' "ROW-001 | $1"; rows; cmp -s "$T/others" "$T/o0" || { diff "$T/o0" "$T/others" > "$T/out"; fail "$1: another row reads otherwise"; }; }
rows; cp "$T/others" "$T/o0"; [ "$(col 6)" = planned ] || fail 'the toy row is not planned'; c0=$(col 10); d0=$(col 11); pt_check; ! grep -q 'ROW-001' "$T/out" || fail 'the toy flags ROW-001'
with "limit: $A"; [ "$(col 6)" = limit ] && [ "$(col 10)" = "known limit ($A)" ] && [ "$(col 11)" = "$d0" ] || fail 'the whole row is no known limit'; pt_check; grep -q '^class ROW-001 — a known limit, in step S02' "$T/out" || fail 'the whole row in a step is not flagged'
for p in '(2)' '[1]' '(2)[1]'; do with "limit: $A $p"; [ "$(col 6)" = planned ] && [ "$(col 10)" = "$c0, $p a known limit ($A)" ] && [ "$(col 11)" = "$d0 · waived: $p $A" ] || { printf '%s\n' "$R" > "$T/out"; fail "$p: $R"; }
  pt_check; ! grep -q 'ROW-001' "$T/out" || fail "$p is flagged"; done
for x in '(3)|has no (3)' '[3]|has no \[3\]' '(2)[4]|has no \[4\]' '(0)|names no failure as (2) or case as \[3\]' '(2|names no failure' '(2) and more|names no failure'; do with "limit: $A ${x%%|*}"; pt_check; grep -q "^form ROW-001 — limit: .*${x#*|}" "$T/out" || fail "not flagged: ${x%%|*}"; done
with 'limit: A-999 (2)'; pt_check; grep -q '^answer ROW-001 — A-999 is no answer' "$T/out" || fail 'an answer PRD.md has not'
with "moved: STAGE-2 $A | limit: $A (2)"; [ "$(col 6)" = moved ] && case $(col 10) in *", (2) a known limit ($A)") : ;; *) false ;; esac || fail 'moved with a part waived'; pt_check; ! grep -q '^class ROW-001 — both' "$T/out" || fail 'a part is taken for a second class'
with "moved: STAGE-2 $A | limit: $A"; pt_check; grep -q '^class ROW-001 — both moved: and limit:' "$T/out" || fail 'two classes not flagged'
exit 0
