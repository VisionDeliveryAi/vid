#!/bin/sh
# Purpose: selftest case — a row a named person has signed is paid, everywhere (docs/specs/FINISHED-22-SPEC.md, 1). On the stages toy, grammar 0.9.3, ROW-004 is signed (`owed: sign-off —
# … · signed <date>`) and ROW-005 waits for its signature: the state `signed`; the closure and the headline name ROW-004 apart and no reader calls it unmet, red, kept or to be
# graded; ROW-005 alone is unfinished; the stage's close wants no test and no verdict of ROW-004, and its rows kept leave it out; the production check asks it for neither. A requirement
# whose rows are a signed and a deploy-owed one is no gap, with a signed and an unsigned one it is. With no signed row the closure is its five lines and the headline as before. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/stages.sh"
fail() { echo "signed-row: $*" >&2; cat "$T/out" >&2 2> /dev/null; exit 1; }
put() { sed "/^$1 |/ s#| [a-z][^|]*/test_[a-z]*\.py.*#| $2#; /^$1 |/ s#| owed: .*#| $2#" INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md; grep -qF "| $2" INVENTORY.md || fail "the toy did not take $1"; }
U='owed: sign-off — the records owner · the signed form · stage 2'; S="$U · signed 2026-12-10"
st_close_repo "$T/r" > /dev/null 2>&1; cp "$CHECKS/evidence.sh" "$CHECKS/brief.sh" checks/
sh checks/metrics.sh closure > "$T/out" 2>&1; [ "$(grep -c '^closure ' "$T/out")" = 5 ] || fail 'with no signed row the closure is not its five lines'
put ROW-004 "$S"; put ROW-005 "$U"; g add -A; g commit -qm 'one signed, one not'
st_rcpt; st_keep ROW-001 ROW-002 ROW-003 ROW-006
sh checks/metrics.sh row-state --table > "$T/out"; awk -F'\t' '$1 == "ROW-004" && $2 == "signed"' "$T/out" | grep -q . || fail 'the state of the signed row'; awk -F'\t' '$1 == "ROW-005" && $2 == "owed"' "$T/out" | grep -q . || fail 'the unsigned one is not owed'
sh checks/metrics.sh row-state ROW-004 REQ-004 > "$T/out" 2>&1; grep -q '^ROW-004: owed: sign-off .* signed 2026-12-10$' "$T/out" && grep '^REQ-004:' "$T/out" | grep -q 'signed 1' || fail 'row-state'
sh checks/metrics.sh closure > "$T/out"; grep -qx 'closure unfinished-implementation n=1 ROW-005' "$T/out" && grep -qx 'closure signed n=1 ROW-004' "$T/out" || fail 'the closure'
sh checks/metrics.sh > "$T/out" 2>&1; grep '^rows: kept 4 ' "$T/out" | grep -q 'owed 1 · deploy-owed 0 · signed 1 (unmet 1;' || fail 'the headline'
# the completion: the unsigned one alone, nothing to confirm on the signed one
cp .vid/metrics-events "$T/ev"; for r in ROW-004 ROW-005; do echo "law-changed row=$r sha=$(git rev-parse --short=12 HEAD) item=REQ-004 at=2026-12-11T00:00:00Z"; done >> .vid/metrics-events
sh checks/metrics.sh completion > "$T/out" 2>&1 || :; grep -q '^completion unmet=1 ' "$T/out" && ! grep -v '^closure signed' "$T/out" | grep -q ROW-004 || fail 'the completion'; cp "$T/ev" .vid/metrics-events
# the stage's close
sh checks/metrics.sh stage-close --stage 2 > "$T/out" 2>&1; ! grep -q ROW-004 "$T/out" || fail 'the close asks for the signed row'
# a signed row beside a deploy-owed one, and beside an unsigned one
cov() { sh checks/coverage.sh --strict > "$T/out" 2>&1 || :; grep '^REQ-004 ' "$T/out"; }
sed '/^ROW-006 /d' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md; cov | grep -q 'SIGNED (ROW-004)' || fail 'a requirement whose only row is signed'
cp INVENTORY.md "$T/keep"; for w in "owed: paid by /vid deploy gate 1 — a restored backup" "$U"; do
  awk -v w="$w" '{ print } /^ROW-004 / { print "ROW-007 | behavior | REQ-004 | n/a | n/a | the rest | REQ-004 | " w }' "$T/keep" > INVENTORY.md
  case "$w" in *gate*) cov | grep -q 'SIGNED (ROW-004) · the rest DEPLOY-OWED' && ! cov | grep -q GAP ;; *) cov | grep -q GAP ;; esac || fail "ROW-004 signed beside: $w"; done
cp "$T/keep" INVENTORY.md
# the production check, without stages: neither unmet nor to be graded, and its verdict is never asked, though no verdict stands
put ROW-005 "tests/invariants/test_e.py | $(sed -n 's/^ROW-001 .*\(proved-red: [0-9a-f]*\).*/\1/p' INVENTORY.md)"; g rm -q STAGES.md; g add -A; g commit -qm 'one stage'; st_rcpt; st_keep ROW-001 ROW-002 ROW-003 ROW-005
sh checks/metrics.sh deploy-check --target staging --record > "$T/out" 2>&1; grep -q '^deploy-check staging ready' "$T/out" && ! grep -q ROW-004 "$T/out" || fail 'the staging check'
sed '/^ROW-004 /s/2026-12-10/2026-12-11/' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md; g commit -qam 'the signature set right'; st_rcpt
c=$(git rev-parse --short=12 HEAD); printf 'deploy-gate gate=2 state=start candidate=%s env=staging at=2026-10-20T10:00:00Z\ndeploy-gate gate=2 state=end result=pass at=2026-10-20T10:00:01Z\n' "$c" >> .vid/metrics-events
sh checks/metrics.sh deploy-check --target production > "$T/out" 2>&1; grep -qx 'deploy-check production ready' "$T/out" && ! grep -q ROW-004 "$T/out" || fail 'the production check'
exit 0
