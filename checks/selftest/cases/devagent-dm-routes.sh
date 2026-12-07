#!/bin/sh
# Purpose: selftest case — two of the dev manager's routes, by its words (FP-P4 §3, §8). The measure rides on the red run: when a measure is due
# at a step ticket's tests first and the red report's selection is the measure's, the setup pass is started before the red run and runs it,
# its job note giving the red report's command word for word, `measured:` written from that run, its hand-back once the run has ended; the
# dev manager reads that run's pushed report as the red report, with no measuring run of its own; any other selection, or a measure due for
# another reason, runs the setup's step 3 as before. And the `evidence missing` route reports again for a `fault inconclusive` line, with no
# route of its own. Skips where devagent/ is absent. Env: CHECKS.
# selftest-reads: the files devagent/agents/dev-manager.md — the document it reads by name
set -eu
DMA=$CHECKS/../devagent/agents/dev-manager.md
[ -f "$DMA" ] || { echo 'needs devagent/'; exit 77; }
fail() { echo "devagent-dm-routes: $*" >&2; exit 1; }
A=$(awk '/^\*\*The measure on the red run\*\*/ { on = 1 } on && /^$/ { exit } on' "$DMA" | tr '\n' ' ' | tr -s ' ')
[ -n "$A" ] || fail 'dev-manager.md has no paragraph for the measure on the red run'
for w in "a step ticket's tests first" "the red report's selection is the one the measure would take" 'the setup pass is started before the red run and runs it' \
  "its job note gives the red report's command, word for word" 'it starts that run with `run.sh start`' 'writes `measured:` from it' 'hands back once the run has ended, with its folder' \
  "You read that run's pushed report as the red report" 'no measuring run of its own' 'With any other selection, or a measure due for another reason' 'step 3 runs as before'; do
  printf '%s' "$A" | grep -qF -- "$w" || fail "the measure on the red run lacks: $w"; done
E=$(grep '^- `evidence missing`: ' "$DMA" || true); [ -n "$E" ] || fail 'the evidence missing route is gone'
printf '%s' "$E" | grep -qF 'by what the line names, a `fault inconclusive` among them' || fail 'the evidence missing route does not name fault inconclusive'
[ "$(grep -c 'fault inconclusive' "$DMA")" = 1 ] || fail 'fault inconclusive has a route of its own'
echo 'devagent-dm-routes: ok'
