#!/bin/sh
# Purpose: selftest case — a held row's question at acceptance (FP-P4 §12). On the results reader's made-up reports, a row held for an
# inconclusive fault at head 1 (two attempts) and asked as a Q line; head 2 asked and not yet decided: the line stays; head 2 decided,
# its fault proven: the handed record no longer reads held, `list` drops the line and says nothing, then `sync --say` prints its
# closing words once, `queue-closed … why=released` recorded. A held line whose pull request a move closed unmerged: closed and said,
# `why=moved`, naming the DevAgent the ticket moved to, and only once a read with its main line shows it. Review r1 (4): a released
# row's line is said though its pull request merged before the sync; (5): a row answered, held again and released, said once. Line
# check: a held line whose pull request closed unmerged with no move on its ticket, closed `why=closed` only on a read with its main
# line and said once; a held row whose newest decision reads it failing, said once with the "no longer held" words. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "queue-held-released: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
RS=$CHECKS/results.sh; DS=$CHECKS/decide.sh; QS=$CHECKS/queue.sh; rr_project; : > .vid/RUN-STATE.md
# these scenes count a ticket's heads for its holds alone: each decision starts with no trend and no stop (a step's convergence: decide-stop.sh)
printf '#!/bin/sh\nrm -f .vid/decide/trend .vid/decide/stops\nexec sh "%s" "$@"\n' "$DS" > "$T/ds"; DS=$T/ds
printf 'repo: owner/code\nlabels-prefix:\ndevagent: Shop A | lanes: x\ndevagent: Shop B | lanes: y\n' > .vid/tw/settings
git init -q --bare "$T/code.git"; gh_fake; mv "$T/bin/gh" "$T/bin/gh-fake"
cat > "$T/bin/gh" <<'G'
#!/bin/sh
case "$1 $2 ${7:-}" in 'pr view labels') echo; exit 0 ;; 'pr view body') printf 'ticket: #x\n\nDecisions: none\n'; exit 0 ;; esac
exec "$(dirname "$0")/gh-fake" "$@"
G
chmod +x "$T/bin/gh"; mkdir -p "$T/gh/issues/3/comments" "$T/gh/prs/4/comments" "$T/gh/prs/6/comments" "$T/gh/prs/10/comments" "$T/gh/prs/12/comments" "$T/gh/prs/14/comments" "$T/gh/prs/16/comments" .vid/round; echo OPEN > "$T/gh/issues/3/state"
for n in 3 4 5 6 7 8 9 10 11 12; do echo "$n" > "$T/w/n$n"; git -C "$T/w" add -A; rr_git -C "$T/w" commit -qm "n$n"; eval "C$n=\$(git -C \"\$T/w\" rev-parse HEAD)"; done; git -C "$T/w" push -q "$T/p/.vid/code" main
# rep <pull request> <commit> <attempt> inc|prov: a head report, every test passing, ROW-001's fault inconclusive or proven; no red report
rep() { h=$(printf %s "$2" | cut -c1-12); A=pr-$1-$h-$3; rr_put "$A" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$2")"; rr_put "$A" cases-alpha.xml "$(rr_cases $RR_ALL)"
  case $4 in inc) rr_put "$A" faults/ROW-001/inconclusive.txt 'it would not plant' ;; prov) rr_put "$A" faults/ROW-001/control.txt ROW-009; rr_put "$A" faults/ROW-001/cases-alpha.xml "$(rr_cases ROW-001=fail:x ROW-009=pass)" ;; esac; rr_send "$A"; }
dc() { sh "$RS" read --ticket 3 --pr "$1" --head "$2" > /dev/null 2>&1; sh "$DS" decide --ticket 3 --pr "$1" --head "$2" > "$T/out" 2>&1 || fail 'decide failed'; }
rd() { printf '%s\n' "$@" | tr '|' '\t' > .vid/round/read; }
ql() { sh "$QS" list > "$T/ql" 2> "$T/out" || fail 'queue list failed'; }
say() { sh "$QS" sync --say > "$T/out" 2>&1 || fail 'queue sync failed'; }
# head 1: held at its second attempt, and asked
rep 4 "$C3" 1 inc; dc 4 "$C3"; rep 4 "$C3" 2 inc; dc 4 "$C3"; grep -q '^ROW-001 held' "$T/out" || fail 'ROW-001 is not held at head 1'
rd "open|4|3|$C3|false|||||"; ql; Q=$(awk -F'\t' '$2 == "held:ROW-001" { print $1 }' "$T/ql"); [ -n "$Q" ] || { cp "$T/ql" "$T/out"; fail 'no Q line for the held row'; }
# head 2 asked, not yet decided: the line stays
rd "open|4|3|$C4|false|||||"; ql; grep -q "^$Q	held:ROW-001	" "$T/ql" || { cp "$T/ql" "$T/out"; fail 'a new head waiting on its decision dropped the Q line'; }
# head 2 decided, its fault proven: released; the handed record leaves held; list says nothing, sync --say once
h=$(printf %s "$C4" | cut -c1-12); rep 4 "$C4" 1 prov; dc 4 "$C4"; grep -q '^ROW-001 accepted$' "$T/out" || fail 'ROW-001 not accepted at head 2'
! grep -q '^row ROW-001 held' .vid/tw/handed 2>/dev/null || fail "the handed record still reads held: $(grep '^row ROW-001' .vid/tw/handed)"
ql; ! grep -q '	held:ROW-001	' "$T/ql" || { cp "$T/ql" "$T/out"; fail 'the released row is still on the list'; }; ! grep -q 'needs no answer' "$T/ql" "$T/out" || fail 'list said the closing'
W="say to the owner now, as text: $Q needs no answer: ROW-001 passed with its fault proven at $h."
say; [ "$(grep -cxF "$W" "$T/out")" = 1 ] || fail "sync --say did not print, once: $W"
say; ! grep -q 'needs no answer' "$T/out" || fail 'the closing was said twice'
grep -q "queue-closed $Q why=released" .vid/metrics-events || fail 'no queue-closed event'
# a held line whose pull request a move closed unmerged: why=moved, the DevAgent named
rep 6 "$C5" 1 inc; dc 6 "$C5"; rep 6 "$C5" 2 inc; dc 6 "$C5"; grep -q '^ROW-001 held' "$T/out" || fail 'ROW-001 is not held on #6'
rd "open|6|3|$C5|false|||||"; ql; Q6=$(awk -F'\t' '$2 == "held:ROW-001" { print $1 }' "$T/ql"); [ -n "$Q6" ] || { cp "$T/ql" "$T/out"; fail 'no Q line on #6'; }
rd "issue|3|ticket|vid: claimed shop-a$(printf '\001')vid: move shop-b|2026-12-01T00:00:00Z"; ql; ! grep -q 'needs no answer' "$T/ql" "$T/out" || fail 'a read with no main line closed a line'
rd "main|$C5" "issue|3|ticket|vid: claimed shop-a$(printf '\001')vid: move shop-b|2026-12-01T00:00:00Z"; say
grep -qxF "say to the owner now, as text: $Q6 needs no answer here: its ticket moved to Shop B." "$T/out" || fail 'the moved line was not said'
grep -q "queue-closed $Q6 why=moved" .vid/metrics-events || fail 'no queue-closed why=moved event'
# review r1 (4): released, and the pull request merged before any sync: still said
: > .vid/decide/halted; : > .vid/decide/counts; : > .vid/decide/state
rep 10 "$C6" 1 inc; dc 10 "$C6"; rep 10 "$C6" 2 inc; dc 10 "$C6"; grep -q '^ROW-001 held' "$T/out" || fail 'ROW-001 is not held on #10'
rd "main|$C6" "open|10|3|$C6|false|||||"; ql; grep -q "^$Q	held:ROW-001	" "$T/ql" || { cp "$T/ql" "$T/out"; fail 'no Q line on #10'; }
h=$(printf %s "$C7" | cut -c1-12); rep 10 "$C7" 1 prov; dc 10 "$C7"; grep -q '^ROW-001 accepted$' "$T/out" || fail 'ROW-001 not accepted on #10'
rd "main|$C7" "merged|10|3|$C7|$C7"; say; grep -qxF "say to the owner now, as text: $Q needs no answer: ROW-001 passed with its fault proven at $h." "$T/out" || fail 'a released line whose pull request merged before the sync was not said'
# review r1 (5): answered once, held again, then released: said once
: > .vid/decide/halted; : > .vid/decide/counts; : > .vid/decide/state
rep 12 "$C8" 1 inc; dc 12 "$C8"; rep 12 "$C8" 2 inc; dc 12 "$C8"; rd "main|$C8" "open|12|3|$C8|false|||||"; ql; grep -q "^$Q	held:ROW-001	" "$T/ql" || { cp "$T/ql" "$T/out"; fail 'no Q line on #12'; }
sh "$QS" answer "$Q" b 1 'one more round' > "$T/out" 2>&1 || fail 'the answer was refused'
rep 12 "$C8" 3 inc; dc 12 "$C8"; grep -q '^ROW-001 held' "$T/out" || fail 'ROW-001 is not held again on #12'; ql
h=$(printf %s "$C9" | cut -c1-12); rep 12 "$C9" 1 prov; dc 12 "$C9"; rd "main|$C9" "open|12|3|$C9|false|||||"; say
[ "$(grep -cxF "say to the owner now, as text: $Q needs no answer: ROW-001 passed with its fault proven at $h." "$T/out")" = 1 ] || fail 'a row answered once, held again and released, was not said once'
# line check: a held line whose pull request closed unmerged, no move on its ticket: kept until a read with its main line, then why=closed, said once
: > .vid/decide/halted; : > .vid/decide/counts; : > .vid/decide/state
rep 14 "$C10" 1 inc; dc 14 "$C10"; rep 14 "$C10" 2 inc; dc 14 "$C10"; rd "main|$C10" "open|14|3|$C10|false|||||"; ql; QC=$(awk -F'\t' '$2 == "held:ROW-001" { print $1 }' "$T/ql"); [ -n "$QC" ] || { cp "$T/ql" "$T/out"; fail 'no Q line on #14'; }
WC="say to the owner now, as text: $QC needs no answer here: its pull request #14 was closed unmerged."
rd "issue|3|ticket|vid: claimed shop-a|2026-12-01T00:00:00Z"; say; ! grep -q 'needs no answer' "$T/out" || fail 'a read with no main line closed the line of a pull request closed unmerged'
rd "main|$C10" "issue|3|ticket|vid: claimed shop-a|2026-12-01T00:00:00Z"; say; [ "$(grep -cxF "$WC" "$T/out")" = 1 ] || fail "sync --say did not print, once: $WC"
say; ! grep -q 'needs no answer' "$T/out" || fail 'the closed line was said twice'; grep -q "queue-closed $QC why=closed" .vid/metrics-events || fail 'no queue-closed why=closed event'
# line check: a transition held only by its journey's count at its limit, asked; that count dropped, its newest decision reads it failing (its
# fault proven): said once, "no longer held"
jr() { h=$(printf %s "$1" | cut -c1-12); A=pr-16-$h-1; rr_put "$A" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$1")"; rr_put "$A" cases-alpha.xml "$(rr_cases ROW-001=pass ROW-002-T1=$2 ROW-002-T2=pass HOS-001=pass RULE-001=pass ROW-009=pass)"
  rr_put "$A" faults/ROW-002-T1/control.txt ROW-009; rr_put "$A" faults/ROW-002-T1/cases-alpha.xml "$(rr_cases ROW-002-T1=fail:x ROW-009=pass)"; rr_send "$A"; dc 16 "$1"; }
: > .vid/decide/halted; printf 'ROW-002 x1\nROW-002 x2\n' > .vid/decide/counts; : > .vid/decide/state
jr "$C11" pass; grep -q '^ROW-002-T1 held' "$T/out" || fail 'ROW-002-T1 is not held on #16'; rd "main|$C11" "open|16|3|$C11|false|||||"; ql
QJ=$(awk -F'\t' '$2 == "held:ROW-002-T1" { print $1 }' "$T/ql"); [ -n "$QJ" ] || { cp "$T/ql" "$T/out"; fail 'no Q line for ROW-002-T1'; }
grep -v '^ROW-002 ' .vid/decide/counts > "$T/c" || :; cp "$T/c" .vid/decide/counts; h=$(printf %s "$C12" | cut -c1-12)
jr "$C12" fail:x; grep -q '^ROW-002-T1 failing' "$T/out" || fail 'ROW-002-T1 does not read failing on #16'; rd "main|$C12" "open|16|3|$C12|false|||||"
WJ="say to the owner now, as text: $QJ needs no answer: ROW-002-T1 is no longer held at $h."; say; [ "$(grep -cxF "$WJ" "$T/out")" = 1 ] || fail "sync --say did not print, once: $WJ"
say; ! grep -q "$QJ needs no answer" "$T/out" || fail 'the failing row was said twice'
exit 0
