#!/bin/sh
# Purpose: selftest case — a refusal gives every reason it has at once (the testing strategy, amendment 1, part S), on the results reader's
# made-up reports and the fake gh, in GitHub auto. A row whose proof is missing (its T2 refused) with its fault inconclusive reads
# `evidence missing — T2 refused, <red> — also: fault inconclusive, <report>`; one with no red and no proven fault, `… — also: no red and no
# proven fault`; on a ticket held by an open question (its blocked label), each row with missing proof `… — also: question open` too, after
# the fault's reason. A failing row gets neither, a regression row and one whose fault folder is missing no fault reason; with none of them
# the text is today's. The state and the counts stay as without the segment. Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tickets.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "decide-also: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
RS=$CHECKS/results.sh; DS=$CHECKS/decide.sh; rr_project; : > .vid/RUN-STATE.md; printf 'repo: owner/code\nlabels-prefix:\n' > .vid/tw/settings
git init -q --bare "$T/code.git"; gh_fake; mv "$T/bin/gh" "$T/bin/gh-fake"
# the pull request's labels: none, or the file $T/lab's (blocked: the ticket held by an open question)
cat > "$T/bin/gh" <<'G'
#!/bin/sh
case "$1 $2 ${7:-}" in 'pr view labels') cat "$(dirname "$0")/../lab" 2>/dev/null || echo; exit 0 ;; 'pr view body') printf 'ticket: #x\n\nDecisions: none\n'; exit 0 ;; esac
exec "$(dirname "$0")/gh-fake" "$@"
G
chmod +x "$T/bin/gh"; mkdir -p "$T/gh/issues/3/comments" "$T/gh/prs/4/comments" .vid/round; echo OPEN > "$T/gh/issues/3/state"
for n in 3 4 5 6 7; do echo "$n" > "$T/w/n$n"; git -C "$T/w" add -A; rr_git -C "$T/w" commit -qm "n$n"; eval "C$n=\$(git -C \"\$T/w\" rev-parse HEAD)"; done; git -C "$T/w" push -q "$T/p/.vid/code" main
# red <rows>: a T2 report of those rows, refused (no cases file); rep <commit> <case>…: the head report; inc <row>: its fault inconclusive
red() { rr_put red-3-1 results.txt "$(printf 'by: TM\ncommit: %s\nrows: %s' "$RR_RED" "$*")"; rr_send red-3-1; }
rep() { h=$(printf %s "$1" | cut -c1-12); A=pr-4-$h-1; rr_put "$A" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$1")"; shift; rr_put "$A" cases-alpha.xml "$(rr_cases "$@")"; }
inc() { rr_put "$A" faults/$1/inconclusive.txt 'it would not plant'; }
dc() { rr_send "$A"; sh "$RS" read --ticket 3 --pr 4 --head "$1" > /dev/null 2>&1 || fail 'the read failed'; sh "$DS" decide --ticket 3 --pr 4 --head "$1" > "$T/out" 2>&1 || fail 'decide failed'; }
is() { grep -qxF -- "$1" "$T/out" || fail "not the line: $1"; }
cn() { awk -v r="$1" '$1 == r { printf "%s%s", (n++ ? " " : ""), $2 }' .vid/decide/counts; }
st() { [ "$(awk -F'\t' -v r="$1" '$1 == r { print $3 "|" $4 }' ".vid/decide/pr-4-$h.rows")" = "$2" ] || fail "$1's state is not $2"; }
# missing proof with an inconclusive fault, and with no red and no proven fault; a regression row and a row with no fault folder, today's text
red ROW-001 HOS-001; rep "$C3" ROW-001=pass ROW-002-T1=pass ROW-002-T2=pass HOS-001=pass RULE-001=pass; inc HOS-001; dc "$C3"
is "HOS-001 evidence missing — T2 refused, red-3-1 — also: fault inconclusive, pr-4-$h-1"
is "ROW-001 evidence missing — T2 refused, red-3-1 — also: no red and no proven fault"
is "ROW-002-T1 evidence missing — no fault folder, pr-4-$h-1"; is "ROW-009 evidence missing — no case of it in the results at this commit (a test is found by the row's id in its name)"
[ "$(grep -c ' — also: ' "$T/out")" = 2 ] || fail 'a segment where none is due'
st HOS-001 'evidence missing|evidence missing'; st ROW-001 'evidence missing|evidence missing'; [ "$(cn HOS-001)" = red-3-1 ] && [ "$(cn ROW-001)" = red-3-1 ] || fail "not today's counts: $(cat .vid/decide/counts)"
[ ! -s .vid/decide/halted ] || fail 'a halt at the first decision'
# the same ticket held by an open question: question open after the fault's reason, on every row with missing proof; a failing row, neither
rm -rf .vid/decide; echo blocked > "$T/lab"; red HOS-001; rep "$C4" 'ROW-001=fail:no row' ROW-002-T1=pass ROW-002-T2=pass HOS-001=pass RULE-001=pass ROW-009=pass; inc HOS-001; dc "$C4"
is "HOS-001 evidence missing — T2 refused, red-3-1 — also: fault inconclusive, pr-4-$h-1; question open"
is "ROW-002-T1 evidence missing — no fault folder, pr-4-$h-1 — also: question open"; is "ROW-001 failing, a product failure — its test failed, pr-4-$h-1"
is 'DIF-001 question open'; is 'ROW-009 question open'
st HOS-001 'evidence missing|evidence missing'; [ "$(cn HOS-001)" = red-3-1 ] && [ "$(cn ROW-002-T1)" = "pr-4-$h-1" ] || fail "not today's counts: $(cat .vid/decide/counts)"
# a fault proven at one head carries past a head with no case under a question, as without the segment (review r1)
rm -rf .vid/decide; rm -f "$T/lab"; rep "$C5" $RR_ALL; rr_put "$A" faults/ROW-002-T1/control.txt ROW-009; rr_put "$A" faults/ROW-002-T1/cases-alpha.xml "$(rr_cases 'ROW-002-T1=fail:x' ROW-009=pass)"; dc "$C5"
echo blocked > "$T/lab"; rep "$C6" ROW-001=pass ROW-002-T2=pass HOS-001=pass RULE-001=pass ROW-009=pass; dc "$C6"; is "ROW-002-T1 evidence missing — no case of it in the results at this commit (a test is found by the row's id in its name) — also: question open"
rm -f "$T/lab"; rep "$C7" $RR_ALL; dc "$C7"; is 'ROW-002-T1 accepted'
echo 'decide-also: ok'
