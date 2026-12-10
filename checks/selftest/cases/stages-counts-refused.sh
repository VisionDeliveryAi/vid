#!/bin/sh
# Purpose: selftest case — `stages.sh counts` prints no figures for a cut the court refuses. On the toy two-stage product
# (fixtures/stages.sh) its own cut gives a `stage <k> …` line a stage; with FEAT-03 in no stage (the court refuses it) it
# exits 1, prints no `stage ` line, and says on standard error `counts: refused — the stage cut does not hold: feature
# FEAT-03 (pilot) is in no stage…`, the court's first refusal, as `debt` does. Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/'s scripts into its scratch folder
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/stages.sh"
fail() { echo "stages-counts-refused: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
mkdir -p "$T/r/checks"; cd "$T/r"; git init -q
cp "$CHECKS/stages.sh" "$CHECKS/prd.sh" checks/
st_files; git add -A
# the toy's own cut: figures, one line a stage
sh checks/stages.sh counts > "$T/out" 2> "$T/err" || fail 'counts refused the toy'"'"'s own cut'
[ "$(grep -c '^stage ' "$T/out")" -eq 2 ] || fail 'the toy'"'"'s cut does not give two stage lines'
# a cut the court refuses: no figures, the refusal on standard error
st_stages 'STAGE-1 | the basics | features: FEAT-01 FEAT-02' 'split: REQ-003 -> STAGE-1'; git add -A
if sh checks/stages.sh > /dev/null 2>&1; then fail 'the court passed FEAT-03 in no stage'; fi
RC=0; sh checks/stages.sh counts > "$T/out" 2> "$T/err" || RC=$?
[ "$RC" -eq 1 ] || fail "counts exited $RC on a refused cut, not 1"
! grep -q '^stage ' "$T/out" || fail 'counts printed figures for a refused cut'
grep -q '^counts: refused — the stage cut does not hold: feature FEAT-03 (pilot) is in no stage' "$T/err" || fail 'the refusal does not name the court'"'"'s first refusal'
exit 0
