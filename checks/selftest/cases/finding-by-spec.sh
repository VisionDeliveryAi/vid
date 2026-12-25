#!/bin/sh
# Purpose: selftest case — a clear high or medium finding becomes a test without a question (the testing strategy, part C), in GitHub
# auto and in GitHub manual, on the ticket writer's toy. A new finding's line is `read before asking`, a held row's is said as before.
# A medium finding ruled `row` by ViD with its three parts: the door line, the draft's why, its commits, the plan change and the
# ratification name ViD and the spec, and hold no word of the owner's; the draft of one row lands by ViD and the status lists both
# answers. Refused, no record changed: a low finding, one with no rank, words missing a part, an id the PRD lacks, one of a later phase,
# a finding the owner ruled, a stage's grade line, a medium one at a second candidate. `same`: a `partial` grade line settled by its
# finding; an `absent` one, and a finding of another candidate, refused. A yes by ViD refused and the draft asked: each thing a draft may
# not hold, one at a time; the owner's own yes then lands it in their words, with the limits nobody set that its own answer row names.
# The walk's return and the stage grade's template name the rank. Env: CHECKS.
# selftest-reads: the files checks/walker.md, devagent/agents/stage-grader.md — the two texts that give a finding's form
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT
HOME=$T0/home; export HOME; mkdir -p "$HOME"   # a home of the case's own
. "$CHECKS/selftest/fixtures/tw-toy.sh"
TB=$(printf '\t'); QS=$CHECKS/queue.sh; LS=$CHECKS/land.sh; QD=.vid/decide/queue; DRS=.vid/decide/drafts; MODE=''; T=$T0
fail() { echo "finding-by-spec${MODE:+ ($MODE)}: $*" >&2; cat "$T/out" >&2 2>/dev/null || :; exit 1; }
qs() { RC=0; sh "$QS" "$@" > "$T/out" 2>&1 || RC=$?; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
P='breaks REQ-001: a job is listed twice in one digest | no row: ROW-001, which compares one day with another | no answer against'
recs() { cat "$QD/answers" "$QD/doors" .vid/tw/known-findings "$QD/moves" .vid/metrics-events 2>/dev/null | cksum; git rev-parse HEAD; }
# refused <why> <answer arguments…>: refused, the finding said to be the owner's, no record changed
refused() { _w=$1; shift; recs > "$T/r0"; qs answer "$@"; [ "$RC" != 0 ] || fail "not refused: $_w"; grep -q "owner's" "$T/out" || fail "the refusal does not say the finding is the owner's: $_w"; recs | cmp -s - "$T/r0" || fail "a refusal changed a record: $_w"; }
qof() { awk -F'\t' -v k="$1" '$1 == k { print $2; exit }' "$QD/ids"; }
# cand <c> <finding line>…: stage 1's candidate c, named, its S1 read, with those findings
cand() { F=.vid/decide/stage/1/$1; mkdir -p "$F"; c_=$1; shift; printf 'issue\t%s\ncommit\t%s\nasked\t2026-11-0%sT10:00:00Z\n' "9$c_" "$XC" "$c_" > "$F/ask"; echo "$XC" > "$F/commit"; : > "$F/named"
  printf 'issue\t%s\ncommit\t%s\nreqs\tREQ-001\n' "8$c_" "$XC" > "$F/s1ask"; : > "$F/s1done"; printf '%s\n' "$@" > "$F/findings"; }
# change <row line>: the row added in the working tree, and its plan block in $T/blk, in step S02
change() { awk -v l="$1" '{ print } index($0, "ROW-020 ") == 1 { print l }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
  _r=${1%% *}; sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed "s/^\(step S02 .*rows: ROW-001 \)/\1$_r /; s/^needs ROW-001 /needs ROW-001 $_r /" > "$T/blk"; }
draft() { _wy=$1; shift; [ "$MODE" = manual ] || set -- "$@" --plan "$T/blk"; RC=0; sh "$LS" draft --review "$T/rv" --why "$_wy" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "a draft was refused: $_wy"; DN=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); }
row() { printf '%s | behavior | REQ-001 | anonymous | n/a | %s | REQ-001 | %s | origin: REQ-001' "$1" "$2" "${3:-owed: spec-only — ticket}"; }
grep -q '^finding: bug|rule <high|medium|low> — ' "$CHECKS/walker.md" || fail "the walk's return template gives a finding no rank"
for w in high medium low; do grep -q "\`$w\`, " "$CHECKS/walker.md" || fail "the walk's text does not say what $w means"; done
SG=$CHECKS/../devagent/agents/stage-grader.md; [ ! -f "$SG" ] || grep -q '^ *finding: bug|rule <high|medium|low> — ' "$SG" || fail "the stage grade's template gives a finding no rank"

for MODE in auto manual; do T=$T0/$MODE; mkdir -p "$T"; cd "$T0"; : > "$T/out"
tw_toy "$T/toy"; sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'
[ "$MODE" = auto ] || { printf 'setup-answered key=github-mode value="manual" words="manual" at=2026-11-03T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied; }
printf 'none\n' > "$T/rv"; mkdir -p .vid/round .vid/decide .vid/results; XC=$(git --git-dir="$T/code.git" rev-parse main); H=0123456789ab0123456789ab0123456789ab0123; h=0123456789ab
printf 'published 7 kind=step step=S02 rows=ROW-001 at=2026-11-09T10:00:00Z\n' >> .vid/tw/log
# ticket #7, its newest evidence: a held row, and five findings; stage 1's first candidate, its grade read
printf 'open\t4\t7\t%s\tfalse\t\t1\t1\t2026-11-09T10:00:00Z\t\n' "$H" > .vid/round/read
printf 'ROW-001\tROW-001\theld\tfailing\tnot-proven\theld — failing, a weak test, pr-4-%s-1\t0\tpassed\tw\t1\tw\n' "$h" > .vid/decide/pr-4-$h.rows
printf 'ticket 7, pull request 4, head %s\nfinding: bug medium — one digest lists a job twice — the digest — two feeds\nfinding: bug high — the footer lacks the address — the digest — open it\nfinding: rule low — names drift\nfinding: bug — a page is slow\nfinding: bug medium — a late feed hides a job — the digest — hold one feed\n' "$H" > .vid/results/pr-4-$h.txt
cand 1 'grade REQ-001 partial — a job can come twice' 'grade REQ-002 absent — no link' 'finding: bug medium — the same job twice in one mail — the digest — two feeds' 'finding: bug low — a word is misspelt' 'finding: bug — no rank here' 'unmatched test_x passed'
# a round's sync: the findings are read before they are asked, a held row is said as before
qs sync --say; [ "$RC" = 0 ] || fail 'the sync failed'
if [ "$MODE" = auto ]; then ok '^read before asking: Q[0-9]*: findings of #7 '; ok '^read before asking: Q[0-9]*: finding of #7, high '; ok "^read before asking: Q[0-9]*: stage 1's finding (S1"; ok '^read before asking: Q[0-9]*: held ROW-001 '
  no '^say to the owner now, as text: Q[0-9]*: finding'; no "^say to the owner now, as text: Q[0-9]*: stage 1's finding"; else no '^read before asking'; no '^say to the owner now'; fi
Q7=$(qof findings:7); [ -n "$Q7" ] || fail 'no line for the findings of #7'
# refused, the finding the owner's, nothing recorded
refused 'a low finding' "$Q7" --by RM 3 row "$P"
refused 'a finding with no rank' "$Q7" --by RM 4 row "$P"
refused 'no requirement named' "$Q7" --by RM 1 row 'a job twice | no row: none near | no answer against'
refused 'no row read' "$Q7" --by RM 1 row 'breaks REQ-001: a job twice | no answer against'
refused 'no answer read' "$Q7" --by RM 1 row 'breaks REQ-001: a job twice | no row: none near'
refused 'an id the PRD lacks' "$Q7" --by RM 1 row 'breaks REQ-999: a job twice | no row: none near | no answer against'
refused 'an item of a later phase' "$Q7" --by RM 1 row 'breaks REQ-020: a job twice | no row: none near | no answer against'
refused 'fix as row' "$Q7" --by RM 3 fix "$P"
refused "a stage's grade line" "$(qof stage:1:1:1)" --by RM row "$P"
refused "a stage's finding with no rank" "$(qof stage:1:1:5)" --by RM row "$P"
refused 'an unmatched case' "$(qof stage:1:case:test_x)" --by RM row "$P"
qs answer "$Q7" 5 no 'late jobs may wait a day'; [ "$RC" = 0 ] || fail "the owner's no was refused"; refused 'a finding the owner ruled' "$Q7" --by RM 5 row "$P"
# one problem, one answer: the partial grade line settled by the finding that explains it
refused 'an absent grade line by same' "$(qof stage:1:1:2)" --by RM same stage:1:1:3 'the same thing'
cand 2 'finding: bug medium — a second candidate finds more' 'grade REQ-001 partial — still twice'; qs sync
refused 'a finding of another candidate by same' "$(qof stage:1:1:1)" --by RM same stage:1:2:1 'the same thing'
refused 'a medium finding at a second candidate' "$(qof stage:1:2:1)" --by RM row "$P"; ok 'working on it repeats the stage'
refused "the first candidate's, a second one named" "$(qof stage:1:1:3)" --by RM row "$P"
mv .vid/decide/stage/1/2 "$T/c2"
qs answer "$(qof stage:1:1:1)" --by RM same stage:1:1:3 'both say a job comes twice in one mail'; [ "$RC" = 0 ] || fail 'same was refused'
qs sync; ! grep -q '^stage:1:1:1	' "$QD/items" || fail 'the grade line is asked after it was settled'; grep -q '^stage:1:1:3	' "$QD/items" || fail 'the finding left with its grade line'
# the ruling: a ticket's medium finding and the stage's, in one pass
qs answer "$Q7" --by RM 1 row "$P"; [ "$RC" = 0 ] || fail 'a clear medium finding was refused'; DL=$(grep '^door: ' "$T/out"); no owner
case $DL in *"(ViD, by the spec: $P)"*'--for finding:7:1'*) ;; *) fail "the door line: $DL" ;; esac
qs answer "$(qof stage:1:1:3)" --by RM row "$P"; [ "$RC" = 0 ] || fail "the stage's clear medium finding was refused"; ok '(ViD, by the spec: breaks REQ-001'; no owner
blk() { printf '7\n' > "$T/tf"; sh "$QS" blockers --stage 1 --tickets "$T/tf" > "$T/bl" 2> "$T/out" || fail 'blockers failed'; }
blk; grep -qx '5 finding:7:1' "$T/bl" && grep -qx '5 stage:1:1:3' "$T/bl" && ! grep -qx '5 stage:1:1:1' "$T/bl" || fail "the close before the landing: $(cat "$T/bl")"
# one draft for both, landed by ViD: no question, no word of the owner's
change "$(row ROW-021 'One digest lists a job once, however many feeds carry it. Fails if one digest lists a job twice.')"
draft "one digest never lists a job twice (ViD, by the spec: $P)" --for finding:7:1,stage:1:1:3; D1=$DN; H0=$(git rev-parse HEAD); wc -l < .vid/metrics-events > "$T/m0"
cp -R "$DRS/$D1" "$T/d1"   # the draft as it was made, for the ones below
qs answer "draft:$D1" --by RM yes REQ-001; [ "$RC" = 0 ] || fail 'a clear draft did not land by ViD'; [ -f "$DRS/$D1/landed" ] && [ -f "$DRS/$D1/asked" ] || fail 'the draft is not landed, or kept no line'
git log --format=%B "$H0..HEAD" > "$T/msg"; grep -q '^Land draft' "$T/msg" || fail 'no commit of the landing'; sed -n "$(($(cat "$T/m0") + 1)),\$p" .vid/metrics-events > "$T/ev"
! grep -iq owner "$T/msg" || { cp "$T/msg" "$T/out"; fail "a commit of ViD's landing names the owner"; }
grep -qx "ViD's yes, by the spec: \"REQ-001\"" "$T/msg" && grep -q "^Decisions: admits .* — ViD's yes, by the spec$" "$T/msg" || { cp "$T/msg" "$T/out"; fail 'the commits do not say whose yes it was'; }
! grep -iq owner "$T/ev" || { cp "$T/ev" "$T/out"; fail "an event of ViD's landing names the owner"; }
if [ "$MODE" = auto ]; then grep '^plan-change ' "$T/ev" | grep -q "ViD's yes, by the spec, to draft $D1" || { cp "$T/ev" "$T/out"; fail "the plan change's why"; }
  DC=$(sed -n 's/^plan-change .* decision=\([^ ]*\) .*/\1/p' "$T/ev" | tail -n 1); [ -n "$DC" ] && ! cat .vid/plans/decisions/"$DC"* | grep -iq owner || fail 'the plan decision names the owner'
  cat .vid/plans/decisions/"$DC"* | grep -q test-evidence || fail 'the plan change does not say test-evidence'
  tail -n 1 .vid/plan/ratified | grep -q ' words=ViD, by the spec: REQ-001$' || fail "the ratification: $(tail -n 1 .vid/plan/ratified)"
else ! grep -q '^plan-change ' "$T/ev" || fail 'a landing in GitHub manual changed the plan'; sh "$CHECKS/next.sh" pending > "$T/out" 2>&1 || fail 'pending'; grep -q "^pending${TB}added${TB}ROW-021" "$T/out" || fail 'the landed row does not wait for the apply'; fi
grep -q "draft:$D1${TB}yes${TB}REQ-001${TB}RM${TB}landed\$" "$QD/answers" || fail 'the landing is not an answer of RM'
qs status; ok "finding:7:1 — breaks REQ-001.* · by RM"; ok "draft:$D1 — REQ-001 · by RM"
blk; ! grep -q 'finding:7:1$\|stage:1:1:[13]$' "$T/bl" || fail "the close still waits on a landed finding: $(cat "$T/bl")"
# a draft ViD may not land: each planted from the first, refused, then asked, nothing landed; then declined, for the next
H1=$(git rev-parse HEAD); n=$D1
plant() { n=$((n + 1)); X=$DRS/$n; cp -R "$T/d1" "$X"; echo "$H1" > "$X/base"; git show HEAD:INVENTORY.md > "$X/files/INVENTORY.md"; NR=$(row ROW-022 'A digest is sent before noon. Fails if one is sent later.' "${1:-}")
  awk -v l="$NR" '{ print } index($0, "ROW-021 ") == 1 { print l }' "$X/files/INVENTORY.md" > "$T/i" && cat "$T/i" > "$X/files/INVENTORY.md"; printf 'added\tROW-022\n' > "$X/sets"; }
asked() { qs answer "draft:$n" --by RM yes REQ-001; [ "$RC" != 0 ] && grep -q "owner's" "$T/out" || fail "ViD's yes was taken: $1"; [ -f "$X/asked" ] && [ ! -f "$X/landed" ] && [ "$(git rev-parse HEAD)" = "$H1" ] || fail "not asked, or landed: $1"; grep -q "^draft:$n	" "$QD/items" || fail "no line for the owner: $1"
  ! grep -q "draft:$n${TB}yes" "$QD/answers" || fail "an answer recorded: $1"; : > "$X/declined"; }
plant; printf 'reset\tROW-001\n' >> "$X/sets"; asked 'a row reset'
plant; printf 'reached\tROW-001\tREQ-001\n' >> "$X/sets"; asked 'a row reached'
plant; cp PRD.md "$X/files/PRD.md"; asked 'a change to PRD.md'
plant; printf 'STAGES.md\n' > "$X/deleted"; asked 'a file deleted'
plant; grep -v '^ROW-019 ' "$X/files/INVENTORY.md" > "$T/i"; cat "$T/i" > "$X/files/INVENTORY.md"; asked 'a row taken out'
plant; printf 'finding ROW-022 | it repeats ROW-001\n' > "$X/review"; asked 'a review with a finding'
plant 'owed: sign-off — the lawyer · before stage 1 closes'; asked 'a sign-off'
plant 'owed: owner-decision — OQ-9 pending'; asked 'a limit nobody set'
plant 'OWED: sign-off — the lawyer · before stage 1 closes'; asked 'a sign-off in capitals'
plant; RC=0; sh "$LS" "$n" --words REQ-001 --by RM > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] && [ ! -f "$X/landed" ] && [ "$(git rev-parse HEAD)" = "$H1" ] || fail "a draft landed as ViD's that the queue did not read"; : > "$X/declined"
plant; rm -f "$X/for"; asked 'no finding named'
plant; printf 'finding:7:1\nfinding:7:5\n' > "$X/for"; asked 'a finding the owner ruled'
# asked, a draft lands by the owner's yes, in the owner's words, as before
change "$(row ROW-022 'A digest is sent before noon. Fails if one is sent later.')"
draft 'a digest before noon' --for finding:7:2; qs answer "draft:$DN" --by RM yes REQ-001; [ "$RC" != 0 ] || fail 'a draft for an unruled finding landed by ViD'
QN=$(qof "draft:$DN"); H2=$(git rev-parse HEAD); qs answer "$QN" yes 'Yes, before noon'; [ "$RC" = 0 ] || fail "the owner's yes was refused"
git log --format=%B "$H2..HEAD" > "$T/msg"; grep -qx 'Owner: "Yes, before noon"' "$T/msg" && grep -qx "The owner's yes, during the run: \"Yes, before noon\"" "$T/msg" || { cp "$T/msg" "$T/out"; fail "the owner's landing lost their words"; }
# a yes given in the owner's place says so everywhere, and no trailer quotes the owner
change "$(row ROW-024 'A digest is sent once a day. Fails if two are sent on one day.')"
draft 'one digest a day' --for finding:7:2; H4=$(git rev-parse HEAD); wc -l < .vid/metrics-events > "$T/m0"; [ "$MODE" = manual ] || { qs control auto on 'decide for me'; ok '^Automated mode is on'; qs answer "draft:$DN" --by delegate yes 'as recommended'; [ "$RC" != 0 ] || fail 'a row no answer asked for landed in the owner'"'"'s place'; qs answer findings:7 --by delegate 2 row "$P"; [ "$RC" = 0 ] || fail 'a broken promise ruled in the owner'"'"'s place was refused'; wc -l < .vid/metrics-events > "$T/m0"; }
qs answer "draft:$DN" --by delegate yes 'as recommended'; if [ "$MODE" = manual ]; then [ "$RC" != 0 ] || fail 'a yes in the owner'"'"'s place was taken in GitHub manual'; : > "$DRS/$DN/declined"; else [ "$RC" = 0 ] || fail "a delegate's yes was refused"
git log --format=%B "$H4..HEAD" > "$T/msg"; sed -n "$(($(cat "$T/m0") + 1)),\$p" .vid/metrics-events > "$T/ev"
grep -qx "ViD's yes, in the owner's place: \"as recommended\"" "$T/msg" && grep -q "^Decisions: admits .* — ViD's yes, in the owner's place$" "$T/msg" && ! grep -q "^Owner:\|[Tt]he owner's yes" "$T/msg" || { cp "$T/msg" "$T/out"; fail "a delegate's yes reads as the owner's in the commits"; }
! grep -q "the owner's yes" "$T/ev" || { cp "$T/ev" "$T/out"; fail "a delegate's yes reads as the owner's in the events"; }
[ "$MODE" = manual ] || { grep '^plan-change ' "$T/ev" | grep -q "ViD's yes, in the owner's place, to draft $DN" && tail -n 1 .vid/plan/ratified | grep -q " words=ViD, in the owner's place: as recommended$"; } || fail "the plan change or the ratification does not say whose yes: $(tail -n 1 .vid/plan/ratified)"; fi
# limits nobody set (part I): the draft of a finding ViD ruled carries their table as its own answer row, so ViD's yes is refused and the draft
# asked; the owner's one yes lands the rows and the answer, and no second question stands (limit-waits shows that the row goes out)
ig() { sh "$CHECKS/inventory.sh" 2>&1 | grep '^GAP ' || :; }; ig > "$T/g0"   # the toy's own gaps, before
A='a yes to this draft approves: ROW-023, a digest is built within 10 minutes, against a digest that comes after the morning'
change "$(row ROW-023 'A digest is built in time. Fails if one is still not built 10 minutes after its hour.')"
{ cat PRD.md; printf '\n### 2026-11-16 (the self-test)\n\n```vid-prd-answers\nA-309 | human | 2026-11-16 | Q: which limits does this change set? | A: %s | settles: REQ-001\n```\n' "$A"; } > "$T/p" && cat "$T/p" > PRD.md
draft 'a digest built in time' --for finding:7:1; H3=$(git rev-parse HEAD); qs answer "draft:$DN" --by RM yes REQ-001; [ "$RC" != 0 ] && [ "$(git rev-parse HEAD)" = "$H3" ] || fail 'ViD landed a limit nobody set'
ok "draft $DN is the owner's to answer, and is asked: it changes PRD.md"; QN=$(qof "draft:$DN"); cut -f1 "$QD/items" | grep -vx "draft:$DN" | sort > "$T/q0"
qs answer "$QN" yes 'Yes, with those limits'; [ "$RC" = 0 ] || fail "the owner's yes to a draft with its limits was refused"
git show HEAD:PRD.md | grep -qF "| A: $A |" && git show HEAD:INVENTORY.md | grep -q '^ROW-023 ' || fail 'HEAD lacks the answer or its row'; git log --format=%B "$H3..HEAD" | grep -qx 'Owner: "Yes, with those limits"' || fail "the limits' landing lost the owner's words"
sh "$CHECKS/prd.sh" > "$T/out" 2>&1 || fail 'prd.sh refuses the answer row'; ig | cmp -s - "$T/g0" || { ig > "$T/out"; fail 'inventory.sh has a gap more for the landed row'; }
qs sync; cut -f1 "$QD/items" | sort | cmp -s - "$T/q0" || { diff "$T/q0" "$QD/items" > "$T/out" || :; fail 'a second question stands after the yes'; }
done
exit 0
