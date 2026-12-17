#!/bin/sh
# Purpose: selftest case — a re-plan is refused only on a flag it adds (P9-4), in GitHub manual. A copy of checks/ stands for a refresh
# that brings a new court, its planner.sh flagging ten rows of the plan ratified before it. On the form fixture's toy, S02 posted, ROW-021
# added and committed: the analysis of a candidate putting it in a new step is proposed, its warnings naming the plan `flagged`
# before this change, and the page saying so; a candidate leaving ROW-021 in no step is refused on it alone. The proposal applies
# in the owner's words, the flags let through kept in .vid/plan/ratified-flags and the gate open. A test the team then adds to #S02's issue
# goes in at the owner's yes and the ticket is amended. A flag a later commit of PLAN.md brings (its `standing work` line gone) is none the plan
# had: the next candidate is refused on it and on the rule that line named, alone. Env: CHECKS.
# selftest-reads: the whole tree — a copy of every script of checks/, with one court added
# selftest-limit: 1800 s
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "replan-flags-before: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N2=$FM_N
mkdir "$T/ck"; for f in "$CHECKS"/* ; do [ "$(basename "$f")" = selftest ] || cp -R "$f" "$T/ck/"; done
awk '{ print } index($0, "mv \"$T/fl0\" \"$T/flags\"") { n++; print "  awk -F\"\\t\" \047$1 ~ /^ROW-00[0-9]+$/ { print \"newcourt \" $1 \" — the new court flags ten rows\" }\047 \"$T/rows\" >> \"$T/flags\"" } END { exit n != 1 }' "$CHECKS/planner.sh" > "$T/x" && cat "$T/x" > "$T/ck/planner.sh" || fail 'planner.sh holds no one place for the new court'
CHECKS=$T/ck; export CHECKS; run() { RC=0; sh "$@" > "$T/out" 2>&1 || RC=$?; }
awk '{ print } /^ROW-020 / && !d { print "ROW-021 | behavior | REQ-001 | anonymous | n/a | A saved search shows the day its last digest went out. Fails if a saved search shows no day. | REQ-001 | owed: spec-only — first stage | origin: REQ-001"; d = 1 }' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
g commit -qam 'ROW-021 landed'; run "$CHECKS/next.sh" read; [ "$RC" = 0 ] || fail 'next.sh read failed'
run "$CHECKS/planner.sh" ratified; [ "$RC" = 1 ] || fail "the new court does not shut the gate before the re-plan ($RC)"
blk() { awk '/^## The plan/ { s = 1; next } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b' .vid/RUN-STATE.md; }
# cand <folder>: a candidate there, its block from stdin
cand() { mkdir -p "$1"; cat > "$1/block"; printf 'S06\tscope-change\tcommit:%s\tROW-021 is built and tested in a step of its own\n' "$(git rev-parse --short HEAD)" > "$1/changes"
  printf 'trigger\tnot-taken #%s\tthe team takes it in its own time; no plan change helps it\n' "$N2" > "$1/left"; printf 'none\n' > "$1/review"; pt_placed "$1/placement"; }
blk | cand "$T/nostep"; : > "$T/nostep/changes"; run "$CHECKS/replan.sh" check "$T/nostep/block"
[ "$RC" = 1 ] && [ "$(grep -c '^rule-' "$T/out")" = 1 ] && grep -q '^rule-1 ROW-021 — in no step' "$T/out" || fail "a new test in no step is not refused on it alone ($RC)"
blk | sed -e '/^step S05 /{p;s/.*/step S06 | name: the day of the last digest | modules: digest | builds-on: S02 | rows: ROW-021 | lane: devagent/;}' -e '/^needs ROW-017 /{p;s/.*/needs ROW-021 | -/;}' | cand "$T/c"
run "$CHECKS/replan.sh" analyse --candidate "$T/c"; [ "$RC" = 0 ] || fail "a candidate adding no flag was refused ($RC)"
grep -q "^flagged${TB}plan${TB}[0-9]* flag(s) .*newcourt ROW-00" .vid/next/proposal/warnings || { cp .vid/next/proposal/warnings "$T/out" 2>/dev/null; fail "the proposal's warnings do not say the plan was flagged before"; }
grep -q 'The plan was flagged before this change, which adds none: newcourt .*ROW-00.* and [0-9]* more' .vid/next/proposal/REPLAN-PAGE.md && grep -q 'The plan was flagged before this change, which adds none: ' .vid/pages/REPLAN-PAGE.html || fail 'the page does not say the plan was flagged before'
run "$CHECKS/replan.sh" apply --review "$T/rv0" --words 'Yes, apply it'; [ "$RC" != 0 ] || fail 'an apply with no review file was taken'
printf 'none\n' > "$T/rv0"; run "$CHECKS/replan.sh" apply --review "$T/rv0" --words 'Yes, apply it'; [ "$RC" = 0 ] || fail "the apply of a proposal adding no flag was refused ($RC)"
[ "$(cat .vid/tw/applied)" = "$(git rev-parse HEAD)" ] && grep -q '^newcourt ROW-00' .vid/plan/ratified-flags || fail 'the apply did not keep the flags it let through'
run "$CHECKS/planner.sh" ratified; [ "$RC" = 0 ] && grep -q '^flagged before: ' "$T/out" || fail "after the apply the gate is shut ($RC)"
# a test the team adds
printf 'Also ROW-002, the team adds it.\n' >> "$FAKEGH/issues/$N2/body"; am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail 'next.sh read or changes failed'; }
RC=0; CLAUDE_CODE_SESSION_ID=owner-t sh "$CHECKS/team-change.sh" "$N2" ROW-002 yes "Yes, take ROW-002 into #$N2" > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -q "^amended $N2 .*added=ROW-002" .vid/tw/log || fail "the team's test was refused under the old flags, or its ticket not amended ($RC)"
run "$CHECKS/planner.sh" ratified; [ "$RC" = 0 ] || fail "after the team's change the gate is shut ($RC)"
# PLAN.md changed since the ratification
grep -v '^standing work ' PLAN.md > "$T/pm"; ! cmp -s "$T/pm" PLAN.md || fail 'PLAN.md has no standing work line'; cat "$T/pm" > PLAN.md; g commit -qam 'PLAN.md without its standing work'
blk | cand "$T/pl"; : > "$T/pl/changes"; run "$CHECKS/replan.sh" check "$T/pl/block"
[ "$RC" = 1 ] && [ "$(grep -c '^rule-' "$T/out")" = 2 ] && grep -q '^rule-1 work — standing' "$T/out" && grep -q '^rule-1 RULE-005 — form' "$T/out" || fail "the flags PLAN.md's later commit brings are not refused, alone ($RC)"
exit 0
