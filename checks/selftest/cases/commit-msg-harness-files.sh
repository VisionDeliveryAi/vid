#!/bin/sh
# Purpose: selftest case — the skeleton's harness client and measure module pass commit-msg with no Tests-by: trailer
# (BL-B6 §3, B-20). They are the harness, not ledger tests, and the skeleton commits them once HEAD holds checks/, where
# the golden-path exemption no longer applies. Real commits in a temporary repository with checks/ at HEAD and the
# commit-msg hook installed: tests/invariants/harness.py and measure.py added alone, no trailer: accepted; added again
# with a ledger test beside them, no trailer: refused, naming the ledger test alone, the refusal naming the two exempt
# files. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "commit-msg-harness-files: $*" >&2; cat "$T/err" >&2 2>/dev/null; exit 1; }
cd "$T"
git init -q
mkdir -p hooks checks app tests/invariants
cp "$CHECKS/hooks/commit-msg" hooks/commit-msg && chmod +x hooks/commit-msg
git config core.hooksPath hooks
G='git -c user.email=vid@selftest -c user.name=vid'
printf '# Purpose: toy\n' > app/main.py; printf '# Purpose: toy checks\n' > checks/toy.sh
git add -A && $G commit -qm 'root

Decisions: none — nothing surprising'
git rev-parse -q --verify HEAD:checks > /dev/null || fail 'the root holds no checks/'
# 1. the harness client and the measure module alone, no trailer: accepted
printf '# Purpose: the harness client\n' > tests/invariants/harness.py
printf '# Purpose: the measure module\n' > tests/invariants/measure.py
git add tests/invariants
$G commit -qm 'skeleton: the harness

Decisions: none — nothing surprising' 2> "$T/err" || fail 'the harness client and measure module were refused'
git rm -q --cached tests/invariants/harness.py tests/invariants/measure.py
$G commit -qm 'drop the harness

Decisions: none — nothing surprising' 2> "$T/err" || fail 'the removal was refused'
R=$(git rev-parse HEAD)
# 2. the same with a ledger test beside them, no trailer: refused, naming the ledger test alone
printf '# REQ-001 ROW-001\ndef test_x():\n    assert False\n' > tests/invariants/test_x.py
git add tests/invariants
if $G commit -qm 'skeleton with a test

Decisions: none — nothing surprising' 2> "$T/err"; then fail 'a ledger test beside the harness landed with no Tests-by:'; fi
[ "$(git rev-parse HEAD)" = "$R" ] || fail 'HEAD moved'
grep -q 'no valid "Tests-by:" trailer' "$T/err" || fail 'the refusal is not the Tests-by: one'
grep -qx '    tests/invariants/test_x.py' "$T/err" || fail 'the refusal does not name the ledger test'
grep -qE '^    tests/invariants/(harness|measure)\.py$' "$T/err" && fail 'the refusal lists the harness client or the measure module'
grep -q 'harness\.\*' "$T/err" && grep -q 'measure\.\*' "$T/err" || fail 'the refusal does not name the two exempt files'
# 3. the trailer still lets the three in
$G commit -qm 'skeleton with a test

Decisions: none — nothing surprising
Tests-by: test-author 2026-12-03 skeleton' 2> "$T/err" || fail 'the valid trailer was refused'
exit 0
