#!/bin/sh
# Purpose: selftest case — a project that is finished counts as finished (docs/specs/FINISHED-22-SPEC.md, 2 and the whole chain). On the stages toy a requirement with no ROW row of its own is
# tested by the attack rows that protect it: green when every one is, named with or without its dash, and also through a rule it stands behind; a GAP that names the attack row when one failed
# or has no case, though another case of its file names the requirement or a second attack row is green. One with ROW rows is judged as before. Then every row kept, one signed, one requirement
# guarded by attack tests alone, two steps closed in one old line: `completion unmet=0 strict-gaps=0`, and `unmet=1` with an attack test red. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/stages.sh"
fail() { echo "finished-chain: $*" >&2; cat "$T/out" >&2 2> /dev/null; exit 1; }
st_close_repo "$T/r" > /dev/null 2>&1; rm -f STAGES.md
# REQ-004 guarded by HOS-001 and HOS-003, REQ-005 through RULE-001 by HOS-004; ROW-004 now of REQ-002, signed; no ROW-005, no ROW-006
sed -E '/^ROW-00[56] /d; /^ROW-004 /{ s/REQ-004/REQ-002/g; s#[|] tests/invariants/test_d.py.*#| owed: sign-off — the records owner · the signed form · /vid deploy gate 1 · signed 2026-12-10#; }; /^rule /s/$/ | origin: REQ-005/; s/ [|] proved-red: [0-9a-f]+//' INVENTORY.md |
  awk '{ print } /^hostility \| HOS-001 /{ a = $0; sub(/HOS-001/, "HOS-003", a); print a; sub(/HOS-003/, "HOS-004", a); sub(/protects: REQ-004/, "protects: RULE-001", a); print a }' > "$T/i"; cat "$T/i" > INVENTORY.md
sed 's/| phase: later/| phase: pilot/' PRD.md > "$T/i"; cat "$T/i" > PRD.md; printf 'def test_h3(): pass  # HOS-003 HOS-004 REQ-004\n' >> tests/invariants/test_hos1.py
g add -A; g commit -qm 'attack rows'; h=$(git rev-parse --short=12 HEAD); sed -E "s#^(.*[|] tests/invariants/test_[a-z0-9]*\.py)(.*)#\1 | proved-red: $h\2#" INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md; g commit -qam stamped; h=$(git rev-parse --short=12 HEAD)
cases() { { echo '<r>'; for x in 'a.py::t[ROW-001]' 'b.py::t[ROW-002]' 'c.py::t[ROW-003]' 'rule.py::t[RULE-001]' 'hos2.py::t[HOS-002]' 'hos1.py::t[REQ-004]'; do echo "$x passed"; done; for x in "$@"; do echo "hos1.py::t[${x%%=*}] ${x#*=}"; done; } |
  sed 's#^\([^ <]*\) \(.*\)$#<case name="tests/invariants/test_\1" status="\2" time="0.1"/>#' > ".vid/ledger-results/$h.full.xml"; echo '</r>' >> ".vid/ledger-results/$h.full.xml"; }
cov() { sh checks/coverage.sh --strict > "$T/out" 2>&1 || :; grep "^$1 " "$T/out" > "$T/l" || fail "$1 is not listed"; }
st_keep ROW-001 ROW-002 ROW-003
cases HOS-001=passed HOS-003=passed HOS-004=passed; for r in REQ-004 REQ-005; do cov $r; grep -q 'OK$' "$T/l" || fail "$r, its attack tests green"; done
cases HOS_001=passed HOS-003=passed HOS_004=passed; for r in REQ-004 REQ-005; do cov $r; grep -q 'OK$' "$T/l" || fail "$r, named with _"; done
cases HOS-001=passed HOS-003=failed HOS-004=passed; cov REQ-004; grep -q 'GAP.*HOS-003 not green' "$T/l" && ! grep -q HOS-001 "$T/l" || fail 'one attack test failed'
cases HOS-001=passed HOS-004=passed; cov REQ-004; grep -q 'GAP.*HOS-003 absent' "$T/l" || fail 'one attack test absent'
cases HOS-001=passed HOS-003=passed; cov REQ-005; grep -q 'GAP.*HOS-004 absent' "$T/l" || fail 'the one behind the rule absent'
{ sed 's/test_hos1\.py/test_HOS_001.py/' ".vid/ledger-results/$h.full.xml" | grep -v 'HOS-001\]'; } > "$T/i"; cp INVENTORY.md "$T/inv"; sed 's/test_hos1\.py/test_HOS_001.py/' "$T/inv" > INVENTORY.md; cat "$T/i" > ".vid/ledger-results/$h.full.xml"; cov REQ-004; grep -q 'HOS-001 absent' "$T/l" || fail "the attack row's name in its file's name counts as a case"; cat "$T/inv" > INVENTORY.md
# the whole chain
cases HOS-001=passed HOS-003=passed HOS-004=passed; printf 'step-closed step=S1 S2 report=%s.full.xml batch=b at=2026-12-11T00:00:00Z\n' "$h" >> .vid/metrics-events
sh checks/metrics.sh completion > "$T/out" 2>&1 || :; grep -qx 'completion unmet=0 strict-gaps=0' "$T/out" && grep -qx 'closure signed n=1 ROW-004' "$T/out" || fail 'the project is finished, and the completion does not say so'
[ "$(grep -c '^step-closed step=S2 ' .vid/metrics-events)" = 1 ] || fail 'the second step of the old line has no line of its own'
cases HOS-001=failed HOS-003=passed HOS-004=passed; sh checks/metrics.sh completion > "$T/out" 2>&1 || :; ! grep -qx 'completion unmet=0 strict-gaps=0' "$T/out" || fail 'a red attack test, and it is finished'
exit 0
