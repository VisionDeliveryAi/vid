#!/bin/sh
# Purpose: selftest case — a word holding a slash is a file path only when it is not the product's own word. On TW's toy, with
# "A/B" in PRD.md and a route (/api/v1/products) in an S02 row's text: S02 renamed "Alert attribution and A/B tests" is written
# and passes `writer.sh check`, its title and its step's name: included, and a test lesson naming the route (the row the ticket
# quotes holds it) is in its Test lessons. A slash word in a ratified line the ticket quotes (a planted decision) passes in TW's
# own words beside it, and is refused once that line is gone; the product's words in typographic quotes pass. Still refused in
# TW's own words: a slash word in no quoted line, PRD.md or INVENTORY.md (src/app; C/D in the title; /api/v1/productsé, a letter
# longer than the route; db/migrations, which only the plan's quoted shared: line holds; web/kit, which only a planner's
# quoted row holds), and the five words the older check
# refuses (db/move.sql, web/app.py, notes.txt, app/limits.py, web/mail.py). Env: CHECKS.
# selftest-reads: its fixture alone — TW's toy, built in a scratch folder
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "tw-slash-words: $*" >&2; cat "$T/out" "$T/werr" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; W=$CHECKS/writer.sh; GS=$CHECKS/github.sh
tw_skel || fail 'the skeleton round failed'
# the product's own words: "A/B" in PRD.md's prose, a route in ROW-001's text
printf '\nThe alert wording is chosen by A/B tests.\n' >> PRD.md
sed 's#^\(ROW-001 | behavior | REQ-001 | anonymous | n/a | Each saved search gets one digest a day\)#\1, read from /api/v1/products#' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
grep -q '^ROW-001 .*/api/v1/products' INVENTORY.md || fail 'the route was not planted in ROW-001'
g commit -qam 'A/B and a route'
pt_rs 's/^\(step S02 | name: \)new jobs only, each listed once/\1Alert attribution and A\/B tests/'
sh "$CHECKS/plan.sh" change other 'S02 renamed' --trigger initial --expect 'S02 named' > "$T/out" 2>&1 || fail 'the rename was refused'
tw_ratify 'Yes, the renamed step' || fail 'the renamed plan was not ratified'
sh "$GS" spec-export > "$T/out" 2>&1 || fail 'the export failed'
tw_hand 'lesson ROW-001 | the route /api/v1/products answers slowly under load'
tw_start S02 || fail 'S02 was refused'
F=$(sh "$W" write step S02 2> "$T/werr") || { cp "$T/werr" "$T/out"; fail 'the ticket of a step named with the product word A/B, with a lesson naming the route, was refused'; }
grep -qx '# Step ticket S02: Alert attribution and A/B tests' "$F" || fail 'the title does not name the step as renamed'
grep -q '^- the route /api/v1/products answers slowly under load (ROW-001)$' "$F" || fail 'the lesson is not in the Test lessons'
ck() { RC=0; sh "$W" check "$1" > "$T/out" 2>&1 || RC=$?; }
has() { grep -qF -- "$1" "$T/out" || fail "not refused: $1"; }
ck "$F"; [ "$RC" = 0 ] || fail 'the written ticket was refused by check'
# TW's own words: a planted History line
plant() { awk -v l="$2" '{ print } $0 == "## History" { getline; print; print l }' "$1" > "$T/p.md"; cp "${F%.md}.meta" "$T/p.meta"; ck "$T/p.md"; }
plant "$F" '- the source sits in src/app'; [ "$RC" = 1 ] || fail 'src/app, in no quoted line, PRD.md or INVENTORY.md, passed'; has 'a file path — src/app'
plant "$F" '- see db/move.sql, web/app.py, notes.txt, app/limits.py and web/mail.py'; [ "$RC" = 1 ] || fail 'the older refused words passed'
for x in db/move.sql web/app.py notes.txt app/limits.py web/mail.py; do has "a file path — $x"; done
plant "$F" '- the A/B tests and /api/v1/products, as the spec says'; [ "$RC" = 0 ] || fail 'the product words were refused in TW'"'"'s own words'
plant "$F" '- the “A/B” tests and «/api/v1/products» stand'; [ "$RC" = 0 ] || fail 'the product words in typographic quotes were refused'
plant "$F" '- the route /api/v1/productsé stands'; [ "$RC" = 1 ] || fail 'a slash word one letter longer than the product'"'"'s own passed'; has 'a file path — /api/v1/productsé'
# the plan's shared: line names paths, never the product's words
grep -q '^> shared: ' "$F" || fail 'the ticket quotes no shared: line'
sed 's#^> shared: .*#& db/migrations#' "$F" > "$T/s.md"; plant "$T/s.md" '- the db/migrations step is slow'; [ "$RC" = 1 ] || fail 'a slash word the shared: line alone holds passed'; has 'a file path — db/migrations'
# a planner's row, quoted, is no product line: its slash word stays refused in TW's own words
awk '{ print } $0 == "## Rows a ruling reached" { getline; print; print "> ROW-099 | behavior | REQ-001 | anonymous | n/a | the kit at web/kit answers | origin: plan" }' "$F" > "$T/r.md"
grep -q '^> ROW-099 ' "$T/r.md" || fail 'the planner row was not planted'
plant "$T/r.md" '- the web/kit answers slowly'; k=$(grep -n '^- the web/kit answers slowly$' "$T/p.md" | cut -d: -f1)
grep -q "line $k: a file path — web/kit" "$T/out" || fail "web/kit, held by a planner's quoted row alone, passed in TW's words"
# a ratified line the ticket quotes: a planted decision holding in/out
awk '{ print } $0 == "## Decisions" { getline; print; print "> - **D-009** the export keeps the in/out term | why: the self-test | enforced: convention" }' "$F" > "$T/q.md"
grep -q '^> - \*\*D-009\*\*' "$T/q.md" || fail 'the decision was not planted'
plant "$T/q.md" '- the in/out term stands'; [ "$RC" = 0 ] || fail 'a slash word a quoted decision holds was refused'
plant "$F" '- the in/out term stands'; [ "$RC" = 1 ] || fail 'in/out passed with no quoted line holding it'; has 'a file path — in/out'
# the title and the step's name:, RM's words: a slash word the spec does not hold, though the quoted step line holds it too
sed 's#A/B tests#C/D tests#g' "$F" > "$T/p.md"; ck "$T/p.md"; [ "$RC" = 1 ] || fail 'a step named with C/D passed'
[ "$(grep -c 'a file path — C/D' "$T/out")" = 2 ] || fail "the title and the step's name were not each refused for C/D"
exit 0
