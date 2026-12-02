#!/bin/sh
# Purpose: selftest case — a question by one rule (FP-P3 R6), lib.sh's one test, read by queue.sh's scan and round.sh's count alike. In
# GitHub auto on the ticket writer's toy and the fake gh: on ticket #1, "Questions from the builder's pass … (by: BU)", "## Question",
# "**Question:** …", "TA: Questions", "Question: …" and "> _question_ …" are listed as questions by their places; "Questionnaire …" and
# the answer "RM: Question: …" are not, and the question it answers is answered. round.sh's count of them, its `qs` line, agrees.
# Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "queue-question-forms: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; R=owner/code
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $1: $RC"; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=33'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; grep -q '^published 1$' "$T/out" || fail 'next did not publish ticket #1'; rd step
say() { printf '%s\nby: x\n\nthe rest\n' "$1" > "$T/c"; gh issue comment 1 -R $R --body-file "$T/c" > /dev/null; }
say "Questions from the builder's pass at 05318c3 (by: BU)"   # 1
say '## Question'                                              # 2
say '**Question:** which words go on the button?'              # 3
say 'TA: Questions'                                            # 4
say 'Question: which limit holds?'                             # 5
say 'Questionnaire for the owner, filled in'                   # 6
say 'RM: Question: which limit holds?'                         # 7
say '> _question_ in lower case: may the list be longer?'      # 8
rd step
Q=.vid/decide/queue/questions; [ -f "$Q" ] || fail 'the scan recorded no question'
for k in 1 2 3 4 5 8; do awk -F'\t' -v k="1:$k" '$1 == k { f = 1 } END { exit !f }' "$Q" || { cp "$Q" "$T/out"; fail "comment $k of #1 is not listed as a question"; }; done
for k in 6 7; do ! awk -F'\t' -v k="1:$k" '$1 == k { f = 1 } END { exit !f }' "$Q" || { cp "$Q" "$T/out"; fail "comment $k of #1 is listed as a question"; }; done
awk -F'\t' '$1 == "1:5" && $4 == "answered" { f = 1 } END { exit !f }' "$Q" || { cp "$Q" "$T/out"; fail "the question RM: answered is not answered"; }
grep -qx 'qs 1 6' .vid/round/now || { cp .vid/round/now "$T/out"; fail "round.sh's count of #1's questions is not 6"; }
echo 'queue-question-forms: ok'
