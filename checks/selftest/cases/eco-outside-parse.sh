#!/bin/sh
# Purpose: selftest case — EC-4.1, the outside: line in the vid-stages block (docs/specs/ECOSYSTEM.md, eco-outside-parse).
# On the toy two-stage product (fixtures/stages.sh) under the real pre-commit hook with stub courts (fixtures/stub-courts.sh)
# and the real stages.sh, prd.sh's effective reading, lawfiles, ecosystem.sh and lib.sh: both forms land, `outside: STAGE-1
# needs I-07 v1 published — <cite>` and `outside: STAGE-2 needs gate orders/G-1 met — <cite>`; refused by=stages, each with
# its STAGES.md line: a bad form (no version; a gate with no system; no cite) and a stage the block does not hold. The stage
# court's other rules are unchanged (a feature in no stage is still refused beside a good outside: line), and
# `stages.sh check --work` reads the same. Made-up data only. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir "$T/r"; cd "$T/r"
. "$CHECKS/selftest/fixtures/stub-courts.sh"
. "$CHECKS/selftest/fixtures/stages.sh"
fail() { echo "eco-outside-parse: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
cp "$CHECKS/stages.sh" "$CHECKS/lawfiles" "$CHECKS/event.sh" "$CHECKS/ecosystem.sh" "$CHECKS/lib.sh" checks/
cp "$CHECKS/prd.sh" "$T/prd-real.sh"
printf '#!/bin/sh\n# Purpose: stub court prd; the effective reading is the real one\ncase "${1:-}" in --effective|--failifs) exec sh "%s" "$@" ;; esac\n: > .ran/prd\necho "prd ok"\n' "$T/prd-real.sh" > checks/prd.sh
st_files; g add -A && g commit -qm 'the toy product and its cut' --no-verify
C='https://github.com/acme-eco/hub/blob/0123456789abcdef0123456789abcdef01234567/interfaces/I-07/interface.md'
G='https://github.com/acme-eco/hub/blob/0123456789abcdef0123456789abcdef01234567/systems/orders/system.md'
S1='STAGE-1 | the basics | features: FEAT-01 FEAT-02'; S2='STAGE-2 | sharing | features: FEAT-03'; B='split: REQ-003 -> STAGE-2'; R='row: ROW-006 -> STAGE-2'
O1="outside: STAGE-1 needs I-07 v1 published — $C"; O2="outside: STAGE-2 needs gate orders/G-1 met — $G"
hook() { g add -A; sh checks/hooks/pre-commit > "$T/out" 2>&1; }
st_stages "$S1" "$S2" "$B" "$R" "$O1" "$O2"
hook || fail 'both forms of the outside: line were refused'
sh checks/stages.sh check --work > "$T/out" 2>&1 || fail 'check --work refused both forms'
g commit -qm 'the outside: lines' --no-verify
bad() { # <what> <STAGES.md line> <why fragment>; STAGES.md already rewritten
  if hook; then fail "$1: passed"; fi
  grep -qF -- "STAGES.md:$2 — " "$T/out" || fail "$1: no refusal names STAGES.md:$2"
  grep -qF -- "$3" "$T/out" || fail "$1: the refusal does not say '$3'"
  grep -q 'refused by: .*stages' "$T/out" || fail "$1: not refused by stages"
  if sh checks/stages.sh check --work > "$T/out" 2>&1; then fail "$1: check --work passed"; fi
  g checkout -q HEAD -- . ; g reset -q; }
# STAGES.md: 1 # Stages, 2 blank, 3 the fence, then the block's lines from 4
st_stages "$S1" "$S2" "$B" "$R" "outside: STAGE-1 needs I-07 published — $C" "$O2"
bad 'no version' 8 'outside: is neither STAGE-n needs <id> v<n> published nor STAGE-n needs gate <system>/<id> met'
st_stages "$S1" "$S2" "$B" "$R" "$O1" "outside: STAGE-2 needs gate G-1 met — $G"
bad 'a gate with no system' 9 'outside: is neither'
st_stages "$S1" "$S2" "$B" "$R" 'outside: STAGE-1 needs I-07 v1 published' "$O2"
bad 'no cite' 8 'has no " — <cite>"'
st_stages "$S1" "$S2" "$B" "$R" "$O1" "outside: STAGE-3 needs gate orders/G-1 met — $G"
bad 'a missing stage' 9 'STAGE-3 is no stage of the vid-stages block'
# the stage court's other rules, unchanged
st_stages "$S1" 'STAGE-2 | sharing | features: FEAT-01' "$B" "$R" "$O1" "$O2"
if hook; then fail 'a feature in no stage passed beside a good outside: line'; fi
grep -qF 'feature FEAT-03 (pilot) is in no stage' "$T/out" || fail 'the stage court no longer refuses a feature in no stage'
grep -q 'outside:' "$T/out" && fail 'a good outside: line was refused'
exit 0
