#!/bin/sh
# Purpose: selftest case — `close.sh owed` names no okay for a candidate about to be replaced (PD-10, F-091), on the writer's toy and the
# fake gh, GitHub auto: stage 1's full run passed, its staging okay owed; then a ticket of the stage merges: the new candidate alone is
# owed, and each line owed can be done in its order; the same with a staging run owed, and with a walk. Env: CHECKS.
set -eu
HOME=$(mktemp -d); export HOME; unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T" "$HOME"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
. "$CHECKS/selftest/fixtures/closes.sh"
fail() { echo "stage-okay-replaced: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
cl_toy; cl_c3; cs owed; ok '^okay staging 1$'
nt fix S02 ROW-001; mg 41 "$TN"; tw_hand 'row ROW-001 accepted'; fetch
cs owed; ok '^stage 1$'; cp "$T/out" "$T/o"; cs ask --stage 1; ok '^candidate 1 2$'
cp "$T/o" "$T/out"; no '^okay staging 1$'
# and no staging run: the new candidate's deploy passed, its run is owed; a merge more, and the candidate after it alone is
CN=2; K=.vid/decide/stage/1/2; X=$(cat "$K/commit"); C3N=$(sed -n "s/^issue$TAB//p" "$K/ask"); ROWS=$(awk -F'\t' '$1 == "chunk" && $2 == "p1c1" { print $4 }' "$K/ask"); cl_c3; cl_d1; cs owed; ok '^cs 1$'
cp .vid/decide/merges "$T/m0"; nt fix S02 ROW-001; mg 42 "$TN"; fetch; cs owed; ok '^stage 1$'; no '^cs 1$'
# nor a walk: that merge aside, the staging run passes and the walk is owed; with it back, the new candidate alone is
cp .vid/decide/merges "$T/m1"; cp "$T/m0" .vid/decide/merges; cl_cs; csr 1 pass; cs owed; ok '^walk 1$'; cp "$T/m1" .vid/decide/merges; cs owed; ok '^stage 1$'; no '^walk 1$'
exit 0
