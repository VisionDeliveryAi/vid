#!/bin/sh
# Purpose: selftest case — "How could this still be broken?" is asked twice of every requirement, and an answer of nothing is an answer (docs/specs/REQUIRED-STEPS-SPEC.md, rule 4). On a toy init
# convicts unless `notes --ask <which>` prints every requirement in force; `notes --asked` is refused, naming the item, while one has neither a new line of NOTES.md nor a place in the call, takes
# a call that finds nothing anywhere, and keeps apart, in .vid/asked and in what it prints, what was not asked, a new idea and nothing new; unless pause 2 needs the first asking and a new test list
# the second; an item added or reworded later is asked alone; a line of the list that names no item answers for none; for the tests only a line written since counts; with no `detail:` nothing is asked
# and nothing refused, nor in an init begun by an older ViD. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID CLAUDECODE CODEX_THREAD_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); T=$(cd "$T" && pwd -P); trap 'rm -rf "$T"' EXIT
HOME="$T/home"; mkdir -p "$HOME"; export HOME
fail() { echo "asked-twice: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/required.sh"
notes() { RC=0; sh "$CHECKS/inventory.sh" notes "$@" > "$T/out" 2>&1 || RC=$?; }
rq_toy "$T/toy"; mkdir "$T/x"; mv INVENTORY.md OVERVIEW.md "$T/x/"; asked nothing 2>/dev/null || :; rm -f .vid/asked
notes --asked requirements REQ-001; [ "$RC" = 1 ] && grep -q 'was not put yet' "$T/out" || fail 'closed before it was asked'
notes --ask requirements; [ "$RC" = 0 ] || fail 'the asking'; I=$(awk '/^(REQ|INV)-/ { print $1 }' "$T/out"); n=$(echo "$I" | wc -l | tr -d ' '); [ "$n" -ge 8 ] && grep -q '^REQ-001 | .*fail-if:' "$T/out" && grep -q 'as good as an idea' "$T/out" || fail 'the items are not printed'
brief contract-lens; brief thesis-red-team; reply; lens --ready pause-2; [ "$RC" = 1 ] && grep -q "not asked of $n of $n requirements" "$T/out" || fail 'pause 2 without it'
echo 'N-5 | - | an idea about nothing in particular -> nothing | score: small/small' >> NOTES.md
notes --asked requirements; [ "$RC" = 1 ] && grep -q ': REQ-003 ' "$T/out" && ! grep -q 'REQ-001' "$T/out" && ! grep -q '^requirements' .vid/asked || fail 'an item with no word about it'
notes --asked requirements REQ-777 $I; [ "$RC" = 1 ] && grep -q 'REQ-777 is no requirement' "$T/out" || fail 'an id that is none'
notes --asked requirements $I; [ "$RC" = 0 ] && grep -q "asked of $n: a new idea for 2, nothing new for $((n - 2))" "$T/out" || fail 'finding nothing is refused, or looks like an idea'
[ "$(grep -c '^requirements	.*	nothing	' .vid/asked)" = $((n - 2)) ] && [ "$(grep -c '^requirements	.*	note	' .vid/asked)" = 2 ] || fail 'the record'
lens --ready pause-2; ! grep -q 'still be broken' "$T/out" || fail 'asked, and asked again'
# reworded: that one alone, and an old line does not answer for it
sed 's/^REQ-001 \(.*\)fail-if:/REQ-001 \1fail-if: (0) it never comes;/' PRD.md > "$T/p"; cat "$T/p" > PRD.md; lens --ready pause-2; grep -q 'not asked of 1 of .*: REQ-001\.' "$T/out" || fail 'a reworded requirement'
notes --ask requirements; [ "$(grep -c '^REQ-' "$T/out")" = 1 ] || fail 'more than the reworded one'; notes --asked requirements; [ "$RC" = 1 ] && grep -q ': REQ-001\.' "$T/out" || fail 'an old line answers for new words'; notes --asked requirements REQ-001; [ "$RC" = 0 ] || fail 'the reworded one'
# the tests: the second asking, by lines written since
upto pause-3; mv "$T/x/INVENTORY.md" .; lens --ready tests; [ "$RC" = 1 ] && grep -q "not asked of $n of $n requirements (at the making of the tests)" "$T/out" || fail 'tests made without the second asking'
notes --ask tests; notes --ask tests; notes --asked tests $(echo "$I" | sed '/REQ-00[12]$/d'); [ "$RC" = 1 ] && grep -q ': REQ-001 REQ-002\.' "$T/out" || fail 'the old lines answer for the second asking'
printf 'N-6 | REQ-001 | the clock jumps -> it comes once | score: small/small | end: none: left out, small\n' >> NOTES.md; notes --ask tests; notes --asked tests $(echo "$I" | sed '/REQ-001$/d'); [ "$RC" = 0 ] && grep -q 'a new idea for 1,' "$T/out" || fail 'a line written since'
notes --ask tests; grep -q 'nothing to ask' "$T/out" || fail 'asked again for nothing'; upto tests
# whom it reaches
rm .vid/asked; cp PRD.md "$T/pd"; grep -v '^detail:' "$T/pd" > PRD.md; lens --ready tests; ! grep -q 'still be broken' "$T/out" || fail 'no detail:'; notes --ask tests; [ "$RC" = 0 ] && grep -q 'nothing to ask' "$T/out" || fail 'no detail:, the asking'; cat "$T/pd" > PRD.md
sed 's/ readings=1//' .vid/metrics-events > "$T/e"; cat "$T/e" > .vid/metrics-events; lens --ready tests; ! grep -q 'still be broken' "$T/out" || fail 'an older init'
exit 0
