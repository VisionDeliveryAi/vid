#!/bin/sh
# Purpose: selftest case — a row spanning stages with no row: line is refused with the line to add (BL-B2 R2, F-55 cause 3). Under the
# real pre-commit hook with stub courts (fixtures/stub-courts.sh), the real checks/stages.sh, prd.sh's reading and lawfiles, on the toy
# two-stage product (fixtures/stages.sh) cut in three (REQ-003 split to a third stage, so the last stage is never the one named):
# ROW-006 derives from REQ-002 (stage 1) and REQ-004 (stage 2); with no row: line the hook's refusal and `stages.sh check --work` both
# say `add \`row: ROW-006 -> STAGE-2\` to STAGES.md, or name the stage of the step it goes to`; with that line the hook passes.
# ROW-006 marking screen S01, built in the third of four stages (`screen: S01 -> STAGE-3`, REQ-001 split to STAGE-4): the line names
# STAGE-3, and with it the hook passes. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir "$T/r"; cd "$T/r"
. "$CHECKS/selftest/fixtures/stub-courts.sh"
. "$CHECKS/selftest/fixtures/stages.sh"
fail() { echo "stages-row-line-hint: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
cp "$CHECKS/stages.sh" "$CHECKS/lawfiles" "$CHECKS/event.sh" checks/
cp "$CHECKS/prd.sh" "$T/prd-real.sh"
printf '#!/bin/sh\n# Purpose: stub court prd; the effective reading is the real one\ncase "${1:-}" in --effective|--failifs) exec sh "%s" "$@" ;; esac\n: > .ran/prd\necho "prd ok"\n' "$T/prd-real.sh" > checks/prd.sh
st_files; g add -A && g commit -qm 'the toy product and its cut' --no-verify
S1='STAGE-1 | the basics | features: FEAT-01 FEAT-02'; S2='STAGE-2 | sharing | features: FEAT-03'; S3='STAGE-3 | later | features: -'; B3='split: REQ-003 -> STAGE-3'
hook() { g add -A; sh checks/hooks/pre-commit > "$T/out" 2>&1; }
says() { grep -qF -- "$2" "$T/out" || fail "$1 does not say: $2"; }
L2='ROW-006 derives from items of stages 1,2 and no row: line places it: add `row: ROW-006 -> STAGE-2` to STAGES.md, or name the stage of the step it goes to'
# no row: line: the hook and check --work name the line to add
st_stages "$S1" "$S2" "$S3" "$B3"
if hook; then fail 'the hook passed a spanning row with no row: line'; fi; says 'the hook' "$L2"
if sh checks/stages.sh check --work > "$T/out" 2>&1; then fail 'check --work passed a spanning row with no row: line'; fi; says 'check --work' "$L2"
# the line added: the hook passes
st_stages "$S1" "$S2" "$S3" "$B3" 'row: ROW-006 -> STAGE-2'
hook || fail 'the hook refused the cut with the line it named'
g checkout -q HEAD -- . ; g reset -q
# the row's screen built in a later stage than its items: the line names that stage
sed 's#^\(ROW-006 | journey | /notes | anonymous | \)n/a#\1S01/list#' INVENTORY.md > "$T/i" && cp "$T/i" INVENTORY.md
grep -q '^ROW-006 .* S01/list |' INVENTORY.md || fail 'ROW-006 does not mark S01'
S4='STAGE-4 | last | features: -'; B4='split: REQ-001 -> STAGE-4'
st_stages "$S1" "$S2" "$S3" "$B3" "$S4" "$B4" 'screen: S01 -> STAGE-3'
if hook; then fail 'the hook passed a spanning screen row with no row: line'; fi
says 'the hook, for a screen row' 'ROW-006 derives from items of stages 1,2 and no row: line places it: add `row: ROW-006 -> STAGE-3` to STAGES.md, or name the stage of the step it goes to'
st_stages "$S1" "$S2" "$S3" "$B3" "$S4" "$B4" 'screen: S01 -> STAGE-3' 'row: ROW-006 -> STAGE-3'
hook || fail 'the hook refused the screen row placed by the line it named'
exit 0
