#!/bin/sh
# Purpose: selftest case — a disputed criterion is the owner's (the testing strategy, part O), in GitHub auto and in GitHub manual, on the
# ticket writer's toy and the manual toy with the fake gh. A `Question: criterion —` line is ViD's to read first: a line `dispute` of
# the sync's, no item of the owner's, its failing row `question open` with nothing counted, the ticket's other rows as they are. `ask`
# with ViD's reading makes it the owner's item, the words now and the new ones in it; refused with no reading, with a new line that
# changes more than the criterion, and, its proof another item, with no new line of that one. RM, a stand-in and a delegate never answer it. With no
# proof it is sent back, its why posted, closed, and no item ever was; the same line again is no question, a line with a new proof, from
# the same text too, is one. `loosen`: the row stays uncounted until the new words are in its open ticket (GitHub auto, PT-12) or applied (GitHub manual);
# the draft lands on that yes with no second question when it changes those words alone, and is asked when it changes more; one declined
# leaves the criterion standing. `stands`: the row counts again, the same line again is refused. Two criteria that contradict each
# other: the answer says which gives way, and that one's draft lands the same way, an item of a PRD ratified final too, its new line given with or without AMENDED (PT-15). A team's ordinary question is as it was. Env: CHECKS.
# selftest-limit: 2700 s — its drafts and landings in both modes: 463 s before PT-15's scene, 2016 s with it at a load of 30
# selftest-reads: none
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"
MODE=''; T=$T0; QS=$CHECKS/queue.sh; QD=.vid/decide/queue; R=owner/code; TB=$(printf '\t')
fail() { echo "criterion-dispute${MODE:+ ($MODE)}: $*" >&2; cat "$T/out" >&2 2>/dev/null || :; exit 1; }
ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
qs() { RC=0; sh "$QS" "$@" > "$T/out" 2>&1 || RC=$?; }; good() { [ "$RC" = 0 ] || fail "$1"; }; bad() { [ "$RC" != 0 ] || fail "not refused: $1"; }
row() { grep -q "^$1 $2" "$DF" || { cp "$DF" "$T/out"; fail "$1 does not read: $2"; }; }; qof() { awk -F'\t' -v k="question:$1" '$1 == k { print $2; exit }' "$QD/ids"; }
item() { grep -q "^question:$1$TB" "$QD/items"; }; spent() { grep -c "^$1 " .vid/decide/counts || true; }; posted() { cat "$FAKEGH/issues/$N/comments/"* | grep -c -- "$1" || true; }
cmt() { printf '%s\n' "$@" > "$T/c"; gh issue comment "$N" -R $R --body-file "$T/c" > /dev/null; K=$N:$(ls "$FAKEGH/issues/$N/comments" | grep -c .); }
# look: GitHub read again, then the sync
look() { sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || fail "the read failed"; qs sync; }
# rdg <file>: ViD's reading, its new lines from the arguments
rdg() { printf 'recommend: %s\nexample: a digest that repeats a job on purpose is refused\n' "$1" > "$T/rd"; shift; [ $# -eq 0 ] || printf '%s\n' "$@" >> "$T/rd"; }
inv() { grep "^$1 |" INVENTORY.md; }
# draft <key>: the tree's change drafted for the key, its number in DN
draft() { sh "$CHECKS/land.sh" draft --review "$T/rv" --why 'a disputed criterion; seen: its criterion refuses a right product ; right: the words the owner saw ; stays: the rest of the row' --for "question:$1" > "$T/out" 2>&1 || fail 'the draft was refused'; DN=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); }
# law <words>: the answer's own row at the end of PRD.md
law() { AK=$((AK + 1)); { cat PRD.md; printf '\n### 2026-11-15 (the self-test)\n\n```vid-prd-answers\nA-%s | human | 2026-11-15 | Q: is the criterion loosened? | A: %s | settles: REQ-001\n```\n\nreview: delta, round 1, 0 findings\n' "$AK" "$1"; } > "$T/p"; cat "$T/p" > PRD.md; }
swap() { awk -v id="$1" -v NF_="$T/new" 'BEGIN { getline l < NF_ } index($0, id " |") == 1 { print l; next } { print }' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md; }

for MODE in auto manual; do T=$T0/$MODE; mkdir -p "$T/r"; cd "$T0"; : > "$T/out"; AK=400; printf 'none\n' > "$T/rv"
if [ "$MODE" = auto ]; then . "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/results-reports.sh"
  tw_toy "$T/toy"; grep -q '^## Appends' PRD.md || { printf '\n## Appends\n' >> PRD.md; g add -A; g commit -qm appends; }; sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$CHECKS/github.sh" lock-take t > "$T/out" 2>&1 || fail 'no lock'
  tw_ready || fail 'the steps were not made ready'; sh "$CHECKS/round.sh" next > "$T/out" 2>&1 || fail 'next failed'; N=1; R1=ROW-003; R2=ROW-004-T1; OT=ROW-006
  W=$T/w; git clone -q "$T/code.git" "$W" 2>/dev/null; git -C "$W" checkout -q -B ticket-1 origin/main 2>/dev/null; P=''
  send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; git -C "$T/x" -c user.name=a -c user.email=a@b commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
  head_() { git -C "$W" -c user.name=a -c user.email=a@b commit -q --allow-empty -m t; git -C "$W" push -q -f origin ticket-1; H=$(git -C "$W" rev-parse HEAD); h=$(printf %.12s "$H")
    if [ -z "$P" ]; then P=$(gh pr create -R $R --head ticket-1 --base main --title t --body "$(printf 'ticket: #1\n\nDecisions: none')" | sed 's/.*\///'); rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\nROW-003 kept — a\nROW-004-T1 kept — b' "$H")"; send "grade-pr-$P-$h-1"; fi
    rr_put "pr-$P-$h-1" faults/ROW-004-T2/cases-alpha.xml "$(rr_cases ROW-004-T2=fail:gone)"; rr_put "pr-$P-$h-1" results.txt "$(printf 'by: TM\ncommit: %s\nengines: alpha\nenvironments: 2' "$H")"
    rr_put "pr-$P-$h-1" cases-alpha.xml "$(rr_cases "$R1=$1" "$R2=$2" ROW-004-T2=pass ROW-004-T3=pass)"; send "pr-$P-$h-1"; DF=.vid/decide/pr-$P-$h.txt; }
  go() { printf 'vid: decide %s\nby: MR\n' "$H" > "$T/c"; gh pr comment "$P" -R $R --body-file "$T/c" > /dev/null; sh "$CHECKS/round.sh" step > "$T/out" 2>&1 || fail 'the step failed'; }
  again() { sh "$CHECKS/round.sh" step > "$T/out" 2>&1 || fail 'the step failed'; }
else . "$CHECKS/selftest/fixtures/accept.sh"; ac_project "$T/toy" || fail 'the manual toy could not be made'; grep -q '^## Appends' PRD.md || { printf '\n## Appends\n' >> PRD.md; git add -A; git commit -qm appends; }; git rev-parse HEAD > .vid/tw/applied; sh "$CHECKS/event.sh" 'stage name=replan state=start session=t'; N=$AC_N; R1=ROW-001; R2=ROW-012; OT=ROW-006; FIRST=1; ac_red
  head_() { [ -n "$FIRST" ] || { tk_dev 'a fix'; AC_C=$(git -C "$T/dev" rev-parse HEAD); }; H=$AC_C; h=$(printf %.12s "$H"); ac_head "$H" 1 "$R1=$1" "$R2=$2"; [ -z "$FIRST" ] || ac_grade "$H"; FIRST=''; DF=.vid/decide/step-$N-$h.txt; }
  go() { ac_round accept "$N" "$H"; [ "$RC" = 0 ] || fail 'accept failed'; }; again() { ac_round step; [ "$RC" = 0 ] || fail 'the step failed'; go; }
fi
NW=$(inv "$R1" | sed 's/ a day, / a day unless they asked for more, /; s/ to confirm\././'); [ "$NW" != "$(inv "$R1")" ] || fail 'the case has no new words'
RQ=$(sh "$CHECKS/prd.sh" --effective PRD.md | grep '^REQ-001 *|' | head -n 1 | sed 's/^REQ-001/REQ-001 AMENDED/; s/$/ and never more/')
NO=$(inv "$OT" | sed 's/Every page shows/Every page but the login page shows/'); B2=${R2%-T*}; N2=$(inv "$B2" | sed 's/The new subscriber: hears/The new subscriber hears/; s/at the stated size of 10,000/at 10,000/'); [ "$N2" != "$(inv "$B2")" ] || fail 'the case has no new words for the second row'

# a text quoted: ViD's to read, the row question open, nothing counted, the rest as it is; a team's ordinary question is as it was
L2="Question: criterion — $R2 — it is too strict"; head_ pass fail:wrong; printf '2026-11-15\t%s\taccept\tfine\towner\n' "$R1" >> .vid/decide/rulings; L1="Question: criterion — $R1 — REQ-001 \"a saved search may ask for more than one mail\""; cmt "$L1" '' 'The proof, in full.' 'by: BU'; K1=$K; cmt 'Question: may the footer name the team?'; KO=$K; cmt "$L2"; K2=$K; go
row "$R1" 'question open'; row "$R2" 'question open'; [ "$MODE" = manual ] || row ROW-004-T3 accepted; sed -n 2p "$DF" | grep -qx 'ticket: not yet' || fail 'accepted with a dispute open, a ruling of its row before it'; grep -v "${TB}accept${TB}fine${TB}" .vid/decide/rulings > "$T/u" || :; cat "$T/u" > .vid/decide/rulings; head_ fail:refused fail:wrong; go; row "$R1" 'question open'; row "$R2" 'question open'; [ "$(spent "$R1")$(spent "$R2")" = 00 ] || fail 'a failed round was counted'
qs sync --say; ok "^dispute $N ${K1#*:} — "; no "^question $N ${K1#*:}\$"; no 'say to the owner now, as text: Q[0-9]*: Question: criterion'; ! item "$K1" || fail 'the owner has it before ViD read it'
if [ "$MODE" = auto ]; then ok "^question $N ${KO#*:}\$"; else item "$KO" || fail 'an ordinary question is no item in GitHub manual'; fi
# ViD's reading: none, more than the criterion, a line of another row, refused; then the owner's item
qs ask "$K1"; bad 'no reading'; rdg 'loosen — REQ-001 allows it'; qs ask "$K1" "$T/rd"; bad 'no new line'
rdg 'loosen — REQ-001 allows it' "new: $NW | origin: elsewhere"; qs ask "$K1" "$T/rd"; bad 'more than the criterion'; rdg 'loosen — REQ-001 allows it' "new: $NO"; qs ask "$K1" "$T/rd"; bad "another row's line"; rdg 'loosen — REQ-001 allows it' "new: $(inv "$R1")"; qs ask "$K1" "$T/rd"; bad 'the same words'
rdg 'loosen — REQ-001 allows it' "new: $NW"; qs ask "$K1" "$T/rd"; bad 'its proof a requirement, with no new line of that one'; rdg 'loosen — REQ-001 allows it' "new: $NW" "other: $RQ"; ! item "$K1" || fail 'a refused ask made it an item'; qs ask "$K1" "$T/rd"; good 'the ask was refused'; ok '^asked Q'; [ "$MODE" = manual ] || ok '^say to the owner now, as text: Q[0-9]*: Question: criterion'
item "$K1" || fail 'it is no item'; grep "^question:$K1$TB" "$QD/items" > "$T/out"; W1=$(printf '%s\n' "$NW" | awk -F' [|] ' '{ print $6 }'); grep -qF "$W1" "$T/out" || fail 'the new words are not in the item'; grep -qF "$(inv "$R1" | awk -F' [|] ' '{ print $6 }')" "$T/out" || fail 'the words now are not in the item'; ok 'ViD recommends: loosen — REQ-001 allows it'; ok 'for example: a digest that repeats'; ok 'answer loosen or stands'
Q1=$(qof "$K1"); for b in RM stand-in delegate; do qs answer "$Q1" --by $b loosen 'fine'; bad "an answer --by $b"; done; qs answer "$Q1" 'yes, fine'; bad 'neither loosen nor stands'; qs answer "$Q1" loosen; bad 'no words'; qs sent-back "$K1" 'no proof'; bad "sent back once the owner's"; item "$K1" || fail 'a refusal closed it'; again; row "$R1" 'question open'
# no proof: sent back, its why posted, closed, never an item; the same line again is no question
look; ok "^dispute $N ${K2#*:} — "; qs sent-back "$K2" ''; bad 'sent back with no why'; qs sent-back "$KO" 'no'; bad 'an ordinary question sent back'
qs sent-back "$K2" 'it names no text and nothing tried'; good 'sent-back was refused'; [ "$(posted "^RM: $L2\$")" = 1 ] && [ "$(posted 'it names no text and nothing tried')" = 1 ] || fail 'the why was not posted under its line'
[ -z "$(qof "$K2")" ] || fail "a line with no proof was the owner's item"; cmt "$L2"; look; no "^dispute $N ${K2#*:} "; no "^dispute $N ${K#*:} "; rdg 'stands — no proof' "new: $N2"; qs ask "$K" "$T/rd"; bad 'the same line again'
again; row "$R1" 'question open'; row "$R2" 'failing, a product failure'; [ "$(spent "$R1")" = 0 ] && [ "$(spent "$R2")" = 1 ] || fail 'the counts after a line sent back'
# loosen: posted, the door, uncounted until the new words are in the ticket
OW='A search may ask for more mails, say so'; qs answer "$Q1" loosen "$OW"; good 'loosen was refused'; ok "^door: /vid fix — .*$R1.*--for question:$K1"; [ "$(posted "^RM: $L1\$")" = 1 ] || fail 'the answer was not posted'; qs sync; no "^dispute $N ${K1#*:} "; ! item "$K1" || fail 'an answered one is an item'
again; row "$R1" 'question open'; [ "$(spent "$R1")" = 0 ] || fail 'counted before the new words are there'
H1=$(git rev-parse HEAD); printf '%s\n' "$NW" > "$T/new"; swap "$R1"; printf '%s\n' "$NO" > "$T/new"; swap "$OT"; law "$OW"; draft "$K1"; D1=$DN
qs answer "draft:$D1" --by RM yes question:9:9; bad 'the key of no answer'; qs answer "draft:$D1" --by RM yes "question:$K1"; bad 'a draft with another row'; [ -f ".vid/decide/drafts/$D1/asked" ] && [ "$(git rev-parse HEAD)" = "$H1" ] || fail 'a draft that changes more was not asked'; again; row "$R1" 'question open'; echo 9 > ".vid/decide/drafts/$D1/replaced"
printf '%s\n' "$NW" > "$T/new"; swap "$R1"; AK=$((AK - 1)); law "$OW"; draft "$K1"; qs answer "draft:$DN" --by RM yes "question:$K1"; good 'the draft did not land on that yes'
[ -f ".vid/decide/drafts/$DN/landed" ] && ! grep -q "^draft:$DN$TB" "$QD/ids" || fail 'a second question was asked'; git log --format=%B "$H1..HEAD" | grep -qx "Owner: \"$OW\"" || fail "the commits lack the owner's words"; [ "$(inv "$R1" | sed 's/ | law-changed:.*//')" = "$NW" ] || fail 'the new words are not there'
# GitHub auto: the ticket owes its amendment now, so it is not decided before the next `next` posted it
if [ "$MODE" = auto ]; then again; ok "^waits for its update: #$N\$"; row "$R1" 'question open'; [ "$(spent "$R1")" = 0 ] || fail 'counted before its ticket has the new words'; sh "$CHECKS/round.sh" next > "$T/out" 2>&1 || fail 'next failed'; grep -q "^amended $N " .vid/tw/log || fail 'the ticket was not amended'
else again; row "$R1" 'question open'; git rev-parse HEAD > .vid/tw/applied; again; row "$R1" 'failing'; fi
# a new proof, from the same text too: a new question; it stands, the row counts, and the same line again is refused
L3="Question: criterion — $R2 — D-001 \"the mail provider is the one\""; cmt "$L3"; K3=$K; again; row "$R2" 'question open'; rdg 'stands — D-001 says nothing of it' "new: $N2 | cases: [1] a slow page still comes"; qs ask "$K3" "$T/rd"; good 'a numbered case is the criterion'"'"'s too, and was refused'; Q3=$(qof "$K3"); grep "^question:$K3$TB" "$QD/items" | grep -q 'cases: \[1\] a slow page still comes' || fail 'the case is not in the item'
qs answer "$Q3" stands 'It stands, build it'; good 'stands was refused'; no '^door: '; again; row "$R2" 'failing, a product failure'; cmt "$L3"; look; no "^dispute $N ${K#*:} "; qs ask "$K" "$T/rd"; bad 'the same line after it stands'
L4="Question: criterion — $R2 — D-001 \"one provider\""; cmt "$L4"; K4=$K
[ "$MODE" = auto ] || { sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || fail 'the read failed'; cp "$QD/questions" "$T/q0"; sh "$CHECKS/next.sh" triggers > "$T/out" 2>&1 || fail 'the triggers failed'; ok "^context${TB}dispute${TB}$N ${K4#*:} — "; cmp -s "$QD/questions" "$T/q0" || fail 'the triggers wrote the records'; }   # and asked in that call, with no sync before
[ "$MODE" = manual ] || { look; ok "^dispute $N ${K4#*:} — "; }; rdg 'loosen — D-001 names one' "new: $N2"; qs ask "$K4" "$T/rd"; good 'the ask was refused'; qs answer "$(qof "$K4")" loosen 'Yes, loosen that one'; good 'loosen was refused'
printf '%s\n' "$N2" > "$T/new"; swap "$B2"; law 'Yes, loosen that one'; draft "$K4"; sh "$QS" ask draft "$DN" > "$T/out" 2>&1; again; row "$R2" 'question open'; qs answer "draft:$DN" no 'on reflection, no'; good 'no was refused'; again; row "$R2" 'failing, a product failure'
# two criteria that contradict each other: the other one's new line is needed, and the answer says which gives way
cmt "Question: criterion — $R2 — $OT \"Every page shows the header\""; K5=$K; rdg 'stands — a page with no session has no header' "new: $N2"; look; qs ask "$K5" "$T/rd"; bad 'no new line of the other criterion'; rdg 'stands — a page with no session has no header' "new: $N2" "other: $NO"; qs ask "$K5" "$T/rd"; good 'the ask was refused'
grep "^question:$K5$TB" "$QD/items" > "$T/out"; ok "stands: $OT gives way"; OW="The other one gives way"; qs answer "$(qof "$K5")" stands "$OW"; good 'stands was refused'; ok "^door: /vid fix — .*$OT.*--for question:$K5"; again; row "$R2" 'failing, a product failure'
printf '%s\n' "$NO" > "$T/new"; swap "$OT"; law "$OW"; draft "$K5"; qs answer "draft:$DN" --by RM yes "question:$K5"; good "the other criterion's draft did not land on that yes"; [ "$(inv "$OT" | sed 's/ | law-changed:.*//')" = "$NO" ] && [ "$(inv "$B2")" != "$N2" ] || fail 'not the one that gives way was changed'
# the one that gives way is an item of a PRD ratified final, which takes it as an AMENDED row with its arms: account and its answer in source: in a new section alone, its old line staying
grep -q '— final —' PRD.md || fail 'the toy PRD is not ratified final'; cmt "Question: criterion — $R2 — REQ-001 \"a saved search asks for one mail\""; K6=$K; look; RN=$(sh "$CHECKS/prd.sh" --effective PRD.md | grep '^REQ-001 *|' | sed 's/one digest/at most one digest/'); case $RN in *'at most one digest'*'| source: '*) ;; *) fail 'the toy has no such requirement' ;; esac; rdg 'stands — a visitor may ask for more' "new: $N2" "other: $RN"; qs ask "$K6" "$T/rd"; good 'the ask was refused'
OW='The requirement gives way'; qs answer "$(qof "$K6")" stands "$OW"; good 'stands was refused'; ok '^door: /vid fix — .*REQ-001'
am() { AK=$((AK + 1)); printf 'append "the self-test" "review: delta, round 1, 0 findings"\nrow A-%s | human | 2026-11-15 | Q: does the criterion stand? | A: %s | settles: REQ-001\nrow %s\nend\n' "$AK" "$OW" "$1" > "$T/ed"; sh "$CHECKS/prd-apply.sh" PRD.md "$T/ed" --date 2026-11-15 > "$T/out" 2>&1 || fail 'prd-apply refused the section'; }
nl() { printf '%s\n' "$RN" | sed -e 's/^REQ-001/REQ-001 AMENDED/' -e "s/source: [^|]*[^ |]/&, A-$((AK + 1))/" -e 's/$/ | arms: 1 retained, 2 retained/'; }
am "$(nl | sed 's/at most one digest/at most one short digest/')"; draft "$K6"; qs answer "draft:$DN" --by RM yes "question:$K6"; bad 'a draft with a word the owner did not see'; echo 9 > ".vid/decide/drafts/$DN/replaced"; git checkout -q PRD.md
NN=$(nl); am "$NN"; draft "$K6"; qs answer "draft:$DN" --by RM yes "question:$K6"; good "the draft of a PRD item ratified final did not land on that yes"; grep -qxF "$NN" PRD.md || fail "the PRD item's new line is not there"
done
exit 0
