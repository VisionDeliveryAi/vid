#!/bin/sh
# Purpose: selftest case — a design whose question the owner answered lands on that one yes (TECH-DESIGN sections 2 and 6), in GitHub auto, on
# the writer's toy. The proposal is committed alone and cited; ViD's question waits, the mark settled on it; the owner's yes; the
# incorporation is drafted `--for own:<id>` and never asked: no line of the queue is the draft's. Its mark stays unsettled by it
# until the landing: a first draft gone stale lands nothing, and the one drafted in its place (`--replaces`) lands on the
# same words with no second question; the landed row and decision are the proposal's, word for word but their numbers, the cite and the origin; then the mark is settled by the draft, `shown by` its
# row. The skill texts, where they are beside checks/: no question of append mode's, no draft where a review changes a test, and one new
# question about that change, which settles the mark again (run where plan.sh takes it). Env: CHECKS.
# selftest-reads: the files skills/vid-incorporate/SKILL.md, skills/vid-tech-design/SKILL.md — the skill texts it reads by name
set -eu
HOME=$(mktemp -d); export HOME; unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T" "$HOME"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "design-lands: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
I=$CHECKS/../skills/vid-incorporate/SKILL.md; K=$CHECKS/../skills/vid-tech-design/SKILL.md
if [ -d "$CHECKS/../skills/vid-plan" ]; then
  has() { f=$1; shift; [ -f "$f" ] || fail "there is no $f"; J=$(tr '\n' ' ' < "$f" | tr -s ' '); for w; do printf '%s' "$J" | grep -qF -- "$w" || fail "${f#"$CHECKS/../"} lacks: $w"; done; }
  has "$I" 'word for word from its part "Tests and decisions"' 'The owner'"'"'s yes stands for their ratification: append mode asks nothing again' '`--for own:<id>` added' 'It is never asked' \
    'They do: no draft is made and the spec files are put back as HEAD holds them' 'the owner is asked about that change alone, by a new `ask own` that settles the mark again'
  has "$K" 'the landing on that same yes' 'landed on the same yes, its tests and decisions unchanged'; fi
tw_toy "$T/toy"; git config user.email vid@selftest; git config user.name vid; PS=$CHECKS/plan.sh; QS=$CHECKS/queue.sh; LS=$CHECKS/land.sh; RF=.vid/plan/ready
r() { RC=0; sh "$@" > "$T/out" 2>&1 || RC=$?; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }
printf 'finding S05 1 design ROW-017 | size | "a synonym search answers within a second" (REQ-003) | none | S05 | how the search stays fast\n' >> "$RF"
# the proposal, committed alone
RW='A search for a word finds the listings of its synonyms. Fails if a synonym'"'"'s listing is missing.'; DC='the synonyms of a word are looked up in a table before the search'
mkdir -p proposals; printf '# Search: how the time is kept\n\n## What still stands against it\n\nnothing\n\n## Tests and decisions\n\n- S05: %s\n- decision: %s\n' "$RW" "$DC" > proposals/S05-1.md
g add proposals; g commit -qm 'a proposal'; r "$CHECKS/incorporate.sh" cite proposals/S05-1.md; [ "$RC" = 0 ] || fail 'the proposal has no cite'; C=$(cat "$T/out")
# asked once, the mark settled on the question; the yes
r "$QS" ask own 'How should we do this: synonym-aware search? A table. Yes takes it into the spec.' --gates ROW-017; O=$(sed -n 's/^asked Q[0-9]* own \(.*\)$/\1/p' "$T/out"); [ -n "$O" ] || fail 'the question was not asked'
r "$PS" ready S05 settle 1 question "own:$O" 'asked of the owner'; [ "$RC" = 0 ] || fail "the mark was not settled on the question ($RC)"
r "$PS" ready S05 settle 1 door 1 'before the answer'; [ "$RC" != 0 ] || fail 'a mark was settled by a draft before the owner answered'
r "$QS" answer "own:$O" 'Yes, do it so'; [ "$RC" = 0 ] || fail "the yes was refused ($RC)"
n0=$(sh "$QS" list 2>/dev/null | grep -c . || true)
# the incorporation, in the tree
change() { printf -- '- **D-005** %s | why: %s | enforced: convention | applies-to: search\n' "$DC" "$C" >> DECISIONS.md
  awk -v w="$RW" '{ print } /^ROW-017 \|/ { print "ROW-021 | behavior | REQ-003 | (process) | n/a | " w " | REQ-003 | owed: spec-only — ticket | origin: incorporation 2026-12-01 D-005" }' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md; }
sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed '1d;$d' | sed 's/^\(step S05 .*rows: ROW-017\)/\1 ROW-021/' > "$T/plan"; ! grep -q '^needs ' "$T/plan" || printf 'needs ROW-021 | -\n' > "$T/nd"
[ ! -f "$T/nd" ] || awk -v F="$T/nd" '{ print } /^needs ROW-017 / { while ((getline l < F) > 0) print l }' "$T/plan" > "$T/pl2"; [ ! -f "$T/pl2" ] || cat "$T/pl2" > "$T/plan"
printf 'DECISIONS.md | D-005 | today: none | change: the table | record: the table\nINVENTORY.md | ROW-021 | today: none | change: a row | record: its test\n' > "$T/map"; printf 'none\n' > "$T/rv"; W='/vid incorporate: Yes, do it so'
dr() { change; r "$CHECKS/incorporate.sh" check "$T/map" --record "$C"; [ "$RC" = 0 ] || fail "the amendment and its map differ ($RC)"; r "$LS" draft --review "$T/rv" --why "$W" --plan "$T/plan" --map "$T/map" --for "own:$O" "$@"; [ "$RC" = 0 ] || fail "the design was not drafted ($RC)"; }
notasked() { sh "$QS" sync > /dev/null 2>&1; sh "$QS" list > "$T/out" 2>/dev/null; ! grep -q 'draft' "$T/out" && [ "$(grep -c . "$T/out" || true)" = "$n0" ] || fail "the draft is asked of the owner: $1"; }
dr; ok '^draft 1$'; grep -qx "own:$O" .vid/decide/drafts/1/for || fail 'the draft does not say what it answers'; notasked 'made'
# stale: another change lands first; nothing lands, and the draft in its place lands on the same yes
printf '\nA word on the listings.\n' >> ARCHITECTURE.md; g add -A; g commit -qm 'another change'; sh "$CHECKS/planner.sh" page > /dev/null 2>&1 || :
H=$(git rev-parse HEAD); r "$QS" answer draft:1 yes 'Yes, do it so'; [ "$RC" = 4 ] && [ "$(git rev-parse HEAD)" = "$H" ] || fail "a stale design landed, or was not said stale ($RC)"
notasked 'stale'; tw_ratify 'Yes' > "$T/out" 2>&1 || fail 'the toy was not ratified again'
dr --replaces 1; ok '^draft 2$'; notasked 'drafted again'; H=$(git rev-parse HEAD)
r "$QS" answer draft:2 yes 'Yes, do it so'; [ "$RC" = 0 ] || fail "the one yes did not land it ($RC)"; ok '^landed '
git log --format=%B "$H..HEAD" | grep -qF "$W" || fail 'the commits do not carry the owner'"'"'s words'
grep -qF "| $RW | REQ-003 |" INVENTORY.md && grep -qF -- "- **D-005** $DC | why: $C |" DECISIONS.md || fail 'the landed words are not the proposal'"'"'s'
notasked 'landed'
# the mark, settled by the landed draft, and not twice
r "$PS" ready S05 settle 1 door 2 'shown by ROW-021 — Yes, do it so'; [ "$RC" = 0 ] || fail "the mark was not settled by the landed draft ($RC)"
grep -q '^settled S05 1 door 2 at=[^ ]* | shown by ROW-021 — Yes, do it so$' "$RF" || fail 'the settlement is not on record'
r "$PS" ready S05 settle 1 none 'again'; [ "$RC" != 0 ] || fail 'a landed design was settled again'
# a review that changes a test: a new question settles the mark again, where plan.sh knows a design (its part of this release)
if grep -q '^rd_dsn()' "$PS"; then printf 'finding S05 2 design ROW-017 | once | "nothing is lost" (REQ-001) | none | S05 | how\n' >> "$RF"
  for q in 'How should we do the second?' 'One test changed: is that right?'; do r "$QS" ask own "$q" --gates ROW-017; O=$(sed -n 's/^asked Q[0-9]* own \(.*\)$/\1/p' "$T/out")
    r "$PS" ready S05 settle 2 question "own:$O" 'asked'; [ "$RC" = 0 ] || fail "the mark was not settled on: $q ($RC)"; r "$QS" answer "own:$O" yes; done; fi
echo 'design-lands: ok'
