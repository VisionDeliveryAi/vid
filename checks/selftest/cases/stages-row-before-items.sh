#!/bin/sh
# Purpose: selftest case — a row: line may not place a row before every item it derives from. On the toy two-stage
# product (fixtures/stages.sh, REQ-003 split to stage 2): `row: ROW-003 -> STAGE-1` (ROW-003 derives from REQ-003 alone)
# is refused, by the court on the index and by `check --work`, naming the line and the earliest stage
# (`row: ROW-003 -> STAGE-1 places it before every item it derives from (the earliest: STAGE-2)`). ROW-006 (stages 1 and
# 2) placed at STAGE-1, its earliest item's stage, passes; so does a stage-0 cut placing ROW-003 at STAGE-0 (stage 0 is
# fed by row: lines alone). Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/'s scripts into its scratch folder
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/stages.sh"
fail() { echo "stages-row-before-items: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
mkdir -p "$T/r/checks"; cd "$T/r"; git init -q
cp "$CHECKS/stages.sh" "$CHECKS/prd.sh" checks/
st_prd; st_inv
S1='STAGE-1 | the basics | features: FEAT-01 FEAT-02'; S2='STAGE-2 | sharing | features: FEAT-03'; B='split: REQ-003 -> STAGE-2'
L='row: ROW-003 -> STAGE-1 places it before every item it derives from (the earliest: STAGE-2)'
# the row placed before its only item: refused, on the index and on disk
st_stages "$S1" "$S2" "$B" 'row: ROW-006 -> STAGE-2' 'row: ROW-003 -> STAGE-1'; git add -A
if sh checks/stages.sh > "$T/out" 2>&1; then fail 'a row placed before every item it derives from passed'; fi
grep -qF -- "$L" "$T/out" || fail "the refusal does not say: $L"
if sh checks/stages.sh check --work > "$T/out" 2>&1; then fail 'check --work passed a row placed before every item it derives from'; fi
grep -qF -- "$L" "$T/out" || fail "check --work does not say: $L"
# a spanning row placed at its earliest item's stage: not before every item, so it passes
st_stages "$S1" "$S2" "$B" 'row: ROW-006 -> STAGE-1'; git add -A
sh checks/stages.sh > "$T/out" 2>&1 || fail 'a spanning row placed at its earliest item'"'"'s stage was refused'
# stage 0 stays exempt
st_stages 'STAGE-0 | the skeleton | technical' "$S1" "$S2" "$B" 'row: ROW-006 -> STAGE-2' 'row: ROW-003 -> STAGE-0'; git add -A
sh checks/stages.sh > "$T/out" 2>&1 || fail 'a stage-0 cut placing ROW-003 at STAGE-0 was refused'
exit 0
