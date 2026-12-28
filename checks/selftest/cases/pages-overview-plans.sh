#!/bin/sh
# Purpose: selftest case — the plans to choose from on the overview (INIT-PHASES R13). `pages.sh cuts` with an OVERVIEW.md hands the folders to the overview, the recommended one first, and makes no page
# of the cuts; they are still the plan shown after `face.sh write stages`, and gone after `pages.sh stages`, called by name, with a STAGES.md or without one. Where the overview cannot be made, and
# in a project with no OVERVIEW.md, in init and after it, the page of the cuts is made as before. Env: CHECKS.
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "pages-overview-plans: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
unset VID_CALLER CODEX_THREAD_ID CLAUDECODE FAKE_GH_LOGIN 2>/dev/null || true
. "$CHECKS/selftest/fixtures/overview-toy.sh"; ov_toy "$T/toy"; O=.vid/pages/overview; S=$CHECKS/pages.sh
printf 'stage name=init state=start session=x at=2026-01-01T00:00:00Z\n' > .vid/metrics-events
mkdir "$T/a" "$T/b"; for d in a b; do cp STAGES.md PRD.md INVENTORY.md "$T/$d/"; done; sed 's/^STAGE-1 | the basics/STAGE-1 | the small one/' STAGES.md > "$T/a/STAGES.md"
sed 's/^name: Sharing first$/name: Weighed now/' OVERVIEW.md > "$T/ov1"; cat "$T/ov1" > OVERVIEW.md   # written before the sitting, not committed
first() { ov_flat; ov_get parts.0.stages.0.name; }
sh "$S" cuts "$T/a" "$T/b" > "$T/out" 2>&1 || fail 'cuts'
[ "$(first)" = 'the small one' ] && [ -d $O/cuts/1 ] && [ -d $O/cuts/2 ] || fail 'the recommended plan is not the one shown'
[ "$(ov_get parts.0.others.0.name)" = 'Weighed now' ] || fail 'the plan not chosen, written before the sitting, is not on the page'
[ ! -e .vid/pages/CUTS.md ] && ! grep -q '^cuts	' .vid/pages/index || fail 'a page of the cuts beside the overview'
grep -q '^page: .*: the overview | .*/overview/index\.html' "$T/out" || fail 'the overview is not handed over'
printf 'section cuts\nitem s1 | The small one\nvalue | 2 requirements, 3 tests\nsection stages\nitem t1 | The small one\ndetail | You write a note.\nsection which\nitem w | Which plan?\nchoice | The small one first\nchoice | One stage\nrecommend | The small one first\nempty open | none\nempty findings | none\n' > l
CLAUDE_CODE_SESSION_ID=s sh "$CHECKS/face.sh" write stages l > "$T/out" 2>&1 && [ -f .vid/face/sitting.json ] || fail 'the sitting is not written'
[ "$(first)" = 'the small one' ] || fail 'the plans are gone once the sitting is written'
sh "$S" stages > "$T/out" 2>&1 || fail 'stages'; [ "$(first)" = 'the basics' ] && [ ! -e $O/cuts ] || fail 'the plans not picked are still shown after the pick'
sh "$S" cuts "$T/a" "$T/b" > "$T/out" 2>&1; mv STAGES.md "$T/S"; sh "$S" stages > "$T/out" 2>&1 || fail 'stages, one stage'; [ ! -e $O/cuts ] || fail 'the plans are still shown after one stage was picked'; mv "$T/S" STAGES.md
rm -rf $O; echo x > $O; sh "$S" cuts "$T/a" "$T/b" > "$T/out" 2>&1 || fail 'cuts, with no overview'; [ -f .vid/pages/CUTS.md ] || fail 'neither the overview nor the page of the cuts'
rm -f $O .vid/pages/CUTS.md; rm OVERVIEW.md; g rm -q --cached OVERVIEW.md; g commit -qm 'no texts'; for e in '' 'stage name=init state=end session=x at=2026-01-02T00:00:00Z'; do [ -z "$e" ] || echo "$e" >> .vid/metrics-events
  rm -f .vid/pages/CUTS.md; sh "$S" cuts "$T/a" "$T/b" > "$T/out" 2>&1 || fail 'cuts, with no OVERVIEW.md'; grep -q '^## The ladder' .vid/pages/CUTS.md && [ ! -e $O ] || fail 'with no OVERVIEW.md the page of the cuts, with its table, is not as before'; done
exit 0
