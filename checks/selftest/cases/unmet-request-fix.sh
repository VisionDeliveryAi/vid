#!/bin/sh
# Purpose: selftest case — a problem ViD confirmed and no test showed never ends as a comment (the testing strategy, part O), on GitHub
# manual's toy and the fake gh (fixtures/ask-pull.sh), in GitHub manual and then switched to auto. A ticket accepted with a `test it` line not
# met leaves one line of the handed record, `fix <row> | no test shows <its failure, in the row's own words> | unmet #<n> of <step>, <the sort
# report>`, never the reviewer's words (they name a file here), once however often the acceptance is recorded; its row stays accepted, the
# writer owes a ticket of it in that ticket's step, and the stage's candidate waits for it. That ticket asks it as its own request: held once,
# and accepted without it no third line is made: the owner's question unmet:<row>, which holds the stage, refused to ViD itself; `test` makes
# one more ticket, which a test added at its first head meets with no request said; `limit` ends it. A part of .vid/plan/later not shown is the
# same, in the step that was to show it, in the case's own words, with the part also shown there, where a test named for it makes the item
# read shown; given up, the item reads ruled, a door line asks for the limit of that part alone, and the stage waits for its draft. Accepted outside
# ViD: an open part gets the line at once, a `test it` line none, and the ticket made of one leaves it settled, never met. In GitHub manual an ask at the requests' own commit says them not met.
# A ticket with no request, as every one of today: no line and no record. A draft of the row that lies uncommitted in the tree at the acceptance is in no line. Env: CHECKS.
# selftest-limit: 1800 s — a case of many tickets, in both GitHub modes
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/ask-pull.sh"
MODE=manual; TB=$(printf '\t'); DS=$CHECKS/decide.sh; QS=$CHECKS/queue.sh; W=$CHECKS/writer.sh; D=.vid/decide; LR=.vid/plan/later; HF=.vid/tw/handed
fail() { echo "unmet-request-fix ($MODE): $*" >&2; { cat "$T/out"; grep '^fix ' $HF; cat $D/unmet; } >&2 2>/dev/null; exit 1; }
ac_project "$T/p" || fail 'the toy could not be made'
awk -F'|' -v OFS='|' '$1 == "ROW-001 " { $6 = " Each saved search gets one digest a day. Fails if (1) a job appears again in a later digest for the same search; (2) one search gets two digests on the same day. "; $0 = $0 " | cases: [1] two days in a row; [2] a job held over a day; [3] the mail service sends one digest twice" } $1 == "ROW-012 " { $8 = " owed: spec-only — first stage " } { print }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
git commit -qam 'ROW-001, its failures and cases'; git rev-parse HEAD > .vid/tw/applied; ac_plan || fail 'the plan could not be recorded'
printf 'withdrawn %s decision=closed-outside at=2026-11-18T09:00:00Z\n' "$AC_N" >> .vid/tw/log; for s in S02 S04; do printf 'step-start step=%s at=2026-11-18T09:00:00Z\n' "$s" >> .vid/metrics-events; done; printf 'engines alpha | stand-in: results reader\n' >> $HF
# tk <step> <row>…: a ticket, its number N; nc: a new commit; rep <case>…: its results; rev <a line of the review>…, srt <a line of its sort>…; ask: the decision in $T/out
tk() { _s=$1; shift; N=$(gh_issue "Step $_s"); P=''; { mn_ticket "$N" "$_s" step "$@"; printf '\n## Engines\n\n- primary: alpha\n\n## Faulted rows\n\nnone\n'; } > ".vid/tw/out/issue-$N.md"; KD=step
  printf 'published %s kind=step step=%s rows=%s at=2026-11-18T09:00:00Z\n' "$N" "$_s" "$(echo "$@" | tr ' ' ,)" >> .vid/tw/log; }
nc() { if [ "$MODE" = manual ]; then tk_dev "more of $N"; C=$(git -C "$T/dev" rev-parse HEAD); else if [ -z "${P:-}" ]; then ap_pull "t-$N" "$(printf 'ticket: #%s\n\nDecisions: none' "$N")"; P=$AP_P; else ap_push "t-$N"; fi; C=$AP_H; fi; h=$(printf %.12s "$C"); k=0; }
rep() { k=$((k + 1)); if [ "$MODE" = manual ]; then ac_report "m$N-$h-x$k" 'A. Person' "$C" "u.xml=$*"; else rr_put "pr-$P-$h-1" results.txt "$(printf 'by: TM\ncommit: %s' "$C")"; rr_put "pr-$P-$h-1" cases-alpha.xml "$(rr_cases "$@")"
    [ "$KD" = step ] || for _r in $(printf '%s\n' "$@" | sed 's/[=_].*//' | sort -u); do rr_put "pr-$P-$h-1" "faults/$_r/control.txt" ROW-009; rr_put "pr-$P-$h-1" "faults/$_r/cases-alpha.xml" "$(rr_cases "$_r=fail:x" ROW-009=pass)"; done; ac_send "pr-$P-$h-1"; fi; }
red() { [ "$MODE" = manual ] || { rr_put "red-$N-1" results.txt "$(printf 'by: TM\ncommit: %s\nrows: %s' "$AC_RED" "$*")"; rr_put "red-$N-1" cases-alpha.xml "$(for _r; do printf '%s=fail:a\n' "$_r"; done | { set --; while read -r _r; do set -- "$@" "$_r"; done; rr_cases "$@"; })"; ac_send "red-$N-1"; }; }
rev() { if [ "$MODE" = manual ]; then AC_N=$N; ac_grade "$C" "$@"; else rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\n' "$C"; printf '%s\n' "$@")"; ac_send "grade-pr-$P-$h-1"; fi; }
srt() { if [ "$MODE" = manual ]; then AC_N=$N; ac_sort "$C" "$@"; SR="sort-step-$N-$h-1"; else SR="sort-pr-$P-$h-1"; rr_put "$SR" sorted.txt "$(printf 'by: SR\ncommit: %s\n' "$C"; printf '%s\n' "$@")"; ac_send "$SR"; fi; }
ask() { if [ "$MODE" = manual ]; then AC_N=$N; ac_ask "$C"; ac_round accept "$N"; ac_last > "$T/out"; else rm -f "$D/posted-pr-$P-$h"; sh "$CHECKS/github.sh" results-fetch > /dev/null
    sh "$CHECKS/results.sh" read --ticket "$N" --pr "$P" --head "$C" > /dev/null 2> "$T/out" || fail 'the read failed'; for _o in '' --post; do sh "$DS" decide --ticket "$N" --pr "$P" --head "$C" $_o > "$T/out" 2>&1 || fail 'the decision failed'; done; ap_lastp "$P" > "$T/out"
    if grep -qx 'ticket: accepted' "$T/out"; then sh "$DS" merged --pr "$P" > "$T/mo" 2>&1 || { cat "$T/mo" > "$T/out"; fail 'the merge is not recorded'; }; gh issue close "$N" -R owner/code > /dev/null; fi; fi; }
is() { [ "$(sed -n 2p "$T/out")" = "ticket: $1" ] || fail "$2: not '$1'"; }
none() { ! grep -q '^request' "$T/out" || fail "$1: a request line"; }
fixes() { grep -c "^fix $1 " $HF || :; }
row() { [ "$(sed -n "s/^row $1 \([^ |]*\).*/\1/p" $HF)" = accepted ] || fail "$2: the row $1 is not accepted still"; }
key() { printf '%s' "$1" | cksum | cut -d' ' -f1; }
st() { [ "$(awk -F'\t' -v k="$1" '$1 == k { print $6 }' $D/unmet)" = "$2" ] || fail "$3: the record does not read $2"; }
blk() { sh "$QS" blockers --stage 1 --steps 'S01 S02 S03 S04' > "$T/out" 2>&1 || fail 'blockers failed'; }
rat() { echo none > "$T/none"; { sh "$CHECKS/planner.sh" review --in "$T/none" && sh "$CHECKS/planner.sh" page && sh "$CHECKS/planner.sh" ratify --words 'Yes, as it is' && sh "$CHECKS/github.sh" spec-export && sh "$CHECKS/github.sh" tw-sync; } > "$T/out" 2>&1 || fail 'the plan is not ratified'; printf 'publish-approved words="Yes, as it is" at=2026-11-18T09:00:00Z\n' >> .vid/metrics-events; }
# out: the fix ticket of the key K written and given the number N, as the act publishes it
out() { sh "$CHECKS/github.sh" tw-sync > "$T/out" 2>&1 || fail 'no sync'; _f=$(sh "$W" write fix "$K" 2> "$T/out") || fail "the fix ticket of $K is not written"; N=$(gh_issue "Fix $K"); P=''; KD=fix; cp "$_f" ".vid/tw/out/issue-$N.md"; printf 'published %s %s at=2026-11-18T10:00:00Z\n' "$N" "$(head -n 1 "${_f%.md}.meta")" >> .vid/tw/log; }
scenes() {
  # no request, as a ticket of today
  tk S02 ROW-001 ROW-012; nc; rep ROW-001=pass ROW-012=pass; red ROW-001 ROW-012; rev 'ROW-001 kept — seen' 'ROW-012 kept — seen'; ask; is accepted 'today'; none today; [ "$(fixes ROW-012)" = 0 ] && [ ! -f $D/unmet ] || fail 'today: a line of it'
  # a test it line not met
  tk S02 ROW-001 ROW-012; N0=$N; nc; rep ROW-001=pass ROW-012=pass; red ROW-001 ROW-012; rev 'ROW-001 kept — seen' 'ROW-012 breached product — a page is short'; srt 'ROW-012 test it — add to src/list.ts a page cut short — ROW-012 breached product — a page is short'; SR0=$SR; ask; is 'not yet' 'the first head'; [ "$(fixes ROW-012)" = 0 ] || fail 'a fix line before the acceptance'
  # a draft of the spec lies in the tree, not committed: the decision reads the inventory at the applied commit, HEAD in GitHub auto (docs/specs/FLOW-WAITS-SPEC.md, C2)
  sed 's/is missing a job or out of order/is DRAFTED anew/' INVENTORY.md > "$T/i"; ! cmp -s "$T/i" INVENTORY.md || fail 'the draft changes nothing'; cat "$T/i" > INVENTORY.md
  [ "$MODE" = manual ] || nc; [ "$MODE" = manual ] || rep ROW-001=pass ROW-012=pass; ask; is accepted 'none added'; git checkout -q -- INVENTORY.md; ! grep -q DRAFTED $HF || fail 'the draft is in the fix line'; grep -q '^request not met — ROW-012: no test was added since ' "$T/out" || fail 'it is not said not met'
  L="fix ROW-012 | no test shows a page of the listings at 10,000 jobs is missing a job or out of order | unmet #$N0 of S02, $SR0"; K=$(key "$L"); grep -qxF "$L | stand-in: decision" $HF || fail 'no fix line of it'; row ROW-012 'not met'; st "$K" fix 'not met'
  if [ "$MODE" = manual ]; then sh "$DS" merged --ticket "$N" > /dev/null; else sh "$DS" merged --pr "$P" > /dev/null; fi; [ "$(fixes ROW-012)" = 1 ] || fail 'recorded again, a second line'
  sh "$W" due > "$T/out" 2>&1; grep -qx "new fix $K" "$T/out" || fail 'the writer owes no ticket of it'
  sh "$CHECKS/close.sh" why > "$T/out" 2>&1 || fail 'why failed'; grep -q '^1: .*fix tickets owed for what no test shows 1' "$T/out" || fail 'the stage does not wait for it'
  # its ticket: the step, the words, asked once; accepted without it, the owner's
  out; N1=$N; grep -q 'kind=fix step=S02 rows=ROW-012 ' ".vid/tw/out/fix-$K.meta" || { cat ".vid/tw/out/fix-$K.meta" > "$T/out"; fail 'the ticket is in another step'; }
  grep -qx -- '- ROW-012: no test shows a page of the listings at 10,000 jobs is missing a job or out of order; the row stays accepted, add the test that shows it' ".vid/tw/out/issue-$N.md" || { cat ".vid/tw/out/issue-$N.md" > "$T/out"; fail 'the ticket does not say it'; }
  sh "$CHECKS/close.sh" why > "$T/out" 2>&1; ! grep -q 'no test shows' "$T/out" || fail 'once published it is owed still'
  nc; rep ROW-012=pass; red ROW-012; rev 'ROW-012 kept — seen'; ask; is 'not yet' 'the fix ticket'; grep -qx 'request ROW-012 — no test shows a page of the listings at 10,000 jobs is missing a job or out of order' "$T/out" || fail 'the fix ticket does not ask it'; st "$K" fix 'asked again'
  nc; rep ROW-012=pass; ask; is accepted 'the fix ticket, none added'; [ "$(fixes ROW-012)" = 1 ] || fail 'a third ticket is made of it'; st "$K" owner 'not met twice'; row ROW-012 'not met twice'
  sh "$QS" list > "$T/out" 2>&1; grep "${TB}unmet:ROW-012$TB" "$T/out" | grep -F "asked on #$N0 and again on #$N1," | grep -qF "${TB}test|limit \"<words>\"$TB" || fail 'no question of the owner'
  blk; grep -qx '5 unmet:ROW-012' "$T/out" || fail 'the question does not hold the stage'
  ! sh "$QS" answer unmet:ROW-012 --by RM test 'go on' > "$T/out" 2>&1 && grep -q "the owner's word" "$T/out" || fail 'ViD answers it itself'
  # a test after all: one more ticket, met at its first head
  sh "$QS" answer unmet:ROW-012 test 'I want that test' > "$T/out" 2>&1 || fail 'test is refused'; st "$K" test 'answered'; L="fix ROW-012 | no test shows a page of the listings at 10,000 jobs is missing a job or out of order | unmet #$N1 of S02, asked once more by the owner"; K=$(key "$L"); grep -qxF "$L | stand-in: queue" $HF || fail 'no ticket at the word of the owner'
  blk; ! grep -q 'unmet' "$T/out" || fail 'answered, it is asked still'; ! sh "$QS" answer unmet:ROW-012 limit 'no' > "$T/out" 2>&1 || fail 'answered twice'
  out; nc; rep ROW-012=pass ROW-012_short_page=pass; red ROW-012; rev 'ROW-012 kept — seen'; ask; is accepted 'the test added'; none 'the test added'; st "$K" met 'the test added'
  # a part a later step was to show
  printf 'ROW-001\t[3]\tS04\topen\tonly the failure log sees it\t-\n' > $LR
  tk S04 ROW-002 ROW-018; N0=$N; nc; rep ROW-002=pass ROW-018=pass; red ROW-002 ROW-018; rev 'ROW-002 kept — seen' 'ROW-018 kept — seen'; ask; is 'not yet' 'the part'; [ "$MODE" = manual ] || nc; [ "$MODE" = manual ] || rep ROW-002=pass ROW-018=pass; ask; is accepted 'the part, not shown'
  L=$(grep '^fix ROW-001 ' $HF) || fail 'no fix line of the part'; case $L in "fix ROW-001 | no test shows the mail service sends one digest twice | unmet #$N0 of S04, "*' | stand-in: decision') ;; *) fail 'the line of the part' ;; esac
  K=$(key "${L% | stand-in*}"); out; N1=$N; grep -q 'kind=fix step=S04 rows=ROW-001 ' ".vid/tw/out/fix-$K.meta" || fail 'the part: another step'; grep -q '^\*Also shown here\*$' ".vid/tw/out/issue-$N.md" || fail 'the part is not under Also shown here'
  nc; rep ROW-001=pass; red ROW-001; rev 'ROW-001 kept — seen'; ask; is 'not yet' 'the part again'; nc; rep ROW-001=pass; ask; is accepted 'the part, twice'; st "$K" owner 'the part, twice'; [ "$(fixes ROW-001)" = 1 ] || fail 'the part: a third ticket'
  sh "$QS" sync > /dev/null 2>&1; sh "$QS" answer unmet:ROW-001 limit 'we live with it' > "$T/out" 2>&1 || fail 'limit is refused'
  grep -q '^door: /vid fix — a known limit of ROW-001, \[3\] alone: the mail service sends one digest twice .*--for unmet:ROW-001$' "$T/out" || fail 'no door line'; grep -qx "ROW-001$TB\[3\]${TB}S04${TB}ruled$TB.*$TB"'the owner: we live with it' $LR || fail 'the part is not given up'
  blk; grep -qx '5 unmet:ROW-001' "$T/out" || fail 'the stage does not wait for the limit to be written'; mkdir -p $D/drafts/70; echo unmet:ROW-001 > $D/drafts/70/for; : > $D/drafts/70/landed; blk; ! grep -q 'unmet' "$T/out" || fail 'the stage waits once it landed'; rm -rf $D/drafts/70
  # a part its fix ticket shows: that decision makes it shown
  printf 'ROW-001\t[1]\tS04\topen\ttwo days must pass\t-\n' > $LR; tk S04 ROW-002 ROW-018; nc; rep ROW-002=pass ROW-018=pass; red ROW-002 ROW-018; rev 'ROW-002 kept — seen' 'ROW-018 kept — seen'; ask; [ "$MODE" = manual ] || nc; [ "$MODE" = manual ] || rep ROW-002=pass ROW-018=pass; ask; is accepted 'the part to be shown'
  K=$(key "$(grep '^fix ROW-001 | no test shows two days in a row | ' $HF | sed 's/ | stand-in.*//')"); out; nc; rep ROW-001=pass ROW-001_case_1=pass; red ROW-001; rev 'ROW-001 kept — seen'; ask; is accepted 'the part shown'; none 'the part shown'
  grep -qx "ROW-001$TB\[1\]${TB}S04${TB}shown$TB.*$TB[a-z]*-[0-9]*-$h" $LR || { cat $LR > "$T/out"; fail 'the item does not read shown'; }; st "$K" met 'the part shown'
  # the ticket made of a test it line, accepted outside ViD: the word of the owner, no test
  printf 'fix ROW-012 | no test shows x | unmet #9 of S02, accepted before | stand-in: decision\n' >> $HF; K=$(key 'fix ROW-012 | no test shows x | unmet #9 of S02, accepted before'); printf '%s\tROW-012\t-\t-\t9\tfix\t2026-11-18T09:00:00Z\tx\n' "$K" >> $D/unmet
  tk S02 ROW-012; printf 'published %s kind=fix step=S02 rows=ROW-012 fix=%s at=2026-11-18T10:00:00Z\n' "$N" "$K" >> .vid/tw/log; [ "$MODE" = auto ] || nc; ac_round accept "$N" "$(git --git-dir="$T/code.git" rev-parse main)" --outside 'we took it'; st "$K" settled 'outside, the fix ticket'
  # outside ViD: the part at once, the test it line never
  printf 'ROW-001\t[2]\tS04\topen\ta day must pass\t-\n' > $LR; tk S04 ROW-002 ROW-018; [ "$MODE" = auto ] || nc; f0=$(grep -c '^fix ' $HF); ac_round accept "$N" "$(git --git-dir="$T/code.git" rev-parse main)" --outside 'we took it'; grep -q ", outside ViD" "$T/out" || fail 'outside: not recorded'
  grep -qxF "fix ROW-001 | no test shows a job held over a day | unmet #$N of S04, accepted outside ViD | stand-in: decision" $HF && [ "$(grep -c '^fix ' $HF)" = $((f0 + 1)) ] || fail 'outside: not the line of the part, and it alone'; rm -f $LR; }
rat; scenes
MODE=auto; printf 'setup-answered key=github-mode value="auto" words="auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup
sed -n 's/^published \([0-9]*\) .*/withdrawn \1 decision=closed-outside at=2026-11-19T09:00:00Z/p' .vid/tw/log > "$T/wd"; cat "$T/wd" >> .vid/tw/log
grep -v '^fix \|^row ' $HF > "$T/h"; cat "$T/h" > $HF; rm -rf $D/counts $D/halted $D/state $D/rulings $D/accepted-at $D/unmet $D/queue; touch $D/counts $D/halted $D/state $D/rulings; rat; scenes
echo 'unmet-request-fix: ok'
