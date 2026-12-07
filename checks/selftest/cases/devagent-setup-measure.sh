#!/bin/sh
# Purpose: selftest case — the measure rides on the red run (FP-P4 §3, designs 2 to 4). The setup's step 3 says that when its
# job note gives a red report's command, word for word, it starts that run itself, reads the memory while it runs, writes
# `measured:` from it and hands back once the run has ended, with no measuring run of its own; any other selection measures as
# before. The test manager's order starts the setup pass before the red run when the selections match, and reads that run's
# pushed report as the red report. The setup's harness rules forbid a fixed host port, and the README keeps the work folder off
# any synced folder and DevAgent inside WSL on Windows. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/setup.md, devagent/test-manager/SKILL.md — the documents it reads by name
set -eu
R=$CHECKS/..; [ -d "$R/devagent" ] || { echo 'needs devagent/'; exit 77; }
fail() { echo "devagent-setup-measure: $*" >&2; exit 1; }
TM=$R/devagent/test-manager/SKILL.md; SU=$R/devagent/test-manager/setup.md; DR=$R/devagent/README.md
one() { tr '\n' ' ' < "$1" | tr -s ' '; }
# the setup's step 3: the measure on the red run
S3=$(awk '/^3\. \*\*Measure, pick and prove\*\*/ { on = 1 } /^4\. / { on = 0 } on' "$SU" | tr '\n' ' ' | tr -s ' ')
[ -n "$S3" ] || fail "setup.md has no step 3"
for w in "when your job note gives a red report's command, word for word" 'Start that run with `run.sh start` as given' \
  'read the memory while it runs' 'write `measured:` from it' 'hand back once it has ended, with its folder' \
  'You run no measuring run of your own' 'Any other selection, or a measure due for another reason'; do
  printf '%s' "$S3" | grep -qF -- "$w" || fail "setup.md's step 3 lacks: $w"; done
# the test manager's order: the setup pass before the red run, its report the red report
O=$(awk '/^2\. \*\*The red run\*\* at that commit/ { on = 1 } /^3\. \*\*The builder\*\*/ { on = 0 } on' "$TM" | tr '\n' ' ' | tr -s ' ')
[ -n "$O" ] || fail "the test manager's step order has no red run"
for w in "the red report's selection is the one the measure would take" 'a setup pass is started before it' \
  "its job note giving the red report's command word for word" "That run's pushed report is the red report" \
  'there is no measuring run of its own' 'With any other selection, or a measure due for another reason, step 3 runs as it always has'; do
  printf '%s' "$O" | grep -qF -- "$w" || fail "the test manager's red run lacks: $w"; done
# no fixed host port; the work folder's place
one "$SU" | grep -qF 'nothing binds a fixed host port, so two environments can run at once' || fail 'setup.md allows a fixed host port'
one "$DR" | grep -qF "on the machine's own disk, outside any synced folder" || fail 'the README does not keep the work folder off a synced folder'
one "$DR" | grep -qF 'On Windows, DevAgent runs inside WSL, not through `wsl.exe` calls from Windows: a run that one such call starts ends with it' || fail 'the README does not keep DevAgent inside WSL'
echo 'devagent-setup-measure: ok'
