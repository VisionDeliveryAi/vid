#!/bin/sh
# Purpose: selftest case — a held row's severity and the follow-up (a step's convergence, R6, R7). On the results reader's made-up reports
# (fixtures/results-reports.sh), ticket 3 of step S01: on one pull request ROW-001 held for a product failure reads `severity: medium`;
# then, from an empty record, ROW-001 held for an inconclusive fault (evidence missing) reads `severity: low` and
# offers `(e) a follow-up`, which `list` gives as an answer; `answer Q<n> e "<words>"` rules it a known limit and prints the door line of a
# new row for its promise, into step S01, sent in its follow-up ticket after #3. A finding of ticket 3 ruled `row` prints its door line naming the step too. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "queue-held-followup: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
RS=$CHECKS/results.sh; DS=$CHECKS/decide.sh; QS=$CHECKS/queue.sh; rr_project; echo 'answers: auto 2026-11-01T00:00:00Z' > .vid/RUN-STATE.md
printf 'repo: owner/code\nlabels-prefix:\n' > .vid/tw/settings; printf 'published 3 kind=step step=S01 rows=ROW-001 at=2026-11-01T00:00:00Z\n' > .vid/tw/log
git init -q --bare "$T/code.git"; gh_fake; mv "$T/bin/gh" "$T/bin/gh-fake"
cat > "$T/bin/gh" <<'G'
#!/bin/sh
case "$1 $2 ${7:-}" in 'pr view labels') echo; exit 0 ;; 'pr view body') printf 'ticket: #x\n\nDecisions: none\n'; exit 0 ;; esac
exec "$(dirname "$0")/gh-fake" "$@"
G
chmod +x "$T/bin/gh"; mkdir -p "$T/gh/issues/3/comments" "$T/gh/prs/4/comments" "$T/gh/prs/6/comments" .vid/round; echo OPEN > "$T/gh/issues/3/state"
for n in 3 4 5 6; do echo "$n" > "$T/w/n$n"; git -C "$T/w" add -A; rr_git -C "$T/w" commit -qm "n$n"; eval "C$n=\$(git -C \"\$T/w\" rev-parse HEAD)"; done; git -C "$T/w" push -q "$T/p/.vid/code" main
# rep <pull request> <commit> <attempt> inc|fail: a head report, ROW-001's fault inconclusive, or ROW-001 failing
rep() { h=$(printf %s "$2" | cut -c1-12); A=pr-$1-$h-$3; rr_put "$A" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$2")"
  case $4 in inc) rr_put "$A" cases-alpha.xml "$(rr_cases $RR_ALL)"; rr_put "$A" faults/ROW-001/inconclusive.txt 'it would not plant' ;; fail) rr_put "$A" cases-alpha.xml "$(rr_cases ROW-001=fail:a ROW-002-T1=pass ROW-002-T2=pass HOS-001=pass RULE-001=pass ROW-009=pass)" ;; esac; rr_send "$A"; }
dc() { sh "$RS" read --ticket 3 --pr "$1" --head "$2" > /dev/null 2>&1; sh "$DS" decide --ticket 3 --pr "$1" --head "$2" > "$T/out" 2>&1 || fail 'decide failed'; }
rd() { printf '%s\n' "$@" | tr '|' '\t' > .vid/round/read; }
ql() { sh "$QS" list > "$T/ql" 2> "$T/out" || fail 'queue list failed'; }
# held for a product failure: medium
h=$(printf %s "$C5" | cut -c1-12); rep 6 "$C5" 1 fail; dc 6 "$C5"; h=$(printf %s "$C6" | cut -c1-12); rep 6 "$C6" 1 fail; dc 6 "$C6"; grep -q '^ROW-001 held' "$T/out" || fail 'the scene is wrong: ROW-001 is not held on #6'
rd "open|6|3|$C6|false|||||"; ql; L=$(awk -F'\t' '$2 == "held:ROW-001"' "$T/ql"); printf '%s\n' "$L" | grep -q ' · severity: medium · how far? ' || { cp "$T/ql" "$T/out"; fail "the product failure's held line has no medium severity: $L"; }
rm -rf .vid/decide
# held for an inconclusive fault: low; e offered and taken
h=$(printf %s "$C3" | cut -c1-12); rr_put "grade-pr-4-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\nROW-001 kept — seen\nfinding: bug medium — a stray route — the menu — open it' "$C3")"; rr_send "grade-pr-4-$h-1"
rep 4 "$C3" 1 inc; dc 4 "$C3"; rep 4 "$C3" 2 inc; dc 4 "$C3"; grep -q '^ROW-001 held' "$T/out" || fail 'the scene is wrong: ROW-001 is not held'
rd "open|4|3|$C3|false|||||"; ql; L=$(awk -F'\t' '$2 == "held:ROW-001"' "$T/ql"); Q=$(printf '%s\n' "$L" | cut -f1); [ -n "$Q" ] || { cp "$T/ql" "$T/out"; fail 'no Q line for the held row'; }
printf '%s\n' "$L" | grep -q ' · severity: low · how far? ' || fail "the held line has no low severity: $L"
printf '%s\n' "$L" | grep -q '(d) amend (e) a follow-up · recommended: ' || fail "the held line offers no follow-up: $L"
[ "$(printf '%s\n' "$L" | cut -f3)" = 'a | b <N> | c | d | e "<words>"' ] || fail "list does not give e: $(printf '%s\n' "$L" | cut -f3)"
# an answer not the owner's says whose it is, in its door line (each tried on a copy of the records)
cp -R .vid "$T/vid0"; for x in e d; do ! sh "$QS" answer "$Q" --by delegate $x 'carry it' > "$T/out" 2>&1 && grep -q 'changes a test or adds one' "$T/out" || fail "a test was changed or added in the owner's place: $x"; done
for x in 'RM|ViD, by the spec' 'stand-in|a stand-in'; do
  sh "$QS" answer "$Q" --by "${x%%|*}" e 'carry it' > "$T/out" 2>&1 || fail "e --by ${x%%|*} was refused"
  grep -q "^door: .* known limit of its ticket (${x#*|}: carry it)" "$T/out" || fail "the follow-up's door line does not say who answered: ${x#*|}"; rm -rf .vid; cp -R "$T/vid0" .vid
  sh "$QS" answer "$Q" --by "${x%%|*}" d 'say it so' > "$T/out" 2>&1 || fail "d --by ${x%%|*} was refused"
  grep -qx "door: /vid fix — amend ROW-001 (${x#*|}): say it so" "$T/out" || fail "the amendment's door line does not say who answered: ${x#*|}"; rm -rf .vid; cp -R "$T/vid0" .vid; done
sh "$QS" answer "$Q" e 'carry it to the next ticket' > "$T/out" 2>&1 || fail 'the answer e was refused'
grep -qx "door: /vid fix — a follow-up of ROW-001: a new row for its promise, ROW-001 now a known limit of its ticket (the owner: carry it to the next ticket) · into step S01, sent in its follow-up ticket after #3" "$T/out" || fail 'no follow-up door line naming the step'
awk -F'\t' '$1 == "ROW-001" && $2 == "known limit"' .vid/decide/state | grep -q . || fail "e did not rule ROW-001 a known limit: $(grep '^ROW-001' .vid/decide/state)"
awk -F'\t' -v q="held:ROW-001" '$2 == q && $3 == "e"' .vid/decide/queue/answers | grep -q . || fail 'the answer e is not on record'
# a finding of ticket 3 ruled row: its door line names the step
ql; F=$(awk -F'\t' '$2 == "findings:3" { print $1 }' "$T/ql"); [ -n "$F" ] || { cp "$T/ql" "$T/out"; fail 'the scene is wrong: no findings line for ticket 3'; }
sh "$QS" answer "$F" 1 row 'make it a row' > "$T/out" 2>&1 || fail 'the finding ruled row was refused'
grep -q '^door: /vid fix — a new row for the finding of #3: .* · into step S01, sent in its follow-up ticket after #3$' "$T/out" || fail 'the finding door line does not name the step'
exit 0
