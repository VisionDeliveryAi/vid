#!/bin/sh
# Purpose: selftest case — no reading ViD's method requires can be left out of an init (docs/specs/REQUIRED-STEPS-SPEC.md, rule 1). On a toy init whose start event has `readings=1`, convicts
# unless `inventory.sh lens --ready <place>` asks, at each place and at every later one, for each reading of the table that has no report, was read short of one file, or has nothing under its first
# line; a report no brief issued counts for nothing; a dead reader and one that returned half have a way on; a test whose words changed is read again after rounds 1 and 2 and only listed after 3,
# and once more after a ruling of the owner's; what was changed after its last reading (docs/specs/REVIEW-END-SPEC.md) is named, uncut, at exit 0, and one with the words last read is not; an idea meets
# the same limit in the comparison, no harm and no case does; the comparison comes first until both passes have begun, then after the strength pass; a replaced reader is not waited for; findings with no row in PRD.md stop the next place; PRD.md approved before init: nothing up to pause 3; an init begun by an older ViD, or none, is
# asked nothing new; each pass file of the skills stands in the table. face.sh writes no sitting, pages.sh no plans, the hook takes no commit, event.sh no end meanwhile. Env: CHECKS.
# selftest-reads: the whole tree — each pass file of the skills, held against the table of readings
set -eu
unset CLAUDE_CODE_SESSION_ID CLAUDECODE CODEX_THREAD_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); T=$(cd "$T" && pwd -P); trap 'rm -rf "$T"' EXIT
HOME="$T/home"; mkdir -p "$HOME"; export HOME
fail() { echo "required-readings: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/required.sh"
no() { _p=$1; _w=$2; shift 2; lens --ready "$_p"; [ "$RC" = 1 ] && grep -qF "$_w" "$T/out" && grep -q 'Next: ' "$T/out" || fail "$*: $_p not refused with '$_w' (rc $RC)"; }
ok() { lens --ready "$1"; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail "$2: $1 refused, or something is named (rc $RC)"; }
past() { lens --ready "$1"; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = "Changed after the last reading and not read again: $2. No further reading is asked; the sitting gives the owner the count." ] || fail "$3: $1 does not name $2 (rc $RC)"; }
out() { [ "$(sed -n 's/^Its readers that have not returned: \(.*\)\. Wait for them.*/\1/p' "$T/out")" = "$1" ] || fail "$2: not these alone are waited for: $1"; }

# the table names every pass file, each at its own skill
for f in "$CHECKS"/../skills/vid-create-prd/passes/*.md "$CHECKS"/../skills/vid-test-inventory/passes/*.md "$CHECKS"/../skills/vid-design/passes/*.md; do [ -f "$f" ] || continue
  b=$(basename "$f" .md); d=$(basename "$(dirname "$(dirname "$f")")"); sh "$CHECKS/readings.sh" passes | awk -F'\t' -v b="$b" -v d="$d" '$1 == b && $6 == d { f = 1 } END { exit !f }' || fail "the pass file $d/passes/$b.md is not in the table of readings.sh"; done

rq_toy "$T/toy"; mkdir -p design/screens; printf '<!-- @screen P01 state=empty reqs=REQ-001 --><div>Hello</div>' > 'design/screens/P01 Home.dc.html'
mkdir "$T/later"; mv INVENTORY.md OVERVIEW.md "$T/later/"
# each reading without its report, at its own place and at a later one
no pause-1 'the reading contract-lens has not run' 'nothing read'; grep -q 'After it: thesis-red-team' "$T/out" && grep -q 'Say to the owner' "$T/out" || fail 'the rest, or the sentence for the owner, is missing'
brief contract-lens; newest() { N=$(tail -n 1 .vid/readings/issued | cut -f7); F=.vid/reviews/$(tail -n 1 .vid/readings/issued | cut -f1); }
newest; a=$N; printf 'read:%s\nnone\n' "$(held "$a/held-3")" > "$F"; no pause-1 'has 1 whole reports of the 3' 'the newest of three back'; out "$a-1-r1-agent.md $a-2-r1-agent.md" 'three experts, one back'
brief contract-lens; newest; no pause-1 'has 1 whole reports of the 3' 'two replaced by three'; out "$N-2-r1-agent.md $N-3-r1-agent.md" 'two are missing, five are out'; reply; no pause-1 'thesis-red-team has not run' 'no red-team'; no pause-2 'notes --ask requirements' 'the question'; asked requirements; no pause-2 'thesis-red-team has not run' 'an earlier place'; upto pause-1; ok pause-1 'pause 1 read'
for p in harm-reader completeness-audit choice-reader; do no pause-2 "the reading $p has not run" "no $p"; brief $p; reply; done; ok pause-2 'pause 2 read'
mv "$T/later/OVERVIEW.md" .; no pause-2 'choice-reader has not read the texts of OVERVIEW.md' 'the second return'; grep -q 'choice-reader --round 2' "$T/out" || fail 'its command'; upto pause-2
for p in wording-lens whole-set-review; do no pause-3 "the reading $p has not run" "no $p"; brief $p; reply; done; ok pause-3 'pause 3 read'
no design-approval 'consistency has not run' 'no consistency'; no architecture 'consistency has not run' 'design-approval was never written'; upto architecture
mv "$T/later/INVENTORY.md" .; no tests 'notes --ask tests' 'the second question'; asked tests
for p in genus-lens merge-review counterexample-lens; do no tests "the reading $p has not run" "no $p"; brief $p; reply; done; ok tests-review 'the list read'
# the comparison has not begun, the strength pass has: the comparison first, as before either began
cp .vid/readings/issued "$T/is"; awk -F'\t' '$2 != "merge-review"' "$T/is" > .vid/readings/issued; f=$(ls .vid/reviews/counterexample-lens-*-1-r1-agent.md); mv "$f" "$T/r"; no tests 'the reading merge-review has not run' 'the strength pass alone begun'; grep -q 'After it: counterexample-lens' "$T/out" || fail 'the strength pass after it'; mv "$T/r" "$f"; cp "$T/is" .vid/readings/issued
no consolidation 'whole-set-review has not run' 'the consolidation'; upto consolidation; no product 'final-review has not run' 'no final review'; upto product; ok product 'a complete run'

# one file short, a first line alone, a line of its own; the way on
R=$(ls .vid/reviews/counterexample-lens-*-1-r1-agent.md | sed -n 1p); cp "$R" "$T/r"; rp() { { printf 'read:%s\n' "$1"; echo none; } > "$2"; }
rp " $(sed -n 1p "$T/r" | sed 's/^read: *//; s/ ARCHITECTURE[^ ]*//')" "$R"; no tests 'counterexample-lens has not read' 'one document short'; grep -q "Read in part, with the files not named: ${R##*/} (ARCHITECTURE" "$T/out" || fail 'the file is not named'; cp "$T/r" "$R"; ok tests 'the whole report'
sed 's/part-1-/part-01-/' "$T/r" > "$R"; no tests 'has not read' 'a name that is not in the brief'; { echo "read: /unissued/$(cut -d' ' -f2- "$T/r" | sed 's/ / \/unissued\//g')"; echo none; } > "$R"; no tests 'has not read' 'a path of another place'
D=$PWD/.vid/readings/$(awk -F'\t' -v r="${R##*/}" '$1 == r { print $7 }' .vid/readings/issued); { echo "read: $(sed -n 1p "$T/r" | cut -d' ' -f2- | sed "s| | $D/|g; s|^|$D/|")"; echo none; } > "$R"; ok tests 'the full paths of its own brief'
rm "$R"; no tests 'have not returned' 'a reader that died'; out "${R##*/}" 'a reader that died'; lens --brief counterexample-lens; [ "$RC" = 0 ] || fail 'no new brief for a dead reader'; newest; no tests 'have not returned' 'its follower'; out "${F##*/}" 'a replaced reader'; cp "$T/r" "$R"; ok tests "a replaced reader's late report"; rm "$R"; grep -q '^item' ".vid/readings/$N/held-1" && [ ! -f ".vid/readings/$N/held-2" ] || fail 'not the tests alone'
printf '%s\n' "$(sed -n 1p "$T/r")" > "$F"; no tests 'nothing follows its first line' 'only a first line'; printf 'The rows are fine.\n' > "$F"; no tests 'its first line is not' 'no first line'
cp "$T/r" .vid/reviews/counterexample-lens-home-made.md; no tests 'has not read' 'a report on a home-made brief'; reply; rm "$F"; reply; ok tests 'the rest read'; cp "$T/r" "$R"
# the reader of the whole list: dead, or a file short, the whole goes out again, in its place
R2=$(ls .vid/reviews/counterexample-lens-*-1-2-r1-agent.md | sed -n 1p); cp "$R2" "$T/r2"; rm "$R2"; no tests 'the documents among themselves' 'the reader of the whole list'; lens --brief counterexample-lens; newest
grep -q 'documents among themselves' ".vid/readings/$N/brief-1.md" && grep -q '`tests.md`' ".vid/readings/$N/brief-1.md" && [ ! -f ".vid/readings/$N/part-1-1.md" ] || fail 'the whole list is not given again'; rp ' tests.md PRD.md' "$F"; no tests 'the documents among themselves' 'a part of the whole'; cp "$T/r2" "$R2"; ok tests 'the whole list read'
# a reader of documents counts whole or not at all
W2=$(ls .vid/reviews/wording-lens-*-r1-agent.md); cp "$W2" "$T/w"; sed 's/ SEED.md//' "$T/w" > "$W2"; no pause-3 'wording-lens is not done' 'a document short'; lens --brief wording-lens; newest; grep -q SEED.md ".vid/readings/$N/held-1" && grep -q requirements.md ".vid/readings/$N/held-1" || fail 'not all of it again'; cp "$T/w" "$W2"; ok pause-3 'all documents read'
# an idea: its link changed, a linked test's words changed, between brief and report
cp NOTES.md "$T/n"; sed 's/^\(N-1 .*\)ROW-001/\1ROW-020/' "$T/n" > NOTES.md; no tests 'merge-review has not read 1 of' 'a changed link'; lens --brief merge-review; newest; grep -q '^test: ROW-020' ".vid/readings/$N/part-1-1.md" || fail 'the idea goes without its test'; reply; ok tests 'the link read'
link() { sed "s/^\\(N-1 .*\\)ROW-0[0-9]*/\\1ROW-$1/" NOTES.md > "$T/n"; cat "$T/n" > NOTES.md; }
link 014; no tests 'merge-review has not read 1 of' 'its link changed again'; upto tests; link 003; past tests N-1 'its link changed a third time'; lens --brief merge-review; [ "$RC" = 0 ] && ! grep -q 'nothing changed since' "$T/out" && grep -q 'not read again: N-1\. ' "$T/out" || fail 'the brief of an idea past its readings'
link 001; past tests N-1 'a link put back as it was before'; link 014; ok tests 'the link as it was read last'
# no limit for a harm or a case
for x in one two three four; do sed "s/^N-3 .*/N-3 | REQ-001 | a small matter, $x -> a small thing | score: small\/small | end: none: left out, small/" NOTES.md > "$T/n"; cat "$T/n" > NOTES.md; no pause-2 'harm-reader has not read 1 of' "a harm changed, $x"; brief harm-reader; reply; no consolidation 'case-reader has not read 1 of' "a case changed, $x"; brief case-reader; reply; done; ok consolidation 'the harms and the cases read'
# a linked test's words, of an idea of its own: the strength pass first, then the approval refuses for the comparison alone
echo 'N-5 | REQ-002 | the link is opened late -> it still works | score: serious/serious | end: ROW-005' >> NOTES.md; upto consolidation
word() { awk -v w="$1" -v k="${2:-ROW-003}" 'index($0, k " ") == 1 { n = split($0, a, "|"); a[6] = a[6] w " "; $0 = a[1]; for (i = 2; i <= n; i++) $0 = $0 "|" a[i] } { print }' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md; }
word late ROW-005; no tests ': ROW-005. Next' "a linked test's words, the strength pass"; grep -q '^After it: merge-review\.' "$T/out" || fail 'the comparison is not named after it'; lens --brief counterexample-lens; reply; no tests 'merge-review has not read 1 of' 'the comparison alone'; brief merge-review; reply; ok tests 'both read'
sed '/^ROW-005 /s/owed: [^|]*/owed: owner-decision — OQ-9 /' INVENTORY.md > "$T/i"; cmp -s "$T/i" INVENTORY.md && fail 'the toy, owed'; cp INVENTORY.md "$T/inv"; cat "$T/i" > INVENTORY.md; ok tests 'another owed'; cat "$T/inv" > INVENTORY.md
# a list cut into files: those named count, and only with the file their requirement stands in; an idea taken out after a reader died is asked of nobody
cp INVENTORY.md "$T/inv"; awk '{ print } /^ROW-003 / { pad = sprintf("%4000s", ""); gsub(/ /, "abc ", pad); for (i = 601; i <= 640; i++) print "ROW-" i " | behavior | REQ-002 | anonymous | n/a | Thing " i " " pad ". Fails if (1) not. | REQ-002 | owed: spec-only — first stage | origin: domain" }' "$T/inv" > INVENTORY.md
lens --brief counterexample-lens; newest; L=$(held "$N/held-1"); n=$(printf '%s\n' $L | grep -c '^part-'); [ "$n" -ge 10 ] || fail "the toy: $n files"; f1=$(printf '%s\n' $L | grep '^part-' | sed -n 1p); fl=$(printf '%s\n' $L | grep '^part-' | tail -n 3)
S=" $L "; for x in $fl; do S=$(printf '%s' "$S" | sed "s/ $x / /"); done; rp "$S" "$F"; lens --ready tests; q=$(sed -n 's/.*has not read \([0-9]*\) of.*/\1/p' "$T/out"); [ "${q:-0}" -gt 0 ] && [ "$q" -lt 20 ] || fail "three files not named: $q missing"
rp "$(printf '%s' " $L " | sed "s/ $f1 / /")" "$F"; lens --ready tests; q=$(sed -n 's/.*has not read \([0-9]*\) of.*/\1/p' "$T/out"); [ "${q:-0}" -ge 40 ] || fail "without the file of their requirement tests count: $q missing"
cp "$T/inv" INVENTORY.md; ok tests 'tests taken out again'
# the strength pass's own record: by the brief, in the words handed out; a final review's report is none; a brief of the caller's own keeps its ids
cp INVENTORY.md "$T/inv"; awk '/^ROW-003 / { sub(/The S01/, "The page S01") } { print }' "$T/inv" > INVENTORY.md; sh "$CHECKS/inventory.sh" lens --read "$R" > "$T/out" 2>&1 || fail '--read refuses a report by files'; lens; grep -qx ROW-003 "$T/out" || fail 'a test changed since its brief is kept as read'
if sh "$CHECKS/inventory.sh" lens --read .vid/reviews/final-review-*-1-r1-agent.md > /dev/null 2>&1; then fail "a final review's report is kept as the strength pass's"; fi
cp "$T/inv" INVENTORY.md; lens; ! grep -qx ROW-003 "$T/out" || fail 'the test as it was handed out'; printf 'read: ROW-003 checklist\nnone\n' > .vid/reviews/strength-own-1.md; sh "$CHECKS/inventory.sh" lens --read .vid/reviews/strength-own-1.md > "$T/out" 2>&1 || fail 'a hand-written brief lost its ids'; rm -f .vid/reviews/strength-read .vid/reviews/strength-own-1.md

# a test changed after rounds 1, 2 and 3; its requirement's words alone; a ruling of the owner's
for r in 2 3; do word soon; no tests ': ROW-003. Next' "round $r"; lens --brief counterexample-lens; newest; o=$F; no tests 'have not returned' "round $r, a reader out"; out "${o##*/}" 'the reader of a changed test'; word now; no tests ': ROW-003. Next' 'changed while it is read'; out '' 'its words have changed since'
  lens --brief counterexample-lens; grep -q "round $r: 1 reader" "$T/out" || fail "not round $r"; newest; grep -q '^Mode: delta' .vid/readings/$N/brief-1.md || fail 'not a later round'; { sed -n 's/^`\(read: .*\)`$/\1/p' .vid/readings/$N/brief-1.md; echo none; } > "$F"; ok tests "round $r read"; done
cp INVENTORY.md "$T/inv"; word again; past tests ROW-003 'after round 3'; lens; grep -qx ROW-003 "$T/out" || fail 'the test changed after round 3 is not listed'; lens --brief counterexample-lens; [ "$RC" = 0 ] && ! grep -q 'nothing changed since' "$T/out" && grep -q 'not read again: ROW-003\. ' "$T/out" || fail 'the brief of a test past its readings'
cat "$T/inv" > INVENTORY.md; ok tests 'as it was read last'; sed '/^ROW-003 /s/ now //' "$T/inv" > INVENTORY.md; past tests ROW-003 'put back as it was read before'; link 003; past tests 'ROW-003; N-1' 'a test and an idea'
cp PRD.md "$T/prd"; sed 's/^REQ-001 \(.*\)fail-if:/REQ-001 \1fail-if: (0) it never comes;/' "$T/prd" > PRD.md; cmp -s PRD.md "$T/prd" && fail 'the toy'; past tests-review 'ROW-003; N-1' "a requirement's words"; cat "$T/prd" > PRD.md
awk '{ print } /^```vid-prd-answers/ && !d { print "A-901 | human | 2026-01-02 | Q: which? | A: that one | settles: contract"; d = 1 }' "$T/prd" > PRD.md; no tests ': ROW-003. Next' 'after a ruling'; lens --brief counterexample-lens; grep -q 'round 1: 1 reader' "$T/out" || fail 'not as round 1'; reply; no tests 'merge-review has not read 1 of' 'after a ruling, the idea'; brief merge-review; reply; ok tests 'the ruling read'
# forty tests past their readings: every number
cp INVENTORY.md "$T/inv"; forty() { awk -v x="$1" '{ print } /^ROW-003 / { for (i = 601; i <= 640; i++) print "ROW-" i " | behavior | REQ-002 | anonymous | n/a | Thing " i " " x ". Fails if (1) not. | REQ-002 | owed: spec-only — first stage | origin: domain" }' "$T/inv" > INVENTORY.md; }
for r in one two three; do forty $r; no tests 'has not read 40 of' "forty, $r"; lens --brief counterexample-lens; reply; done; forty four; past tests "$(awk 'BEGIN { for (i = 601; i <= 640; i++) printf "%sROW-%s", (i > 601 ? ", " : ""), i }')" 'forty tests'; cp "$T/inv" INVENTORY.md; ok tests 'the forty taken out'

# the findings: with no row of the pass about any of the same things the next place asks; one row is enough
upto product; f=$(ls .vid/reviews/final-review-*-1-r1-agent.md | sed -n 1p); cp "$f" "$T/f"; { sed -n 1p "$T/f"; echo 'REQ-002, INVENTORY.md:ROW-005 | blocking | they differ'; echo 'REQ-003 | advisory | odd'; } > "$f"
ok product 'findings of the place itself'; no stages 'the findings of the final-review before `product` have no row in PRD.md' 'findings not recorded'; grep -q "$f" "$T/out" || fail 'the report is not named'
cp PRD.md "$T/p2"; printf '\n## Findings\n\n```vid-prd-findings\nF-90 | final | advisory | REQ-003 | noted | evidence: odd\n```\n' >> PRD.md; ok stages 'one of them recorded'; cp "$T/p2" PRD.md
{ sed -n 1p "$T/f"; echo 'STAGES.md | blocking | the first stage cannot be used'; } > "$f"; no stages 'the findings of the final-review' 'a finding about a file'; cp "$T/f" "$f"
{ sed -n 1p "$T/f"; echo 'No finding.'; } > "$f"; lens --ready stages; grep -q 'the findings of' "$T/out" && fail 'words that are no finding'; cp "$T/f" "$f"

# a plan's own new tests: asked for by its folder, one the owner did not pick asks nothing
mkdir -p .vid/tmp/plan-2; cp PRD.md INVENTORY.md .vid/tmp/plan-2/; (cd .vid/tmp/plan-2; awk '{ print } /^ROW-003 / { x = $0; sub(/ROW-003/, "ROW-399", x); print x }' INVENTORY.md > i; mv i INVENTORY.md)
ok stages 'without the plan'; mv .vid/tmp/plan-2/PRD.md "$T/pp"; lens --ready stages .vid/tmp/plan-2; [ "$RC" != 0 ] && grep -q 'needs its own PRD.md' "$T/out" || fail 'a plan that cannot be read passes'; mv "$T/pp" .vid/tmp/plan-2/PRD.md; lens --ready stages .vid/tmp/plan-2; [ "$RC" = 1 ] && grep -q 'ROW-399. Next.*--in ' "$T/out" || fail "a plan's new test"
CLAUDE_CODE_SESSION_ID=s sh "$CHECKS/pages.sh" cuts .vid/tmp/plan-2 > "$T/out" 2>&1; grep -q 'ROW-399' "$T/out" && grep -q 'no page of the plans' "$T/out" || fail 'the plans are shown unread'
lens --brief counterexample-lens --in .vid/tmp/plan-2; newest; { echo "read:$(held "$N/held-1")"; echo 'ROW-399 | blocking | x'; } > "$F"; lens --ready stages .vid/tmp/plan-2; [ "$RC" = 0 ] || fail 'the plan read'; ok end "a plan not picked"

# the sittings, the record of the end
printf '{"format":2,"sitting":"pause-2","stop":4,"session":"s","state":"waiting"}\n' > "$T/s"; mkdir -p .vid/face; mkdir "$T/h"; mv .vid/reviews/thesis-red-team* "$T/h/"; cp "$T/s" .vid/face/sitting.json
for s in $(sh "$CHECKS/readings.sh" ready x 2>&1 | sed 's/.*: //; s/interview//; s/stages-own end//'); do RC=0; echo 'empty x' | CLAUDE_CODE_SESSION_ID=s sh "$CHECKS/face.sh" write $s - > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q 'thesis-red-team' "$T/out" && grep -q 'nothing is asked in the chat' "$T/out" && [ ! -f .vid/face/sitting.json ] || fail "the sitting $s"; done
if sh "$CHECKS/event.sh" 'stage name=init state=end made=spec session=x' > "$T/out" 2>&1; then fail 'init ended'; fi; grep -q 'thesis-red-team' "$T/out" && ! grep -q state=end .vid/metrics-events || fail 'the end is recorded'
mv "$T/h"/* .vid/reviews/
# whom it reaches: PRD.md approved before init, an older init, none
rm -rf .vid/readings .vid/reviews .vid/asked; sed -i.b '/create-prd/d' .vid/metrics-events; printf '\n## Ratifications\n\n- 2025-12-01 — final — 0123456\n' >> PRD.md
ok pause-3 'approved before init'; no design-approval 'consistency has not run' 'approved before init, the design'; sed 's/ readings=1//' .vid/metrics-events > "$T/ev"; cp "$T/ev" .vid/metrics-events
for p in pause-1 pause-3 design-approval architecture consolidation stages end; do ok $p 'an older init'; done; lens --ready tests; grep -q 'strength pass' "$T/out" || fail 'an older init lost its two readings'; rm .vid/metrics-events; ok tests 'no init'
sh "$CHECKS/event.sh" 'stage name=init state=start session=x' > /dev/null; grep -q ' readings=1 at=' .vid/metrics-events || fail 'a new init does not say so'

# the hook: the spec commit, the commit that brings STAGES.md, and nothing in between
. "$CHECKS/selftest/fixtures/spec-only.sh"; so_tree "$T/hk"; mkdir -p .vid; echo 'stage name=init state=start session=x readings=1 at=2026-01-01T00:00:00Z' > .vid/metrics-events; echo 'A toy.' > SEED.md
by() { tail -n 1 .vid/hook-times | sed -n 's/.* by=\([^ ]*\).*/,\1,/p'; }
if so_commit 'the spec' > "$T/out" 2>&1; then fail 'the spec commit went in with nothing read'; fi; case $(by) in *,list-readings,*) ;; *) fail 'not refused by list-readings' ;; esac; grep -q 'genus-lens has not run' "$T/out" || fail 'the hook does not say what is missing'
upto product; so_commit 'the spec' > "$T/out" 2>&1 || fail 'the spec commit with every reading done'
sed 's/^ROW-004 \(.*\)refused/ROW-004 \1turned away/' INVENTORY.md > "$T/i"; printf '# Stages\n' > STAGES.md; if so_commit 'the stages' > "$T/out" 2>&1; then fail 'STAGES.md without the answer on stage 0'; fi; case $(by) in *,stage-0,*) ;; *) fail 'not refused by stage-0' ;; esac
case $(by) in *,list-readings,*) fail 'a reading asked of an unchanged list' ;; esac; cat "$T/i" > INVENTORY.md; sh "$CHECKS/stages.sh" stage-0 no --words no > /dev/null; if so_commit 'the stages' > "$T/out" 2>&1; then fail 'STAGES.md with an unread test'; fi; case $(by) in *stage-0*) fail 'the answer is not seen' ;; *,list-readings,*) grep -q ': ROW-004\.' "$T/out" || fail 'the unread test is not named' ;; *) fail 'STAGES.md with an unread test, the reason' ;; esac
exit 0
