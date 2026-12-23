#!/bin/sh
# Purpose: selftest case — who reads a refusal's ` — also: ` segment (the testing strategy, amendment 1, part S). In GitHub auto, on the
# results reader's made-up reports and the fake gh: the posted decision, which the fixer's job note quotes, holds the text whole; the row's
# record (.vid/decide/rows/<row>.txt), the owner's held line and the again key read today's text, the segment cut, so a reason given only
# there makes no repeat of its own and one given twice under it still does; a weak-test line keeps its siblings and gets no segment; the
# handed record's word is as without it. Each decision posted keeps
# its word in .vid/decide/asks: refused for missing proof alone, or for something else, a question or a stopped step among them. A regression row, and in GitHub manual (fixtures/ask-pull.sh) a row with missing proof, get none. Env: CHECKS.
# selftest-limit: 900 s — three decisions on the reports' toy, then one in GitHub manual on the fake gh
set -eu
unset VID_CALLER 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T0:?}"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"; T=$T0/auto; mkdir -p "$T"
. "$CHECKS/selftest/fixtures/tickets.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
MODE=auto; fail() { echo "decide-also-readers ($MODE): $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
RS=$CHECKS/results.sh; DS=$CHECKS/decide.sh; rr_project; : > .vid/RUN-STATE.md; printf 'repo: owner/code\nlabels-prefix:\n' > .vid/tw/settings
git init -q --bare "$T/code.git"; gh_fake; mv "$T/bin/gh" "$T/bin/gh-fake"
# the pull request's labels: none, or the file $T/lab's (blocked: the ticket held by an open question)
cat > "$T/bin/gh" <<'G'
#!/bin/sh
case "$1 $2 ${7:-}" in 'pr view labels') cat "$(dirname "$0")/../lab" 2>/dev/null || echo; exit 0 ;; 'pr view body') printf 'ticket: #x\n\nDecisions: none\n'; exit 0 ;; esac
exec "$(dirname "$0")/gh-fake" "$@"
G
chmod +x "$T/bin/gh"; mkdir -p "$T/gh/issues/3/comments" "$T/gh/prs/4/comments" .vid/round; echo OPEN > "$T/gh/issues/3/state"
for n in 3 4 5 6; do echo "$n" > "$T/w/n$n"; git -C "$T/w" add -A; rr_git -C "$T/w" commit -qm "n$n"; eval "C$n=\$(git -C \"\$T/w\" rev-parse HEAD)"; done; git -C "$T/w" push -q "$T/p/.vid/code" main
ALL='ROW-001=pass ROW-002-T1=pass ROW-002-T2=pass HOS-001=pass RULE-001=pass ROW-009=pass'
rep() { h=$(printf %s "$1" | cut -c1-12); A=pr-4-$h-1; rr_put "$A" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$1")"; shift; rr_put "$A" cases-alpha.xml "$(rr_cases "$@")"; }
dc() { rr_send "$A"; sh "$RS" read --ticket 3 --pr 4 --head "$1" > /dev/null 2>&1 || fail 'the read failed'; sh "$DS" decide --ticket 3 --pr 4 --head "$1" --post > "$T/out" 2>&1 || fail 'decide failed'; }
is() { grep -qxF -- "$1" "$T/out" || fail "not the line: $1"; }
rec() { [ "$(tail -n 1 .vid/decide/rows/ROW-002-T1.txt | cut -f4)" = "$1" ] || fail "the row's record does not read: $1"; }
# held by a question: the segment in the decision, not in the row's record
echo blocked > "$T/lab"; rep "$C3" $ALL; dc "$C3"; is "ROW-002-T1 evidence missing — no fault folder, pr-4-$h-1 — also: question open"; is 'ROW-009 question open'; rec "evidence missing — no fault folder, pr-4-$h-1"
# the question answered: the same proof missing, so again, by the text with its segment cut
rm -f "$T/lab"; rep "$C4" $ALL; dc "$C4"; is "ROW-002-T1 held — evidence missing — no fault folder, pr-4-$h-1"; is 'again ROW-002-T1 — can this be shown here at all?'; ! grep -q ' — also: ' "$T/out" || fail 'a segment with no question'
# held again by a question: posted whole; the record, the held line and the handed record as today; a weak test keeps its siblings, no segment
echo blocked > "$T/lab"; rep "$C5" $ALL; rr_put "$A" faults/HOS-001/control.txt ROW-009; rr_put "$A" faults/HOS-001/cases-alpha.xml "$(rr_cases HOS-001=pass ROW-009=pass)"; dc "$C5"
L="ROW-002-T1 held — evidence missing — no fault folder, pr-4-$h-1 — also: question open"; is "$L"; cat "$T"/gh/prs/4/comments/* > "$T/out"; is "$L"
is "HOS-001 held — failing, a weak test — its fault not proven, pr-4-$h-1 — siblings: any other test with the same data pattern"; rec "held — evidence missing — no fault folder, pr-4-$h-1"
grep -qx 'row ROW-002 held | stand-in: decision' .vid/tw/handed || fail 'the handed record does not hold the journey held'
printf 'open\t4\t3\t%s\tfalse\t\t\t\t\t\n' "$C5" > .vid/round/read; sh "$CHECKS/queue.sh" list > "$T/out" 2>&1 || fail 'queue list failed'
grep -F "held ROW-002-T1 · #3 · evidence missing — no fault folder, pr-4-$h-1 · severity: " "$T/out" > /dev/null || fail 'the held line is not the text with its segment cut'; ! grep -q 'also: ' "$T/out" || fail 'the held line holds the segment'
# each decision posted keeps its word (amendment 1, P): a question open, other; missing proof alone, proof; then a stopped step, other
printf '3\t4\t%s\t4\t2026-11-19T09:00:00Z\tthe budget is spent, 4 of 4\n' "$h" >> .vid/decide/stops; printf '4\tROW-002-T1\ts\n' >> .vid/decide/halted
rm -f "$T/lab"; rep "$C6" $ALL; dc "$C6"; is 'ROW-002-T1 held — the step stopped — evidence missing — no fault folder, pr-4-'"$h"'-1'
[ "$(cut -f5 .vid/decide/asks | paste -sd ' ' -)" = 'other proof other other' ] || { cat .vid/decide/asks > "$T/out" 2>/dev/null || :; fail "not the words of the asks: $(cut -f5 .vid/decide/asks 2>/dev/null | paste -sd " " -)"; }
# GitHub manual: a row with missing proof, no segment
MODE=manual; T=$T0/manual; mkdir -p "$T"; cd "$T0"; . "$CHECKS/selftest/fixtures/ask-pull.sh"; ac_project "$T/p" || fail 'the toy could not be made'; ac_plan || fail 'the plan could not be recorded'
N=$(gh_issue 'Step S04'); { mn_ticket "$N" S04 step ROW-002 ROW-018; printf '\n## Engines\n\n- primary: alpha\n\n## Faulted rows\n\nnone\n'; } > ".vid/tw/out/issue-$N.md"
printf 'published %s kind=step step=S04 rows=ROW-002,ROW-018 at=2026-11-18T09:00:00Z\n' "$N" >> .vid/tw/log; tk_dev "more of $N"; C=$(git -C "$T/dev" rev-parse HEAD); h=$(printf %.12s "$C")
ac_report "m$N-$h" 'A. Person' "$C" 'u.xml=ROW-002=pass'; AC_N=$N; ac_ask "$C"; ac_round accept "$N"; ac_last > "$T/out"
[ "$(sed -n 2p "$T/out")" = 'ticket: not yet' ] && grep -q '^ROW-018 evidence missing — ' "$T/out" || fail 'not evidence missing'; ! grep -q ' — also: ' "$T/out" || fail 'a segment in GitHub manual'
echo 'decide-also-readers: ok'
