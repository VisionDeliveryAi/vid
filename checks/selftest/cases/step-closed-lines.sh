#!/bin/sh
# Purpose: selftest case — each step closed in one batch has its own line (docs/specs/FINISHED-22-SPEC.md, 3). A claim over a batch of two steps writes `step-closed` once for S1 and once for S2,
# with one report and batch. An old line `step=S1 S2 …`, with a batch or without, is mended where metrics.sh next reads the closes: step-state holds both kept, the missing line is appended
# with the old line's report, batch and time, once however often it is read; a step started or resumed after the old line gets none, and the old line stays.
# In the same run a row a person has signed stands apart in progress.sh's lines, with the rows of a deploy and of later, and is not blocked (FINISHED-22, 1). Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'set +e; rm -rf "$T" 2> /dev/null' EXIT
. "$CHECKS/selftest/fixtures/gated-run.sh"
. "$CHECKS/selftest/fixtures/plan-run.sh"
. "$CHECKS/selftest/fixtures/batch.sh"
fail() { echo "step-closed-lines: $*" >&2; cat "$T/out" >&2 2> /dev/null; tail -n 8 .vid/metrics-events >&2; exit 1; }
E=.vid/metrics-events; batch_repo "$T/repo"; grep -v '^step-closed' $E > "$T/ev"; cp "$T/ev" $E
H=$(git rev-parse --short=12 HEAD); P=$H.run-20260101T000000Z-1.checkpoint.xml
RCPT_KIND=checkpoint rcpt "$P" HEAD inline ROW-001=passed ROW-002=passed ROW-003=passed ROW-004=passed
groups "$T/p1" 1 2 3 4; : > "$T/p2"
batch --steps 'S1 S2' || { cp "$T/req" "$T/out"; fail 'the batch was refused'; }; bwait || { cp "$T/wait" "$T/out"; fail 'the batch did not end green'; }
sh checks/metrics.sh claim --batch "$TK" > "$T/out" 2>&1 || fail 'the claim was refused'
for s in S1 S2; do [ "$(grep -c "^step-closed step=$s report=[^ ]* batch=$TK at=" $E)" = 1 ] || fail "no line of its own for $s"; done
[ "$(grep '^step-closed' $E | cut -d' ' -f3- | sort -u | wc -l | tr -d ' ')" = 1 ] || fail 'the two lines differ in more than the step'
R=$(sed -n 's/^step-closed step=S1 report=\([^ ]*\) .*/\1/p' $E); O="report=$R batch=$TK at=2026-12-11T00:00:00Z"; grep -v '^step-closed' $E > "$T/ev"
n() { grep -cxF "$1" $E || :; }
read_() { sh checks/metrics.sh step-state --all > "$T/out" 2>&1 || :; sh checks/metrics.sh step-state --all > /dev/null 2>&1 || :; }
for o in "$O" "${O%% *} at=2026-12-11T00:00:00Z"; do { cat "$T/ev"; echo "step-closed step=S1 S2 $o"; } > $E; read_
  [ "$(n "step-closed step=S2 $o")" = 1 ] && [ "$(n "step-closed step=S1 S2 $o")" = 1 ] && [ "$(grep -c '^step-closed' $E)" = 2 ] || fail "the old line is not mended once: $o"; done
for w in start resumed closed; do { cat "$T/ev"; echo "step-closed step=S1 S2 $O"; echo "step-$w step=S2 report=x plan=p at=2026-12-12T00:00:00Z"; } > $E; read_; [ "$(n "step-closed step=S2 $O")" = 0 ] || fail "S2 has a later step-$w, and is closed again"; done
cp "$T/ev" $E; cp "$CHECKS/inventory.sh" checks/; sed '/^ROW-004 /s#| tests/invariants/test_s2.py.*#| owed: sign-off — the records owner · the signed form · stage 1 · signed 2026-12-10#' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md; commit_all signed
sh checks/progress.sh > "$T/out" 2>&1 || :; grep -q 'Apart: 0 checked at deploy, 0 later, 1 signed' "$T/out" && ! grep -q 'blocked' "$T/out" || fail 'the progress'
# breadth first, both rows of a hardening step not done, one of them signed: one row of debt, and one in hardening
{ echo 'strategy: breadth-first'; cat .vid/RUN-STATE.md; } > "$T/i"; cat "$T/i" > .vid/RUN-STATE.md; plan 'step S1 | name: first | modules: app/s1 | builds-on: - | rows: ROW-001 ROW-002' 'step S2 | name: second | modules: app/s2 | builds-on: S1 | kind: hardening | rows: ROW-003 ROW-004' "shared: $PLANS_SHARED"; grep -v '^step-closed step=S2' $E > "$T/i"; cat "$T/i" > $E
sh checks/progress.sh > "$T/out" 2>&1 || :; grep -q 'in hardening, not done 1 ' "$T/out" && ! grep -q '2 rows in 1 steps' "$T/out" || fail 'the signed row is a debt of its hardening step'
exit 0
