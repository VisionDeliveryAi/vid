#!/bin/sh
# Purpose: selftest case — a pull request's merge recorded with no evidence file at its decision's head (checks/decide.sh merged --pr), in
# GitHub auto, on the results reader's made-up reports and the fake gh. Its ticket is read from the decision itself, so an open item of
# .vid/plan/later that another ticket is asked to show makes no fix line, and no line names an empty ticket or step. Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tickets.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "merged-no-results: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
RS=$CHECKS/results.sh; DS=$CHECKS/decide.sh; rr_project; : > .vid/RUN-STATE.md; printf 'repo: owner/code\nlabels-prefix:\n' > .vid/tw/settings
git init -q --bare "$T/code.git"; gh_fake; mv "$T/bin/gh" "$T/bin/gh-fake"
cat > "$T/bin/gh" <<'G'
#!/bin/sh
case "$1 $2 ${7:-}" in 'pr view labels') echo; exit 0 ;; 'pr view body') printf 'ticket: #x\n\nDecisions: none\n'; exit 0 ;; esac
exec "$(dirname "$0")/gh-fake" "$@"
G
chmod +x "$T/bin/gh"; mkdir -p "$T/gh/issues/3/comments" "$T/gh/prs/4/comments" .vid/round .vid/plan; echo OPEN > "$T/gh/issues/3/state"
echo 3 > "$T/w/n3"; git -C "$T/w" add -A; rr_git -C "$T/w" commit -qm n3; C3=$(git -C "$T/w" rev-parse HEAD); git -C "$T/w" push -q "$T/p/.vid/code" main; h=$(printf %.12s "$C3")
A=pr-4-$h-1; rr_put "$A" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$C3")"; rr_put "$A" cases-alpha.xml "$(rr_cases $RR_ALL)"; rr_send "$A"
sh "$RS" read --ticket 3 --pr 4 --head "$C3" > /dev/null 2>&1 || fail 'the read failed'; sh "$DS" decide --ticket 3 --pr 4 --head "$C3" > "$T/out" 2>&1 || fail 'decide failed'
# ticket 3 of step S02, ticket 7 of S04; an open part of ROW-001 that S04 is to show
printf 'ROW-001 | behavior | a | b | n/a | Each search saves. Fails if (1) a search is lost | REQ-001 | origin: REQ-001 | cases: [1] two days in a row\n' > INVENTORY.md
printf 'published 3 kind=step step=S02 rows=ROW-001 at=2026-11-18T09:00:00Z\npublished 7 kind=step step=S04 rows=ROW-002 at=2026-11-18T09:00:00Z\n' > .vid/tw/log
printf 'ROW-001\t[1]\tS04\topen\ttwo days must pass\t-\n' > .vid/plan/later
rm -f ".vid/results/pr-4-$h.txt"; sh "$DS" merged --pr 4 > "$T/out" 2>&1 || fail 'the merge is not recorded'
! grep '^fix ' .vid/tw/handed > "$T/out" || fail "a fix line for another ticket's item"; [ ! -s .vid/decide/unmet ] || { cat .vid/decide/unmet > "$T/out"; fail 'an unmet record'; }
# its own request not met still makes its line, of its own ticket and step
echo 'request not met — ROW-001: no test was added since abcdefabcdef (a search lost)' >> ".vid/decide/pr-4-$h.txt"; sh "$DS" merged --pr 4 > "$T/out" 2>&1 || fail 'the merge is not recorded again'
grep -qxF "fix ROW-001 | no test shows (1) a search is lost | unmet #3 of S02, pr-4-$h | stand-in: decision" .vid/tw/handed || { grep '^fix ' .vid/tw/handed > "$T/out"; fail 'not the fix line of its own request'; }
echo 'merged-no-results: ok'
