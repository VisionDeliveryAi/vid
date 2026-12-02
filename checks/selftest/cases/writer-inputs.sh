#!/bin/sh
# Purpose: selftest case — writer.sh inputs <step> [--hash], the readiness pass's material (FP-P3 R7.1). On TW's toy, S02 not
# started: inputs prints the step's line, its rows' lines, the requirements and answers, the decisions in full and the index lines
# (R1), the module table, the plan's steps with their stages, and the seam lines, and writes nothing; S01, started, prints too.
# --hash: a decision of S02's own readiness (enforced: readiness S02, naming its row) leaves it; so does a replaced-by: mark that
# brings that decision in after a decision quoted in full; another step's settlement brought in the same way changes it; so does
# a change to one of its rows' lines. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "writer-inputs: $*" >&2; cat "$T/o" "$T/e" "$T/sk" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; W=$CHECKS/writer.sh
sec() { awk -v s="## $2" '$0 == s { on = 1; next } on && /^## / { exit } on' "$1"; }
snap() { find .vid -type f | LC_ALL=C sort | while IFS= read -r f; do cksum "$f"; done; }
printf -- '- **D-005** the ingest module keeps each raw page for a week | why: replays | enforced: convention | applies-to: ingest\n' >> DECISIONS.md
g commit -qam 'a module decision'
snap > "$T/s0"
sh "$W" inputs S02 > "$T/o" 2> "$T/e" || fail 'inputs S02 failed on a step not started'
snap > "$T/s1"; cmp -s "$T/s0" "$T/s1" || fail "inputs wrote to .vid: $(diff "$T/s0" "$T/s1" | head -n 3)"
[ ! -e .vid/tw/log ] && [ ! -d .vid/tw/out ] || fail 'inputs made a record or a folder'
sec "$T/o" 'The step' | grep -q '^step S02 | name: new jobs only, each listed once | modules: ingest digest' || fail "the step's line is missing"
sec "$T/o" Rows | grep -q '^ROW-013 | behavior | ingest' || fail "a row's inventory line is missing"
sec "$T/o" Rows | grep -q '^ROW-012 ' || fail "ROW-012's line is missing"
sec "$T/o" Requirements | grep -q 'REQ-001' || fail 'the requirements are missing'
sec "$T/o" 'Decisions in full' | grep -q '^- \*\*D-001\*\*' || fail 'D-001, project-wide, is not in full'
sec "$T/o" 'Decisions as index lines' | grep -qx -- '- D-005: the ingest module keeps each raw page for a week | why: replays | enforced: convention | applies-to: ingest' || fail 'D-005, on a module alone, is not an index line'
sec "$T/o" Modules | grep -q '^| ingest | reading the feeds ' || fail 'the module table is missing'
sec "$T/o" "The plan's steps" | grep -q '^step S03 | name: the footer, unsubscribe and the mail provider | stage: 1 | modules: web mail | rows: ROW-006 ' || fail "the plan's steps are missing, or S03's stage"
sec "$T/o" Seams | grep -q '^seam | SEAM-001 ' || fail 'the seam lines are missing'
h0=$(sh "$W" inputs S02 --hash 2> "$T/e") || fail 'inputs --hash failed'
printf '%s\n' "$h0" | grep -qE '^[0-9a-f]{12}$' || fail "the fingerprint is not 12 hex digits: $h0"
[ "$(sh "$W" inputs S02 --hash)" = "$h0" ] || fail 'the fingerprint is not stable'
# S02's own settlement, naming its row: in full, left out of the fingerprint
printf -- '- **D-006** ROW-013 reads the feed twice within one minute | why: the readiness read | enforced: readiness S02 | applies-to: ROW-013 | origin: vid\n' >> DECISIONS.md
g commit -qam 'a readiness decision of S02'
sh "$W" inputs S02 > "$T/o" 2> "$T/e"; sec "$T/o" 'Decisions in full' | grep -q '^- \*\*D-006\*\*' || fail 'D-006, naming ROW-013, is not in full'
[ "$(sh "$W" inputs S02 --hash)" = "$h0" ] || fail "S02's own readiness decision changed its fingerprint"
# the mark a --replaces writes on a decision quoted in full: D-001 replaced by D-006
sed 's/^\(- \*\*D-001\*\* the mail provider is the one the owner named\) | why:/\1 | replaced-by: D-006 | why:/' DECISIONS.md > D.x && cat D.x > DECISIONS.md && rm D.x
g commit -qam 'D-001 replaced by D-006'
[ "$(sh "$W" inputs S02 --hash)" = "$h0" ] || fail 'a replaced-by: mark bringing in its own readiness decision changed the fingerprint'
# another step's settlement replacing a decision S02 quotes counts
printf -- '- **D-007** the mail provider is chosen per region | why: the readiness read | enforced: readiness S03 | applies-to: ROW-999 | origin: vid\n' >> DECISIONS.md
sed 's/replaced-by: D-006 |/replaced-by: D-006, D-007 |/' DECISIONS.md > D.x && cat D.x > DECISIONS.md && rm D.x
g commit -qam 'D-001 replaced by D-007 too'
h1=$(sh "$W" inputs S02 --hash); [ "$h1" != "$h0" ] || fail "another step's settlement replacing D-001 left the fingerprint"
# a row's line changed
sed 's/^\(ROW-013 | behavior | ingest | (process) | n\/a | Reading the same feed twice\)/\1 in a row/' INVENTORY.md > I.x && cat I.x > INVENTORY.md && rm I.x
grep -q 'Reading the same feed twice in a row' INVENTORY.md || fail 'the fixture could not change ROW-013'
g commit -qam 'ROW-013 changed'; tw_ratify 'Yes, publish it' || fail 'the changed row was not ratified'
[ "$(sh "$W" inputs S02 --hash)" != "$h1" ] || fail "a change to ROW-013's line left the fingerprint"
# a started step
tw_skel || fail 'the skeleton round failed'
sh "$W" inputs S01 > "$T/o" 2> "$T/e" || fail 'inputs S01 failed on a started step'
sec "$T/o" Rows | grep -q '^ROW-003 ' || fail "S01's rows are missing"
if sh "$W" inputs S99 > "$T/o" 2>&1; then fail 'an unknown step was read'; fi
echo 'writer-inputs: ok'
