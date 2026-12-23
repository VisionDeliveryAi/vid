#!/bin/sh
# Purpose: selftest case — what a row's own step cannot show is on record and shown by a later step (the testing strategy, part K), in GitHub
# manual and, the toy switched, in GitHub auto (fixtures/ask-pull.sh). `plan.sh later`: each refusal, changing nothing; `open` with a step,
# `carried` with a deploy-owed row; list by step and by stage; `ready … settle <k> later`; a plan change that takes a step away from an open
# item refused until the item has another, one of the new plan too, and a retired row taking its items with it. The first ticket is accepted
# with nothing said of the item, a skipped case of that part too. At the named step's: a green case of another part, or none, holds the decision once, with the name looked
# for, then is `request not met`; one skipped in one report beside a green row in another does not show it; a green case with the part in
# its name does, with the head on record. Open, the stage does not close; ruled, it does. A follow-up whose rows are all accepted is not
# accepted already while its step has an open item. A ticket other than the step's own, a fix or a reached one, is asked for an item its text names alone. `unmet` tells the item before an acceptance outside ViD. With no record, the evidence,
# the decision and the blockers read as before. Env: CHECKS.
# selftest-limit: 1800 s — 24 decisions on the fake gh, at the rate of auto-requests-hold
# selftest-reads: its fixture alone — the toy, the fake gh and the records it writes
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/ask-pull.sh"
TB=$(printf '\t'); MODE=manual
fail() { echo "later-record ($MODE): $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
DS=$CHECKS/decide.sh; D=.vid/decide; LR=.vid/plan/later
lat() { RC=0; sh "$CHECKS/plan.sh" later "$@" > "$T/out" 2>&1 || RC=$?; }
no() { _w=$1; shift; cat $LR > "$T/l0" 2>/dev/null || : > "$T/l0"; lat "$@"; [ "$RC" = 1 ] && grep -q "^ViD plan: refused — .*$_w" "$T/out" || fail "not refused for '$_w': later $*"; cat $LR 2>/dev/null | cmp -s - "$T/l0" || fail "a refusal changed the record: later $*"; }
item() { grep -qxF "$(printf '%s\t%s\t%s\t%s\t%s\t%s' "$@")" $LR || { cat $LR > "$T/out"; fail "the record does not hold: $*"; }; }
ac_project "$T/p" || fail 'the toy could not be made'
# ROW-001 with two failures and three cases
awk -F'|' -v OFS='|' '$1 == "ROW-001 " { $6 = " Each saved search gets one digest a day. Fails if (1) a job appears again in a later digest for the same search; (2) one search gets two digests on the same day. "; $0 = $0 " | cases: [1] two days in a row; [2] a job held over a day; [3] the mail service sends one digest twice" } { print }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
git commit -qam 'ROW-001, its failures and cases'; git rev-parse HEAD > .vid/tw/applied; ac_plan || fail 'the plan could not be recorded'
# refused, the record as it was
cp .vid/RUN-STATE.md "$T/rsm"; sed 's/^mode: tickets/mode: develop/' "$T/rsm" > .vid/RUN-STATE.md; no 'on record in ticket mode alone' 'ROW-001:[3]' S04 'why'; cp "$T/rsm" .vid/RUN-STATE.md   # local develop keeps no such record
no 'is no <row>:<parts>' ROW-001 S04 'why'; no 'is no <row>:<parts>' 'ROW-001:3' S04 'why'; no 'is no <row>:<parts>' 'ROW-001:[3]x' S04 'why'
no 'the reason has no words' 'ROW-001:[3]' S04 ' '
no 'ROW-001 has no \[4\]: its parts are (1) (2) \[1\] \[2\] \[3\]' 'ROW-001:[4]' S04 'why'; no 'ROW-001 has no (3)' 'ROW-001:(3)' S04 'why'; no 'ROW-012 has no \[1\]: the inventory gives it no numbered' 'ROW-012:[1]' S04 'why'
no 'S03 does not build on S02' 'ROW-001:[3]' S03 'why'; no 'S01 does not build on S02' 'ROW-001:[3]' S01 'why'; no 'S02 does not build on S02' 'ROW-001:[3]' S02 'why'
no 'S99 is neither a step' 'ROW-001:[3]' S99 'why'; no 'ROW-012 is neither a step' 'ROW-001:[3]' ROW-012 'why'
no 'that is all ROW-001 has: move the row' 'ROW-001:(1)(2)[1][2][3]' S04 'why'
# added: a step open, its parts in one order; a row that waits for a deploy gate carried; another open item of the same part given another step
lat 'ROW-001:[3]' S05 'the mail service of the toy sends no digest twice'; [ "$RC" = 0 ] || fail 'a right item refused'; item ROW-001 '[3]' S05 open 'the mail service of the toy sends no digest twice' -
lat 'ROW-001:[3]' S04 'only the failure log sees it'; [ "$RC" = 0 ] || fail 'the item is not given another step'; item ROW-001 '[3]' S04 open 'only the failure log sees it' -; [ "$(grep -c . $LR)" = 1 ] || fail 'the item stands twice'
lat 'ROW-001:[2], (2)' S05 'a day must pass'; item ROW-001 '(2)[2]' S05 open 'a day must pass' -
no '\[3\] is in another item already' 'ROW-001:[3][1]' S05 'why'; no 'that is all ROW-001 has' 'ROW-001:(1)[1]' S04 'why'
lat 'ROW-001:[1]' ROW-010 'only the test site sends'; item ROW-001 '[1]' ROW-010 carried 'only the test site sends' -
no 'holds no open' ruled 'ROW-001:[1]' --words 'leave it'
lat list --step S04; [ "$(cat "$T/out")" = "$(grep "${TB}S04$TB" $LR)" ] || fail 'list --step'; lat list --stage 2; [ "$(cut -f3 "$T/out")" = S05 ] || fail 'list --stage 2'; lat list --stage 1; [ "$(cut -f3 "$T/out")" = S04 ] || fail 'list --stage 1'
lat list; cmp -s "$T/out" $LR || fail 'list'
# a readiness point settled by an item on record
printf 'finding S02 1 number ROW-001 | how many digests\nfinding S02 2 number ROW-012 | how many jobs\n' > .vid/plan/ready
settle() { RC=0; sh "$CHECKS/plan.sh" ready S02 settle "$@" > "$T/out" 2>&1 || RC=$?; }
settle 1 later 'ROW-001:[2]' 'shown later'; [ "$RC" = 1 ] && grep -q 'holds no ROW-001:\[2\]' "$T/out" || fail 'settled by no item'
settle 2 later 'ROW-001:[3]' 'shown later'; [ "$RC" = 1 ] && grep -q "ROW-001 is none of finding 2's rows" "$T/out" || fail "settled by another row's item"
settle 1 later 'ROW-001:[3]' 'shown later'; [ "$RC" = 0 ] && grep -q '^settled S02 1 later ROW-001:\[3\] at=.* | shown later$' .vid/plan/ready || fail 'not settled by the item'; rm -f .vid/plan/ready
# a plan change: S05 taken away, then replaced by S06, with the item given it from the new plan; the row retired, its items gone
chg() { sh "$CHECKS/event.sh" 'stage name=replan state=start session=ac-plan records=29' > /dev/null 2>&1; RC=0; sh "$CHECKS/plan.sh" change "$@" --trigger unknown --expect 'the same rows' > "$T/out" 2>&1 || RC=$?; sh "$CHECKS/event.sh" 'stage name=replan state=end session=ac-plan' > /dev/null 2>&1; }
cp .vid/RUN-STATE.md "$T/rs0"; sed 's/^step S05 /step S06 /' "$T/rs0" > .vid/RUN-STATE.md; h0=$(grep -c '^plan-change ' .vid/metrics-events)
chg split 'S05 under another name'; [ "$RC" = 1 ] && grep -q 'removes a step that is to show a part of a row: ROW-001 (2)\[2\], to be shown by S05' "$T/out" && [ "$(grep -c '^plan-change ' .vid/metrics-events)" = "$h0" ] || fail 'a step an item waits for is taken away'
cp .vid/RUN-STATE.md "$T/rs1"; cp "$T/rs0" .vid/RUN-STATE.md; no 'S06 is neither a step' 'ROW-001:(2)[2]' S06 'the new name'
sed -n '/^```vid-plan/,/^```$/p' "$T/rs1" | sed '1d;$d' > "$T/blk"; lat 'ROW-001:(2)[2]' S06 'the new name' --block "$T/blk"; [ "$RC" = 0 ] || fail 'no step of the new plan is taken'
cp "$T/rs1" .vid/RUN-STATE.md; chg split 'S05 under another name'; ! grep -q 'is to show a part' "$T/out" || fail 'refused still'; [ "$RC" = 0 ] || fail 'the change is refused'
printf '%s\t(1)\tS04\topen\ta row retired since\t-\n' ROW-998 >> $LR; cp .vid/RUN-STATE.md "$T/rs1"; sed 's/^\(step S06 .*\)name: /\1name: the /' "$T/rs1" > .vid/RUN-STATE.md
chg other 'a name'; [ "$RC" = 0 ] || fail 'a name is refused'; ! grep -q ROW-998 $LR && [ "$(grep -c . $LR)" = 3 ] || fail 'a retired row keeps its item, or another lost its own'
lat ruled 'ROW-001:(2)[2]' --words 'two digests a day are fine'; item ROW-001 '(2)[2]' S06 ruled 'the new name' 'the owner: two digests a day are fine'
REC=$(cat $LR); reset() { printf '%s\n' "$REC" > $LR; }
blk() { sh "$CHECKS/queue.sh" blockers --stage "$1" --steps 'S01 S02 S03 S04' > "$T/out" 2>&1 || fail 'blockers failed'; }
blk 1; grep -qx '5 later:ROW-001:\[3\]' "$T/out" || fail 'an open item does not hold its stage'; blk 2; ! grep -q 'later:' "$T/out" || fail 'another stage is held'
# tk <step> <kind> <follows or -> <row>…: a ticket, its number N
tk() { _s=$1; _k=$2; _f=$3; shift 3; N=$(gh_issue "Step $_s"); { mn_ticket "$N" "$_s" "$_k" "$@" | awk -v f="$_f" '{ print } f != "-" && /^- rows: / { print "- follows: #" f }'; printf '\n## Engines\n\n- primary: alpha\n\n## Faulted rows\n\nnone\n'; } > ".vid/tw/out/issue-$N.md"
  printf 'published %s kind=%s step=%s rows=%s at=2026-11-18T09:00:00Z\n' "$N" "$_k" "$_s" "$(echo "$@" | tr ' ' ,)" >> .vid/tw/log; }
# rep <case>…: a report at C in GitHub manual, at the head of the ticket's pull request in GitHub auto; nc: a new commit; ask: the decision, in $T/out
nc() { if [ "$MODE" = manual ]; then tk_dev "more of $N"; C=$(git -C "$T/dev" rev-parse HEAD); else if [ -z "${P:-}" ]; then ap_pull "t-$N" "$(printf 'ticket: #%s\n\nDecisions: none' "$N")"; P=$AP_P; else ap_push "t-$N"; fi; C=$AP_H; fi; h=$(printf %.12s "$C"); k=0; }
rep() { k=$((k + 1)); if [ "$MODE" = manual ]; then ac_report "m$N-$h-x$k" 'A. Person' "$C" "u.xml=$*"; else rr_put "pr-$P-$h-1" results.txt "$(printf 'by: TM\ncommit: %s' "$C")"; rr_put "pr-$P-$h-1" cases-alpha.xml "$(rr_cases "$@")"; ac_send "pr-$P-$h-1"; fi; }
# rev <row>…: the review of the ticket, nothing found
rev() { if [ "$MODE" = manual ]; then AC_N=$N; _g=; for _r; do _g="$_g$_r kept — seen
"; done; ac_grade "$C" "$_g"; else rr_put "red-$N-1" results.txt "$(printf 'by: TM\ncommit: %s\nrows: %s' "$AC_RED" "$*")"; rr_put "red-$N-1" cases-alpha.xml "$(for _r; do echo "$_r=fail:a"; done | { set --; while read -r _r; do set -- "$@" "$_r"; done; rr_cases "$@"; })"; ac_send "red-$N-1"
    rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\n' "$C"; for _r; do echo "$_r kept — seen"; done)"; ac_send "grade-pr-$P-$h-1"; fi; }
ask() { if [ "$MODE" = manual ]; then AC_N=$N; ac_ask "$C"; ac_round accept "$N"; ac_last > "$T/out"; E=.vid/results/step-$N-$h.txt; else E=.vid/results/pr-$P-$h.txt
    rm -f "$D/posted-pr-$P-$h"; sh "$CHECKS/github.sh" results-fetch > /dev/null; sh "$CHECKS/results.sh" read --ticket "$N" --pr "$P" --head "$C" > /dev/null 2> "$T/out" || fail 'the read failed'; for _o in '' --post; do sh "$DS" decide --ticket "$N" --pr "$P" --head "$C" $_o > "$T/out" 2>&1 || fail 'the decision failed'; done; ap_lastp "$P" > "$T/out"; fi; }
is() { [ "$(sed -n 2p "$T/out")" = "ticket: $1" ] || fail "$2: not '$1'"; }
OPEN='requests open — each request above asks for one added test, this once: a later ask is not held by it'
RQ='request ROW-001 [3] — to be shown by this ticket: a test whose name holds ROW-001 and "case 3", passed at this head'
held() { is 'not yet' "$1"; [ "$(grep -cxF "$RQ" "$T/out")" = 1 ] && grep -qxF "$OPEN" "$T/out" && [ "$(grep -c '^request' "$T/out")" = 2 ] || fail "$1: the item is not asked, once"; item ROW-001 '[3]' S04 open 'only the failure log sees it' -; }
unmet() { grep -qxF "request not met — ROW-001 [3]: no test whose name holds ROW-001 and \"case 3\" passed at $h" "$T/out" && [ "$(grep -c '^request' "$T/out")" = 1 ] || fail "$1: the item is not said not met, once"; }
scenes() { P=''
  # the ticket of the row's own step: accepted, nothing said
  tk S02 step - ROW-001 ROW-012; nc; rep ROW-001_case_1=pass ROW-001_case_3=skip ROW-012=pass; rev ROW-001 ROW-012; ask; is accepted 'the first ticket'; ! grep -q '^request\|again' "$T/out" && ! grep -q '^later\|^part' "$E" || fail "the first ticket is told of the item"
  # its step's close reads the skipped case the same way; with no record it is red, as of today
  cd=.vid/decide/close/S02; mkdir -p $cd; printf 'issue\t77\ncommit\t%s\nasked\t2026-11-18T10:00:00Z\nchunk\tp1c1\talpha\tROW-001 ROW-012\n' "$C" > $cd/ask
  rr_put req-77-p1c1-1 results.txt "$(printf 'by: TM\ncommit: %s' "$C")"; rr_put req-77-p1c1-1 cases-alpha.xml "$(rr_cases ROW-001_case_1=pass ROW-001_case_3=skip ROW-012=pass)"; ac_send req-77-p1c1-1; sh "$CHECKS/github.sh" results-fetch > /dev/null
  sh "$CHECKS/results.sh" close --step S02 > "$T/out" 2>&1 || fail 'the close is not read'; grep -q "^chunk${TB}p1c1${TB}green" "$T/out" || fail 'the close is not green'
  mv $LR "$T/l2"; sh "$CHECKS/results.sh" close --step S02 > "$T/out" 2>&1; mv "$T/l2" $LR; grep -q "^row${TB}p1c1${TB}alpha${TB}ROW-001${TB}failed${TB}ROW-001_case_3" "$T/out" || fail 'with no record the skipped case is not red'; rm -rf $cd; P=''
  # the step named: another part green, and none; then at a later head none either
  tk S04 step - ROW-002 ROW-018; nc; rep ROW-002=pass ROW-018=pass ROW-001_case_2=pass ROW-001_case_13=pass ROW-018_case_3=pass; rev ROW-002 ROW-018; ask; held 'another part green'; grep -qx "later${TB}ROW-001${TB}\\[3\\]" "$E" && ! grep -q '^part' "$E" || fail 'the evidence'
  c0=$(ap_replies "$([ "$MODE" = manual ] && echo "$N" || echo "$P")"); [ "$MODE" = auto ] || { ac_round accept "$N"; [ "$(ap_replies "$N")" = "$c0" ] || fail 'the same head unasked is posted again'; }
  nc; rep ROW-002=pass ROW-018=pass ROW-001=pass ROW-001_case_3=skip; ask; is accepted 'a skipped one'; unmet 'a skipped one'; item ROW-001 '[3]' S04 open 'only the failure log sees it' -; P=''
  # with each ticket of the step accepted, no item is added to it
  cp $LR "$T/l1"; printf 'ROW-001\t(2)[2]\tS06\truled\tx\ty\n' > $LR; no 'S04 has no ticket left to decide' 'ROW-001:[3]' S04 'why'; cp "$T/l1" $LR
  # shown at once; its failure says so too
  tk S04 step - ROW-002 ROW-018; nc; rep ROW-002=pass ROW-018=pass 'ROW-001_mail_Case-3_twice=pass'; rev ROW-002 ROW-018; ask; is accepted 'the part green'; ! grep -q '^request' "$T/out" || fail 'the part green: asked'
  grep -qx "part${TB}ROW-001${TB}\\[3\\]${TB}passed" "$E" || fail 'no part line'; item ROW-001 '[3]' S04 shown 'only the failure log sees it' "$([ "$MODE" = manual ] && echo "step-$N" || echo "pr-$P")-$h"; blk 1; ! grep -q 'later:' "$T/out" || fail 'a shown item holds the stage'; P=''
  # one green, one red with the part in its name: not shown
  reset; tk S04 step - ROW-002 ROW-018; nc; rep ROW-002=pass ROW-018=pass ROW-001_case_3_a=pass ROW-001_case_3_b=fail:two; rev ROW-002 ROW-018; ask; held 'one of two red'
  sh "$DS" unmet --ticket "$N" --at "$C" > "$T/out" 2>&1 || fail 'unmet failed'; unmet 'unmet'
  if [ "$MODE" = manual ]; then   # a report made before the row was restated shows no part of it
    cp .vid/tw/log "$T/lg0"; nc; rep ROW-002=pass ROW-018=pass ROW-001_case_3=pass; printf 'amended %s decision=d-x rows=ROW-002,ROW-018 restated=ROW-001 at=2099-01-01T00:00:00Z\n' "$N" >> .vid/tw/log
    ac_ask "$C"; sh "$CHECKS/github.sh" results-fetch > /dev/null; sh "$CHECKS/results.sh" read --ticket "$N" --at "$C" > "$T/out" 2>&1 || fail 'the read failed'; grep -q "^later" "$T/out" && ! grep -q '^part' "$T/out" || fail 'a report older than the amendment shows the part'; cp "$T/lg0" .vid/tw/log; fi
  nc; rep ROW-002=pass ROW-018=pass ROW-001_case_3_a=pass ROW-001_case_3_b=pass; ask; is accepted 'both green'; ! grep -q '^request' "$T/out" || fail 'both green: a request line'; item ROW-001 '[3]' S04 shown 'only the failure log sees it' "$([ "$MODE" = manual ] && echo "step-$N" || echo "pr-$P")-$h"; P=''
  # ruled: not asked, and the stage free
  reset; lat ruled 'ROW-001:[3]' --words 'we take that risk'; [ "$RC" = 0 ] || fail 'not ruled'; blk 1; ! grep -q 'later:' "$T/out" || fail 'a ruled item holds the stage'
  tk S04 step - ROW-002 ROW-018; nc; rep ROW-002=pass ROW-018=pass; rev ROW-002 ROW-018; ask; is accepted 'ruled'; ! grep -q '^request' "$T/out" || fail 'ruled: asked'; P=''; reset;
  # any other ticket is asked what its own writing says it shows: a fix ticket of the step that says nothing of the item is not, one of the row's step that does is
  tk S04 fix - ROW-002; nc; rep ROW-002=pass; rev ROW-002; ask; is accepted 'a fix ticket'; ! grep -q '^request' "$T/out" && ! grep -q '^later' "$E" || fail 'a fix ticket is held for a part its text never names'; P=''
  tk S02 fix - ROW-001; printf '\n## Read this first\n\n*Also shown here*\n\n- ROW-001 [3], the mail service sends one digest twice: only the failure log sees it. The name of its test holds ROW-001 and case 3.\n\n*Facts*\n\n- ROW-001 [2], none\n' >> ".vid/tw/out/issue-$N.md"
  nc; rep ROW-001_case_1=pass; rev ROW-001; ask; held 'a fix ticket whose text holds it'; P=''; reset; }
scenes
# a project of today, no record: the evidence and the decision hold no line of it, and the blockers none
rm $LR; tk S04 step - ROW-002 ROW-018; nc; rep ROW-002=pass ROW-018=pass ROW-001_case_3=pass; rev ROW-002 ROW-018; ask; is accepted 'no record'; ! grep -q '^later\|^part' "$E" && ! grep -q '^request\|^again' "$T/out" && [ ! -f "$D/requested-later-$N" ] || fail 'no record: a line of it'; blk 1; ! grep -q 'later:' "$T/out" || fail 'no record: the stage held'; lat list; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail 'no record: list'; reset
# accepted already: a follow-up, its rows all accepted, while its step has the item open, and once it is ruled
for r in ROW-002 ROW-018; do printf 'row %s accepted | stand-in: decision\n' "$r" >> .vid/tw/handed; done; F0=$N; tk S04 step "$F0" ROW-002; F=$N; m12=$(git --git-dir="$T/code.git" rev-parse main | cut -c1-12)
al() { RC=0; sh "$DS" outside --ticket "$F" --already --test > "$T/out" 2>&1 || RC=$?; [ "$RC" = "$1" ] || fail "--already --test: $RC, not $1"; ac_round step; if [ "$1" = 0 ]; then grep -qx "decide #$F $m12" "$T/out" || fail 'the follow-up is not listed'; else ! grep -q "^decide #$F " "$T/out" || fail 'the follow-up is listed as accepted already'; fi; }
al 1; sh "$DS" outside --ticket "$F" --at "$m12" --already > "$T/out" 2>&1 && fail 'recorded as accepted already' || grep -q 'its step is still to show ROW-001 \[3\]' "$T/out" || fail 'the reason is not said'
F1=$F; tk S04 reached - ROW-002; F=$N; al 0; F=$F1   # a ticket of the step whose text never names it
lat ruled 'ROW-001:[3]' --words 'we take that risk'; al 0; reset
MODE=auto; printf 'setup-answered key=github-mode value="auto" words="auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup; printf 'engines alpha | stand-in: results reader\n' >> .vid/tw/handed
sed -n 's/^published \([0-9]*\) .* step=S04 .*/withdrawn \1 decision=closed-outside at=2026-11-19T09:00:00Z/p' .vid/tw/log > "$T/wd"; cat "$T/wd" >> .vid/tw/log   # GitHub auto begins with no ticket of the step out
rm -rf $D/counts $D/halted $D/state $D/rulings $D/accepted-at; touch $D/counts $D/halted $D/state $D/rulings; scenes
tk S04 step - ROW-002; h=$(git --git-dir="$T/code.git" rev-parse main | cut -c1-12); rm -f .vid/round/read; sh "$DS" unmet --ticket "$N" --at "$h" > "$T/out" 2>&1 || fail 'unmet failed'; unmet 'unmet, a ticket with no pull request'
echo 'later-record: ok'
