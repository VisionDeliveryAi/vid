#!/bin/sh
# Purpose: selftest case — a plan of one stage on the overview (INIT-PHASES R13), in init and after it. Recommended among others: the page shows the one stage, which has no STAGES.md, with the numbers of
# `stages.sh counts` and no card's texts, the decision about the order (its source is STAGE-1, by the line `owed` gives) and the plans not chosen; Stages is not done while the choice is open, and done
# once it is picked, the texts staying. The reverse: several stages recommended, the one stage among the plans not chosen, before the pick and after it. No page of the cuts beside it. Before any
# cut in init, no stage is shown. Env: CHECKS.
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; ROOT=$T
fail() { echo "overview-one-stage (${when:-}, ${way:-}): $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
unset VID_CALLER CODEX_THREAD_ID CLAUDECODE FAKE_GH_LOGIN 2>/dev/null || true
. "$CHECKS/selftest/fixtures/overview-toy.sh"; S=$CHECKS/pages.sh; O=.vid/pages/overview
state() { ov_get parts.0.phases.5; }
nums() { ( cd "$1" && sh "$CHECKS/stages.sh" counts ) | grep '^stage '; }
many() { n=$(grep -c '^parts\.0\.stages\.[0-9]*\.name=' "$T/flat" || :); [ "$n" = "$1" ] || fail "$2: $n stages on the page, not $1"; }
# one <when it is>: the page holds the one stage, counted by the script, the decision and the other plan
one() { many 1 "$1"; [ "stage 1 requirements=$(ov_get parts.0.stages.0.requirements) journeys=$(ov_get parts.0.stages.0.journeys) tests=$(ov_get parts.0.stages.0.tests) | -" = "$(nums "$T/one" | sed 's/ rows=[0-9]*//')" ] || fail "$1: not the numbers of stages.sh"
  [ "$(ov_get parts.0.stages.0.name)" = 'The whole product' ] && ! grep -q '^parts\.0\.stages\.0\.\(can\|show\|not\|why\|needs\|size\)=' "$T/flat" || fail "$1: a name or a text made up"
  [ "$(ov_get parts.0.order.0.q)" = 'Why not in parts?' ] || fail "$1: the decision about the order is not shown"
  [ "$(ov_get parts.0.others.0.name) $(ov_get parts.0.others.0.stages.0.name)" = 'In parts the small one' ] || fail "$1: the plan not chosen is not beside it"; }
# rev <when it is>: several stages, and the one stage among the others
rev() { many 2 "$1"; [ "$(ov_get parts.0.stages.0.name) $(ov_get parts.0.others.0.name)" = 'the small one In one go' ] || fail "$1: not the plan of several stages with the one stage beside it"
  [ "stage 1 requirements=$(ov_get parts.0.others.0.stages.0.requirements) tests=$(ov_get parts.0.others.0.stages.0.tests)" = "$(nums "$T/one" | sed 's/ rows=.* tests=/ tests=/; s/ | .*//')" ] && [ "$(ov_get parts.0.others.0.stages.0.name)" = 'The whole product' ] || fail "$1: the one stage is not shown as it was counted"; }
seen() { ! grep -q "$2" "$T/html" || return 0; fail "$1: the page does not say: $2"; }
# waits: in init the sitting is written and Stages asks, by it; after init it asks with no sitting
waits() { [ "$(state)" != 'done' ] || fail 'Stages is done while the choice is open'; [ $when = later ] || { printf 'section cuts\nitem s1 | The plan\nvalue | 2 requirements, 3 tests\nsection stages\nitem t1 | The plan\ndetail | You write a note.\nsection which\nitem w | Which plan?\nchoice | One stage\nchoice | In parts\nrecommend | One stage\nempty open | none\nempty findings | none\n' > "$T/l"
    CLAUDE_CODE_SESSION_ID=s sh "$CHECKS/face.sh" write stages "$T/l" > "$T/out" 2>&1 || fail 'the sitting is not written'; ov page; ov_flat; }; [ "$(state)" = asks ] || fail "Stages is $(state), and the choice is open"; }
picked() { [ $when = later ] || CLAUDE_CODE_SESSION_ID=s sh "$CHECKS/face.sh" end stages > "$T/out" 2>&1 || fail 'the sitting does not end'; sh "$S" stages > "$T/out" 2>&1 || fail 'stages'; ov_flat; }
# texts <plan not chosen> <its folder> <the decision's question>: what the session writes before it asks; the `of:` line is the one `owed` gives
texts() { awk '/^## (order|stage-group|stage-decision) / { o = 1; next } /^## / { o = 0 } !o' "$T/whole" > OVERVIEW.md
  { printf '\n## order 1\nname: %s\ngains: Something.\nloses: Something else.\nwhy: It is not as good.\n' "$1"; nums "$2" | sed 's/^/stage: /'; printf '\n## stage-decision one\nquestion: %s\nplanned: This one.\nother: The other.\nwhy: It is better.\nof: STAGE-1\n' "$3"; } >> OVERVIEW.md; }
cuts() { sh "$S" cuts "$@" > "$T/out" 2>&1 || fail 'cuts'; h=$(sed -n 's/^owed stage-decision one .* | of: \(STAGE-1 [0-9a-f]*\)$/\1/p' "$T/out"); [ -n "$h" ] || fail 'owed gives no line for STAGE-1'
  sed "s/^of: STAGE-1$/of: $h/" OVERVIEW.md > "$T/n"; cat "$T/n" > OVERVIEW.md; sh "$S" cuts "$@" > "$T/out" 2>&1 || fail 'cuts, again'; ! grep -q '^owed stage-decision' "$T/out" || fail 'the decision is still owed'; ov_flat || fail 'the data'
  [ ! -e .vid/pages/CUTS.md ] || fail 'a page of the cuts beside the overview'; ov check; ! grep -q 'order\|stage' "$T/out" || fail 'the form'; }
for when in init later; do T=$ROOT/$when; mkdir "$T"; way=''; ov_toy "$T/toy"; cp OVERVIEW.md "$T/whole"
  printf 'stage name=init state=start session=x at=2026-01-01T00:00:00Z\n' > .vid/metrics-events
  mkdir "$T/one" "$T/a"; cp PRD.md INVENTORY.md "$T/one/"; cp PRD.md INVENTORY.md "$T/a/"; sed 's/^STAGE-1 | the basics/STAGE-1 | the small one/' STAGES.md > "$T/a/STAGES.md"
  if [ $when = later ]; then echo 'stage name=init state=end session=x at=2026-01-02T00:00:00Z' >> .vid/metrics-events
  else g rm -q STAGES.md; g commit -qm 'no cut yet'; ov page; ov_flat; ! grep -q '^parts\.0\.stages\.' "$T/flat" || fail 'a stage before any cut'; fi
  way='one stage recommended'; texts 'In parts' "$T/a" 'Why not in parts?'; cuts "$T/one" "$T/a"; one 'before the pick'; waits
  if [ -n "$JS" ]; then ov_draw stages; seen 'before the pick' '1\. The whole product'; seen 'before the pick' 'One stage\. It holds the whole product\.'; ! grep -q '✓ Approved' "$T/html" || fail 'the plan being chosen is called approved'
    [ $when = init ] || seen 'before the pick' 'ViD asks you which plan to take'; ov_draw stages/0; seen 'the stage' 'Stage 1 of 1'; ov_draw stages/other-0; seen 'the other plan' 'the small one'; fi
  [ ! -f STAGES.md ] || g rm -q STAGES.md; g add OVERVIEW.md; g commit -qm 'one stage'; echo 'stage-cut n=1 answer=A-001 at=2026-01-03T00:00:00Z' >> .vid/metrics-events; picked
  one 'after the pick'; [ "$(state)" = 'done' ] && [ ! -e $O/cuts ] || fail 'one stage picked, and Stages is not done'; [ -z "$JS" ] || { ov_draw stages; seen 'after the pick' '✓ Approved'; }
  ov owed; ! grep -q '^owed stage' "$T/out" || fail 'a text of the plan picked is owed'
  [ $when = init ] || { cp .vid/metrics-events "$T/e"; sed '/^stage-cut /d' "$T/e" > .vid/metrics-events; ov page; ov_flat; one 'no record of the pick in this folder'; cat "$T/e" > .vid/metrics-events; }
  way='several recommended'; [ $when = later ] || sed '/^stage-cut /d' .vid/metrics-events > "$T/e"; [ $when = later ] || cat "$T/e" > .vid/metrics-events
  texts 'In one go' "$T/one" 'Why in parts?'; cuts "$T/a" "$T/one"; rev 'before the pick'; waits; [ -z "$JS" ] || { ov_draw stages/other-0; seen 'the one stage' 'The whole product'; }
  cp "$T/a/STAGES.md" STAGES.md; g add STAGES.md OVERVIEW.md; g commit -qm 'two stages'; echo 'stage-cut n=2 answer=A-001 at=2026-01-04T00:00:00Z' >> .vid/metrics-events; picked
  rev 'after the pick'; [ "$(state)" = 'done' ] || fail 'picked, and Stages is not done'; done
[ -n "$JS" ] || echo 'overview-one-stage: nothing here runs the page'"'"'s script, so it was not drawn'
exit 0
