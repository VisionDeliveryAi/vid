#!/bin/sh
# Purpose: selftest case — the measure rides on the red run (FP-P4 §3, designs 2 to 4). The setup's step 3 says that when its
# job note gives a red report's command, word for word, it starts that run itself, reads the memory while it runs, writes
# `measured:` from it and hands back once the run has ended, with no measuring run of its own; any other selection measures as
# before. The test manager's order starts the setup pass before the red run when the selections match, and reads that run's
# pushed report as the red report. The setup's harness rules forbid a fixed host port, and the README keeps the work folder off
# any synced folder and DevAgent inside WSL on Windows. A part the environment lacks, and a first record, start from the other DevAgents'
# notes (SHARED-LISTS R7), less what is one machine's. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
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
# one engine for the runs that measure and prove, the primary, or the one a run was killed or lost in (CHECK-ONE-BROWSER)
for w in 'the measuring run and the proving ones go in the primary engine alone, whatever engines the ticket'"'"'s report covers: never `--engines` with the others' \
  'After a run killed for memory or lost, the engine it was in (the last `== ` line of its `start.log`) takes the primary'"'"'s place in the whole pass, by `--engines <it>`' '**A clash known in another engine:**' 'or a row of it, that failed beside another run in another engine' '`environments:` goes up only once what that answer asks first is done and the file has passed there' 'while the number about to be written, less one, of whole runs in the measured engine are at work beside it' 'With no such clash named, nothing. `together:` does not wait for it' \
  'its measuring run is step 12'"'"'s own run, where that went one file after another' 'When step 12 is due in the same pass, its run in rows is this step'"'"'s measuring run, and there is no other' 'The record'"'"'s text says which engine was measured, and a later measure goes in the same one, on the red run only when that is the primary'; do
  printf '%s' "$S3" | grep -qF -- "$w" || fail "setup.md's step 3 lacks: $w"; done
# the test manager's order: the setup pass before the red run, its report the red report
O=$(awk '/^2\. \*\*The red run\*\* at that commit/ { on = 1 } /^3\. \*\*The builder\*\*/ { on = 0 } on' "$TM" | tr '\n' ' ' | tr -s ' ')
[ -n "$O" ] || fail "the test manager's step order has no red run"
for w in "the red report's selection is the one the measure would take" 'a setup pass is started before it' \
  "its job note giving the red report's command word for word" "That run's pushed report is the red report" \
  'there is no measuring run of its own' 'With any other selection, or a measure due for another reason, step 3 runs as it always has'; do
  printf '%s' "$O" | grep -qF -- "$w" || fail "the test manager's red run lacks: $w"; done
# a part the environment lacks, from the others' notes
one "$SU" | grep -qF 'when a run'"'"'s `setup:` errors name a part the environment lacks' || fail 'setup.md does not run again for a part the environment lacks'
one "$R/devagent/agents/dev-manager.md" | grep -qF 'A run whose `setup:` errors name a part the environment lacks, not the product, calls for a setup pass too, at the first such run' || fail 'the dev manager starts no setup pass for a part the environment lacks'
S1=$(awk '/^1\. \*\*Find the local dev environment\*\*/ { on = 1 } /^2\. / { on = 0 } on' "$SU" | tr '\n' ' ' | tr -s ' ')
for w in 'With no record yet, or for a part it lacks, look first in `others/`' 'the newest record that has the part' '`select-form:` and the files they name into the work folder, written for this folder' \
  'Never take `measured:`, `environments:`, `max-environments:`, `together:`, an address, or a host, sign-in or production line' 'What steps 3, 10, 11 and 12 measure or prove is measured and proved here'; do
  printf '%s' "$S1" | grep -qF -- "$w" || fail "setup.md's step 1 lacks: $w"; done
# step 12, test files side by side: in doubt no line, the proof that two calls do not trip, the measure in rows; who calls for it, and a stage's chunks one after another
S12=$(awk '/^12\. \*\*Test files side by side/ { on = 1 } /^## The record/ { on = 0 } on' "$SU" | tr '\n' ' ' | tr -s ' ')
for w in 'Where you are in doubt, no line' '**No line means that the file runs by itself.**' 'each leave a whole report with their own files'"'"' cases and nobody else'"'"'s, twice over' '--whole --together 5' 'The result must say `rows: 5`, as many as you asked, with no `not whole`' 'in two long runs one after the other: prove *No trip* again' '`together: none — <what differed>`' 'its own tool runs <n>' \
  'Every run of this step, Pick'"'"'s proof too, goes in step 3'"'"'s one engine alone' 'the commit of the last report that has this engine' 'a fresh clone of `repo:`, which holds the reports' 'This run comes first, on a new computer too' 'has no known time (the run folder'"'"'s `shares` and `secs`) is it made once more, once: the first has then given the times' 'before that this step waits and writes no `together:` line' 'After `the record'"'"'s shares: …`, mend the command' 'that number is the most there is, so go on with it' 'a second time, `together: none — <why>`' 'or the whole selection when no report has this engine' \
  'each case with the newest report that has it in this engine' 'when the case ended otherwise, is in no report, is missing in the new run, or did not pass: that result is then the one to compare with' 'Where the first run made no rows, its results are the ones to compare with'; do
  printf '%s' "$S12" | grep -qF -- "$w" || fail "setup.md's step 12 lacks: $w"; done
DMF=$R/devagent/agents/dev-manager.md; for w in 'gets one setup pass, `setup.md`'"'"'s step 12, before the next long run' '`sort due: <n> files` calls for step 12' '**Every chunk of it, the rest chunk too, carries `--together 1`:**' 'a red run goes one test file after another' \
  'Two long runs one after the other that say `not whole` in their `rows:` line, or `its rows gave no whole report`, call for step 12'"'"'s *No trip*' 'Every other `one test file after another: …` calls for nothing'; do
  one "$DMF" | grep -qF -- "$w" || fail "the dev manager lacks: $w"; done
one "$R/devagent/agents/test-author.md" | grep -qF 'A new test makes its own data and looks only for that' || fail 'the test author is not told how a test stands beside others'
one "$TM" | grep -qF -- 'its rows gave no whole report`, in two long runs one after the other, for its *No trip*; every other `one test file after another: …` says why and calls for nothing' || fail 'the test manager does not say which lines call for a setup pass'
# no fixed host port; the work folder's place
one "$SU" | grep -qF 'nothing binds a fixed host port, so two environments can run at once' || fail 'setup.md allows a fixed host port'
one "$DR" | grep -qF "on the machine's own disk, outside any synced folder" || fail 'the README does not keep the work folder off a synced folder'
one "$DR" | grep -qF 'On Windows, DevAgent runs inside WSL, not through `wsl.exe` calls from Windows: a run that one such call starts ends with it' || fail 'the README does not keep DevAgent inside WSL'
echo 'devagent-setup-measure: ok'
