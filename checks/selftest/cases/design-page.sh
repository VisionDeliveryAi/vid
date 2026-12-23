#!/bin/sh
# Purpose: selftest case — the plan page's part "What nobody has said how to do", `plan.sh designs page` and planner.sh's page, after "Where the
# tests go", in GitHub auto and GitHub manual, on the ticket writer's toy. No look yet: said, and no more. A look with no mark: said so. A mark: the step's
# name, the promise, what a wrong guess reaches, the question, and what waits (GitHub auto) or that nothing does (GitHub manual); a step whose first
# ticket is out, already being built; the owner's own by their words. What was left stands with its reason, one that another took over in words, and no
# number of a test or a record alone. The stage's lines, `designs --stage`, for a landed design of its step or its tests. Env: CHECKS.
# selftest-reads: its fixture alone — the ticket writer's toy and the fake gh
set -eu
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
P=$CHECKS/plan.sh; TB=$(printf '\t')
fail() { echo "design-page: $M: $*" >&2; cat "$T/pg" >&2 2>/dev/null; exit 1; }
for M in auto manual; do T=$T0/$M; mkdir "$T"; tw_toy "$T/toy" > "$T/pg" 2>&1 || fail 'no toy'; RF=.vid/plan/ready
  [ "$M" = auto ] || { printf 'setup-answered key=github-mode value="manual" words="by hand" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied; }
  pg() { sh "$CHECKS/planner.sh" page > "$T/pg" 2>&1 || fail 'the page was not written'; awk '/^## / { on = ($0 == "## What nobody has said how to do") } on' .vid/plan/PLAN-PAGE.md > "$T/pg"; }
  has() { grep -qF -- "$1" "$T/pg" || fail "the page does not say: $1"; }; hasnt() { ! grep -qF -- "$1" "$T/pg" || fail "the page says: $1"; }
  pg; [ "$(grep '^## ' .vid/plan/PLAN-PAGE.md | grep -A1 '^## Where the tests go' | tail -n 1)" = '## What nobody has said how to do' ] || fail 'the part does not stand after the tests'
  has 'Nobody has looked yet.'; hasnt 'Every part'
  echo 'steps=0 designs=0' > "$T/l"; sh "$P" designs read "$T/l" > "$T/pg" 2>&1 || fail 'steps=0 was refused'; pg; has 'Nobody has looked yet.'
  echo 'steps=5 designs=0' > "$T/l"; sh "$P" designs read "$T/l" > "$T/pg" 2>&1 || fail 'the empty look was refused'; pg; has 'A reader looked through 5 parts for promises whose way of building is written nowhere.'; has "Every part's way of building is said, or is ordinary."
  { echo 'design S02 | once | tests: ROW-001 | quote: "one digest a day" (REQ-001) | looked for: ARCHITECTURE.md | reaches: S04, the send record | question: What marks a digest as sent?'
    echo 'design S05 | ability | tests: ROW-017 | quote: "other common names" (REQ-003) | looked for: x | reaches: the index | question: How are names matched? | left: DIF-001 says it'; echo 'steps=1 designs=2'; } > "$T/l"
  sh "$P" designs read "$T/l" > "$T/pg" 2>&1 || fail 'the look was refused'; pg; has 'looked through 5 parts'; hasnt 'Every part'; Y=' Say "build it without" to skip it.'
  L='- **new jobs only, each listed once.** You promised: "one digest a day". No text says how this is done. A wrong guess would reach limits, backups, failures and the data move (S04), the send record. To work out: What marks a digest as sent?'
  if [ "$M" = auto ]; then has "$L ViD works this out on paper first and asks you once. This part and what builds on it wait; everything else goes on.$Y"; else has "$L Nothing waits. Say so and ViD works it out, or the team does.$Y"; hasnt 'builds on it wait'; fi
  has 'Looked at and left: synonym-aware search, How are names matched? — DIF-001 says it.'; hasnt ROW-
  # its first ticket out; then the owner's own in its place
  echo 'published 9 kind=step step=S02 rows=ROW-001 plan=p at=t' >> .vid/tw/log; pg; has 'This part is already being built.'; hasnt 'Nothing waits'; hasnt 'builds on it wait'
  echo 'design S02 | owner | tests: ROW-001 | quote: "the digest worries me." (owner) | looked for: none | reaches: S04 | question: How is it sent?' > "$T/l"; sh "$P" designs read --hand "$T/l" > "$T/pg" 2>&1 || fail "the owner's was refused"
  pg; has '- **new jobs only, each listed once.** You asked for a technical design: "the digest worries me". A wrong guess'; hasnt 'You promised'; has 'What marks a digest as sent? — it is in what you asked for yourself.'; hasnt 'S02:'
  # landed: in the spec, so no longer on the page; said by its stage
  K=$(awk '$1 == "finding" && $6 == "owner" { print $3 }' "$RF" | tail -n 1); [ -n "$K" ] || K=2; mkdir -p .vid/decide/drafts/1; : > .vid/decide/drafts/1/base; sh "$P" ready S02 settle "$K" door 1 'shown by ROW-001, ROW-017 — so' > "$T/pg" 2>&1 || fail 'not settled'
  g_() { sh "$P" designs --stage "$1" > "$T/pg" 2>&1 || fail "designs --stage $1 failed"; }; g_ 1; [ ! -s "$T/pg" ] || fail 'a design not landed is in the stage'
  : > .vid/decide/drafts/1/landed; tw_hand 'row ROW-001 accepted'; tw_hand 'row ROW-017 held'; g_ 1; X="design${TB}S02:$K${TB}new jobs only, each listed once: How is it sent?${TB}did not hold${TB}ROW-001 accepted; ROW-017 held"
  [ "$(cat "$T/pg")" = "$X" ] || fail 'the stage of its step does not say it'; g_ 2; [ "$(cat "$T/pg")" = "$X" ] || fail 'the stage of a test that shows it does not say it'; g_ 0; [ ! -s "$T/pg" ] || fail 'another stage says it'
  pg; hasnt 'You asked for'; done
exit 0
