#!/bin/sh
# Purpose: selftest case — readiness before a step's first ticket (FP-P3 R7.2), `plan.sh ready`, on the ticket writer's toy
# (fixtures/tw-toy.sh; step S03 holds SEAM-001, whose line holds `probe: owed`). Before a read S03 is `unread` with all its rows. A
# read naming a row of another step is refused by line and word, recording nothing. A read with a technical number, a technical
# contradiction naming a decision and an answer with RULE-001 resting on them, a product number and `modules | web mail digest`
# records them, and adds `seam SEAM-001 | probe: owed` and `modules | digest` itself. Each settle form is refused when its check
# fails. A readiness decision of S03's own (decisions.sh add) settles a finding and leaves the spec read, and so does one replacing
# D-004 with its mark; a question settlement waits (door or none refused until the owner answers), is open once the owner answers
# (none then accepted), is settled by a landed draft, after which the step is `unread spec`. A requirement changed alone makes it `unread spec`, and so does another step's settlement replacing a
# decision S03 quotes in full. A row's line changed makes it `unread <row>`; a modules-only plan change `unread step-line`. A seam
# finding settled by a plan whose prior step holds only the deploy-owed seam row is refused, and accepted once that row is placed
# `place: dev`. All settled and read again: `ready S03`; a contradiction of two lines of the architecture holds it until a decision settles it; `ready due` names the steps not started and not ready that may start, then the first 3 others. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "plan-ready: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/v"
sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'
RF=.vid/plan/ready
rdy() { RC=0; sh "$CHECKS/plan.sh" ready "$@" > "$T/out" 2>&1 || RC=$?; }
has() { grep -qxF -- "$1" "$T/out" || fail "plan.sh ready did not print '$1'"; }
hasnt() { ! grep -qF -- "$1" "$T/out" || fail "plan.sh ready printed '$1'"; }
add() { sh "$CHECKS/decisions.sh" add "$@" > "$T/add" 2>&1 || { cat "$T/add" >&2; fail "decisions.sh add $* failed"; }; sed -n 's/^decision //p' "$T/add"; }
change() { sh "$CHECKS/plan.sh" change other "$1" --trigger initial --expect 'the step is read again' > "$T/ch" 2>&1 || { cat "$T/ch" >&2; fail "plan.sh change failed: $1"; }; sed -n 's/.* decision=\([^ ]*\) .*/\1/p' "$T/ch"; }
commit() { g add -A && g commit -qm "$1" || fail "the commit '$1' failed"; }
# 1. no read: every row unread
rdy S03; [ "$RC" = 3 ] || fail "an unread step exited $RC, not 3"
grep -q '^unread ROW-006 .*SEAM-001' "$T/out" || fail 'S03 before its read is not unread with its rows'
# 2. a line naming a row of another step: refused, nothing recorded
printf 'number ROW-017 | technical | the page size\nmodules | web\n' > "$T/bad"
rdy S03 read "$T/bad"; [ "$RC" = 1 ] || fail "a line naming no row of the step was not refused (exit $RC)"
grep -q 'line 1: names no row of step S03 — number ROW-017' "$T/out" || fail 'the refusal does not name line 1 and its word'
[ ! -s "$RF" ] || fail 'a refused read recorded something'
# 3. the read
cat > "$T/r1" <<'R'
number ROW-019 | technical | the footer's text size
contradiction D-004 A-005 RULE-001 | technical | the footer's wording, plain words against the answer's form
number ROW-007 | product | how long the unsubscribe page keeps the address
modules | web mail digest
R
rdy S03 read "$T/r1"; [ "$RC" = 0 ] || fail "the read exited $RC"
grep -qE '^read S03 line=[0-9a-f]{12} spec=[0-9a-f]{12} ROW-006=[0-9a-f]{12},.*SEAM-001=[0-9a-f]{12}.* at=' "$RF" || fail "the read line is not as it should be: $(grep '^read' "$RF")"
grep -qxF 'finding S03 2 contradiction D-004 A-005 RULE-001 | technical | the footer'"'"'s wording, plain words against the answer'"'"'s form' "$RF" || fail 'the contradiction is not recorded'
grep -qxF 'finding S03 4 seam SEAM-001 | probe: owed' "$RF" || fail 'the seam finding was not added'
grep -qxF 'finding S03 5 modules | digest' "$RF" || fail 'the modules finding was not added'
rdy S03; has 'open 1 number ROW-019'; has 'open 4 seam SEAM-001'; has 'open 5 modules'; hasnt unread
# 4. each settle form refused when its check fails
for a in '1 decision D-001 chosen' '1 question own:9 asked' '1 door 7 landed' '1 plan 20990101T000000Z-x changed' '9 none no-such'; do
  set -- $a; rdy S03 settle "$@"; [ "$RC" = 1 ] || fail "settle $a was not refused (exit $RC)"; done
rdy S03 settle 1 none ''; [ "$RC" = 1 ] || fail 'a settlement with no words was not refused'
grep -q '^settled ' "$RF" && fail 'a refused settlement was recorded'
# 5. a readiness decision of the step's own: settled, the spec still read
D5=$(add S03 "the footer's text is 14 px" 'readable on a phone' ROW-019)
rdy S03 settle 1 decision "$D5" 'chosen for the step'; [ "$RC" = 0 ] || fail "settle 1 decision $D5 exited $RC"
rdy S03; hasnt 'open 1 '; hasnt 'unread spec'
# 6. a technical contradiction settled by a decision replacing D-004: its mark changes nothing read
D6=$(add S03 --replaces D-004 'footers name the support address as a link' 'one form for every footer' RULE-001)
grep -q '^- \*\*D-004\*\* .*replaced-by: '"$D6" DECISIONS.md || fail 'D-004 is not marked replaced'
rdy S03 settle 2 decision "$D6" 'the answer wins'; [ "$RC" = 0 ] || fail "settle 2 decision $D6 exited $RC"
rdy S03; hasnt 'open 2 '; hasnt 'unread spec'
# 7. a product number asked of the owner: waiting, open once answered, settled by a landed draft, then unread spec
mkdir -p .vid/decide/queue; printf '1\t2026-12-01T00:00:00Z\tROW-007\tHow long does the unsubscribe page keep the address?\n' > .vid/decide/queue/own
rdy S03 settle 3 question own:1 'asked of the owner'; [ "$RC" = 0 ] || fail "settle 3 question exited $RC"
rdy S03; has 'waiting 3 own:1'
cp "$RF" "$T/rf0"; rdy S03 settle 3 none 'settled before the answer'; [ "$RC" = 1 ] || fail "a finding asked of the owner was settled none before the answer (exit $RC)"
cmp -s "$RF" "$T/rf0" || fail 'a refused settlement before the answer recorded something'
rdy S03; has 'waiting 3 own:1'
printf '2026-12-01T01:00:00Z\town:1\ta day\towner\t-\n' >> .vid/decide/queue/answers
rdy S03; has 'open 3 number ROW-007'
cp "$RF" "$T/rf0"; rdy S03 settle 3 none 'the answer settles it'; [ "$RC" = 0 ] || fail "an answered question settled none exited $RC"; cp "$T/rf0" "$RF"
rdy S03 settle 3 decision "$D5" 'not this way'; [ "$RC" = 1 ] || fail 'an answered question settled by a decision was not refused'
awk '{ if ($0 ~ /^REQ-002 AMENDED \|/ && !d) { sub(/one-click unsubscribe/, "one-click unsubscribe kept for a day"); d = 1 } print }' PRD.md > "$T/p" && cat "$T/p" > PRD.md; commit 'the landing of draft 1'
printf 'land-landed draft=1 at=%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/metrics-events
rdy S03 settle 3 door 1 'the answer is in the spec'; [ "$RC" = 0 ] || fail "settle 3 door 1 exited $RC"
rdy S03; hasnt 'open 3 '; has 'unread spec'
# 8. read again (the same gaps found again are not added again): read
printf 'modules | web mail digest\n' > "$T/r2"
rdy S03 read "$T/r2"; [ "$RC" = 0 ] || fail "the second read exited $RC"
[ "$(grep -c '^finding S03 ' "$RF")" = 5 ] || fail 'a read again added a finding the step has'
rdy S03; hasnt unread; has 'open 4 seam SEAM-001'
# 9. a requirement changed alone
awk '{ if ($0 ~ /^REQ-012 \|/ && !d) { sub(/support/, "named support"); d = 1 } print }' PRD.md > "$T/p" && cat "$T/p" > PRD.md; commit 'REQ-012 reworded'
rdy S03; has 'unread spec'; hasnt 'unread ROW'
rdy S03 read "$T/r2"; rdy S03; hasnt unread
# 10. another step's settlement replacing a decision S03 quotes in full (D-001, project-wide)
add S02 --replaces D-001 'the mail provider is named in the settings' 'one place for it' ROW-001 > /dev/null
rdy S03; has 'unread spec'
rdy S03 read "$T/r2"; rdy S03; hasnt unread
# 11. a row's line changed
L7=$(grep '^ROW-007 |' INVENTORY.md | sed 's/with no sign-in/with no sign-in and no password/'); pt_set ROW-007 "$L7"; commit 'ROW-007 reworded'
rdy S03; has 'unread ROW-007'
rdy S03 read "$T/r2"; rdy S03; hasnt unread
# 12. a modules-only plan change: unread step-line; it settles the modules finding
pt_rs 's/^step S03 | name: the footer, unsubscribe and the mail provider | modules: web mail |/step S03 | name: the footer, unsubscribe and the mail provider | modules: web mail digest |/'
P1=$(change 'S03 changes the digest module too'); [ -n "$P1" ] || fail 'no decision id for the modules change'
rdy S03; has 'unread step-line'; hasnt 'unread ROW'
rdy S03 settle 5 plan "$P1" 'the step changes the digest module'; [ "$RC" = 0 ] || fail "settle 5 plan exited $RC"
# 13. a seam finding: a prior step holding only the deploy-owed seam row refused; placed place: dev, accepted
pt_rs 's/ HOS-004 SEAM-001 HOS-005 | lane: devagent/ HOS-004 HOS-005 | lane: devagent/'
pt_rs 's/| modules: web mail digest | builds-on: S01 |/| modules: web mail digest | builds-on: S01 S06 |/'
pt_rs '/^step S05 /a\
step S06 | name: the mail provider for real | modules: mail | builds-on: S01 | rows: SEAM-001 | lane: devagent'
P2=$(change 'the mail provider in a small step of its own'); [ -n "$P2" ] || fail 'no decision id for the seam step'
rdy S03 settle 4 plan "$P2" 'the seam goes first'; [ "$RC" = 1 ] || fail "a prior step holding only a deploy-owed seam row settled the seam finding (exit $RC)"
L1=$(grep '^seam | SEAM-001 |' INVENTORY.md); pt_set SEAM-001 "$L1 | place: dev"; commit 'SEAM-001 placed with the developers'
grep -q 'SEAM-001 .*place: dev' INVENTORY.md || fail 'the fixture did not place SEAM-001'
rdy S03 settle 4 plan "$P2" 'the seam goes first, tested at its head'; [ "$RC" = 0 ] || fail "a place: dev seam in the prior step did not settle the seam finding (exit $RC)"
# 14. everything settled, read again: ready
rdy S03 read "$T/r2"; rdy S03; [ "$RC" = 0 ] || fail "S03 is not ready: $(cat "$T/out")"; has 'ready S03'
# 14b. two lines of the architecture that disagree hold the step until a decision settles them
printf 'contradiction ARCHITECTURE ARCHITECTURE ROW-019 | technical | the web pages send the digest mail, and only the mail worker may\nmodules | web mail digest\n' > "$T/r3"
rdy S03 read "$T/r3"; [ "$RC" = 0 ] || fail "a read naming two lines of the architecture exited $RC"
KA=$(awk '$1 == "finding" { k = $3 } END { print k }' "$RF"); rdy S03; [ "$RC" = 3 ] || fail "S03 with an open architecture contradiction exited $RC, not 3"; has "open $KA contradiction ARCHITECTURE ARCHITECTURE ROW-019"
DA=$(add S03 'the mail worker alone sends the digest mail' 'one sender' ROW-019); rdy S03 settle "$KA" decision "$DA" 'one sender'; [ "$RC" = 0 ] || fail "settle $KA decision $DA exited $RC"
rdy S03; [ "$RC" = 0 ] || fail 'S03 is not ready once the architecture contradiction is settled'; has 'ready S03'
# 15. ready due: the steps not started and not ready that may start (S01), then the first 3 others
rdy due; [ "$RC" = 0 ] || fail "ready due exited $RC"
[ "$(cat "$T/out")" = "$(printf 'ready-due S01\nready-due S02\nready-due S04\nready-due S05')" ] || fail "ready due printed: $(cat "$T/out")"
exit 0
