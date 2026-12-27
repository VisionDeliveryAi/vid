#!/bin/sh
# Purpose: selftest case — planted faults spread over several test environments (devagent/test-manager/run.sh), on the fixture project with split: files. A list of five
# over three environments gives one report, the head report's files unchanged and a folder a fault, each fault's row failed, its control passed and named; a patch that
# does not apply and a run with no report are inconclusive, as in one environment. A report pushed while they run is not lost: the faults are added to that one.
# A list told --whole runs in one environment. Nothing is left running. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh — the script it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
R=$(cd "$CHECKS/.." && pwd -P)/devagent/test-manager/run.sh; T=$(cd "$(mktemp -d)" && pwd -P); D=''
# what the case started is stopped by its recorded id alone
trap 'for d in "$T"/work/runs/2*/; do [ ! -f "$d/pid" ] || [ -f "$d/exit" ] || kill "$(cat "$d/pid")" 2>/dev/null || true; done; for p in $(cat "$T"/up/* 2>/dev/null || true); do kill "$p" 2>/dev/null || true; done; sleep 3; rm -rf "$T"' EXIT
DEVAGENT_ENVIRONMENTS=$T/slots; export DEVAGENT_ENVIRONMENTS
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "run-split-faults: $*" >&2; cat "$T/out" "$T/envs" "$D/log" >&2 2>/dev/null || true; exit 1; }
sp_project; sp_split; cd "$T"; S=$T/work/split.txt; O="git -C $T/origin.git"; H=$(printf %.12s "$SP_C"); Q='ROW-021|ROW-022|ROW-023|ROW-005|ROW-001'
until_() { i=0; until eval "$2"; do i=$((i + 1)); [ "$i" -le "$1" ] || fail "$3"; sleep 1; done; }
ids() { grep '^up ' envs 2>/dev/null | cut -d' ' -f2 | sort -u | wc -l | tr -d ' '; }; show() { $O show "vid-results/$1:$1/$2" 2>/dev/null; }
echo 'grep -q good product.txt || { echo "ROW: saw bad"; r=1; }' > do-ROW-021-two; cp do-ROW-021-two do-ROW-022-one
RC=0; sh "$R" run --setup "$S" --commit "$SP_C" --ask "pr-1-$H" --select "$Q" --engines alpha > out 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the head run ($RC)"
(cd dev && echo bad > product.txt && git diff > "$T/work/p.patch" && git checkout -q product.txt); printf 'diff --git a/n.txt b/n.txt\n--- a/n.txt\n+++ b/n.txt\n@@ -1 +1 @@\n-a\n+b\n' > work/no.patch
{ printf 'ROW-021\tp.patch\tROW-001\tROW-021|ROW-001\nROW-022\tp.patch\tROW-023\tROW-022|ROW-023\nROW-005\tp.patch\tROW-001\tROW-005|ROW-001\n'; printf 'ROW-004\tno.patch\tROW-001\tROW-001\nROW-006\tp.patch\tnone\tnoreport\n'; } > work/list
# each of the first faults holds its environment until the case lets it go
echo 'i=0; until [ -f "$SP_T/free" ] || [ $i -ge 55 ]; do sleep 1; i=$((i + 1)); done' > hold; { cat hold; } > do-ROW-021-one; { cat hold; echo 'grep -q good product.txt || r=1'; } > do-ROW-022-one
rm -f envs; D=$(sh "$R" start --setup "$S" --commit "$SP_C" --ask "pr-1-$H" --faults "$T/work/list"); until_ 90 '[ "$(ids)" = 3 ]' 'the faults were not spread'
git clone -q -b "vid-results/pr-1-$H-1" origin.git r2; ( cd r2 && git mv "pr-1-$H-1" "pr-1-$H-2" && echo 'stand-in: mail — a fake — the real service' >> "pr-1-$H-2/results.txt" && git add -A && sp_git commit -qm two && git push -q origin "HEAD:refs/heads/vid-results/pr-1-$H-2" )
: > free; RC=0; sh "$R" wait "$D" > out 2>&1 || RC=$?; I=pr-1-$H-3; [ "$RC" = 0 ] && show "$I" results.txt > r3 || fail "the fault run ($RC)"
grep -q '^stand-in: mail' r3 || fail 'the report pushed meanwhile is lost'; [ "$($O rev-parse "vid-results/pr-1-$H-2:pr-1-$H-2/cases-alpha.xml")" = "$($O rev-parse "vid-results/$I:$I/cases-alpha.xml")" ] || fail "the head report's cases changed"
[ "$($O ls-tree --name-only "vid-results/$I:$I/faults" | tr '\n' ' ')" = 'ROW-004 ROW-005 ROW-006 ROW-021 ROW-022 ' ] || fail "the folders: $($O ls-tree --name-only "vid-results/$I:$I/faults")"
for x in 'ROW-021 ROW-021-two ROW-001 ROW-001-home' 'ROW-022 ROW-022-one ROW-023 ROW-023-one' 'ROW-005 ROW-005-value ROW-001 ROW-001-home'; do set -- $x; show "$I" "faults/$1/cases-alpha.xml" > c; grep -q "name=\"$2\" time=\"[0-9]*\"><failure" c && grep -q "name=\"$4\" time=\"[0-9]*\"/>" c && [ "$(show "$I" "faults/$1/control.txt")" = "$3" ] || fail "the fault $1"; done
show "$I" faults/ROW-004/inconclusive.txt | grep -q 'did not apply' && show "$I" faults/ROW-006/inconclusive.txt | grep -q '^no results report: alpha wrote none, twice$' || fail 'what could not run is not inconclusive'
! show "$I" faults/ROW-006/cases-alpha.xml > /dev/null || fail 'an inconclusive fault has cases'
grep -q '^ran: .* at once, 3 environments; .*(longest: fault ROW-' out && [ "$(grep -c '^fault ROW-' out)" = 5 ] && grep -qx 'leftovers: none' out || fail 'the result'; [ -z "$(ls up | grep -v '\.was$' || true)" ] || fail 'a product is left up'
rm -f envs; RC=0; sh "$R" run --setup "$S" --commit "$SP_C" --ask "pr-1-$H" --faults "$T/work/list" --whole > out 2>&1 || RC=$?; [ "$RC" = 0 ] && [ "$(ids)" = 1 ] || fail "--whole, faults: exit $RC, $(ids) environments"
echo 'run-split-faults: ok'
