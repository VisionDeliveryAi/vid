#!/bin/sh
# Purpose: selftest case — a question taken back (PT-21, contract M-115). GitHub auto, on the ticket writer's toy and the fake gh: free words that say an
# architecture question no longer stands close nothing; `DM: withdrawn "<its first line>"` after it takes it off the owner's list, posts and records no
# answer, and the ticket held for it is decided again and accepted; its own answer is then refused; the same line asked again is a new question. A
# question asked of the owner, one ViD has not read, a disputed criterion and one whose comment is gone are closed the same way; a withdrawal
# of another line, or one before the question, closes nothing. The blocked label then comes off. In GitHub manual the same line on a ticket's
# merged pull request frees the ticket. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "question-withdrawn: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; QS=$CHECKS/queue.sh; R=owner/code; mkdir -p "$T/r"
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; }; ok() { grep -q "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q "$1" "$T/out" || fail "a line: $1"; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; [ "$RC" = 0 ] || fail 'next failed'; ok '^published 1$'
W=$T/w; git clone -q "$T/code.git" "$W" 2>/dev/null; git -C "$W" checkout -q -B ticket-1 origin/main 2>/dev/null; git -C "$W" -c user.name=a -c user.email=a@b commit -q --allow-empty -m t; git -C "$W" push -q -f origin ticket-1; H=$(git -C "$W" rev-parse HEAD); h=$(printf %.12s "$H")
P=$(gh pr create -R $R --head ticket-1 --base main --title t --body "$(printf 'ticket: #1\n\nDecisions: none')" | sed 's/.*\///')
send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; git -C "$T/x" -c user.name=a -c user.email=a@b commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
rr_put "pr-$P-$h-1" faults/ROW-003/cases-alpha.xml "$(rr_cases ROW-003=fail:gone)"; rr_put "pr-$P-$h-1" results.txt "$(printf 'by: TM\ncommit: %s\nengines: alpha\nenvironments: 2' "$H")"
rr_put "pr-$P-$h-1" cases-alpha.xml "$(rr_cases ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass)"; send "pr-$P-$h-1"
rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\nROW-003 kept — a\nROW-004-T1 kept — b' "$H")"; send "grade-pr-$P-$h-1"
cm() { _w=$1; _n=$2; shift 2; printf '%s\n' "$@" > "$T/c"; gh "$_w" comment "$_n" -R $R --body-file "$T/c" > /dev/null; }
ask() { cm pr "$P" "vid: decide $H" 'by: MR'; }
QD=.vid/decide/queue; TB=$(printf '\t'); DF=.vid/decide/pr-$P-$h.txt
st() { awk -F'\t' -v k="$1" '$1 == k { print $4; exit }' "$QD/questions"; }
kq() { awk -F'\t' -v w="$1" '$3 == w { k = $1 } END { print k }' "$QD/questions"; }
onlist() { sh "$QS" list > "$T/ql" 2> "$T/out" || fail 'queue.sh list failed'; grep -qF -- "$1" "$T/ql"; }
back() { cm "$1" "$2" "DM: withdrawn \"$3\"" 'by: DM' '' 'Nothing in it is left to answer.'; }
AQ='Question: architecture — the digest splits into a module of its own? Default: it stays in the jobs module.'
back issue 1 "$AQ"; cm issue 1 "$AQ" 'by: BU'; ask; rd step; ok "^decided $P $h ticket: not yet"; K=$(kq "$AQ"); onlist "$AQ" || fail 'the architecture question is not on the list'; Q=$(awk -F'\t' -v k="question:$K" '$2 == k { print $1; exit }' "$T/ql")
# free words, and another question's withdrawal: it stands
cm issue 1 'DM: the architecture question falls away: the digest stays where it is' 'by: DM'; back issue 1 'Question: architecture — another'; rd step; [ "$(st "$K")" = asked ] || fail 'free words closed the question'
grep -qx "architecture question open — $K: its ruling waits" "$DF" || { cp "$DF" "$T/out"; fail 'the open question holds nothing'; }
# taken back: off the list, no answer, the ticket accepted
back issue 1 "$AQ"; rd step; ok "^decided $P $h ticket: accepted"; [ "$(st "$K")" = answered ] || fail 'the question taken back is still open'
! onlist "$AQ" || fail 'the question taken back is on the owner'"'"'s list'; ! grep -q "question:$K$TB" "$QD/answers" || fail 'an answer was recorded for it'; ! grep -rqxF "RM: $AQ" "$FAKEGH/issues/1/comments" || fail 'an answer was posted for it'
for a in "$Q" "$K"; do ! sh "$QS" answer "$a" 'It stays' > "$T/out" 2>&1 || fail "$a, taken back, was answered"; done; ok 'taken back'
# the same line again is a new question, and holds; its comment gone, its withdrawal closes it
cm issue 1 "$AQ" 'by: BU'; rd step; ok "^decided $P $h ticket: not yet"; K2=$(kq "$AQ"); [ "$K2" != "$K" ] && [ "$(st "$K2")" = asked ] || fail 'the same line asked again is no new question'
rm "$FAKEGH/issues/1/comments/${K2#*:}"; rd step; [ "$(st "$K2")" = asked ] || fail 'a deleted architecture question closed'
back issue 1 "$AQ"; rd step; ok "^decided $P $h ticket: accepted"
# an ordinary one asked of the owner, on the pull request, its blocked label off; one ViD has not read; a disputed criterion
OQ='Question: may the footer name the team?'; cm pr "$P" "$OQ" 'by: BU'; gh issue edit 1 -R $R --add-label blocked > /dev/null; rd step; K=$(awk -F'\t' '$3 ~ /may the footer/ { print $1 }' "$QD/questions"); sh "$QS" ask "$K" 'It says who sends it.' > "$T/out" 2>&1 || fail 'the question could not be asked'
onlist 'may the footer' || fail 'the asked question is not on the list'
UQ='Question: which colour?'; cm pr "$P" "$UQ" 'by: BU'; CQ='Question: criterion — ROW-003 [1] — the text says otherwise'; cm issue 1 "$CQ" 'by: BU' '' 'the proof'; rd step; KU=$(kq "$UQ"); KC=$(kq "$CQ"); [ "$(st "$KC")" = to-read ] || fail 'the disputed criterion is not to read'
back pr "$P" "$OQ"; back pr "$P" "$UQ"; back issue 1 "$CQ"; rd step; for k in "$K" "$KU" "$KC"; do [ "$(st "$k")" = answered ] || { cp "$QD/questions" "$T/out"; fail "$k is still open"; }; done; ! onlist 'may the footer' || fail 'the question taken back is on the list'
rd step; ! grep -qx 'blocked' "$FAKEGH/issues/1/labels" || fail 'the blocked label still stands'
# GitHub manual: a question on a pull request already merged holds the ticket; its answer re-decides the ticket
. "$CHECKS/selftest/fixtures/accept.sh"
ac_project "$T/m" || fail 'the manual toy could not be made'; ac_red; ac_head "$AC_C"; ac_grade "$AC_C"
git -C "$T/dev" checkout -q -b unit-1 2>/dev/null; git -C "$T/dev" -c user.name=a -c user.email=a@b commit -q --allow-empty -m unit; git -C "$T/dev" push -q origin unit-1 2>/dev/null; UH=$(git -C "$T/dev" rev-parse HEAD); git -C "$T/dev" checkout -q main
MP=$(gh pr create -R $R --head unit-1 --base main --title unit --body "$(printf 'ticket: #%s\n\nDecisions: none' "$AC_N")" | sed 's/.*\///'); echo "$UH" > "$FAKEGH/prs/$MP/headoid"; echo "$AC_C" > "$FAKEGH/prs/$MP/merge"; echo MERGED > "$FAKEGH/prs/$MP/state"
printf 'Question: architecture — the store keeps one table per job? Default: one table.\n' > "$T/c"; gh pr comment "$MP" -R $R --body-file "$T/c" > /dev/null; MK=$MP:$(ls "$FAKEGH/prs/$MP/comments" | grep -c .)
ac_round accept "$AC_N" "$AC_C"; grep -q "^decided #$AC_N $(printf %.12s "$AC_C") ticket: not yet" "$T/out" || fail 'in GitHub manual the merged pull request'"'"'s architecture question did not hold the ticket'
grep -qx "architecture question open — $MK: its ruling waits" ".vid/decide/step-$AC_N-$(printf %.12s "$AC_C").txt" || fail 'the manual decision lacks the architecture line'
sh "$QS" list > "$T/ql" 2> "$T/out" || fail 'queue.sh list failed'; MQ=$(awk -F'\t' -v k="question:$MK" '$2 == k { print $1; exit }' "$T/ql"); [ -n "$MQ" ] || fail 'the manual architecture question is no Q line'
printf 'DM: withdrawn "Question: architecture — the store keeps one table per job? Default: one table."\nby: DM\n' > "$T/c"; gh pr comment "$MP" -R $R --body-file "$T/c" > /dev/null
ac_round step; grep -q "^decide #$AC_N " "$T/out" || fail 'in GitHub manual the question taken back does not re-decide the ticket'; [ "$(st "$MK")" = answered ] || fail 'in GitHub manual the question taken back is open'; ! onlist 'one table per job' || fail 'in GitHub manual it is on the list'
exit 0
