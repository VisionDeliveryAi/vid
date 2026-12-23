#!/bin/sh
# Purpose: selftest case — the planner reads a journey with no `transitions:` as one row, as develop and every other reader do
# (checks/planner.sh), and the writer's fault line names the row itself (checks/writer.sh). On the ticket writer's toy (the planner's
# toy, fixtures/tw-toy.sh) with ROW-004's `transitions:` part removed: `planner.sh check` exits 0 with no `unread ROW-004`; `rows
# --short` lists ROW-004 once, marked journey, and no ROW-004-T1; the plan page notes "a journey with no transitions: graded as one
# row", and one whose transitions are numbered (1), (2) in words of its own; the skeleton's ticket (S01 holds ROW-004), written in GitHub auto, quotes it, and its fix ticket, red, reads
# `- ROW-004 (of the journey ROW-004): …` in its fault
# list, never an empty id. ROW-005, a journey with transitions, keeps its -T rows. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "planner-journey-one-row: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"
sed 's/^\(ROW-004 | journey | .* the next morning'"'"'s digest\.\) transitions: [^|]*|/\1 |/' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
grep -q '^ROW-004 | journey | ' INVENTORY.md && ! grep '^ROW-004 ' INVENTORY.md | grep -q 'transitions:' || fail 'the toy did not lose its transitions'
g commit -qam 'ROW-004, a journey written with no transitions'
RC=0; sh "$CHECKS/planner.sh" check > "$T/out" 2>&1 || RC=$?
! grep -q 'ROW-004' "$T/out" || fail 'planner.sh check flags the journey with no transitions'
[ "$RC" = 0 ] || fail "planner.sh check exited $RC"
sh "$CHECKS/planner.sh" rows --short > "$T/rows" 2> "$T/out" || fail 'rows failed'
[ "$(awk -F'\t' '$1 == "ROW-004"' "$T/rows" | grep -c .)" = 1 ] && [ "$(awk -F'\t' '$1 == "ROW-004" { print $7 }' "$T/rows")" = journey ] || { cp "$T/rows" "$T/out"; fail 'ROW-004 is not one row marked journey'; }
! awk -F'\t' '$1 ~ /^ROW-004-T/' "$T/rows" | grep -q . || fail 'ROW-004 gained -T rows'
awk -F'\t' '$1 == "ROW-005-T1"' "$T/rows" | grep -q . || fail 'ROW-005, a journey with transitions, lost its -T rows'
cp INVENTORY.md "$T/keep"; sed '/^ROW-004 | journey | /s/ | REQ-/ transitions: (1) a visitor saves; (2) the digest comes | REQ-/' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md; grep -q '^ROW-004 .* transitions: (1)' INVENTORY.md || fail 'the toy did not gain its numbers in brackets'
g commit -qam 'ROW-004, its transitions numbered in brackets'; tw_ratify 'Yes, publish it' || fail 'the plan with numbers in brackets was not ratified'
grep -qF 'ROW-004: a journey whose transitions are not numbered 1., 2., and so on: graded as one row' .vid/plan/PLAN-PAGE.md || fail 'the plan page does not say the transitions are not read'
cat "$T/keep" > INVENTORY.md; g commit -qam 'ROW-004, with no transitions again'
tw_ratify 'Yes, publish it' || fail 'the plan was not ratified again'
grep -qF 'a journey with no transitions: graded as one row' .vid/plan/PLAN-PAGE.md || fail 'the plan page does not note the journey with no transitions'
sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 && sh "$CHECKS/github.sh" tw-sync >> "$T/out" 2>&1 && tw_start S01 || fail 'the skeleton round could not begin'
F=$(sh "$CHECKS/writer.sh" write skeleton 2> "$T/out") || fail "the skeleton's ticket was not written"
grep -q '^> ROW-004 | journey | ' "$F" || { cp "$F" "$T/out"; fail "the skeleton's ticket does not quote ROW-004"; }
# a fix ticket for ROW-004, red: its fault line
for x in S02 S03 S04 S05; do printf 'step-start step=%s at=2026-11-09T09:00:00Z\n' $x >> .vid/metrics-events; done
tw_hand 'engines chromium firefox'; echo 'fix ROW-004 | ROW-004: the digest was not sent | close #9 of S04: req-9-p1c1-2 | stand-in: RM' >> .vid/tw/handed
F=$(sh "$CHECKS/writer.sh" write fix ROW-004 2> "$T/out") || fail "ROW-004's fix ticket was not written"; cp "$F" "$T/out"
grep -q '^- ROW-004 (of the journey ROW-004): ' "$F" || fail 'the fault line does not name ROW-004 itself'
! grep -q '^-  (of the journey' "$F" || fail 'a fault line names an empty id'
exit 0
