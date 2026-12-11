#!/bin/sh
# Purpose: selftest case — the analyst's brief at a step's stop (a step's convergence, R5). `decide.sh stop-brief <ticket>` is refused, exit 1,
# with no stop; after a stop (fixtures/results-reports.sh rr_hold: a row accepted at head 1 failing at head 2), it prints `brief <path>` and
# writes .vid/decide/stop/<ticket>-<head12>/brief.md (asked by the ticket or by its pull request, as the round's stopped line names it), naming the ticket, the output path analysis.md beside it, each decision with its
# evidence, the stops and the rulings, then the pass (skills/vid-accept-step/passes/stop.md) whole. Env: CHECKS.
# selftest-reads: the files skills/vid-accept-step/passes/stop.md — the pass the brief quotes
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "decide-stop-brief: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
PASS=$CHECKS/../skills/vid-accept-step/passes/stop.md; [ -d "$CHECKS/../skills" ] || { echo 'decide-stop-brief: no skills beside checks (project layout)' >&2; exit 77; }
rr_hold; rr_good; mkdir -p "$T/gh/prs/6/comments"
nh() { rr_git -C "$T/w" commit -q --allow-empty -m "$1"; X=$(git -C "$T/w" rev-parse HEAD); git -C "$T/w" push -q "$T/p/.vid/code" main; h=$(printf %s "$X" | cut -c1-12); }
d6() { sh "$RS" read --ticket 3 --pr 6 --head "$X" > /dev/null 2>&1; sh "$DS" decide --ticket 3 --pr 6 --head "$X" > "$T/out" 2>&1 || fail 'decide failed'; }
r6() { rr_put "pr-6-$h-1" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$X")"; rr_put "pr-6-$h-1" cases-alpha.xml "$(rr_cases "$@")"; rr_put "pr-6-$h-1" faults/ROW-002-T1/control.txt ROW-009; rr_put "pr-6-$h-1" faults/ROW-002-T1/cases-alpha.xml "$(rr_cases ROW-002-T1=fail:x ROW-009=pass)"; rr_send "pr-6-$h-1"; d6; }
J='ROW-002-T1=pass ROW-002-T2=pass ROW-009=pass HOS-001=pass'
rm -rf .vid/decide; nh b1; r6 ROW-001=fail:a RULE-001=pass $J; h1=$h
RC=0; sh "$DS" stop-brief 3 > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] || fail "stop-brief with no stop exited $RC"; grep -q 'has no stop' "$T/out" || fail 'the refusal does not say there is no stop'
nh b2; r6 ROW-001=fail:a RULE-001=fail:c $J; grep -q '^stopped — ' "$T/out" || fail 'the scene is wrong: no stop at head 2'
CLAUDE_PLUGIN_ROOT='' sh "$DS" stop-brief 3 > "$T/out" 2>&1 || fail 'stop-brief refused after a stop'
B=.vid/decide/stop/3-$h/brief.md; [ "$(cat "$T/out")" = "brief $B" ] || fail "its line: $(cat "$T/out")"; [ -f "$B" ] || fail 'no brief written'
CLAUDE_PLUGIN_ROOT='' sh "$DS" stop-brief 6 > "$T/out" 2>&1 && [ "$(cat "$T/out")" = "brief $B" ] || fail "stop-brief by the pull request the stopped line names: $(cat "$T/out")"
grep -qF "Write your analysis to: $PWD/.vid/decide/stop/3-$h/analysis.md" "$B" || grep -qF "Write your analysis to: .vid/decide/stop/3-$h/analysis.md" "$B" || fail 'the brief names no output path'
grep -qF '.vid/tw/out/issue-3.md' "$B" || fail 'the brief names no ticket'
grep -qF -- "- head $h1, 1 of its decisions (" "$B" && grep -qF ".vid/decide/pr-6-$h1.txt" "$B" && grep -qF ".vid/results/pr-6-$h.txt" "$B" || fail 'the brief does not name each decision and its evidence'
grep -qF '.vid/decide/stops' "$B" && grep -qF '.vid/decide/rulings' "$B" || fail 'the brief names no stops or rulings'
[ -f "$PASS" ] && tail -n "$(grep -c '' "$PASS")" "$B" | cmp -s - "$PASS" || fail 'the brief does not end with the pass whole'
exit 0
