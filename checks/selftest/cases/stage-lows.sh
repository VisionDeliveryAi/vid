#!/bin/sh
# Purpose: selftest case — low findings are one review at their stage's end (the testing strategy, part D), in GitHub auto and in GitHub
# manual, on the ticket writer's toy. Two tickets with low findings, one a `note` line, and the stage's grade with one: no line of their
# own, no `finding … low` line, the ticket's line says how many wait and for which stage's end; a finding with no rank is asked as having
# none; a ticket in no step, or of a closed stage, keeps its line. The staging okay is held by a medium one, not by a low one. Before the
# walk no item; after it one, numbered, with the recommendation and where the work goes. `act`: refused with no words, by RM, by a
# stand-in, with a number not listed; taken, one `row` with its door and the others `known`. The draft lands on that answer with the
# owner's words and no second question, its append carrying the review line the real pre-commit hook asks for; with a finding in its review,
# a review line that counts one, a second review line, a row reset, a finding not named or no move, it is asked. The close
# waits for it. A later candidate's one new low finding is one item alone, its numbers its own; with no grade asked, the same; a stage
# with none raises none; the last stage's item says a new build comes. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT
HOME=$T0/home; export HOME; mkdir -p "$HOME"   # a home of the case's own
. "$CHECKS/selftest/fixtures/tw-toy.sh"
TB=$(printf '\t'); QS=$CHECKS/queue.sh; LS=$CHECKS/land.sh; CS=$CHECKS/close.sh; QD=.vid/decide/queue; DRS=.vid/decide/drafts; MODE=''; T=$T0
fail() { echo "stage-lows${MODE:+ ($MODE)}: $*" >&2; cat "$T/out" >&2 2>/dev/null || :; exit 1; }
qs() { RC=0; sh "$QS" "$@" > "$T/out" 2>&1 || RC=$?; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
line() { grep -q "^$1$TB.*$2" "$QD/items" || { cp "$QD/items" "$T/out"; fail "no item $1 saying: $2"; }; }; none() { ! grep -q "^$1$TB" "$QD/items" || { cp "$QD/items" "$T/out"; fail "an item $1"; }; }
recs() { cat "$QD/answers" "$QD/doors" .vid/tw/known-findings .vid/metrics-events 2>/dev/null | cksum; }; qof() { awk -F'\t' -v k="$1" '$1 == k { print $2; exit }' "$QD/ids"; }
# cand <c> <finding line>…: stage 1's candidate c, named, its full run passed, its grade asked and read
cand() { F=.vid/decide/stage/1/$1; mkdir -p "$F/w1"; c_=$1; shift; printf 'issue\t%s\ncommit\t%s\nasked\t2026-11-1%sT10:00:00Z\n' "9$c_" "$XC" "$c_" > "$F/ask"; echo "$XC" > "$F/commit"; : > "$F/named"; : > "$F/passed"
  printf 'issue\t%s\ncommit\t%s\nreqs\tREQ-001\n' "8$c_" "$XC" > "$F/s1ask"; : > "$F/s1done"; : > "$F/findings"; [ $# -eq 0 ] || printf '%s\n' "$@" > "$F/findings"; }
# tick <n> <step or -> <finding line>…: a ticket, merged into the candidate's commit, and its newest evidence
tick() { t_=$1; s_=$2; shift 2; [ "$s_" = - ] || printf 'published %s kind=step step=%s rows=ROW-001 at=2026-11-09T10:00:00Z\n' "$t_" "$s_" >> .vid/tw/log
  if [ "$MODE" = manual ]; then echo "$H" > .vid/decide/last-step-$t_; e_=step-$t_; else e_=pr-$t_; printf 'merged\t%s\t%s\t%s\n' "$t_" "$t_" "$H" >> .vid/round/read; fi
  { printf 'ticket %s, head %s\n' "$t_" "$H"; printf 'finding: %s\n' "$@"; } > .vid/results/$e_-$h.txt; echo "$t_" >> .vid/decide/merged-prs; printf '%s\t%s\t%s\t%s\n' "$t_" "$t_" "$XC" "$XC" >> .vid/decide/merges; }
conds() { sh "$CS" conds 1 > "$T/cc" 2>&1 || :; grep '^5 ' "$T/cc" > "$T/out" || : > "$T/out"; }; num() { awk -F'\t' -v k="$1" '$2 == k { print $1 }' ".vid/decide/stage/1/$2/lows"; }
refused() { _w=$1; shift; recs > "$T/r0"; qs answer "$@"; [ "$RC" != 0 ] || fail "not refused: $_w"; recs | cmp -s - "$T/r0" || fail "a refusal changed a record: $_w"; }

for MODE in auto manual; do T=$T0/$MODE; mkdir -p "$T"; cd "$T0"; : > "$T/out"
tw_toy "$T/toy"; sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'
[ "$MODE" = auto ] || { printf 'setup-answered key=github-mode value="manual" words="manual" at=2026-11-03T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied; }
# the hook a landing's commits pass is the real one; the courts it runs are stand-ins
mkdir -p checks/hooks; for c in placement conformance imports seams inventory census design-cite prd harness; do printf '#!/bin/sh\n# Purpose: stub court %s\necho "%s ok"\n' "$c" "$c" > "checks/$c.sh"; done
cp "$CHECKS/hooks/pre-commit" checks/hooks/; cp "$CHECKS/labels.sh" "$CHECKS/lawfiles" checks/; grep -q '^## Appends' PRD.md || printf '\n## Appends\n' >> PRD.md; g add -A && g commit -qm 'the courts'; git config core.hooksPath checks/hooks; [ "$MODE" = auto ] || git rev-parse HEAD > .vid/tw/applied
printf 'none\n' > "$T/rv"; mkdir -p .vid/round .vid/decide .vid/results .vid/tw/out; : > .vid/round/read; XC=$(git --git-dir="$T/code.git" rev-parse main); H=0123456789ab0123456789ab0123456789ab0123; h=0123456789ab
[ "$MODE" = auto ] || git --git-dir="$T/code.git" update-ref refs/heads/main "$XC"; [ -d .vid/code ] || git clone -q --bare "$T/code.git" .vid/code
tick 7 S02 'rule low — names drift' 'note — a word the test cannot see'; tick 8 S03 'bug medium — a late feed hides a job' 'bug low — the date is cut'; tick 9 - 'bug low — in no step'; tick 10 S02 'bug — a page is slow'
cand 1 'finding: bug medium — the same job twice in one mail' 'finding: bug low — a word is misspelt'
# they wait: no line of their own, the ticket's line says so; no rank is said as none; in no step, today's line
qs sync; [ "$RC" = 0 ] || fail 'the sync failed'; no '^finding .* low '; no 'names drift'; ok '^finding .* medium a late feed hides a job'; ok '^finding .* unranked a page is slow'
none findings:7; none finding:7:1; none stage:1:1:2; none stage:1:1:lows; line stage:1:1:1 'the same job twice'
line findings:8 'findings of #8 · 0 high, 1 medium · 1 low waits for the end of stage 1 · rule each'; line findings:9 'findings of #9 · 0 high, 0 medium, 1 low · rule each'; line findings:10 'findings of #10 · 0 high, 0 medium, 0 low, 1 with no rank · rule each'
qs sync; no '^finding '
# the staging okay: held by the medium finding, not by the low one
printf 'ROW-001 abcdef123456 2026-11-09T00:00:00Z\n' > .vid/decide/landed; sh "$CS" owed > "$T/out" 2>&1 || :; no '^okay staging 1$'
qs answer "$(qof stage:1:1:1)" no 'as built is fine'; [ "$RC" = 0 ] || fail "the owner's no was refused"; sh "$CS" owed > "$T/out" 2>&1 || :; ok '^okay staging 1$'
# before the walk: the close names one thing, no item; after it, one item, numbered
for k in 8:1 10:1; do qs answer "$(qof "findings:${k%:*}")" "${k#*:}" no 'fine'; [ "$RC" = 0 ] || fail "no was refused for finding $k"; done
conds; ok ': stage:1:1:lows$'; [ "$(grep -c . "$T/out")" = 1 ] || fail 'more than one line for the low findings'; qs sync; none stage:1:1:lows
: > .vid/decide/stage/1/1/w1/done; conds; qs sync --say; none stage:1:1:2; [ "$(grep -c ':lows	' "$QD/items")" = 1 ] || fail 'not one item'; L=.vid/decide/stage/1/1/lows
line stage:1:1:lows 'stage 1: 4 low findings to review at once · answer act <numbers> for those to work on, or act none; the rest are accepted · '
if [ "$MODE" = auto ]; then ok '^read before asking: Q[0-9]*: stage 1: 4 low findings'; line stage:1:1:lows 'those you name are worked on in stage 2, and this stage closes without them'; else line stage:1:1:lows 'those you name are placed by the re-plan (planning-analysis)'; fi
[ "$(cut -f1 "$L" | tr '\n' ' ')" = '1 2 3 4 ' ] && grep -q "^[1-4]${TB}finding:7:2${TB}note — a word the test cannot see$" "$L" && grep -q "^[1-4]${TB}stage:1:1:2${TB}finding: bug low — a word is misspelt$" "$L" || { cp "$L" "$T/out"; fail 'the list'; }
cp "$L" "$T/l1"; conds; cmp -s "$L" "$T/l1" || fail 'the numbers moved'; QL=$(qof stage:1:1:lows); NB=$(num finding:8:2 1)
qs recommend "$QL" "act $NB" 'the date is read by every user'; qs sync; line stage:1:1:lows " · recommended: act $NB — the date is read by every user"; qs list; ok "^$QL${TB}stage:1:1:lows${TB}act <numbers>|none \"<words>\"${TB}"
refused 'a number not in the list' "$QL" act "$NB,9" 'the cut date'; refused 'no words' "$QL" act "$NB"; refused 'by RM' "$QL" --by RM act "$NB" 'the cut date'; refused 'by a stand-in' "$QL" --by stand-in act none 'none'; refused 'another ruling' "$QL" row 'the cut date'; refused 'no number' "$QL" act , 'the cut date'
OW='The cut date, the others can stay'; qs answer "$QL" act "$NB" "$OW"; [ "$RC" = 0 ] || fail 'act was refused'; ok "^door: /vid fix — .*bug low — the date is cut.* (the owner: $OW) · .*--for finding:8:2"; no finding:7:1
if [ "$MODE" = auto ]; then ok 'into a step of stage 2, moved by the owner'; else ok 'placed by the re-plan'; fi
grep -q "finding:8:2${TB}row${TB}$OW${TB}owner${TB}" "$QD/answers" && [ "$(grep -c "${TB}known${TB}$OW${TB}owner${TB}" "$QD/answers")" = 3 ] && grep -qx 'finding:8:2' "$QD/doors" || { cp "$QD/answers" "$T/out"; fail 'one row and three known'; }
grep -qx 'note — a word the test cannot see' .vid/tw/known-findings || fail 'an accepted one is not among the known findings'; qs sync; none stage:1:1:lows; conds; ok ': finding:8:2$'; no ':lows$'
# the draft for it: in GitHub auto its row is in a step of stage 2, moved by the owner's answer; it lands on the act answer
R='ROW-021 | behavior | REQ-001 | anonymous | n/a | A digest shows each job'"'"'s whole date. Fails if a date is cut. | REQ-001 | owed: spec-only — ticket | origin: REQ-001'
{ cat PRD.md; printf '\n### 2026-11-15 (the self-test)\n\n```vid-prd-answers\nA-307 | human | 2026-11-15 | Q: which low findings of stage 1 are worked on? | A: %s | settles: REQ-001\n```\n\nreview: delta, round 1, 0 findings\n' "$OW"; } > "$T/p"; cat "$T/p" > PRD.md
awk -v l="$R" '{ print } index($0, "ROW-020 ") == 1 { print l }' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md; set -- --review "$T/rv" --why 'a whole date' --for finding:8:2
if [ "$MODE" = auto ]; then awk '{ print } /^standing work \|/ { print "ROW-021 | moved: STAGE-2 A-307" }' PLAN.md > "$T/pl"; cat "$T/pl" > PLAN.md
  sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed 's/^\(step S05 .*rows: ROW-017 \)/\1ROW-021 /; s/^needs ROW-017 /needs ROW-017 ROW-021 /' > "$T/blk"; set -- "$@" --plan "$T/blk"; fi
RC=0; sh "$LS" draft "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail 'the draft was refused'; D1=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); H1=$(git rev-parse HEAD); n=$D1; cp -R "$DRS/$D1" "$T/d1"
plant() { n=$((n + 1)); X=$DRS/$n; cp -R "$DRS/$D1" "$X"; }; asked() { qs answer "draft:$n" --by RM yes stage:1:1:lows; [ "$RC" != 0 ] && [ -f "$X/asked" ] && [ ! -f "$X/landed" ] && [ "$(git rev-parse HEAD)" = "$H1" ] || fail "landed, or not asked: $1"; grep -q "^draft:$n	" "$QD/items" || fail "no line for the owner: $1"; echo "$D1" > "$X/replaced"; }
plant; printf 'finding ROW-021 | it repeats ROW-001\n' > "$X/review"; asked 'a review with a finding'
plant; printf 'reset\tROW-001\n' >> "$X/sets"; asked 'a row reset'
plant; echo finding:7:1 >> "$X/for"; asked 'a finding not named'
plant; printf 'A-308 | human | 2026-11-15 | Q: more? | A: yes | settles: REQ-001\n' >> "$X/files/PRD.md"; asked 'a second answer'
plant; sed 's/^review: delta, round 1, 0 findings$/review: delta, round 1, 1 finding/' "$X/files/PRD.md" > "$T/p"; cat "$T/p" > "$X/files/PRD.md"; grep -q ', 1 finding$' "$T/p" || fail 'the plant holds no finding'; asked 'a review line with a finding'
plant; printf 'review: delta, round 2, 0 findings\n' >> "$X/files/PRD.md"; asked 'a second review line'
plant; sed "s/| A: $OW |/| A: $OW, and the history too |/" "$X/files/PRD.md" > "$T/p"; cat "$T/p" > "$X/files/PRD.md"; asked 'more than the answer'
plant; sed "s/$OW/The cut date/" "$X/files/PRD.md" > "$T/p"; cat "$T/p" > "$X/files/PRD.md"; asked 'other words than the answer'
[ "$MODE" = manual ] || { plant; git show HEAD:PLAN.md > "$X/files/PLAN.md"; asked 'no move to the stage the owner was told'; }
qs answer "draft:$D1" --by RM yes stage:1:1:lows; [ "$RC" = 0 ] && [ -f "$DRS/$D1/landed" ] || fail 'the draft did not land on the act answer'
git log --format=%B "$H1..HEAD" > "$T/msg"; grep -qx "Owner: \"$OW\"" "$T/msg" || { cp "$T/msg" "$T/out"; fail "the commits lack the owner's words"; }
[ "$MODE" = manual ] || { sh "$CHECKS/planner.sh" check > "$T/out" 2>&1 || fail 'the plan does not pass its check'; sh "$CHECKS/planner.sh" rows | awk -F'\t' '$1 == "ROW-021" { print $5 }' | grep -qx 2 || fail 'the row is not of stage 2'; }
conds; [ ! -s "$T/out" ] || fail 'the close still waits on a finding'
# a new candidate, one more low finding: one item, that one alone, and act none settles it
cand 2 'finding: bug low — a comma is missing'; : > .vid/decide/stage/1/2/w1/none; conds; qs sync; line stage:1:2:lows 'stage 1: 1 low finding to review at once'; [ "$(cut -f1,2 .vid/decide/stage/1/2/lows)" = "1${TB}stage:1:2:1" ] || fail 'the new list holds more'
qs answer "$(qof stage:1:2:lows)" act none 'leave it'; [ "$RC" = 0 ] || fail 'act none was refused'; no '^door: '; conds; [ ! -s "$T/out" ] || fail 'the close waits after act none'
# a candidate with no grade asked, and one more ticket with a low finding: the item, then the close free; then a candidate with none
cand 3; rm -f .vid/decide/stage/1/3/s1ask .vid/decide/stage/1/3/s1done .vid/decide/stage/1/3/findings; : > .vid/decide/stage/1/3/w1/limit; tick 11 S02 'bug low — a title is long'; conds; qs sync; line stage:1:3:lows 'stage 1: 1 low finding'
qs answer "$(qof stage:1:3:lows)" --by delegate act 1 'the title matters'; [ "$RC" != 0 ] || fail 'work on a low finding was chosen in the owner'"'"'s place'
qs answer "$(qof stage:1:3:lows)" act 1 'the title matters'; [ "$RC" = 0 ] || fail 'act 1 was refused'; sed "s/^\([^${TB}]*${TB}stage:1:3:lows${TB}.*${TB}\)owner${TB}/\1delegate${TB}/" "$QD/answers" > "$T/an" && cat "$T/an" > "$QD/answers"   # as an older ViD could leave it
n=$((n + 1)); X=$DRS/$n; cp -R "$T/d1" "$X"; echo finding:11:1 > "$X/for"; H1=$(git rev-parse HEAD); qs answer "draft:$n" --by RM yes stage:1:3:lows; [ "$RC" != 0 ] && [ -f "$X/asked" ] && [ "$(git rev-parse HEAD)" = "$H1" ] || fail "a draft landed as the owner's on a delegate's choice"; : > "$X/declined"; conds; [ ! -s "$T/out" ] || fail 'the close waits at the third candidate'
cand 4; : > .vid/decide/stage/1/4/w1/done; conds; [ ! -s "$T/out" ] || fail 'a stage with none is held'; qs sync; [ "$(grep -c ':lows	' "$QD/items")" = 0 ] || fail 'an item with no low finding'
# the last stage: the owner is told a new build comes; a ticket of a closed stage keeps its line
mkdir -p .vid/decide/stage/2; cp -R .vid/decide/stage/1/2 .vid/decide/stage/2/1; : > "$T/tf"; sh "$QS" blockers --stage 2 --tickets "$T/tf" > "$T/out" 2>&1; ok '^5 stage:2:1:lows$'; qs sync; [ "$MODE" = manual ] || line stage:2:1:lows 'working on any of them makes a new build before the stage closes'
tw_hand 'stage-closed 1 | stand-in: RM at 000000000000 candidate 4'; tick 12 S02 'bug low — after the close'; qs sync; line findings:12 'findings of #12 · 0 high, 0 medium, 1 low · rule each'
done
exit 0
