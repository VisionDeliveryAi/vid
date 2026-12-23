#!/bin/sh
# Purpose: selftest case — the ticket half of what cannot be shown in its own step (`.vid/plan/later`), on the ticket writer's toy
# (fixtures/tw-toy.sh), in GitHub auto and GitHub manual. The ticket of the row's own step lists each item under *Not shown here*, the
# case or the failure in words, why, and the step or the row that shows it, in the form the dev side's check of the cases reads; the
# ticket of the step named lists it under *Also shown here*, the row's line whole, the name its test must carry, and the row among its
# regression rows. An item added to a ticket already out with no such section owes one note in GitHub auto, which quotes it with that
# name, and no amendment; in GitHub manual nothing until the next amendment, which holds it. An item given up leaves the named step's
# ticket and is said so on the row's own. A retired row takes its items with it, and one marked shown owes nothing. A fix ticket for a
# request no test met lists its item as also shown here, and an item of another step as not shown. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
W=$CHECKS/writer.sh; GS=$CHECKS/github.sh; M=auto; H='## Read this first'
fail() { echo "later-ticket: $M: $*" >&2; cat "$T/out" "$T/due" "$T/werr" "$T/post" 2> /dev/null | tail -n 12 >&2; exit 1; }
ap() { [ "$M" = auto ] || git rev-parse HEAD > .vid/tw/applied; }   # in GitHub manual, the commit the team has
due() { { sh "$GS" spec-export && sh "$GS" tw-sync; } > /dev/null 2>&1 || fail 'no export'; sh "$W" due > "$T/due" 2>&1 || fail 'due failed'; }
part() { awk -v h="$H" '$0 == h { on = 1; next } on && /^## / { exit } on' "$1" | awk -v p="*$2*" '$0 == p { on = 1; next } on && /^\*[A-Z]/ { exit } on && NF'; }
holds() { part "$TW_F" "$1" | grep -qxF -- "$2" || fail "the part '$1' does not hold: $2 — it is: $(part "$TW_F" "$1")"; }
item() { printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$@" >> .vid/plan/later; }
reg() { awk '/^## / { on = ($0 == "## Regression rows"); next } on' "$TW_F" | grep -qx -- "- $1"; }
for M in auto manual; do T=$T0/$M; mkdir "$T"; tw_toy "$T/toy" > "$T/out" 2>&1 || fail 'no toy'
  [ "$M" = auto ] || { TW_WORDS='Yes, send it'; printf 'setup-answered key=github-mode value="manual" words="by hand" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup; }
  pt_set ROW-012 'ROW-012 | behavior | listings | anonymous | n/a | The listings show the newest first on every page. Fails if (1) a page misses a job; (2) a page is out of order | REQ-001 | owed: spec-only — first stage | origin: domain volume | cases: [1] no job; [2] one job; [3] ten thousand jobs saved'
  pt_set ROW-013 "$(grep '^ROW-013 |' INVENTORY.md) | cases: [1] the same feed read twice"; g commit -qam 'cases'; ap; tw_ratify 'Yes, publish it' || fail 'no ratification'
  tw_skel || fail 'the skeleton round failed'
  item ROW-012 '[3]' S05 open 'the search of `src/x.ts` is built there' 'the plan'; item ROW-012 '(2) [2]' ROW-010 carried 'only the test site holds that many' -; item ROW-013 '[1]' S05 open 'the second feed comes with it' -
  tw_start S02 || fail 'S02 was not admitted'
  # with no earlier writing of the ticket it reads none, its caller's input least of all: that input held open, nothing of it taken
  # (a file, not a pipe: a writer that reads it takes the rest, and nothing waits)
  printf 'S09\n' > "$T/in"; RC=0; x=''; { sh "$W" write step S02 > /dev/null 2> "$T/werr" || RC=$?; read -r x || :; } < "$T/in"
  [ "$RC" = 0 ] || fail "the writer failed (exit $RC)"; [ "$x" = S09 ] || fail "the writer took of its caller's input (left: $x)"
  tw_post step S02 || fail "S02's ticket failed"; N2=$TW_N
  holds 'Not shown here' '- ROW-012 [3], ten thousand jobs saved: the search of (left out) is built there. Shown at step S05.'
  holds 'Not shown here' '- ROW-012 (2), a page is out of order: only the test site holds that many. Shown by ROW-010.'
  holds 'Not shown here' '- ROW-012 [2], one job: only the test site holds that many. Shown by ROW-010.'
  [ -z "$(part "$TW_F" 'Also shown here')" ] || fail 'the own step lists an item as also shown there'
  # the dev side's check of the cases takes each later: end
  grep -v '^> ' "$TW_F" > "$T/tk"; { echo; echo '## Rows'; echo; grep '^> ROW-01[23] ' "$TW_F"; } >> "$T/tk"
  printf 'ROW-012 (1) | fails: t/a\nROW-012 (2) | later: ROW-010\nROW-012 [1] | tried: t/a\nROW-012 [2] | later: ROW-010\nROW-012 [3] | later: S05\nROW-013 [1] | later: S05\n' > "$T/cases.txt"
  sh "$CHECKS/../devagent/test-manager/cases.sh" "$T/tk" "$T/cases.txt" > "$T/out" 2>&1 || [ ! -d "$CHECKS/../devagent" ] || fail 'the check of the cases refuses the form'
  due; [ ! -s "$T/due" ] || fail 'S02 owes something once posted'
  # the step named: its ticket, the row's line whole, the name, the regression row
  mv .vid/plan/later "$T/later"; tw_closed S02; tw_hand 'candidate 1'; tw_close "$N2"
  F5=$(sh "$W" write step S05 2> "$T/werr") && fail 'S05 was written before its admission' || :
  printf 'step-start step=S05 at=2026-12-02T00:00:00Z\n' >> .vid/metrics-events; sh "$GS" tw-sync > /dev/null 2>&1
  tw_post step S05 || fail "S05's ticket failed"; N5=$TW_N; ! grep -qF "$H" "$TW_F" || fail 'S05 has the section with no item'; ! reg ROW-012 || fail 'the toy holds ROW-012 among the regression rows already'
  due; ! grep -q " $N5\$" "$T/due" || fail 'S05 owes something once posted'
  grep -v '^ROW-013' "$T/later" > .vid/plan/later; due
  I='ROW-012 [3], ten thousand jobs saved: the search of (left out) is built there. The name of its test holds ROW-012 and case 3; ROW-012 is one of this ticket'"'"'s regression rows.'
  if [ "$M" = auto ]; then grep -qx "note $N5" "$T/due" || fail 'an item added owes no note'; ! grep -q "^amend $N5" "$T/due" || fail 'an item added owes an amendment'
    sh "$GS" tw-act note "$N5" > "$T/out" 2>&1 || fail 'the note could not be posted'; C=$T/gh/issues/$N5/comments; C=$C/$(ls "$C" | sort -n | tail -n 1)
    grep -qxF -- "- Also shown here, added: $I" "$C" || fail "the note does not quote the item: $(cat "$C")"; grep -q '^> ROW-012 | behavior' "$C" || fail 'the note does not quote the row'
    due; ! grep -q " $N5\$" "$T/due" || fail 'the note is owed again'
  else ! grep -q " $N5\$" "$T/due" || fail 'GitHub manual owes something for an item'; fi
  TW_F=$(sh "$W" write amend "$N5" 2> "$T/werr") || fail 'the amendment was not written'
  holds 'Also shown here' "- $I"; part "$TW_F" 'Also shown here' | grep -q '^> ROW-012 | behavior | listings .*\[3\] ten thousand jobs saved$' || fail "the row's line is not whole: $(part "$TW_F" 'Also shown here')"
  [ -z "$(part "$TW_F" 'Not shown here')" ] || fail 'the named step lists the item as not shown there'; reg ROW-012 || fail 'ROW-012 is no regression row of S05'; [ "$(grep -c '^- ROW-012$' "$TW_F")" = 1 ] || fail 'ROW-012 is listed twice'
  # shown at its head: nothing more owed; given up: gone from the step named
  sed 's/	S05	open	/	S05	shown	/' .vid/plan/later > "$T/l2"; cp .vid/plan/later "$T/l1"; cp "$T/l2" .vid/plan/later; due; ! grep -q " $N5\$" "$T/due" || fail 'an item shown owes something'
  sed 's/	S05	open	/	S05	ruled	/' "$T/l1" > .vid/plan/later; due
  if [ "$M" = auto ]; then grep -qx "note $N5" "$T/due" || fail 'an item given up owes no note'; sh "$GS" tw-act note "$N5" > "$T/out" 2>&1 || fail 'the second note failed'; C=${C%/*}; C=$C/$(ls "$C" | sort -n | tail -n 1)
    grep -qF -- '- Also shown here, no longer there: ROW-012 [3], ten thousand jobs saved:' "$C" || fail "the note does not say the item is gone: $(cat "$C")"; due; ! grep -q " $N5\$" "$T/due" || fail 'the second note is owed again'; fi
  TW_F=$(sh "$W" write amend "$N5" 2> "$T/werr") || fail 'the second amendment was not written'; ! grep -v '^> step ' "$TW_F" | grep -q 'ROW-012' || fail 'an item given up is still asked of S05'
  # a request no test met: the fix ticket asks it
  cp "$T/l1" .vid/plan/later; item ROW-012 '[1]' S04 open 'an empty list is drawn there' -; tw_hand "fix ROW-012 | no test shows case 3 of ROW-012 | unmet #$N5 of S05"
  TW_F=$(sh "$W" write fix ROW-012 2> "$T/werr") || fail 'the fix ticket was not written'
  holds 'Also shown here' '- ROW-012 [3], ten thousand jobs saved: the search of (left out) is built there. The name of its test holds ROW-012 and case 3.'
  holds 'Not shown here' '- ROW-012 [1], no job: an empty list is drawn there. Shown at step S04.'; [ "$(part "$TW_F" 'Also shown here' | grep -c '^- ')" = 1 ] || fail 'the fix ticket asks for an item of another step'
  holds 'Not shown here' '- ROW-012 (2), a page is out of order: only the test site holds that many. Shown by ROW-010.'; ! part "$TW_F" 'Not shown here' | grep -q '\[3\]' || fail 'the fix ticket lists the item twice'
  # a retired row takes its items with it
  pt_del ROW-012; pt_rs 's/ ROW-012 / /'; g commit -qam 'ROW-012 retired'; ap; sh "$CHECKS/plan.sh" change other "ROW-012 retired" --trigger scope-change --evidence step:S02 --expect 'nothing' > "$T/out" 2>&1 || fail 'no plan change'
  tw_ratify 'Yes, it is retired' || fail 'the retirement was not ratified';  due
  TW_F=$(sh "$W" write amend "$N5" 2> "$T/werr") || fail 'the third amendment was not written'; ! grep -v '^> step ' "$TW_F" | grep -q 'ROW-012' || fail 'a retired row left its item'
  cd "$T0"; done
echo 'later-ticket: ok'
