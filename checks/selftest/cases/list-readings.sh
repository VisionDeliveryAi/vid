#!/bin/sh
# Purpose: selftest case — the readings that come before the owner's yes to the test list can not be left out (docs/specs/SPEC-DEPTH-SPEC.md).
# On the planner's toy with an open init, `detail:` and a NOTES.md, convicts unless `inventory.sh lens --ready` refuses, and names what to do, while a line of
# the list that ends at a row is in no comparison report, a row, an attack or a rule in no kept report, the checklist unread or the table pass not run; a report
# whose first line does not say what was read, or gives a range, counts for nothing and is named; a row or a checklist line added later refuses, a reworded row
# does not; a record of an older ViD counts as unread; with no `detail:`, no open init, or both files in HEAD nothing is asked. While it refuses, face.sh writes no
# sitting `tests`, `tests-review` or `product` and takes the waiting one away, also where the map has passed the stop, and pages.sh makes no page of the list, in `for 8` and in
# the book. Under the real hook the spec commit is refused by list-readings, and goes in once the readings are done. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); T=$(cd "$T" && pwd -P); trap 'rm -rf "$T"' EXIT
HOME="$T/home"; mkdir -p "$HOME"; export HOME
fail() { echo "list-readings: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/planner-toy.sh"
. "$CHECKS/selftest/fixtures/spec-only.sh"
R=.vid/reviews
lens() { RC=0; sh "$CHECKS/inventory.sh" lens "$@" > "$T/out" 2>&1 || RC=$?; }
no() { lens --ready; [ "$RC" = 1 ] && grep -qF "$1" "$T/out" || fail "$2: not refused with '$1' (rc $RC)"; }
yes_() { lens --ready; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail "$1: refused (rc $RC)"; }
law() { awk '/^```vid-inventory/ { b = 1; next } /^```/ { b = 0 } b && NF' INVENTORY.md | awk -F' *[|] *' '{ id = ($1 ~ /^[A-Z]+-[0-9]+$/) ? $1 : $2 } id ~ /^(ROW|HOS|RULE)-/ { print id }'; }
rep() { f=$1; shift; mkdir -p $R; printf '%s\n' "$@" > "$R/$f"; }

pt_toy "$T/toy"; rm -rf .git; git init -q; mkdir -p .vid
cp .vid/metrics-events "$T/ev" 2>/dev/null || : > "$T/ev"; echo 'stage name=init state=start session=x at=2026-01-01T00:00:00Z' > .vid/metrics-events
awk '/^## / && !d { print "detail: normal"; print ""; d = 1 } { print }' PRD.md > "$T/p" && cat "$T/p" > PRD.md
cat > NOTES.md <<'N'
N-1 | REQ-001 | a job was sent yesterday -> it is not sent again | score: serious/serious | end: ROW-001
N-2 | REQ-002 | the link is clicked twice -> nothing more happens | score: serious/serious | end: ROW-014 [1], HOS-002
N-3 | REQ-001 | a small matter -> a small thing | score: small/small | end: none: left out, small
N-5 | REQ-001 | the footer is odd -> it is seen | score: small/small | end: Look at the footer, as ROW-001 has it
N-4 | REQ-002 | the same again -> the same | score: serious/serious | end: HOS-002, none: repeats [1]
N
n=$(law | wc -l | tr -d ' ')
no "$n of $n rows, attacks and rules no reader has read" 'nothing read'; grep -q '3 of 3 lines of NOTES.md in no report: N-1 to N-2, N-4\.' "$T/out" || fail 'the lines nobody compared'
grep -q 'batch `table`' "$T/out" && grep -q 'lines of the grading checklist no reader has read' "$T/out" && grep -q 'Say to the owner, .*"The test list is not ready for you yet: ' "$T/out" || fail 'the whole of what is missing is not said'

# the comparison: by its lines, whatever the file's reader is called; one report of two is not enough
rep merge-review-2026-01-01-1-r1-codex.md 'read: N-1' none; no 'of 3 lines of NOTES.md in no report: N-2, N-4.' 'one comparison report of two'
rep merge-review-2026-01-01-2-r1-agent.md '# Merge review' 'read: N-2 N-4'; no 'count for nothing, for their first line does not say what was read (`read: N-1 N-2 …`): merge-review-2026-01-01-2-r1-agent.md' 'a report that begins with something else'
rep merge-review-2026-01-01-2-r1-agent.md '' 'read: N-2, N-04' none; lens --ready; grep -q NOTES.md "$T/out" && fail 'both comparisons are there and lines are missing'

# the strength pass: what each report names, no more
lens --read; [ "$RC" != 0 ] && [ ! -f $R/strength-read ] || fail '--read with no report was taken'
lens --read ROW-001; [ "$RC" != 0 ] && [ ! -f $R/strength-read ] || fail '--read with an id was taken'
A=$(law | awk 'NR % 2' | paste -sd ' ' -); B=$(law | awk 'NR % 2 == 0' | paste -sd ' ' -)
rep strength-1.md "read: $A checklist" 'a finding'; rep strength-2.md 'read: ROW-001 to ROW-020'; rep strength-t.md 'read: table' 'none'
no "are not kept yet" 'reports not kept'; grep -q "strength-1.md $R/strength-t.md" "$T/out" || fail 'the reports not kept are not named'
lens --read $R/strength-1.md $R/strength-2.md $R/strength-t.md; [ "$RC" = 1 ] && grep -q 'strength-2.md counts for nothing' "$T/out" || fail 'a range was taken'
h=$(echo "$B" | wc -w | tr -d ' '); no "$h of $n rows, attacks and rules no reader has read" 'half read'; grep -q 'grading checklist no reader\|batch .table' "$T/out" && fail 'the checklist or the table pass is asked again'
grep -q 'ask that reader for the line' "$T/out" && grep -q 'strength-2.md' "$T/out" || fail 'the way on for a report without its line'
rep strength-2.md "read: $B"; lens --read $R/strength-2.md; [ "$RC" = 0 ] || fail 'the second batch'; yes_ 'all read'
lens; [ ! -s "$T/out" ] || fail 'all read and rows still listed'

# later: a reworded row is listed and refuses nothing, also not after the same report is handed again; an added row, an added checklist line refuse
cp INVENTORY.md "$T/inv"; cp GRADING-CHECKLIST.md "$T/gc"
sed '/^ROW-012 /s/Fails if/Fails at once if/' "$T/inv" > INVENTORY.md; yes_ 'a row reworded'; lens; [ "$(cat "$T/out")" = ROW-012 ] || fail 'a reworded row is not listed'
lens --read $R/strength-1.md $R/strength-2.md; lens; [ "$(cat "$T/out")" = ROW-012 ] || fail 'a report kept before was taken again for new words'
sed 's/^ROW-012 .*/&\
ROW-099 | behavior | REQ-001 | anonymous | n\/a | Another thing. Fails if it is not. | REQ-001 | owed: spec-only — first stage | origin: REQ-001/' "$T/inv" > INVENTORY.md; no '1 of '"$((n + 1))"' rows, attacks and rules no reader has read: ROW-099.' 'a row added after the last reading'
cat "$T/inv" > INVENTORY.md; printf -- '- **New.** Look at\tthe footer.\n' >> GRADING-CHECKLIST.md; no '"**New.** Look at the footer."' 'a checklist line added'
rep strength-3.md 'read: checklist'; lens --read $R/strength-3.md; yes_ 'a checklist line with a tab, read'; cat "$T/gc" > GRADING-CHECKLIST.md; yes_ 'as it was'

# an older ViD's record says nothing of who read what; and where nothing is asked
cp $R/strength-read "$T/sr"; grep -v '^read-by' "$T/sr" > $R/strength-read; no "$n of $n rows, attacks and rules no reader has read" "an older ViD's record"; lens; [ ! -s "$T/out" ] || fail "an older ViD's record is not read by lens"
echo 'stage name=init state=end at=2026-01-01T01:00:00Z' >> .vid/metrics-events; yes_ 'no open init'; sed -i.b '$d' .vid/metrics-events
cp "$T/sr" $R/strength-read; mkdir "$T/m"; mv $R/merge-review* "$T/m"; no 'NOTES.md in no report' 'no comparison'; cp PRD.md "$T/pd"; grep -v '^detail:' "$T/pd" > PRD.md; yes_ 'no detail:'; cat "$T/pd" > PRD.md

# no sitting, no page: the comparison is missing here
CLAUDE_CODE_SESSION_ID=sess-A; export CLAUDE_CODE_SESSION_ID
mkdir -p .vid/face; printf '{"format":2,"sitting":"tests","stop":8,"session":"sess-A","state":"waiting"}\n' > .vid/face/sitting.json
[ -z "$(sh "$CHECKS/face.sh" waiting 2>/dev/null)" ] || fail 'the sitting that waits is still given to the pages'
for s in tests tests-review product; do RC=0; echo 'empty look' | sh "$CHECKS/face.sh" write $s - > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q 'NOTES.md in no report' "$T/out" && ! grep -q 'ask in the chat$' "$T/out" && [ ! -f .vid/face/sitting.json ] || fail "the sitting $s"; done
printf '{"format":2,"sitting":"tests","stop":8,"session":"sess-A","state":"waiting"}\n' > .vid/face/sitting.json; : > .vid/face/page.html
sh "$CHECKS/face.sh" write product /dev/null > "$T/out" 2>&1 || :; [ ! -f .vid/face/sitting.json ] && [ ! -f .vid/face/page.html ] || fail 'another sitting that asks for the list stays, or its page'
mkdir -p .vid/pages; : > .vid/pages/TESTS.html
for a in tests 'for 8' book all; do set -- $a; sh "$CHECKS/pages.sh" "$@" > "$T/out" 2>&1 || fail "pages.sh $a failed"
  [ ! -f .vid/pages/TESTS.html ] && ! grep -rq 'asked to approve it' .vid/pages || fail "pages.sh $a shows the list"; done
mv "$T/m"/* $R/; yes_ 'the comparison back'; sh "$CHECKS/pages.sh" tests > "$T/out" 2>&1; grep -q 'asked to approve it' .vid/pages/TESTS.md || fail 'all read, and no page of the list'

# the hook: the spec commit, and after it nothing is asked
unset CLAUDE_CODE_SESSION_ID; so_tree "$T/r"; mkdir -p .vid; echo 'stage name=init state=start session=x at=2026-01-01T00:00:00Z' > .vid/metrics-events
if so_commit 'the spec' > "$T/out" 2>&1; then fail 'the spec commit went in with nothing read'; fi
tail -n 1 .vid/hook-times | grep -q ' by=list-readings' && grep -q 'no reader has read' "$T/out" || fail 'not refused by list-readings'
rep strength-1.md "read: $(law | paste -sd ' ' -) checklist"; rep strength-t.md 'read: table'; sh checks/inventory.sh lens --read $R/strength-*.md > "$T/out" 2>&1 || fail 'the readings are not kept'
so_commit 'the spec' > "$T/out" 2>&1 || fail 'the spec commit with every reading done'
rm -rf $R; yes_ 'after the spec commit'
exit 0
