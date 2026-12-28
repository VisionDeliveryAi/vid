#!/bin/sh
# Purpose: selftest case — a new cut after init, on the same page (INIT-PHASES R3, R13). `pages.sh cuts` shows the plans just weighed, their texts read from OVERVIEW.md in the working tree with nothing
# committed, the rest of the spec from HEAD; Stages waits, never approved, with no `ask`, and the page says that the question is in the chat. No page of the cuts beside it. A dropped cut, `pages.sh
# stages` with OVERVIEW.md put back, shows the old plan, done. In a spec folder, which writes no texts, the page of the cuts. The texts of the working tree say nothing the spec at HEAD does not hold: one
# written from a change not committed is not shown, nor a version of it; a file cut off anywhere still gives a whole page. Env: CHECKS.
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "overview-recut: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
unset VID_CALLER CODEX_THREAD_ID CLAUDECODE FAKE_GH_LOGIN 2>/dev/null || true
. "$CHECKS/selftest/fixtures/overview-toy.sh"; ov_toy "$T/toy"; O=.vid/pages/overview; S=$CHECKS/pages.sh; H=$(git rev-parse HEAD)
printf 'stage name=init state=start session=x at=2026-01-01T00:00:00Z\nstage name=init state=end session=x at=2026-01-02T00:00:00Z\n' > .vid/metrics-events
# others <when>: the plans not chosen are never called discarded, and each says what speaks against it (INIT-TRY-FIXES T3)
others() { ov_draw stages; grep -q 'Other plans:' "$T/html" || fail "$1: no other plans"; ! grep -qi discarded "$T/html" || fail "$1: a plan is called discarded"
  ov_draw stages/other-0; grep -q 'What speaks against it:' "$T/html" && grep -q 'Nobody shares what is not written yet' "$T/html" && ! grep -qi 'discarded\|why it is not the plan' "$T/html" || fail "$1: the other plan does not say what speaks against it"; }
P5() { grep '^parts\.0\.phases\.' "$T/flat" | sed 's/.*=//' | paste -sd ' ' -; }
ov page; ov_flat || fail 'the data'; [ "$(P5)" = 'done done done done done done' ] || fail "before the cut: $(P5)"
mkdir "$T/a" "$T/b"; for d in a b; do cp STAGES.md PRD.md INVENTORY.md "$T/$d/"; done; sed 's/^STAGE-1 | the basics/STAGE-1 | the small one/' STAGES.md > "$T/a/STAGES.md"
printf -- '- **Why this order:** The small one stands alone.\n' >> "$T/a/STAGES.md"   # its card, written before the choice (INIT-TRY-FIXES T6)
sed 's/^name: Sharing first$/name: Weighed now/; s/^question: Why your own notes first?$/question: Why the small one first?/' OVERVIEW.md > "$T/n"; cat "$T/n" > OVERVIEW.md
sh "$S" cuts "$T/a" "$T/b" > "$T/out" 2>&1 || fail 'cuts'; sed -n 's/^owed stage-.* | of: \(STAGE-1 .*\)/\1/p' "$T/out" | head -n 1 > "$T/h"; [ -s "$T/h" ] || fail 'no of: line for the new stage 1'
sed "s/^of: STAGE-1 .*/of: $(cat "$T/h")/" OVERVIEW.md > "$T/n"; cat "$T/n" > OVERVIEW.md; sh "$S" cuts "$T/a" "$T/b" > "$T/out" 2>&1 || fail 'cuts, again'; ov_flat || fail 'the data'
[ "$(ov_get parts.0.stages.0.name)" = 'the small one' ] && [ "$(ov_get parts.0.others.0.name)" = 'Weighed now' ] && [ "$(ov_get parts.0.order.0.q)" = 'Why the small one first?' ] || fail 'the plans just weighed are not on the page'
[ "$(ov_get parts.0.stages.0.can)" = 'You write and find your notes.' ] && [ "$(ov_get parts.0.stages.0.why)" = 'The small one stands alone.' ] || fail 'the recommended stage does not say, before the choice, what one can do after it and why it comes now'
[ "$(git rev-parse HEAD)" = "$H" ] && [ "$(ov_get made.from)" = HEAD ] || fail 'it needed a commit'
[ "$(P5)" = 'done done done done done asks' ] && ! grep -q '^parts\.0\.ask' "$T/flat" || fail "Stages does not wait: $(P5)"
[ ! -e .vid/pages/CUTS.md ] && ! grep -q '^cuts	' .vid/pages/index || fail 'a page of the cuts beside the overview'
ov page --if-changed; ov page; ov_flat; [ "$(P5)" = 'done done done done done asks' ] || fail 'a later call no longer waits'
if [ -n "$JS" ]; then for p in '' stages; do ov_draw "$p"; grep -q 'ViD asks you which plan to take' "$T/html" && grep -q 'The question is in the chat' "$T/html" || fail "the page at '$p' does not say where the question is"; done
  ! grep -q '✓ Approved' "$T/html" || fail 'the plan being chosen is called approved'; others 'while the choice is open'; fi
# dropped
g checkout -q -- OVERVIEW.md; sh "$S" stages > "$T/out" 2>&1 || fail 'stages'; ov_flat; [ "$(ov_get parts.0.stages.0.name) $(ov_get parts.0.others.0.name)" = 'the basics Sharing first' ] && [ "$(P5)" = 'done done done done done done' ] && [ ! -e $O/cuts ] || fail 'the old plan is not back'
[ -z "$JS" ] || { ov_draw stages; grep -q '✓ Approved' "$T/html" && others 'after the choice'; } || fail 'the old plan is not called approved'
# the numbers of a plan not chosen are of the day it was written: said where they differ from the plan's own over all its stages, never beside equal ones or while the plan's are unread (INIT-LOOK-FIXES L8)
if [ -n "$JS" ]; then cp $O/data.js "$T/d8"; cd8() { ov_draw stages/other-0; grep -c 'Counted when this plan was written' "$T/html" || :; }
  # sums <requirements> <tests>: the other plan's two stages hold so many beside a stage 0 of its own with one test
  sums() { awk -v r="$1" -v t="$2" '{ i = index($0, "\"others\":["); s = substr($0, i); a = index(s, "\"stages\":["); j = index(substr(s, a), "]") + a - 1; print substr($0, 1, i + a - 2) "\"stages\":[{\"n\":0,\"requirements\":0,\"tests\":1,\"name\":\"trial\"},{\"n\":1,\"requirements\":" r ",\"tests\":" t ",\"name\":\"all\"}]" substr(s, j + 1) }' "$T/z8" > $O/data.js; }
  sed 's/"stages":\[{"n":1,"name":"the basics"/"stages":[{"n":0,"name":"trial","requirements":0,"tests":3,"journeys":0},{"n":1,"name":"the basics"/' "$T/d8" > "$T/z8"; ! cmp -s "$T/d8" "$T/z8" || fail 'no stage 0 was planted'
  nr=$(awk -F= '/^parts\.0\.stages\.[0-9]*\.requirements=/ { n += $2 } END { print n }' "$T/flat"); nt=$(awk -F= '/^parts\.0\.stages\.[0-9]*\.tests=/ { n += $2 } END { print n + 3 }' "$T/flat")
  sums "$nr" $((nt - 1)); [ "$(cd8)" = 0 ] || fail 'equal numbers, a stage 0 with them, are called old'
  sums "$nr" "$nt"; [ "$(cd8)" = 1 ] && grep -qF "Counted when this plan was written. The plan now holds $nr requirements and $nt tests." "$T/html" || fail 'numbers of another day stand as if they were today'"'"'s'
  sed 's/"groups":/"unread":1,"groups":/' $O/data.js > "$T/u8"; ! cmp -s "$T/u8" $O/data.js || fail 'unread was not planted'; cp "$T/u8" $O/data.js; [ "$(cd8)" = 0 ] || fail 'numbers that could not be read are given'; cp "$T/d8" $O/data.js; fi
# a text of a change not committed: not shown, and no version of it
cp PRD.md "$T/prd"; sed 's/^planned: A few\.$/planned: Nine at most./' OVERVIEW.md > "$T/n"; cat "$T/n" > OVERVIEW.md; printf '\n### 2026-04-01 (more)\n\n```vid-prd\nREQ-003 AMENDED | functional | T1 | up to nine tags | fail-if: a tag is lost | plain: You tag. | serves: notes | phase: pilot | feature: FEAT-02\n```\n' >> PRD.md; g commit -qam x; ov_fill; printf '\n## version 5\ndate: 2026-04-01\nname: Not in yet\nsays: Nine tags.\nyes: you\nappends: 2026-04-01 (more) #1\n' >> OVERVIEW.md; cp OVERVIEW.md "$T/new"
g reset -q --hard HEAD^; cp "$T/new" OVERVIEW.md; cmp -s PRD.md "$T/prd" || fail 'the toy'; ov page; ! grep -q 'Nine at most\|Not in yet' $O/data.js || fail 'a text of a change that is not in is shown'; ov_flat; [ "$(ov_get parts.0.version)" = 4 ] || fail 'a version that is not in counts'
# a file half written
g checkout -q -- OVERVIEW.md; n=$(wc -c < OVERVIEW.md); cp OVERVIEW.md "$T/w"; for i in 1 9 20 300 700 1111 1900 2750 3333 $((n - 90)) $((n - 5)); do head -c "$i" "$T/w" > OVERVIEW.md; ov page; [ "$RC" = 0 ] && ov_flat || fail "cut off after $i signs, no whole page"; done; cp "$T/w" OVERVIEW.md
# a spec folder
echo 'home: x/y' > .vid/spec-folder; rm -rf $O/cuts; sh "$S" cuts "$T/a" "$T/b" > "$T/out" 2>&1 || fail 'cuts in a spec folder'; [ -f .vid/pages/CUTS.md ] && [ ! -e $O/cuts ] || fail 'a spec folder has no page of the cuts'
[ -n "$JS" ] || echo 'overview-recut: nothing here runs the page'"'"'s script, so it was not drawn'
exit 0
