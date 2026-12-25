#!/bin/sh
# Purpose: selftest case — a question of a ticket nobody answered holds its merge (PD-7), on the ticket writer's toy and the fake gh, GitHub auto.
# The head has every row accepted and is asked; an ordinary `Question:` stands on the ticket, or arrives after the ask or after the
# acceptance: the decision is not yet, with one line naming it, every row as it would be and no round counted; answered, or taken back
# with `DM: withdrawn`, the same head is accepted. The blocked label is not needed for it. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "decide-open-question: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; QS=$CHECKS/queue.sh; R=owner/code; mkdir -p "$T/r"
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; }; ok() { grep -q "$1" "$T/out" || fail "no line: $1"; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_ready || fail 'the steps were not made ready for the round'; rd next; [ "$RC" = 0 ] || fail 'next failed'; ok '^published 1$'
W=$T/w; git clone -q "$T/code.git" "$W" 2>/dev/null; git -C "$W" checkout -q -B ticket-1 origin/main 2>/dev/null; git -C "$W" -c user.name=a -c user.email=a@b commit -q --allow-empty -m t; git -C "$W" push -q -f origin ticket-1; H=$(git -C "$W" rev-parse HEAD); h=$(printf %.12s "$H")
P=$(gh pr create -R $R --head ticket-1 --base main --title t --body "$(printf 'ticket: #1\n\nDecisions: none')" | sed 's/.*\///')
send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; git -C "$T/x" -c user.name=a -c user.email=a@b commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
rr_put "pr-$P-$h-1" faults/ROW-003/cases-alpha.xml "$(rr_cases ROW-003=fail:gone)"; rr_put "pr-$P-$h-1" results.txt "$(printf 'by: TM\ncommit: %s\nengines: alpha\nenvironments: 2' "$H")"
rr_put "pr-$P-$h-1" cases-alpha.xml "$(rr_cases ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass)"; send "pr-$P-$h-1"
rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\nROW-003 kept — a\nROW-004-T1 kept — b' "$H")"; send "grade-pr-$P-$h-1"
cm() { _w=$1; _n=$2; shift 2; printf '%s\n' "$@" > "$T/c"; gh "$_w" comment "$_n" -R $R --body-file "$T/c" > /dev/null; }
DF=.vid/decide/pr-$P-$h.txt; held() { grep -qxF "question open — $1: its answer waits" "$DF" || { cp "$DF" "$T/out"; fail "the decision does not name $1"; }; ! awk 'NR > 2 && $1 ~ /^ROW-/ && $2 != "accepted"' "$DF" | grep -q . || fail 'the question changed a row'; }
Q='Question: does the old code stay, or come out before the merge? Default: the head stays as it is.'
cm pr "$P" "vid: decide $H" 'by: MR'; cm issue 1 "$Q" 'by: BU'; rd step; ok "^decided $P $h ticket: not yet"; held 1:1
sh "$QS" answer 1:1 --by RM 'A new choice: it stays.' > "$T/out" 2>&1 || fail 'the answer was refused'; rd step; ok "^decided $P $h ticket: accepted"
Q2='Question: may the footer name the team?'; cm pr "$P" "$Q2" 'by: BU'; k=$P:$(ls "$FAKEGH/prs/$P/comments" | grep -c .); rd step; ok "^decided $P $h ticket: not yet"; held "$k"
cm pr "$P" "DM: withdrawn \"$Q2\"" 'by: DM'; rd step; ok "^decided $P $h ticket: accepted"
# one an older ViD recorded, which held nothing then: it holds from the first step on; answered on GitHub by hand, the same head is accepted
Q3='Question: which colour is the footer?'; cm pr "$P" "$Q3" 'by: BU'; k=$P:$(ls "$FAKEGH/prs/$P/comments" | grep -c .); printf '%s\t%s\t%s\tseen\n' "$k" "$P" "$Q3" >> .vid/decide/queue/questions; rd step; ok "^decided $P $h ticket: not yet"; held "$k"
cm pr "$P" "RM: $Q3" '' 'Grey.'; rd step; ok "^decided $P $h ticket: accepted"
exit 0
