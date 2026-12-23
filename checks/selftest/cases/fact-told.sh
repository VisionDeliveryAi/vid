#!/bin/sh
# Purpose: selftest case — a fact the dev side found is recorded once and told (the testing strategy, part O), on the ticket writer's toy
# (fixtures/tw-toy.sh), in GitHub auto and GitHub manual, two tickets out. A comment's first line `fact: <what> | touches: <rows or modules>`
# on one of them becomes one line of DECISIONS.md, by `decisions.sh record`: labelled fact, where it applies, its ticket, no decision of the
# architecture's; read again, and said again on another ticket, it is not recorded twice. Each open ticket it touches is told, by the rows it
# names or by a module of its step, and no other: in GitHub auto by the note the writer owes, in GitHub manual by one comment; a comment that
# fails is tried again at the next call, once. The next ticket it touches holds it under Facts. One that touches nothing the spec names is
# said, once, and recorded nowhere. `decisions.sh add <ticket> --label fact` is the same by hand. A draft waiting holds it back. A project
# with no such line reads and writes nothing more. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
W=$CHECKS/writer.sh; GS=$CHECKS/github.sh; DS=$CHECKS/decisions.sh; M=auto; S=$(printf '\001')
fail() { echo "fact-told: $M: $*" >&2; cat "$T/out" "$T/due" "$T/werr" "$T/post" 2> /dev/null | tail -n 12 >&2; exit 1; }
ap() { [ "$M" = auto ] || git rev-parse HEAD > .vid/tw/applied; }
due() { { sh "$GS" spec-export && sh "$GS" tw-sync; } > /dev/null 2>&1 || fail 'no export'; sh "$W" due > "$T/due" 2>&1 || fail 'due failed'; }
rec() { sh "$DS" record > "$T/out" 2>&1 || fail 'record failed'; }
ncom() { ls "$T/gh/issues/$1/comments" 2>/dev/null | grep -c . || true; }
last() { cat "$T/gh/issues/$1/comments/$(ls "$T/gh/issues/$1/comments" | sort -n | tail -n 1)"; }
nfact() { grep -c '| label: fact |' DECISIONS.md || true; }
# rd <n> <first line>…: the round's read, ticket n's comments' first lines
rd() { _n=$1; shift; _c="vid: claimed"; for _l; do _c="$_c$S$_l"; done; { printf 'issue\t%s\t-\t%s\t2026-12-01T00:00:00Z\n' "$_n" "$_c"; printf 'issue\t%s\t-\tvid: claimed\t2026-12-01T00:00:00Z\n' 99; } > .vid/round/read; }
for M in auto manual; do T=$T0/$M; mkdir "$T"; tw_toy "$T/toy" > "$T/out" 2>&1 || fail 'no toy'
  [ "$M" = auto ] || { TW_WORDS='Yes, send it'; printf 'setup-answered key=github-mode value="manual" words="by hand" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup; ap; tw_ratify 'Yes, publish it' || fail 'no ratification'; }
  GH=$(command -v gh); mv "$GH" "$GH-fake"; printf '#!/bin/sh\nif [ "$1 $2" = "issue comment" ] && [ -f "%s" ]; then echo "HTTP 502: Bad Gateway" >&2; exit 1; fi\nexec "%s-fake" "$@"\n' "$T/no-comment" "$GH" > "$GH"; chmod +x "$GH"
  sed 's/^open-tickets:.*/open-tickets: 3/' .vid/tw/settings > "$T/st"; cat "$T/st" > .vid/tw/settings; mkdir -p .vid/round .vid/decide
  tw_skel || fail 'the skeleton round failed'; tw_start S02 && tw_post step S02 || fail "S02's ticket failed"; A=$TW_N
  tw_start S03 && tw_post step S03 || fail "S03's ticket failed"; B=$TW_N
  # a project of today: no such line, nothing read into the record, nothing written
  rd "$A" 'DM: taken'; h0=$(git rev-parse HEAD); rec; [ "$(git rev-parse HEAD)" = "$h0" ] && [ ! -s "$T/out" ] && [ ! -e .vid/decide/facts ] || fail 'a read with no fact wrote something'
  F1='fact: the feed answers at most 60 times a minute | touches: ROW-001'
  # a draft of the door waits: nothing yet
  mkdir -p .vid/decide/drafts/1; echo x > .vid/decide/drafts/1/base; rd "$A" "$F1"; rec; [ "$(nfact)" = 0 ] || fail 'recorded while a draft waits'; echo x > .vid/decide/drafts/1/landed
  a0=$(ncom "$A"); b0=$(ncom "$B"); [ "$M" = auto ] || : > "$T/no-comment"
  rec; [ "$(nfact)" = 1 ] || fail 'the fact is not one line of DECISIONS.md'
  L=$(grep '| label: fact |' DECISIONS.md); D=$(printf '%s\n' "$L" | sed 's/^- \*\*\(D-[0-9]*\)\*\*.*/\1/')
  [ "$L" = "- **$D** the feed answers at most 60 times a minute (ROW-001) | why: found while building | enforced: ticket $A | applies-to: ROW-001 | label: fact | origin: dev-side" ] || fail "the line: $L"
  grep -qx "fact recorded #$A $D" "$T/out" && ! grep -q "architecture-due.*$D" .vid/metrics-events || fail 'it is not said, or a reading of the architecture is owed for it'
  git diff --quiet HEAD -- DECISIONS.md || fail 'it is not committed'
  if [ "$M" = manual ]; then [ "$(ncom "$A")" = "$a0" ] && grep -q "^fact unsaid #$A $D" "$T/out" || fail 'the toy: the comment was posted, or its failure not said'; rm "$T/no-comment"; fi
  # read again, and said again elsewhere: one line
  rd "$B" "$F1"; rec; rd "$A" "$F1"; rec; [ "$(nfact)" = 1 ] || fail 'recorded twice'
  # told
  if [ "$M" = auto ]; then due; grep -qx "note $A" "$T/due" && ! grep -q " $B\$" "$T/due" || fail 'the touched ticket alone is not owed a note'
    sh "$GS" tw-act note "$A" > "$T/out" 2>&1 || fail 'no note'; last "$A" | grep -qF 'the feed answers at most 60 times a minute' || fail 'the note does not tell it'; due; ! grep -q " $A\$" "$T/due" || fail 'told twice'
  else [ "$(ncom "$A")" = $((a0 + 1)) ] && [ "$(ncom "$B")" = "$b0" ] || fail "not told once, or another ticket told: $(ncom "$A") of $a0, $(ncom "$B") of $b0"
    [ "$(last "$A" | head -n 1)" = "vid: fact $D — the feed answers at most 60 times a minute (ROW-001)" ] || fail "the comment: $(last "$A")"; fi
  # by a module of its step: S03's, not S02's. Two facts of one read, each its own line
  a0=$(ncom "$A"); b0=$(ncom "$B"); MB=$(sh "$CHECKS/plan.sh" parse 2>/dev/null | awk -F'\t' '$1 == "step" && ($2 == "S02" || $2 == "S03") { m[$2] = $4 } END { n = split(m["S03"], x, /[ ,]+/); for (i = 1; i <= n; i++) if (x[i] != "" && index(" " m["S02"] " ", x[i]) == 0) { print x[i]; exit } }'); [ -n "$MB" ] || fail 'the toy: S03 has no module of its own'
  rd "$A" "$F1" "fact: a page over 2 MB is cut | touches: \`$MB\`" 'fact: the old list has no day | touches: ROW-011, ROW-001-T2'; rec; [ "$(nfact)" = 3 ] || fail 'not a line each'
  grep -q "^- \*\*D-[0-9]*\*\* a page over 2 MB is cut ($MB) | why: found while building | enforced: ticket $A | applies-to: $MB | label: fact" DECISIONS.md || fail 'a module is not where it applies'
  if [ "$M" = auto ]; then due; grep -qx "note $A" "$T/due" && grep -qx "note $B" "$T/due" || fail 'a module of its step, or a row beside another, owes no note'
  else [ "$(ncom "$A")" = $((a0 + 1)) ] && [ "$(ncom "$B")" = $((b0 + 1)) ] || fail 'not each told once'; fi
  # nothing the spec names: said once, recorded nowhere
  rd "$A" 'fact: the lights are on | touches: ROW-999, nowhere' 'fact: no word of where'; rec; [ "$(nfact)" = 3 ] && [ "$(grep -c "^fact unplaced #$A — " "$T/out")" = 2 ] || fail 'one that touches nothing is recorded, or not said'
  rec; ! grep -q '^fact' "$T/out" || fail 'said twice'
  # by hand, and refused where it touches nothing
  sh "$DS" add "$A" --label fact 'the test mailbox is emptied at night' ROW-001 > "$T/out" 2>&1 || fail 'add --label fact was refused'; [ "$(nfact)" = 4 ] && grep -q '^decision D-' "$T/out" || fail 'add --label fact wrote no fact'
  RC=0; sh "$DS" add "$A" --label fact 'nowhere at all' ROW-999 > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && [ "$(nfact)" = 4 ] || fail 'a fact that touches nothing was taken'
  # the next ticket it touches
  ap; tw_ratify 'Yes, the facts too' || fail 'not ratified'; due; tw_closed S02; tw_closed S03; tw_close "$A"; tw_close "$B"; sh "$GS" tw-sync > /dev/null 2>&1; tw_start S04 && F=$(sh "$W" write step S04 2> "$T/werr") || { cat "$T/start" >> "$T/out"; fail 'S04 was not written'; }
  awk '/^\*Facts/ { on = 1; next } on && /^(\*[A-Z]|## )/ { exit } on' "$F" | grep -q 'the old list has no day (ROW-011' || fail "the next ticket does not hold it at its top: $(sed -n '/^## Read this first/,/^## The/p' "$F")"
  cd "$T0"; done
echo 'fact-told: ok'
