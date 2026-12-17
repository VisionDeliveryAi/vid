#!/bin/sh
# Purpose: selftest case — the owner's yes lands the words they saw (ADR-1b §2.4). In GitHub auto and GitHub manual, on the toys of fixtures/arch.sh. A yes
# stopped with the tree changed, its answer recorded: decisions.sh record says `yes own:1: land it`, architecture.sh land puts the tree back and
# lands it, one draft, the tree clean; again, nothing. In GitHub auto the next ticket quotes the changed seam row; in GitHub manual the change is
# pending and nothing is written to GitHub. A yes stopped while its draft was made is still to land, the half draft gone and words
# written in DECISIONS.md since kept; stopped after, it lands that same draft. While another draft, a fresh proposal (P9-5: one made
# at an earlier commit too, in GitHub manual, until replan.sh fresh says it is stale), or
# a paused run is there a yes is kept and makes no draft, record offers no landing beside the first two, and it lands after. A yes overtaken
# while it waits (another change to its lines landed) changes nothing: record says to draft it again and why; its second form lands on a yes. The
# same where it would run other tests than those shown. A decision it ends (--ends) is marked replaced in the landing. GitHub auto alone: two
# pairs of steps changed places while a question that renames a step's module waits (--plan): after the yes the plan holds both. Env: CHECKS.
set -eu
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0
fail() { echo "arch-yes: $*" >&2; cat "$T/out" >&2 2> /dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/arch.sh"
P=20; asks() { P=$((P + 1)); ar_merge "$P" "decision $P on who keeps the saved searches | why: it changed"; ar_rec; X=$(sed -n "s/^decisions recorded pr=$P n=1 //p" "$T/out"); [ -n "$X" ] || fail "$MODE: no decision of #$P"; }
askd() { sed -n 's/^asked \(Q[0-9]*\) own.*/\1/p' "$T/out"; }
landed() { ls .vid/decide/drafts/*/landed 2> /dev/null | grep -c . || true; }
for M in auto manual; do ar_toy "$M"; A0=$(cat .vid/tw/applied 2> /dev/null || :)
  # 1. stopped with the tree changed
  asks; ar_move digest mail; ar_seam; ar_ask "$X" --ends D-001; Q=$(askd); [ -n "$Q" ] || fail "$M: no question"; gh_wclear
  ar_copy inventory.sh; printf '#!/bin/sh\n[ "$1" != impact ] || { kill -9 $PPID; exit 0; }\nexec sh "%s/inventory.sh.real" "$@"\n' "$CK" > "$CK/inventory.sh"
  ar q answer "$Q" yes 'fine, the mail has them'; CK=$CHECKS; ! git diff --quiet -- ARCHITECTURE.md || fail "$M: the toy's stopped yes changed no tree"; [ "$(ar_drafts)" = 0 ] || fail "$M: the toy's stop came too late"
  ar_rec; [ "$(tail -n 1 "$T/out")" = 'decisions architecture yes own:1: land it' ] || fail "$M: the line of a yes not landed"
  ar a land own:1; [ "$RC" = 0 ] || fail "$M: the yes did not go on"; has 'landed 1 at '; [ "$(ar_drafts)" = 1 ] && [ "$(landed)" = 1 ] || fail "$M: not one draft, landed"; ar_clean 'the landing'; [ "$(ar_doc)" = mail ] || fail "$M: the document says $(ar_doc)"
  git show HEAD:DECISIONS.md | grep -q "^- \*\*D-001\*\* .* | replaced-by: $X | why: " || fail "$M: the decision it ends is not marked replaced by $X"
  grep -qF "the team's decision $X" .vid/decide/drafts/1/why 2> /dev/null || git log -3 --format=%B | grep -qF "the team's decision $X" || fail "$M: the landing does not say whose decision it is"
  H=$(git rev-parse HEAD); ar a land own:1; [ "$RC" = 0 ] && [ "$(git rev-parse HEAD)" = "$H" ] && [ "$(ar_drafts)" = 1 ] || fail "$M: a second landing did something"; has 'is in the architecture already'; ar_rec; [ ! -s "$T/out" ] || fail "$M: a landed yes left a line"
  if [ "$M" = auto ]; then sh "$CK/github.sh" spec-export > "$T/out" 2>&1 || fail 'auto: the export failed'; tw_start S03 || { cp "$T/start" "$T/out"; fail 'auto: S03 was not admitted'; }; tw_post step S03 || { cat "$T/werr" "$T/post" > "$T/out" 2>&1; fail 'auto: S03 was not posted'; }; grep -q '^> .*through the mail module' "$TW_F" || { grep SEAM-001 "$TW_F" > "$T/out"; fail 'auto: the next ticket does not quote the new row'; }
  else [ "$(cat .vid/tw/applied)" = "$A0" ] || fail 'manual: the yes moved what the team was given'; sh "$CK/next.sh" pending > "$T/out" 2>&1 || :; has SEAM-001 'the change is not pending'; [ ! -s "$FAKEGH/writes" ] || { cp "$FAKEGH/writes" "$T/out"; fail 'manual: the yes wrote to GitHub'; }; fi
  # 2. stopped after its draft was made
  asks; ar_move mail web; ar_ask "$X"; Q=$(askd); ar_copy land.sh; printf '#!/bin/sh\nmkdir -p .vid/decide/drafts/2/files; git rev-parse HEAD > .vid/decide/drafts/2/base; kill -9 $PPID\n' > "$CK/land.sh"
  ar q answer "$Q" yes 'go'; [ "$(ar_drafts)" = 2 ] || fail "$M: the toy's half draft"; printf '\nThe session wrote this since.\n' >> DECISIONS.md; ar_rec; has 'decisions architecture yes own:2: land it' 'a half draft holds its own yes'; [ "$(ar_drafts)" = 1 ] || fail "$M: the half draft is still there"
  grep -q '^The session wrote this since' DECISIONS.md || fail "$M: the session's words were taken from DECISIONS.md"; git checkout -q -- DECISIONS.md; ar_clean 'a half draft put right'
  printf '#!/bin/sh\nsh "%s/land.sh.real" "$@"; _r=$?\n[ "$1" != draft ] || kill -9 $PPID\nexit $_r\n' "$CK" > "$CK/land.sh"
  ar a land own:2; CK=$CHECKS; [ "$(ar_drafts)" = 2 ] && [ "$(landed)" = 1 ] || fail "$M: the toy's stopped yes"; ar_rec; has 'decisions architecture yes own:2: land it' 'its own draft hides its line'
  ar a land own:2; [ "$RC" = 0 ] && [ "$(ar_drafts)" = 2 ] && [ "$(landed)" = 2 ] && [ "$(ar_doc)" = web ] || fail "$M: the draft there was not the one landed"
  # 3. what a yes waits for
  asks; ar_move web search; ar_ask "$X"; Q=$(askd); mkdir -p .vid/decide/drafts/90; git rev-parse HEAD > .vid/decide/drafts/90/base
  ar q answer "$Q" yes 'go'; [ "$RC" = 0 ] || fail "$M: a yes was refused beside another draft"; has 'it waits for draft 90'; ar_rec; has 'decisions wait draft=90'; hasno 'own:3: land it'; rm -rf .vid/decide/drafts/90
  mkdir -p .vid/next/proposal; git rev-parse HEAD > .vid/next/proposal/target; ar a land own:3; [ "$RC" = 3 ] || fail "$M: a fresh proposal did not hold it"; has 'the re-plan proposal'; ar_rec; hasno 'own:3: land it'
  # made at another commit: in GitHub manual replan.sh fresh says it, and no answer waits; in GitHub auto it holds nothing
  git rev-parse HEAD~1 > .vid/next/proposal/target; ar_copy replan.sh
  for w in fresh '' stale; do printf '#!/bin/sh\n[ "$1" = fresh ] || exit 2\necho "%s"\nexit 1\n' "$w" > "$CK/replan.sh"; ar_rec
    if [ "$M" = manual ] && [ "$w" != stale ]; then hasno 'own:3: land it' "a proposal whose freshness reads \"$w\" does not hold the yes"; ar a land own:3; [ "$RC" = 3 ] || fail "$M: a proposal whose freshness reads \"$w\" did not hold it"
    else has 'own:3: land it' "a proposal of another commit that reads \"$w\" holds the yes"; fi; done
  CK=$CHECKS; rm -rf .vid/next/proposal
  cp .vid/RUN-STATE.md "$T/rs"; sed 's/^run: .*/run: stopped owner asked to pause/' "$T/rs" > .vid/RUN-STATE.md; ar a land own:3; [ "$RC" = 3 ] || fail "$M: a paused run did not hold it"; cat "$T/rs" > .vid/RUN-STATE.md
  [ "$(ar_drafts)" = 2 ] && [ "$(ar_doc)" = web ] || fail "$M: a yes that waits made a draft"; ar_clean 'a yes that waits'
  ar_rec; has 'decisions architecture yes own:3: land it'; ar a land own:3; [ "$RC" = 0 ] && [ "$(ar_doc)" = search ] || fail "$M: it did not land after"
  # 4. overtaken while it waits: the draft it waited for changes its lines
  asks; ar_move search digest; ar_ask "$X"; Q=$(askd); ar_move search mail; sh "$CK/land.sh" draft --review "$T/rv" --why 'another change' > "$T/out" 2>&1 || fail "$M: the other draft was refused"; N=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out")
  ar q answer "$Q" yes 'go'; has "it waits for draft $N"; sh "$CK/land.sh" "$N" --words 'yes' > "$T/out" 2>&1 || fail "$M: the other draft did not land"; [ "$(ar_doc)" = mail ] || fail "$M: the toy's other change"
  ar a land own:4; [ "$RC" = 1 ] || fail "$M: words that no longer fit landed (exit $RC)"; has 'yes own:4: draft it again, the lines it changes'; [ "$(ar_doc)" = mail ] && [ "$(ar_drafts)" = "$N" ] || fail "$M: an overtaken yes changed something"; ar_clean 'an overtaken yes'
  ar_rec; has 'decisions architecture yes own:4: draft it again, the lines it changes'
  ar_move mail digest; ar_ask "$X" --at own:4; has "asked $Q own 4 form 2"; ar_rec; hasno 'yes own:4'; ar q answer "$Q" --form 2 yes 'go on'; [ "$RC" = 0 ] && [ "$(ar_doc)" = digest ] || fail "$M: its second form did not land"
  # 5. other tests than those shown
  asks; ar_move digest web; ar_ask "$X"; Q=$(askd); grep -q 'no test runs again' .vid/decide/queue/own || fail "$M: a change of the table alone resets a test"
  ar_copy inventory.sh; printf '#!/bin/sh\nsh "%s/inventory.sh.real" "$@" || exit $?\n[ "$1" != impact ] || printf "reset\\tROW-007\\n"\n' "$CK" > "$CK/inventory.sh"
  ar q answer "$Q" yes 'go'; CK=$CHECKS; has 'draft it again, it would run other tests than the ones shown: ROW-007'; [ "$(ar_doc)" = digest ] || fail "$M: it landed with other tests"; ar_clean 'other tests'
  ar_move digest web; ar_ask "$X" --at own:5; ar q answer "$Q" --form 2 yes 'go'; [ "$RC" = 0 ] && [ "$(ar_doc)" = web ] || fail "$M: the form after it did not land"
  # 6. GitHub auto: the plan moved while a rename waits
  [ "$M" = auto ] || continue
  blk() { awk '/^```vid-plan/ { b = 1; next } b && /^```/ { exit } b' .vid/RUN-STATE.md; }
  asks; sed 's/^| *`*mail`* *|/| post |/' ARCHITECTURE.md > "$T/a"; ! cmp -s "$T/a" ARCHITECTURE.md || fail 'auto: no module renamed'; cat "$T/a" > ARCHITECTURE.md; { echo '```vid-plan'; blk | sed '/^step S03 /s/modules: web mail/modules: web post/'; echo '```'; } > "$T/blk"; grep -q 'modules: web post' "$T/blk" || fail 'auto: the toy plan'
  ar_ask "$X" --plan "$T/blk"; [ "$RC" = 0 ] || fail 'auto: the question with a plan was refused'; Q=$(askd); [ -s .vid/decide/queue/own-6/1/plan ] || fail "auto: the plan's difference is not kept"
  blk > "$T/b0"; awk '/^step S02 /{ a = $0; next } /^step S04 /{ c = $0; next } { print } /^step S03 /{ print a } /^step S05 /{ print c }' "$T/b0" > "$T/b1"; ! cmp -s "$T/b0" "$T/b1" || fail 'auto: the toy plan did not move'
  awk -v B="$T/b1" '/^```vid-plan/ { print; while ((getline l < B) > 0) print l; s = 1; next } s && /^```/ { s = 0 } !s' .vid/RUN-STATE.md > "$T/rs"; cat "$T/rs" > .vid/RUN-STATE.md; sh "$CK/plan.sh" change other 'the order of the steps' --trigger scope-change --evidence step:S02 --expect 'S03 first' > "$T/out" 2>&1 || fail 'auto: the plan change was refused'
  ar q answer "$Q" yes 'a better name'; [ "$RC" = 0 ] || fail 'auto: the yes was refused'; git show HEAD:ARCHITECTURE.md | grep -q '^| post |' || fail 'auto: the rename did not land'
  blk > "$T/out"; sed '/^step S03 /s/modules: web mail/modules: web post/' "$T/b1" | cmp -s - "$T/out" || fail 'auto: the plan does not hold both changes'
done
exit 0
