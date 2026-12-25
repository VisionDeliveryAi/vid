#!/bin/sh
# Purpose: selftest case — an answer ViD gives the team by itself names the text it rests on, or says `new choice` (the testing strategy,
# part O), in GitHub manual and GitHub auto, on GitHub manual's toy and the fake gh. `queue.sh answer <n>:<k> --by RM` with neither is
# refused, with the question asked of it, nothing posted and nothing recorded; an id the spec does not hold is no text; an item, a decision
# or a file of the spec is, and so is `new choice`, each posted as before. The same for an answer given in the owner's place. The owner's
# own answer is taken in any words. The sentence stands in vid-answer and, for local develop, in vid-develop's two-channel rule (a planted
# copy without it is convicted). Env: CHECKS.
# selftest-reads: the files skills/vid-answer/SKILL.md, skills/vid-develop/SKILL.md — the two texts that hold the question, read by name
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/accept.sh"
fail() { echo "answer-names-text: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
QS=$CHECKS/queue.sh; AN=.vid/decide/queue/answers; ASKED='what does this leave out, and which text on the same subject says otherwise?'
ac_project "$T/p" || fail 'the toy could not be made'
qa() { RC=0; sh "$QS" answer "$@" > "$T/out" 2>&1 || RC=$?; }
for M in manual auto; do
  printf 'setup-answered key=github-mode value="%s" words="%s" at=2026-11-20T09:00:00Z\n' "$M" "$M" >> .vid/plan/setup; rm -rf .vid/decide/queue
  grep -q '^answers: auto' .vid/RUN-STATE.md || echo 'answers: auto 2026-11-20T09:00:00Z' >> .vid/RUN-STATE.md   # automated mode on: GitHub auto's alone
  I=$(gh_issue "a ticket in $M"); AC_N=$I; for i in 1 2 3 4 5 6; do echo "Question: is it one digest a day, $i?" > "$T/q"; gh issue comment "$I" -R owner/code --body-file "$T/q" > /dev/null; done
  sh "$CHECKS/round.sh" read > /dev/null 2>&1 || true; sh "$QS" sync > "$T/out" 2>&1 || fail "$M: the questions were not read"; grep -q "^$I:6	" .vid/decide/queue/questions || fail "$M: no six questions: $(cat .vid/decide/queue/questions)"
  # neither a text nor `new choice`: refused, nothing posted, nothing recorded
  for w in 'One a day, as the spec says.' 'One a day: ROW-999 says so.' 'A choice, and no new one.'; do c=$(ac_comments); qa "$I:1" --by RM "$w"
    [ "$RC" != 0 ] && [ "$(ac_comments)" = "$c" ] && [ ! -s "$AN" ] && grep -qF "$ASKED" "$T/out" || fail "$M: an answer naming no text was taken, or its refusal does not ask the question: $w"; done
  qa "$I:1" --by delegate 'One a day.'; [ "$RC" != 0 ] && [ ! -s "$AN" ] || fail "$M: an answer in the owner's place naming no text was taken"
  # a text, or a new choice: taken and posted
  k=1; for w in 'One a day: ROW-001.' 'One a day, as D-001 has it.' 'One a day; PRD.md says it under the digest.' 'One a day. New choice: no text says it.'; do case $M:$k in auto:4) w='One a day. New choice, adds no promise.'; qa "$I:$k" --by delegate "$w" ;; *) qa "$I:$k" --by RM "$w" ;; esac   # automated mode: ViD's own choice is the list's
    [ "$RC" = 0 ] && ac_last | grep -qF "$w" && grep -q "	question:$I:$k	" "$AN" || fail "$M: an answer that names its text was refused, or not posted: $w"; k=$((k + 1)); done
  qa "$I:5" --by delegate 'One a day: ROW-001.'; if [ "$M" = auto ]; then [ "$RC" = 0 ] || fail "$M: an answer in the owner's place that names its text was refused"; else [ "$RC" != 0 ] && grep -q "GitHub auto's alone" "$T/out" || fail "$M: an answer in the owner's place was taken"; fi
  qa "$I:6" 'One a day, and that is it.'; [ "$RC" = 0 ] && ac_last | grep -qF 'and that is it' || fail "$M: the owner's own words were refused"
done
# the two texts
[ -d "$CHECKS/../skills" ] || { echo 'answer-names-text: ok (no skills here)'; exit 0; }
flat() { tr '\n' ' ' < "$1" | sed 's/  */ /g'; }
rule() { flat "$1" | grep -qF "$ASKED" && flat "$1" | grep -qF 'names the text it rests on, or says `new choice`'; }
for s in vid-answer vid-develop; do f=$CHECKS/../skills/$s/SKILL.md; rule "$f" || fail "$s does not hold the question, or what the answer says"
  flat "$f" | sed "s/which text on the same subject says otherwise/which text/" > "$T/cut"; ! rule "$T/cut" || fail "a copy of $s without the question is not convicted"; done
sed -n '/^## The two-channel question rule/,/^## Stages/p' "$CHECKS/../skills/vid-develop/SKILL.md" > "$T/two"; rule "$T/two" || fail 'vid-develop holds it outside the two-channel rule'
echo 'answer-names-text: ok'
