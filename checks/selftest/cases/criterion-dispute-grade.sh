#!/bin/sh
# Purpose: selftest case — a grade's line that disputes its criterion (the testing strategy, part O), in GitHub auto and in GitHub manual, on
# the ticket writer's toy and the manual toy with the fake gh. A grade line whose reason begins `disputed:`, after `unclear` or `scope:`, raises the
# question ViD reads first: its passing row `question open`, no sort asked for it, its evidence line `disputed:` and not `open grade line:`; the
# grade's other open line is sorted as ever, and a disputed one handed to the sort is refused by name (GitHub auto) or never prepared for it (GitHub
# manual). Once the criterion stands it is a request that holds one decision and no later one, said as not met when no test was added; sent back, a
# note. A row that failed twice is held as it was: the line says what ViD's reading finds at fault, the criterion or the product, and no one is told
# to ask the owner before ViD read it. Env: CHECKS.
# selftest-reads: devagent/test-manager/run.sh
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"
MODE=''; T=$T0; QS=$CHECKS/queue.sh; QD=.vid/decide/queue; R=owner/code; TB=$(printf '\t')
fail() { echo "criterion-dispute-grade${MODE:+ ($MODE)}: $*" >&2; cat "$T/out" >&2 2>/dev/null || :; exit 1; }
ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
qs() { RC=0; sh "$QS" "$@" > "$T/out" 2>&1 || RC=$?; }; good() { [ "$RC" = 0 ] || fail "$1"; }; bad() { [ "$RC" != 0 ] || fail "not refused: $1"; }
row() { grep -q "^$1 $2" "$DF" || { cp "$DF" "$T/out"; fail "$1 does not read: $2"; }; }; qof() { awk -F'\t' -v k="$1" '$1 == k { print $2; exit }' "$QD/ids"; }
has() { grep -q -- "$1" "$DF" || { cp "$DF" "$T/out"; fail "the decision lacks: $1"; }; }; hasno() { ! grep -q -- "$1" "$DF" || { cp "$DF" "$T/out"; fail "the decision holds: $1"; }; }
inv() { grep "^$1 |" INVENTORY.md; }; ev() { grep -q -- "$1" "$EV" || { cp "$EV" "$T/out"; fail "the evidence lacks: $1"; }; }; evno() { ! grep -q -- "$1" "$EV" || { cp "$EV" "$T/out"; fail "the evidence holds: $1"; }; }

for MODE in auto manual; do T=$T0/$MODE; mkdir -p "$T/r"; cd "$T0"; : > "$T/out"; GX=1
if [ "$MODE" = auto ]; then . "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/results-reports.sh"
  tw_toy "$T/toy"; sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$CHECKS/github.sh" lock-take t > "$T/out" 2>&1 || fail 'no lock'
  tw_ready || fail 'the steps were not made ready'; sh "$CHECKS/round.sh" next > "$T/out" 2>&1 || fail 'next failed'; N=1; R1=ROW-003; R2=ROW-004-T1; R3=ROW-004-T2
  W=$T/w; git clone -q "$T/code.git" "$W" 2>/dev/null; git -C "$W" checkout -q -B ticket-1 origin/main 2>/dev/null; P=''
  send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; git -C "$T/x" -c user.name=a -c user.email=a@b commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
  grade_() { G0=$h; rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\n' "$H"; printf '%s\n' "$@")"; send "grade-pr-$P-$h-1"; }
  sort_() { rr_put "sort-pr-$P-$h-1" sorted.txt "$(printf 'by: SR\ncommit: %s\n' "$H"; printf '%s\n' "$@")"; send "sort-pr-$P-$h-1"; }
  head_() { git -C "$W" -c user.name=a -c user.email=a@b commit -q --allow-empty -m t; git -C "$W" push -q -f origin ticket-1; H=$(git -C "$W" rev-parse HEAD); h=$(printf %.12s "$H")
    [ -n "$P" ] || P=$(gh pr create -R $R --head ticket-1 --base main --title t --body "$(printf 'ticket: #1\n\nDecisions: none')" | sed 's/.*\///')
    rr_put "pr-$P-$h-1" faults/ROW-004-T3/cases-alpha.xml "$(rr_cases ROW-004-T3=fail:gone)"; rr_put "pr-$P-$h-1" results.txt "$(printf 'by: TM\ncommit: %s\nengines: alpha\nenvironments: 2' "$H")"
    rr_put "pr-$P-$h-1" cases-alpha.xml "$(rr_cases ROW-004-T3=pass "$@")"; send "pr-$P-$h-1"; DF=.vid/decide/pr-$P-$h.txt; EV=.vid/results/pr-$P-$h.txt; }
  go() { printf 'vid: decide %s\nby: MR\n' "$H" > "$T/c"; gh pr comment "$P" -R $R --body-file "$T/c" > /dev/null; sh "$CHECKS/round.sh" step > "$T/out" 2>&1 || fail 'the step failed'; }
else . "$CHECKS/selftest/fixtures/accept.sh"; ac_project "$T/toy" || fail 'the manual toy could not be made'; N=$AC_N; R1=ROW-001; R2=ROW-012; R3=''; FIRST=1; ac_red
  grade_() { ac_grade "$H" "$@"; }; sort_() { ac_sort "$H" "$@"; }
  head_() { [ -n "$FIRST" ] || { tk_dev 'a fix'; AC_C=$(git -C "$T/dev" rev-parse HEAD); }; FIRST=''; H=$AC_C; h=$(printf %.12s "$H"); ac_head "$H" 1 "$@"; DF=.vid/decide/step-$N-$h.txt; EV=.vid/results/step-$N-$h.txt; }
  go() { ac_round accept "$N" "$H"; [ "$RC" = 0 ] || fail 'accept failed'; }
fi
D1='D-001 "the mail provider is the one"'; D2='tried on the real mail service: it sends one mail at most'
head_ "$R1=pass" "$R2=fail:wrong" ${R3:+"$R3=pass"}; G1="$R1 unclear — disputed: $D1"; G2="$R2 breached product — scope: disputed: $D2 — also: unclear — which mail?"; G3="$R3 unclear — which page?"
if [ -n "$R3" ]; then grade_ "$G1" "$G2" "$G3" 'ROW-004-T3 kept — seen'; go; has '^sort evidence missing'; ev "^open grade line: $R3\$"
  printf 'by: DM\ncommit: %s\n%s\n%s\n' "$H" "$G1" "$G3" > "$T/l"; printf 'by: SR\ncommit: %s\n%s note it — x — %s\n%s note it — x — %s\n' "$H" "$R1" "$G1" "$R3" "$G3" > "$T/s"; mkdir -p "$T/wk"; printf 'work: %s\nrepo: owner/code\n' "$T/wk" > "$T/setup"
  ! sh "$CHECKS/../devagent/test-manager/run.sh" sort --setup "$T/setup" --ask "sort-pr-$P-$h" --lines "$T/l" --file "$T/s" > "$T/out" 2>&1 || fail 'a disputed line was sorted'; grep -q "$R1.s line disputes its criterion" "$T/out" || { [ ! -f "$CHECKS/../devagent/test-manager/run.sh" ] || fail 'the sort does not name the disputed line'; }
  sort_ "$R3 note it — small — $G3"; go
else grade_ "$G1" "$G2"; go; sh "$CHECKS/review.sh" due > "$T/out" 2>&1 || fail 'due failed'; no '^to-sort'; fi
hasno '^sort evidence missing'; hasno '^review missing'; evno "^open grade line: $R1"; evno "^open grade line: $R2"; ev "^disputed: $R1 — $D1\$"; ev "^disputed: $R2 — $D2\$"
row "$R1" 'question open'; row "$R2" 'question open'; K1=$N:g$R1; K2=$N:g$R2; qs sync; ok "^dispute $N g$R1 — Question: criterion — $R1 — $D1\$"; [ -z "$(qof "question:$K1")" ] || fail 'the owner has it before ViD read it'
# it stands: a request that holds one decision; a second ask at a new head is not held, and says it was not met
printf 'recommend: stands — D-001 says nothing of it\nexample: one mail too many\nnew: %s\n' "$(inv "$R1" | sed 's/ | \(The S01\|Each\) / | As agreed, \1 /; s/| The S01/| As agreed, the S01/; s/| Each saved/| As agreed, each saved/')" > "$T/rd"; qs ask "$K1" "$T/rd"; good 'the ask was refused'; qs answer "$(qof "question:$K1")" stands 'It stands'; good 'stands was refused'
qs sent-back "$K2" 'the mail service sends more'; good 'sent-back was refused'; [ "$(cat "$FAKEGH/issues/$N/comments/"* | grep -c "^RM: Question: criterion — $R2 — ")" = 1 ] || fail 'the why was not posted'
go; row "$R1" accepted; has "^request $R1 — $D1 "; has '^requests open — '; has '^ticket: not yet'; ev "^request: $R1 — $D1 — the criterion stands, $K1\$"; ev "^finding: note — $R2 — $D2"; evno '^disputed: '; row "$R2" 'failing, a product failure'
# the last resort stays: failed twice, held; ViD reads first, and the line says what it finds at fault
head_ "$R1=pass" "$R2=fail:wrong" ${R3:+"$R3=pass"}; go; row "$R1" accepted; hasno '^request ROW'; hasno '^requests open'; has "^request not met — $R1: no test was added since"; row "$R2" 'held — .*failing, a product failure'
if [ "$MODE" = auto ]; then QH=$(qof "held:$R2"); ok "^read before asking: $QH: held"; else qs sync --say; QH=$(qof "held:$R2"); fi; [ -n "$QH" ] || fail 'a row that failed twice is no line of the owner'"'"'s'; no "^say to the owner now, as text: $QH: held"
qs recommend "$QH" d 'the spec asks less' --fault nobody; bad 'a fault that is neither'; qs recommend "$QH" d 'the spec asks less' --fault criterion; good 'the recommendation was refused'; qs sync; grep "^held:$R2$TB" "$QD/items" > "$T/out"; ok 'recommended: d — the spec asks less · ViD read the criterion: it is at fault, not the product'
qs recommend "$QH" b 'one more round'  --fault product; qs sync; grep "^held:$R2$TB" "$QD/items" > "$T/out"; ok 'it holds, and the product is at fault'; qs recommend "$QH" b 'one more round'; qs sync; grep "^held:$R2$TB" "$QD/items" > "$T/out"; no 'ViD read the criterion'
qs sync; no '^dispute '; head_ "$R1=pass" "$R1 the second mail=pass" "$R2=fail:wrong" ${R3:+"$R3=pass"}; go; row "$R1" accepted; hasno '^request not met'
# a grade's line with a new proof is a new question, once
printf 'disputed: %s — D-001 "another mail"\n' "$R1" > "$T/e"; qs graded "$N" "$T/e"; qs graded "$N" "$T/e"; qs sync; [ "$(grep -c "^dispute $N g$R1.2 — Question: criterion — $R1 — D-001 \"another mail\"\$" "$T/out")" = 1 ] && [ "$(grep -c "^$N:g$R1" "$QD/questions")" = 2 ] || fail 'a new proof of the grade is no new question'
done
exit 0
