#!/bin/sh
# Purpose: selftest case — the owner's no, though the work is merged (ADR-1b §2.5). In GitHub auto and GitHub manual, on the toys of fixtures/arch.sh,
# a question on two decisions: a no by the run manager or a stand-in is refused and recorded nowhere, so is one in the
# owner's place in automated mode; theirs is taken. architecture.sh undo before the decision is refused. keep, stopped with its line written and one mark made, then run again: one new line,
# `- **D-c** <what> | why: <the owner's words> | enforced: own:1 | <the first one's label>`, no origin, both lines marked replaced by it, one commit of
# DECISIONS.md alone; again, nothing. undo, stopped before its key is kept, then run again with other words: one task, the first words, a done-when
# line for the merged ticket's tests, its key in own-1/task; then decisions.sh record prints no line. ViD issues the task in GitHub auto. In
# GitHub manual nothing is written to GitHub: the task is an item of the owner's list and one of the end's conditions, and cannot be dropped, until the owner's move sends it.
# ARCHITECTURE.md never changes. Last, on the decision toy with the real commit hooks on (fixtures/dp-record.sh): decisions.sh add own:7 --replaces two
# decisions is taken by them; run again it writes nothing; an id DECISIONS.md lacks is refused. Env: CHECKS.
set -eu
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0
fail() { echo "arch-no: $*" >&2; cat "$T/out" >&2 2> /dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/arch.sh"
for M in auto manual; do ar_toy "$M"; ar_merge 11 'the mail module keeps the saved searches | why: the mail needs them' 'the mail module deletes old searches | why: it holds them'
  ar_rec; L=$(sed -n 's/^decisions architecture read //p' "$T/out"); A=${L%,*}; B=${L#*,}; ar_move digest mail; ar_ask "$L"; Q=$(sed -n 's/^asked \(Q[0-9]*\) own 1$/\1/p' "$T/out"); [ -n "$Q" ] || fail "$M: no question"
  touch .vid/decide/queue/answers; cp .vid/decide/queue/answers "$T/an0"
  for w in RM stand-in; do ar q answer "$Q" --by "$w" no 'they decide it'; [ "$RC" = 1 ] || fail "$M: $w's no was taken"; done; cmp -s .vid/decide/queue/answers "$T/an0" || fail "$M: a refused no was recorded"
  ar q answer "$Q" no ''; [ "$RC" = 1 ] || fail "$M: a no with no words was taken"
  W='Keep them in the digest'; gh_wclear; echo 'answers: auto 2026-11-20T09:00:00Z' >> .vid/RUN-STATE.md
  ar q answer "$Q" --by delegate no "$W"; [ "$RC" = 1 ] || fail "$M: a no in the owner's place was taken"; ar q answer "$Q" no "$W"; [ "$RC" = 0 ] || fail "$M: the owner's no was refused"; has "decisions architecture no own:1: the decision that replaces $L"
  ar_rec; [ "$(cat "$T/out")" = "decisions architecture no own:1: the decision that replaces $L" ] || fail "$M: the first step's line"
  ar a undo own:1 'a' 'b' 'c'; [ "$RC" = 1 ] || fail "$M: the task came before the decision"
  # keep, stopped after the first mark
  H0=$(git rev-parse HEAD); mkdir -p .vid/hk; ar_copy incorporate.sh; printf '#!/bin/sh\nsh "%s/incorporate.sh.real" "$@"; kill -9 $PPID; exit 0\n' "$CK" > "$CK/incorporate.sh"
  ar a keep own:1 'the digest module owns the saved searches'; CK=$CHECKS; [ "$(git rev-parse HEAD)" = "$H0" ] && ! git diff --quiet -- DECISIONS.md || fail "$M: the toy's stopped keep left nothing half written"
  ar a keep own:1 'the digest module owns the saved searches'; [ "$RC" = 0 ] || fail "$M: the keep did not go on"
  [ "$(git rev-list --count "$H0..HEAD")" = 1 ] && [ "$(git diff --name-only "$H0" HEAD)" = DECISIONS.md ] || fail "$M: not one commit of DECISIONS.md alone"
  D=$(git show HEAD:DECISIONS.md | sed -n 's/^- \*\*\(D-[0-9]*\)\*\* .* | enforced: own:1 | .*/\1/p'); [ "$(printf '%s\n' "$D" | grep -c D-)" = 1 ] || { git show HEAD:DECISIONS.md > "$T/out"; fail "$M: not one new decision"; }
  git show HEAD:DECISIONS.md > "$T/out"; Lb=$(sed -n "s/^- \*\*$A\*\* .* | \(applies-to: [^|]*\) | origin: dev-side\$/\1/p" "$T/out"); [ -n "$Lb" ] || fail "$M: the toy's label"
  grep -qxF -- "- **$D** the digest module owns the saved searches | why: $W | enforced: own:1 | $Lb" "$T/out" || fail "$M: the new line is not as it should be"
  for i in "$A" "$B"; do grep -q "^- \*\*$i\*\* .* | replaced-by: $D | why: " "$T/out" || fail "$M: $i is not marked replaced by $D"; done; ar_clean 'the keep'
  ar a keep own:1 'other words'; [ "$RC" = 0 ] && [ "$(git rev-list --count "$H0..HEAD")" = 1 ] || fail "$M: a second keep wrote"; has "decision $D replaces $L already"
  ar_rec; [ "$(cat "$T/out")" = 'decisions architecture no own:1: the task that puts it back' ] || fail "$M: the second step's line"
  # undo, stopped before its key is kept
  ar_copy github.sh; printf '#!/bin/sh\nsh "%s/github.sh.real" "$@"; _r=$?\n[ "$1" != tw-task ] || kill -9 $PPID\nexit $_r\n' "$CK" > "$CK/github.sh"
  ar a undo own:1 'Put the saved searches back into the digest module' 'The owner keeps them there.' 'The digest module alone reads and writes them.'; CK=$CHECKS; [ ! -s .vid/decide/queue/own-1/task ] || fail "$M: the toy's stop came too late"
  ar a undo own:1 'Other words' 'x' 'y'; [ "$RC" = 0 ] || fail "$M: the undo did not go on"; K=$(cat .vid/decide/queue/own-1/task); has "task $K"
  [ "$(ls .vid/tw/tasks 2> /dev/null | grep -c .)" -ge 1 ] || fail "$M: no task is kept"
  grep -rqF 'Put the saved searches back into the digest module' .vid/tw/tasks || fail "$M: the task does not hold the first words"; ! grep -rqF 'Other words' .vid/tw/tasks || fail "$M: a second task was made"
  grep -rqF "The tests of #$TK, the ticket that was merged, still pass." .vid/tw/tasks || fail "$M: the merged ticket's tests are no done-when line"
  ar_rec; [ ! -s "$T/out" ] || fail "$M: the no is done, and a line is left"; git diff --quiet "$H0" HEAD -- ARCHITECTURE.md || fail "$M: a no changed the document"
  if [ "$M" = auto ]; then [ "$(grep -c "^published [0-9]* kind=task key=$K " .vid/tw/log)" = 1 ] || { cp .vid/tw/log "$T/out"; fail 'auto: ViD did not issue the task, once'; }
  else [ ! -s "$FAKEGH/writes" ] || { cp "$FAKEGH/writes" "$T/out"; fail 'manual: the no wrote to GitHub'; }
    bl() { ar q sync; awk -F'\t' -v k="tell-post:$K" '$2 == k { print $3, $5 }' .vid/decide/queue/backlog > "$T/out"; }; bl; has "waiting ViD wrote task $K for the team, to put back what you said no to" 'the task not sent is not on the list'
    sh "$CK/close.sh" endconds > "$T/out" 2>&1 || :; has "5 the architecture: no own:1: the task $K is not sent"
    ! sh "$CK/github.sh" tw-hand withdraw "$K" --words 'drop it' > "$T/out" 2>&1 && ! grep -q '^task-dropped ' .vid/tw/log || fail "manual: the task of a no was dropped"; has "the move task $K sends it"; bl; has "waiting ViD wrote task $K for the team" 'the task is off the list'   # P9-12
    sh "$CK/github.sh" tw-hand task "$K" --words 'send it' > "$T/out" 2>&1 || fail 'manual: the move failed'; grep -q "^published [0-9]* kind=task key=$K " .vid/tw/log || { cp .vid/tw/log "$T/out"; fail 'manual: the move did not send the task'; }
    bl; hasno 'waiting ViD' 'a sent task is still on the list'; sh "$CK/close.sh" endconds > "$T/out" 2>&1 || :; hasno 'the architecture: '; fi
done
# the real hooks take the line and its marks
T=$T0/hooks; mkdir -p "$T"; PATH=$PATH0; M=hooks; MODE=hooks; . "$CHECKS/selftest/fixtures/dp-record.sh"; cp "$CHECKS/incorporate.sh" "$CHECKS/architecture.sh" "$CHECKS/inventory.sh" checks/; g add checks; g commit -q --no-verify -m 'the scripts'
dpr_pr 5 3 "$(printf 'ticket: #3\n\nDecisions:\n- one | why: a\n- two | why: b | scope: project\n')"; dpr_rec; grep -q '^decisions recorded pr=5 n=2 D-002,D-003$' "$T/out" || fail 'hooks: the toy recorded no decisions'; [ "$(git config core.hooksPath)" = checks/hooks ] || fail 'hooks: the toy has none'
H0=$(git rev-parse HEAD); CK=checks; ar d add own:7 --replaces D-002,D-099 'what the document says' 'no'; [ "$RC" = 1 ] || fail 'hooks: an unknown decision was replaced'; has D-099
ar d add own:7 --replaces D-002,D-003 'what the document says' 'no'; [ "$RC" = 0 ] || fail 'hooks: the commit was refused'; has 'decision D-004'
git show HEAD:DECISIONS.md > "$T/out"; grep -q '^- \*\*D-004\*\* what the document says | why: no | enforced: own:7 | applies-to: ' "$T/out" && [ "$(grep -c ' | replaced-by: D-004 | why: ' "$T/out")" = 2 ] && [ "$(git rev-list --count "$H0..HEAD")" = 1 ] || fail 'hooks: the line and its two marks are not one commit'
ar d add own:7 --replaces D-002,D-003 'again' 'no'; [ "$RC" = 0 ] && [ "$(git rev-list --count "$H0..HEAD")" = 1 ] || fail 'hooks: run again it wrote'
exit 0
