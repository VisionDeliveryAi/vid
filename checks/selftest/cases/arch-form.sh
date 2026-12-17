#!/bin/sh
# Purpose: selftest case — the same question in new words (ADR-1b §2.3). In GitHub auto and GitHub manual, on the toys of fixtures/arch.sh: a question on
# D-a open, a second merge brings D-b on the same lines. queue.sh ask decision --at own:1 leaving D-a out is refused; with both it keeps the id
# and the Q number, its ids are both and its form 2. An answer naming no form, or form 1, is refused, changes .vid/decide/queue/answers by nothing and
# shows the question as it stands. A yes to form 2 stopped after its draft was made, then form 3 asked and stopped before its
# line is written: form 2's yes is still to land; asked again, form 2's draft is set aside, and form 3's
# yes lands form 3's words alone, one draft landed. Asked again on a landed question is refused. A second question whose change was moved back by
# a later merge: architecture.sh read of one of its ids is refused, of both withdraws it: off the list, an answer refused, nothing owed. Env: CHECKS.
set -eu
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0
fail() { echo "arch-form: $*" >&2; cat "$T/out" >&2 2> /dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/arch.sh"
ids() { sed -n 's/^decisions recorded .* n=[0-9]* //p' "$T/out" | tail -n 1; }
for M in auto manual; do ar_toy "$M"
  ar_merge 11 'the mail module keeps the saved searches | why: the mail needs them'; ar_rec; A=$(ids); ar_move digest mail; ar_ask "$A"; [ "$RC" = 0 ] || fail "$M: the question was refused"; Q=$(sed -n 's/^asked \(Q[0-9]*\) own 1$/\1/p' "$T/out"); [ -n "$Q" ] || fail "$M: no asked line"
  ar_merge 12 'the web module keeps the saved searches, the mail module reads them | why: one owner'; ar_rec; B=$(ids); has "decisions architecture read $B · open own:1 ($A)"
  ar_move digest web; ar_ask "$B" --at own:1; [ "$RC" = 1 ] || fail "$M: a decision was dropped from its question"; has "$A"
  ar_ask "$A,$B" --at own:1; [ "$RC" = 0 ] || fail "$M: the second form was refused"; has "asked $Q own 1 form 2"; ar_clean 'the second form'
  [ "$(awk -F'\t' '{ print $1, $5 }' .vid/decide/queue/own)" = "1 decision:2:$A,$B" ] || { cp .vid/decide/queue/own "$T/out"; fail "$M: the question's line is not its second form"; }
  cp .vid/decide/queue/answers "$T/an0"
  for f in '' '--form 1'; do ar q answer "$Q" $f yes 'fine by me'; [ "$RC" = 1 ] || fail "$M: an answer to the first words was taken"; has "$B"; has 'form 2'; done
  cmp -s .vid/decide/queue/answers "$T/an0" || { cp .vid/decide/queue/answers "$T/out"; fail "$M: a refused answer was recorded"; }
  ar q list; has "$Q$TAB" 'the question left the list'; has '--form 2 yes|no|leave'
  # form 2's yes, stopped with its draft made
  ar_copy land.sh; printf '#!/bin/sh\nsh "%s/land.sh.real" "$@"; _r=$?\n[ "$1" != draft ] || kill -9 $PPID\nexit $_r\n' "$CK" > "$CK/land.sh"
  ar q answer "$Q" --form 2 yes 'fine by me'; CK=$CHECKS; [ "$(ar_drafts)" = 1 ] && [ ! -f .vid/decide/drafts/1/landed ] || fail "$M: the toy's stopped yes made no draft"; ar_clean 'the stopped yes'
  ar_move digest search; ar a ask 'In other words.' --for "$A,$B" --review "$T/rv" --at own:1; [ "$RC" = 0 ] || fail "$M: the asking failed"; ar_rec; has 'yes own:1: land it' 'a form whose line was never written undid the yes before it'; [ ! -f .vid/decide/drafts/1/declined ] || fail "$M: it set the yes's draft aside"
  ar_ask "$A,$B" --at own:1; [ "$RC" = 0 ] || fail "$M: the third form was refused"; [ -f .vid/decide/drafts/1/declined ] || fail "$M: the older form's draft still waits"
  ar_rec; hasno 'decisions wait'; hasno 'yes own:1'
  ar q answer "$Q" --form 2 yes 'fine by me'; [ "$RC" = 1 ] || fail "$M: an answer to the second form was taken after the third"
  ar q answer "$Q" --form 3 yes 'this one'; [ "$RC" = 0 ] || fail "$M: the third form's yes was refused"; has "answered $Q"
  [ "$(ar_doc)" = search ] || fail "$M: the third form's words are not what landed: $(ar_doc)"
  [ "$(ls .vid/decide/drafts/*/landed | wc -l | tr -d ' ')" = 1 ] || fail "$M: not one draft landed"; ar_clean 'the yes'; ar_rec; [ ! -s "$T/out" ] || fail "$M: a landed question left a line"
  ar_move search mail; ar_ask "$A,$B" --at own:1; [ "$RC" = 1 ] || fail "$M: a landed question was asked again"; git checkout -q -- ARCHITECTURE.md
  # moved, then moved back
  ar_merge 13 'the mail module keeps the saved searches after all | why: the mail needs them'; ar_rec; C=$(ids); ar_move search mail; ar_ask "$C"; Q2=$(sed -n 's/^asked \(Q[0-9]*\) own 2$/\1/p' "$T/out"); [ -n "$Q2" ] || fail "$M: no second question"
  ar_merge 14 'the mail module drops the saved searches again | why: the search module does it'; ar_rec; D=$(ids); ar_move search digest; ar_ask "$C,$D" --at own:2; has "asked $Q2 own 2 form 2"
  ar a read "$C" 'moved back'; [ "$RC" = 1 ] || fail "$M: one id of a question was read alone"; has "own:2 asks about $C,$D"
  ar a read "$C,$D" 'moved and moved back: the document says it'; [ "$RC" = 0 ] || fail "$M: the question was not withdrawn"; has 'withdrawn own:2'
  ar q list; hasno own:2 'a withdrawn question is on the list'; ar q answer "$Q2" --form 2 yes 'late'; [ "$RC" = 1 ] || fail "$M: a withdrawn question was answered"
  ar_rec; [ ! -s "$T/out" ] || fail "$M: a withdrawn question left a line"
done
exit 0
