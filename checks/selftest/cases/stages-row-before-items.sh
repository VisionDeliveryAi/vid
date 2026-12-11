#!/bin/sh
# Purpose: selftest case — a row: line may place a row before every item it derives from (SC-10: a row: line is a
# ratified placement, accepted, never flagged). On the toy two-stage
# product (fixtures/stages.sh, REQ-003 split to stage 2): `row: ROW-003 -> STAGE-1` (ROW-003 derives from REQ-003
# alone) passes, by the court on the index and by `check --work`, and ROW-003 takes the row: line's stage, 1
# (`stage-of ROW-003`). ROW-006 (stages 1 and 2) placed at STAGE-1, its earliest item's stage, passes; so does a
# stage-0 cut placing ROW-003 at STAGE-0 (stage 0 is fed by row: lines alone). Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/'s scripts into its scratch folder
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/stages.sh"
fail() { echo "stages-row-before-items: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
mkdir -p "$T/r/checks"; cd "$T/r"; git init -q
cp "$CHECKS/stages.sh" "$CHECKS/prd.sh" checks/
st_prd; st_inv
S1='STAGE-1 | the basics | features: FEAT-01 FEAT-02'; S2='STAGE-2 | sharing | features: FEAT-03'; B='split: REQ-003 -> STAGE-2'
# the row placed before its only item: accepted, on the index and on disk, at the row: line's stage
st_stages "$S1" "$S2" "$B" 'row: ROW-006 -> STAGE-2' 'row: ROW-003 -> STAGE-1'; git add -A
sh checks/stages.sh > "$T/out" 2>&1 || fail 'a row: line placing a row before every item it derives from was refused'
grep -q '^stages: 2 stages' "$T/out" || fail 'the court did not read the cut through'
sh checks/stages.sh check --work > "$T/out" 2>&1 || fail 'check --work refused a row: line placing a row before every item it derives from'
grep -q '^stages: 2 stages' "$T/out" || fail 'check --work did not read the cut through'
s=$(sh checks/stages.sh stage-of ROW-003 2> "$T/out") || fail 'stage-of ROW-003 failed'
[ "$s" = 1 ] || { echo "stage-of ROW-003: $s" > "$T/out"; fail 'ROW-003 does not take the row: line'"'"'s stage, 1'; }
# a spanning row placed at its earliest item's stage: not before every item, so it passes
st_stages "$S1" "$S2" "$B" 'row: ROW-006 -> STAGE-1'; git add -A
sh checks/stages.sh > "$T/out" 2>&1 || fail 'a spanning row placed at its earliest item'"'"'s stage was refused'
# stage 0 stays exempt
st_stages 'STAGE-0 | the skeleton | technical' "$S1" "$S2" "$B" 'row: ROW-006 -> STAGE-2' 'row: ROW-003 -> STAGE-0'; git add -A
sh checks/stages.sh > "$T/out" 2>&1 || fail 'a stage-0 cut placing ROW-003 at STAGE-0 was refused'
exit 0
