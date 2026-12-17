#!/bin/sh
# Purpose: selftest case — a correction of the architecture made one question that stops no work (ADR-1b §2.3). In GitHub auto and GitHub manual, on the
# toys of fixtures/arch.sh, a merge having brought two decisions: queue.sh ask decision is refused, nothing written, while nothing changed, while
# DECISIONS.md or PLAN.md is changed, for an id not due, with no review or one out of form, and in GitHub manual with --plan. Stopped before its
# line is written (architecture.sh ask alone), the id is still owed and the tree keeps the change; asked again it is one question: `asked Q<n> own 1`, one line of
# .vid/decide/queue/own that gates nothing, `decision:1:D-a` its last field, the words in own-1/1/, the tree as HEAD, no draft made, a changed
# seam row named in the question. Its id is owed no more, the other is, the open question named beside it; an id in a question is refused for
# another. While it is open decisions.sh record takes another merge and decisions.sh add writes a decision; queue.sh blockers passes over it;
# close.sh endconds holds completion for it and for the reading owed, and for neither once both are settled. Env: CHECKS.
set -eu
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0
fail() { echo "arch-ask: $*" >&2; cat "$T/out" >&2 2> /dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/arch.sh"
for M in auto manual; do ar_toy "$M"; ar_merge 11 'the mail module keeps the saved searches | why: the mail needs them' 'the footer is drawn by the web module | why: one place'
  ar_rec; has 'decisions architecture read '; L=$(sed -n 's/^decisions architecture read //p' "$T/out"); A=${L%,*}; B=${L#*,}
  no() { [ "$RC" = 1 ] || fail "$M: $1 was not refused (exit $RC)"; [ ! -s .vid/decide/queue/own ] || fail "$M: $1 wrote a question"; }
  ar_ask "$A"; no 'a question with nothing changed'
  echo '- a line' >> DECISIONS.md; ar_move digest mail; ar_ask "$A"; no 'a question with DECISIONS.md changed'; has DECISIONS.md; git checkout -q -- DECISIONS.md
  printf '\n' >> PLAN.md; ar_ask "$A"; no 'a question with PLAN.md changed'; git checkout -q -- PLAN.md
  ar_ask D-001; no 'an id not due'; has 'D-001 is not due a reading'
  ar q ask decision 'The words.' --for "$A"; no 'a question with no review'; printf 'it is fine\n' > "$T/rx"; ar q ask decision 'The words.' --for "$A" --review "$T/rx"; no 'a review out of form'; printf 'finding ROW-999 | none such\n' > "$T/rx"; ar q ask decision 'The words.' --for "$A" --review "$T/rx"; no "a review's unknown id"
  [ "$M" = auto ] || { echo 'step S01 | x' > "$T/pl"; ar_ask "$A" --plan "$T/pl"; no 'a plan in GitHub manual'; has planning-analysis; }
  ! git diff --quiet -- ARCHITECTURE.md || fail "$M: a refused question did not keep the tree"; ar_seam
  # stopped before its line is written
  ar a ask 'The words.' --for "$A" --review "$T/rv"; [ "$RC" = 0 ] || fail "$M: the asking failed"
  ar_rec; has "decisions architecture read $A,$B" 'a question never written took its id'; ! git diff --quiet -- ARCHITECTURE.md && ! git diff --quiet -- INVENTORY.md || fail "$M: a question never written took the session's change"
  gh_wclear; ar_ask "$A"; [ "$RC" = 0 ] || fail "$M: the question was refused"
  grep -qxE 'asked Q[0-9]+ own 1' "$T/out" || fail "$M: no asked line"; Q=$(sed -n 's/^asked \(Q[0-9]*\) own 1$/\1/p' "$T/out"); ar_clean 'the question'
  [ "$(grep -c . .vid/decide/queue/own)" = 1 ] && [ "$(awk -F'\t' '{ print $1, $3, $5 }' .vid/decide/queue/own)" = "1 nothing decision:1:$A" ] || { cp .vid/decide/queue/own "$T/out"; fail "$M: the question's line"; }
  awk -F'\t' '{ print $4 }' .vid/decide/queue/own | grep -q '^The team moved .* · 1 test runs again: SEAM-001$' || { cp .vid/decide/queue/own "$T/out"; fail "$M: the question does not name the test that runs again"; }
  for f in diff review tests ends why; do [ -f ".vid/decide/queue/own-1/1/$f" ] || fail "$M: own-1/1/$f is not kept"; done; [ "$(ar_drafts)" = 0 ] || fail "$M: asking made a draft"
  grep -q 'saved searches' .vid/decide/queue/own-1/1/diff || fail "$M: the kept difference"
  ar q list; has "$Q$(printf '\t')own:1$(printf '\t')"; has "yes|no|leave"; has "($A)"
  [ "$M" = auto ] || [ ! -s "$FAKEGH/writes" ] || { cp "$FAKEGH/writes" "$T/out"; fail "$M: asking wrote to GitHub"; }
  ar_rec; [ "$(cat "$T/out")" = "decisions architecture read $B · open own:1 ($A)" ] || fail "$M: the line beside an open question"
  ar_move digest mail; ar_ask "$A,$B"; [ "$RC" = 1 ] || fail "$M: an id in a question was asked again"; has 'is in the question own:1 already'; git checkout -q -- ARCHITECTURE.md
  # work goes on while it is open
  ar_merge 12 'a feed is read once an hour | why: the partner asked'; ar_rec; has 'decisions recorded pr=12 n=1 '; C=$(sed -n 's/^decisions recorded pr=12 n=1 //p' "$T/out")
  ar d add S02 'a listing with no title is shown by its place' 'the row needs one answer' ROW-001; [ "$RC" = 0 ] || fail "$M: a decision of ViD's could not be added while the question is open"
  printf 'ROW-001\nROW-006\n' > "$T/rows"; : > "$T/tix"; ar q blockers --stage 1 --tickets "$T/tix" --rows "$T/rows" --steps 'S02 S03'; hasno own:1 'the question stops a stage'
  RC=0; sh "$CK/close.sh" endconds > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] || fail "$M: the end's conditions hold"; has "5 $Q open: "; has "5 the architecture: read $B,$C"
  ar a read "$B,$C" 'the document says both'; ar q answer "$Q" leave 'it does not belong there'; [ "$RC" = 0 ] || fail "$M: the answer was refused"
  sh "$CK/close.sh" endconds > "$T/out" 2>&1 || :; hasno "5 $Q open"; hasno 'the architecture'; ar_rec; [ ! -s "$T/out" ] || fail "$M: something is left to do"
done
exit 0
