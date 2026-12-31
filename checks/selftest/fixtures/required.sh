#!/bin/sh
# Purpose: selftest fixture — an init that asks for every required reading (docs/specs/REQUIRED-STEPS-SPEC.md). Sourced by required-readings, reading-briefs, asked-twice and
# open-counted. `rq_toy <dir>` makes the planner's toy there and enters it: an open init whose start has `readings=1`, `detail:`, a NOTES.md, a SEED.md, an OVERVIEW.md, nothing committed but the
# toy's .gitignore. `lens …` runs the checks under test, output in $T/out, exit in $RC; `reply [<report>] …` writes the reports of the briefs that have none, whole, `none`; `asked` closes both
# questions; `upto <place>` does all that is due by it.
. "$CHECKS/selftest/fixtures/planner-toy.sh"
lens() { RC=0; sh "$CHECKS/inventory.sh" lens "$@" > "$T/out" 2>&1 || RC=$?; }
rq_toy() { pt_toy "$1"; rm -rf .git .vid; git init -q; git config user.email t@t; git config user.name t; mkdir -p .vid; echo .vid/ > .gitignore; git add .gitignore; git commit -qm start --no-verify
  echo 'stage name=init state=start session=x readings=1 at=2026-01-01T00:00:00Z' > .vid/metrics-events; echo 'stage name=create-prd state=start session=x at=2026-01-01T00:00:01Z' >> .vid/metrics-events
  awk '/^## / && !d { print "detail: normal"; print ""; d = 1 } { print }' PRD.md > "$T/p" && cat "$T/p" > PRD.md
  mv STAGES.md PLAN.md "$T/" 2>/dev/null || :; echo 'A product for people who look for work.' > SEED.md; echo '# Overview' > OVERVIEW.md
  cat > NOTES.md <<'N'
N-1 | REQ-001 | a job was sent yesterday -> it is not sent again | score: serious/serious | end: ROW-001
N-2 | REQ-002 | the link is clicked twice -> nothing more happens | score: serious/serious | end: ROW-014 [1], HOS-002
N-3 | REQ-001 | a small matter -> a small thing | score: small/small | end: none: left out, small
N-4 | REQ-002 | no case of this product -> nothing | end: none: it cannot happen
N
}
held() { sed -n 's/^`read:\(.*\)`$/\1/p' ".vid/readings/${1%/*}/brief-${1##*held-}.md"; }
reply() { while IFS='	' read -r _f _p _a _r _i _e _n _k; do [ -f ".vid/reviews/$_f" ] || printf 'read:%s\nnone\n' "$(held "$_n/held-$_k")" > ".vid/reviews/$_f"; done < .vid/readings/issued; }
asked() { for _w in "$@"; do sh "$CHECKS/inventory.sh" notes --ask $_w > "$T/ask"; sh "$CHECKS/inventory.sh" notes --asked $_w $(awk '/^(REQ|INV)-/ { print $1 }' "$T/ask") > /dev/null; done; }
brief() { case $1 in contract-lens) mkdir -p .vid/readings; [ -s .vid/readings/for-contract-lens.md ] || echo 'A board of jobs for people who look for work.' > .vid/readings/for-contract-lens.md; lens --brief $1 one two three ;; genus-lens) lens --brief $1 one two three four ;; *) lens --brief "$@" ;; esac; }
upto() { _u=0; while lens --ready "$1"; [ "$RC" != 0 ]; do _u=$((_u + 1)); [ $_u -lt 25 ] || fail "$1 is never ready"; _q=$(sed -n 's/.*notes --ask \([a-z]*\).*/\1/p' "$T/out" | sed -n 1p); [ -z "$_q" ] || { asked "$_q"; continue; }
  _c=$(sed -n 's/.* lens --brief \([a-z-]*\( --round 2\)*\).*/\1/p' "$T/out" | sed -n 1p); [ -n "$_c" ] || fail "$1: no way on"; brief $_c; [ "$RC" = 0 ] || fail "$1: no brief for $_c"; reply; done; }
