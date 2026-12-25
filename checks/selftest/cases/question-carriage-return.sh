#!/bin/sh
# Purpose: selftest case — a question posted with Windows line ends, or holding a tab or a backslash, is one question, answered once
# (PD-5, PT-22). GitHub auto, on the ticket writer's toy and the fake gh: an `RM:` answer to it marks it answered, whether the answer's own
# line ends in a carriage return or not; the record holds the words as they were typed; an answer ViD posts quotes them the same way;
# a question whose words really hold a backslash keeps it once. The records and answers of before, in GitHub's table form, are the same
# questions: none opens again. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "question-carriage-return: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; R=owner/code; CR=$(printf '\r'); TB=$(printf '\t'); QF=.vid/decide/queue/questions; BAD=0
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $1: $RC"; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=33'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_ready || fail 'the steps were not made ready for the round'; rd next; grep -q '^published 1$' "$T/out" || fail 'next did not publish ticket #1'; rd step
say() { printf '%s\n' "$1" "by: x$CR" "$CR" "the rest$CR" > "$T/c"; gh issue comment 1 -R $R --body-file "$T/c" > /dev/null; }
A='Question: may the list be longer?'; say "$A$CR"; say "RM: $A"                 # 1 2
B='Question: which limit holds?'; say "$B$CR"; say "RM: $B$CR"                   # 3 4
C="Question: a${TB}tab, in the words?"; say "$C$CR"; say "RM: $C"                # 5 6
D='Question: is C:\new\temp the folder?'; say "$D"; say "RM: $D"                 # 7 8
E='Question: who sends the mail?'; say "$E$CR"                                   # 9
rd step; cp "$QF" "$T/out"
for k in 1 3 5 7; do awk -F'\t' -v k="1:$k" '$1 == k && $4 == "answered" { f = 1 } END { exit !f }' "$QF" || { echo "comment $k, answered on GitHub, is still open" >&2; BAD=1; }; done
w() { awk -F'\t' -v k="1:$1" '$1 == k { print $3; exit }' "$QF"; }
[ "$(w 1)" = "$A" ] && [ "$(w 9)" = "$E" ] || { echo 'the record holds the line end with the words' >&2; BAD=1; }
sh "$CHECKS/queue.sh" answer 1:9 --by RM 'A new choice: the product does.' > "$T/o2" 2>&1 || { cat "$T/o2" >&2; fail 'the last question could not be answered'; }
[ "$(sed -n 1p "$FAKEGH/issues/1/comments/10" | tr -d '\r')" = "RM: $E" ] || { sed -n 1p "$FAKEGH/issues/1/comments/10" >&2; echo "ViD's answer does not quote the question's words" >&2; BAD=1; }
# a project of before: an answer posted in the table form still answers, and records in that form come back as the words, none open again
F='Question: is D:\old the folder?'; say "$F$CR"; say 'RM: Question: is D:\\old the folder?\r'; say 'Question: architecture — is E:\new the folder?'   # 11 12 13
rd step; awk -F'\t' '$1 == "1:11" && $4 == "answered" { f = 1 } END { exit !f }' "$QF" || { echo 'an answer posted in the table form does not answer' >&2; BAD=1; }
[ "$(awk -F'\t' '$1 == "1:13" { print $4 }' "$QF")" = asked ] || fail 'the question on the architecture is not asked'
cp "$QF" "$T/words"; awk -F'\t' -v OFS='\t' '{ gsub(/\\/, "&&", $3); $3 = $3 "\\r" } { print }' "$T/words" > "$QF"; ! cmp -s "$QF" "$T/words" || fail 'the records of before are not planted'
sh "$CHECKS/queue.sh" sync > "$T/out" 2>&1 || fail 'the sync failed'; cmp -s "$QF" "$T/words" || { diff "$T/words" "$QF" >&2; echo 'a record of before is not the same question' >&2; BAD=1; }
[ "$BAD" = 0 ] || fail 'a question is not read as it was typed'
exit 0
