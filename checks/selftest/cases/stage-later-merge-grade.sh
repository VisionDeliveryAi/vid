#!/bin/sh
# Purpose: selftest case — a merge of a later stage that a stage's candidate does not hold does not keep the stage from closing
# (PD-3), checks/close.sh on the writer's toy and the fake gh, GitHub auto. Stage 1's candidate has its full run, its
# grade, its deploy and its staging run passed; then a step of stage 2 whose row also cites a requirement of stage 1 merges. No new
# candidate of stage 1 is due for it, so the close's conditions name no requirement `graded before a merge that touched it`. A merge of
# stage 1's own row the candidate does not hold still does, and then a new candidate is due. Env: CHECKS.
set -eu
HOME=$(mktemp -d); export HOME; unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T" "$HOME"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
. "$CHECKS/selftest/fixtures/closes.sh"
fail() { echo "stage-later-merge-grade: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
CL_NOASK=1; cl_toy
sed '/^ROW-017 /s/| REQ-003 |/| REQ-003, REQ-001 |/' INVENTORY.md > "$T/i"; ! cmp -s "$T/i" INVENTORY.md || fail 'the toy has no such row: nothing is proved'
cat "$T/i" > INVENTORY.md; git add INVENTORY.md; git -c user.name=a -c user.email=a@b commit -q --no-verify -m 'a row of stage 2 cites REQ-001 too'
cl_ask; cl_c3; ok '^stage-c3 1 passed$'; cl_d1; cl_cs; csr 1 pass; ok '^stage-cs 1 passed$'
T3='graded before a merge that touched it'
cs conds 1; no "$T3"; cp "$T/out" "$T/c0"
# stage 2's step merges: the candidate does not hold it, and no candidate of stage 1 comes for it
nt step S05 ROW-017; mg 40 "$TN"; tw_hand 'row ROW-017 accepted'; fetch
cs owed; no '^stage 1$'
cs conds 1; no "$T3"; cmp -s "$T/out" "$T/c0" || fail "stage 2's merge changed what stage 1's close lacks"
# stage 1's own row merges again: its requirement is graded no more at this candidate, and a new candidate is due
nt fix S02 ROW-001; mg 41 "$TN"; fetch; cs conds 1; ok "^3 REQ-001 $T3\$"; cs owed; ok '^stage 1$'
exit 0
