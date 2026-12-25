#!/bin/sh
# Purpose: selftest case — a step stops growing once its work is accepted (PD-11), in GitHub auto and in GitHub manual, on the ticket writer's
# toy. A finding of an accepted ticket that breaks a promise goes into the ticket's own step at once, by ViD, as before; one that does not is set
# aside, `waits`: no door line, no question of its own, and it stands in the one review at its stage's end, named as set aside; chosen there, its
# row is in a step of stage 2 (GitHub auto: by the draft; GitHub manual: the re-plan's check takes it there). Refused, no record changed: a
# ticket not accepted, one ruled already, a line of the grade, a ticket in no step, no words. A stage's own finding waits the same. The owner's
# `row` after it wins, into the ticket's own step, and it is asked no more. A held row's `e` goes to the next stage; in the last stage, the own
# step. `later 2` is asked as stage 2 begins. In the last stage the review says so, and the completion report names what waited. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT
HOME=$T0/home; export HOME; mkdir -p "$HOME"   # a home of the case's own
. "$CHECKS/selftest/fixtures/tw-toy.sh"
TB=$(printf '\t'); QS=$CHECKS/queue.sh; LS=$CHECKS/land.sh; CS=$CHECKS/close.sh; QD=.vid/decide/queue; DRS=.vid/decide/drafts; MODE=''; T=$T0
fail() { echo "finding-waits-next-stage${MODE:+ ($MODE)}: $*" >&2; cat "$T/out" >&2 2>/dev/null || :; exit 1; }
qs() { RC=0; sh "$QS" "$@" > "$T/out" 2>&1 || RC=$?; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
line() { grep -q "^$1$TB.*$2" "$QD/items" || { cp "$QD/items" "$T/out"; fail "no item $1 saying: $2"; }; }; none() { ! grep -q "^$1$TB" "$QD/items" || { cp "$QD/items" "$T/out"; fail "an item $1"; }; }
recs() { cat "$QD/answers" "$QD/doors" .vid/tw/known-findings .vid/metrics-events 2>/dev/null | cksum; }; qof() { awk -F'\t' -v k="$1" '$1 == k { print $2; exit }' "$QD/ids"; }
refused() { _w=$1; shift; recs > "$T/r0"; qs answer "$@"; [ "$RC" != 0 ] || fail "not refused: $_w"; recs | cmp -s - "$T/r0" || fail "a refusal changed a record: $_w"; }
# cand <stage> <c> <finding line>…: the stage's candidate c, named, its full run passed, its grade read, its walk done
cand() { F=.vid/decide/stage/$1/$2; mkdir -p "$F/w1"; printf 'issue\t9%s\ncommit\t%s\nasked\t2026-11-1%sT10:00:00Z\n' "$2" "$XC" "$2" > "$F/ask"; printf 'issue\t8%s\ncommit\t%s\nreqs\tREQ-001\n' "$2" "$XC" > "$F/s1ask"; shift 2
  echo "$XC" > "$F/commit"; : > "$F/named"; : > "$F/passed"; : > "$F/s1done"; : > "$F/w1/done"; : > "$F/findings"; [ $# -eq 0 ] || printf '%s\n' "$@" > "$F/findings"; }
# tick <n> <step or -> <accepted|open> <finding line>…: a ticket, its newest evidence and, accepted, its merge
tick() { t_=$1; s_=$2; a_=$3; shift 3; [ "$s_" = - ] || printf 'published %s kind=step step=%s rows=ROW-001 at=2026-11-09T10:00:00Z\n' "$t_" "$s_" >> .vid/tw/log
  if [ "$MODE" = manual ]; then echo "$H" > .vid/decide/last-step-$t_; e_=step-$t_; else e_=pr-$t_; printf '%s\t%s\t%s\t%s\n' "$([ "$a_" = open ] && echo open || echo merged)" "$t_" "$t_" "$H" >> .vid/round/read; fi
  { printf 'ticket %s, head %s\n' "$t_" "$H"; [ $# -eq 0 ] || printf 'finding: %s\n' "$@"; } > .vid/results/$e_-$h.txt; [ "$a_" = accepted ] || return 0
  printf '%s %s %s open=0 at=2026-11-09T11:00:00Z\n' "$e_" "$t_" "$h" >> .vid/decide/accepted-at; echo "$t_" >> .vid/decide/merged-prs; printf '%s\t%s\t%s\t%s\n' "$t_" "$t_" "$XC" "$XC" >> .vid/decide/merges; }
conds() { sh "$CS" conds "$1" > "$T/cc" 2>&1 || :; grep '^5 ' "$T/cc" > "$T/out" || : > "$T/out"; }; num() { awk -F'\t' -v k="$1" '$2 == k { print $1 }' ".vid/decide/stage/$2/$3/lows"; }
# held <ticket>: ROW-002 of it held, as a stopped step leaves it
held() { if [ "$MODE" = manual ]; then k_=step-$1; else k_=$1; fi; printf 'ROW-002\theld\theld\t%s\t%s\t2026-11-09T12:00:00Z\n' "$k_" "$h" > .vid/decide/state
  case $k_ in step-*) f_=$k_ ;; *) f_=pr-$k_ ;; esac; printf 'ROW-002\t-\theld\ta product failure\t-\theld — a product failure\t-\tfailed\n' > ".vid/decide/$f_-$h.rows"; echo "$H" > ".vid/decide/last-$f_"; }

for MODE in auto manual; do T=$T0/$MODE; mkdir -p "$T"; cd "$T0"; : > "$T/out"
tw_toy "$T/toy"; sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'
[ "$MODE" = auto ] || { printf 'setup-answered key=github-mode value="manual" words="manual" at=2026-11-03T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied; }
printf 'none\n' > "$T/rv"; mkdir -p .vid/round .vid/decide .vid/results .vid/tw/out; : > .vid/round/read; XC=$(git --git-dir="$T/code.git" rev-parse main); H=0123456789ab0123456789ab0123456789ab0123; h=0123456789ab
[ "$MODE" = auto ] || git --git-dir="$T/code.git" update-ref refs/heads/main "$XC"; [ -d .vid/code ] || git clone -q --bare "$T/code.git" .vid/code
touch .vid/decide/counts .vid/decide/limits .vid/decide/rulings .vid/decide/halted .vid/decide/record
BRK='breaks REQ-001: a job is lost from the mail | no row: ROW-001, which tries no late feed | no answer against'; WHY='the product does it right; only a test for it is missing'
tick 7 S02 accepted 'bug medium — a late feed hides a job' 'rule medium — no test tries an empty feed'; tick 8 S03 open 'bug medium — a slow page'; tick 9 - accepted 'bug medium — in no step'
tick 10 S02 accepted 'rule medium — no test tries two mails'; cand 1 1 'finding: rule medium — no test reads the footer' 'grade REQ-001 partial — a late job is not in the mail' 'finding: bug medium — the archive has no search'
qs sync; [ "$RC" = 0 ] || fail 'the sync failed'; line findings:7 'findings of #7 · 0 high, 2 medium'
# before acceptance nothing changes; what cannot wait is refused, nothing recorded
refused 'a ticket not accepted' "$(qof findings:8)" --by RM 1 waits "$WHY"; ok '#8 is not accepted yet'
refused 'a ticket in no step' "$(qof findings:9)" --by RM 1 waits "$WHY"; refused 'no words' "$(qof findings:7)" --by RM 2 waits ''; refused 'a line of the grade' "$(qof stage:1:1:2)" --by RM waits "$WHY"; ok 'a requirement not kept'
qs answer "$(qof findings:8)" --by RM 1 row "$BRK"; [ "$RC" = 0 ] || fail 'a finding before acceptance is not ruled as before'; ok 'into step S03'
# a broken promise: at once, into its own step. The other waits: no door line, no question
qs answer "$(qof findings:7)" --by RM 1 row "$BRK"; [ "$RC" = 0 ] || fail 'the broken promise was refused'; ok '^door: /vid fix — a new row for the finding of #7: bug medium — a late feed'; ok 'into step S02'
cp "$QD/doors" "$T/d0"; qs answer "$(qof findings:7)" --by RM 2 waits "$WHY"; [ "$RC" = 0 ] || fail 'waits was refused'
ok "^waits finding:7:2 — rule medium — no test tries an empty feed ($WHY) · for stage 2, chosen at stage 1's end · to have it now instead: answer findings:7 2 row"; no '^door: '; cmp -s "$QD/doors" "$T/d0" || fail 'a door is kept for it'
refused 'ruled already' "$(qof findings:7)" --by RM 2 waits "$WHY"; qs answer "$(qof findings:10)" --by RM 1 waits "$WHY"; qs answer "$(qof stage:1:1:1)" --by RM waits "$WHY"; [ "$RC" = 0 ] || fail "a stage's own finding does not wait"; ok '^waits stage:1:1:1 — '
qs sync; none findings:7; none findings:10; none stage:1:1:1; no 'empty feed'
# the owner's word wins, at any time
qs answer findings:10 1 row 'Do it now, please'; [ "$RC" = 0 ] || fail "the owner's row after waits was refused"; ok '^door: .* (the owner: Do it now, please) .*into step S02'
# the owner's own later <M>: asked as stage 2 begins
qs answer "$(qof stage:1:1:3)" later 2 'with the archive'; [ "$RC" = 0 ] || fail 'later 2 was refused'; qs sync; none stage:2:moved:stage:1:1:3
sed 's/^stage: .*/stage: 2/' .vid/RUN-STATE.md > "$T/rs"; cp .vid/RUN-STATE.md "$T/rs1"; cat "$T/rs" > .vid/RUN-STATE.md; grep -q '^stage: 2' .vid/RUN-STATE.md || { { cat "$T/rs1"; echo 'stage: 2'; } > .vid/RUN-STATE.md; }
qs sync; line stage:2:moved:stage:1:1:3 'the archive has no search · rule it'; cat "$T/rs1" > .vid/RUN-STATE.md
# the stage's end: the close waits for the one review, which names what was set aside
qs answer "$(qof findings:9)" 1 no 'fine'; qs answer "$(qof stage:1:1:2)" no 'fine'; conds 1; ok ': stage:1:1:lows$'; no ': finding:7:2$'; no ': stage:1:1:1$'; no ': finding:10:1$'"$TB"; qs sync
NA=$(num finding:7:2 1 1); NB=$(num stage:1:1:1 1 1); [ -n "$NA" ] && [ -n "$NB" ] && [ -z "$(num finding:10:1 1 1)" ] || { cp .vid/decide/stage/1/1/lows "$T/out"; fail 'the list of the review'; }
# a newer evidence file without the finding loses nothing
if [ "$MODE" = manual ]; then ev7=step-7; else ev7=pr-7; fi; printf 'ticket 7, head later\n' > ".vid/results/$ev7-ffffffffffff.txt"; touch -t 203001010000 ".vid/results/$ev7-ffffffffffff.txt"; conds 1; ok ': stage:1:1:lows$'
[ "$(num finding:7:2 1 1)" = "$NA" ] || { cp .vid/decide/stage/1/1/lows "$T/out"; fail 'a finding set aside is lost with a newer evidence file'; }; rm ".vid/results/$ev7-ffffffffffff.txt"; conds 1; qs sync
line stage:1:1:lows "stage 1: 2 findings to review at once, set aside by ViD after the work was accepted: [12],[12] · answer act"
if [ "$MODE" = auto ]; then line stage:1:1:lows 'those you name are worked on in stage 2, and this stage closes without them'; else line stage:1:1:lows 'those you name are placed by the re-plan (planning-analysis), in a step of stage 2'; fi
OW='The empty feed, the footer can stay'; qs answer "$(qof stage:1:1:lows)" act "$NA" "$OW"; [ "$RC" = 0 ] || fail 'act was refused'; ok '^door: .*no test tries an empty feed.*--for finding:7:2'; no 'footer; '
if [ "$MODE" = auto ]; then ok 'into a step of stage 2, moved by the owner'; else ok 'placed by the re-plan, in a step of stage 2'; fi
grep -q "stage:1:1:1${TB}known${TB}$OW" "$QD/answers" || fail 'the one not chosen is not a known limit'
# its row: GitHub auto in the draft; GitHub manual by the re-plan, whose check takes it in a step of stage 2
R='ROW-021 | behavior | REQ-001 | anonymous | n/a | An empty feed sends no mail. Fails if a mail with no job is sent. | REQ-001 | owed: spec-only — ticket | origin: REQ-001'
{ cat PRD.md; printf '\n### 2026-11-15 (the self-test)\n\n```vid-prd-answers\nA-307 | human | 2026-11-15 | Q: which findings of stage 1 are worked on? | A: %s | settles: REQ-001\n```\n' "$OW"; } > "$T/p"; cat "$T/p" > PRD.md
awk -v l="$R" '{ print } index($0, "ROW-020 ") == 1 { print l }' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md; set -- --review "$T/rv" --why 'an empty feed' --for finding:7:2
awk '{ print } /^standing work \|/ { print "ROW-021 | moved: STAGE-2 A-307" }' PLAN.md > "$T/pl"; sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md > "$T/blk0"; grep -q '^step S05 .*rows: ROW-017 ' "$T/blk0" || fail 'the toy has no S05'
sed 's/^\(step S05 .*rows: ROW-017 \)/\1ROW-021 /; s/^needs ROW-017 /needs ROW-017 ROW-021 /' "$T/blk0" > "$T/blk"; [ "$MODE" = manual ] || { cat "$T/pl" > PLAN.md; set -- "$@" --plan "$T/blk"; }
RC=0; sh "$LS" draft "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail 'the draft was refused'; D1=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); qs answer "draft:$D1" --by RM yes stage:1:1:lows; [ "$RC" = 0 ] && [ -f "$DRS/$D1/landed" ] || fail 'the draft did not land on the act answer'
if [ "$MODE" = auto ]; then sh "$CHECKS/planner.sh" check > "$T/out" 2>&1 || fail 'the plan does not pass its check'; sh "$CHECKS/planner.sh" rows | awk -F'\t' '$1 == "ROW-021" { print $5 }' | grep -qx 2 || fail 'the row is not of stage 2'
else mkdir -p "$T/cd"; grep -v '^```' "$T/blk" > "$T/cd/block"; cp "$T/pl" "$T/cd/PLAN.md"; sh "$CHECKS/replan.sh" check "$T/cd/block" > "$T/out" 2>&1 || :; no 'in step S05 of stage'; ok .; no '^rule-1 '; rm "$T/cd/PLAN.md"; sh "$CHECKS/replan.sh" check "$T/cd/block" > "$T/out" 2>&1 || :; ok '^rule-4 .* in step S05 of stage'; fi   # without the line the step would be of two stages
# a stopped step's follow-up: the next stage; and in the last stage its own step
if [ "$MODE" = manual ]; then fu='placed by the re-plan, in a step of stage 2'; ow='into step S05, placed by the re-plan'; else fu='into a step of stage 2, moved by the owner'; ow='into step S05, sent in its follow-up ticket after #12'; fi
tick 11 S02 open; held 11; qs sync; line held:ROW-002 '(e) a follow-up'; qs answer "$(qof held:ROW-002)" e 'later will do'; [ "$RC" = 0 ] || fail 'e was refused'; ok "^door: .*a follow-up of ROW-002: .* · $fu$"; no 'into step S02'
tick 12 S05 open; held 12; qs answer "$(qof held:ROW-002)" e 'later will do'; [ "$RC" = 0 ] || fail 'e was refused in the last stage'; ok "^door: .*a follow-up of ROW-002: .* · $ow"
cp .vid/RUN-STATE.md "$T/rs2"; grep -v '^step S05 ' "$T/rs2" > .vid/RUN-STATE.md; tick 14 S02 open; held 14; qs answer "$(qof held:ROW-002)" e 'later will do'; ok "^door: .*a follow-up of ROW-002: .* · $fu$"; cat "$T/rs2" > .vid/RUN-STATE.md   # no step of stage 2 is planned yet: it is the next one all the same
# the last stage: what waits is asked at its end, and the report names it
tick 13 S05 accepted 'rule medium — no test tries a long title'; cand 2 1; qs sync; qs answer "$(qof findings:13)" --by RM 1 waits "$WHY"; [ "$RC" = 0 ] || fail 'waits was refused in the last stage'; ok 'stage 2 is the last: asked at its end, to work on it then or leave it a known limit'; no '^door: '
conds 2; ok ': stage:2:1:lows$'; qs sync; [ "$MODE" = auto ] || line stage:2:1:lows '(planning-analysis), before this stage closes'; line stage:2:1:lows '1 finding to review at once, set aside by ViD after the work was accepted: 1 · '; [ "$MODE" = manual ] || line stage:2:1:lows 'working on any of them makes a new build before the stage closes'
qs answer "$(qof stage:2:1:lows)" act none 'leave it'; [ "$RC" = 0 ] || fail 'act none was refused'; conds 2; no ':lows$'; no ': finding:13:1$'; grep -qx 'rule medium — no test tries a long title' .vid/tw/known-findings || fail 'it is no known finding'
sh "$CHECKS/end.sh" complete > "$T/out" 2>&1 || :; cp .vid/decide/completion.md "$T/out" 2>/dev/null || fail 'no completion report'; ok "finding:13:1: $WHY"
done
exit 0
