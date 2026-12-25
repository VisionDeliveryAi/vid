#!/bin/sh
# Purpose: selftest case — an architecture question holds its ticket's merge until the owner answers (ENGINEERS-WATCH DR-8). On the ticket
# writer's toy and the fake gh, GitHub auto: a `Question: architecture —` on the ticket, read in the same step as the ask, makes the head
# `not yet` with the one line `question open — <key>: its answer waits` and no other change; it is the owner's item at once
# and refuses --by RM and --by stand-in; the held head raises no devagent-quiet; `there` is refused while its comment is read; the team
# lead's `ruling:` on a watch finding is ViD's recommendation, the same line from another watcher is not; the answer prints the door,
# re-decides the ticket and, the default kept, accepts the same head; a question arriving after that acceptance turns it `not yet`, as an ordinary one does;
# deleted before an answer, and an ordinary question shifted into its place, it still holds; `there` closes it once gone. The door's
# draft is refused without ARCHITECTURE.md and made with both files. In GitHub manual, a question on a pull request already merged holds
# the ticket's acceptance, and its answer re-decides the ticket. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "decide-architecture: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; QS=$CHECKS/queue.sh; R=owner/code; mkdir -p "$T/r"
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; }; ok() { grep -q "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q "$1" "$T/out" || fail "a line: $1"; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; [ "$RC" = 0 ] || fail 'next failed'; ok '^published 1$'
W=$T/w; git clone -q "$T/code.git" "$W" 2>/dev/null; git -C "$W" checkout -q -B ticket-1 origin/main 2>/dev/null; git -C "$W" -c user.name=a -c user.email=a@b commit -q --allow-empty -m t; git -C "$W" push -q -f origin ticket-1; H=$(git -C "$W" rev-parse HEAD); h=$(printf %.12s "$H")
P=$(gh pr create -R $R --head ticket-1 --base main --title t --body "$(printf 'ticket: #1\n\nDecisions: none')" | sed 's/.*\///')
send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; git -C "$T/x" -c user.name=a -c user.email=a@b commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
rr_put "pr-$P-$h-1" faults/ROW-003/cases-alpha.xml "$(rr_cases ROW-003=fail:gone)"; rr_put "pr-$P-$h-1" results.txt "$(printf 'by: TM\ncommit: %s\nengines: alpha\nenvironments: 2' "$H")"
rr_put "pr-$P-$h-1" cases-alpha.xml "$(rr_cases ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass)"; send "pr-$P-$h-1"
rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\nROW-003 kept — a\nROW-004-T1 kept — b' "$H")"; send "grade-pr-$P-$h-1"
cm() { _w=$1; _n=$2; shift 2; printf '%s\n' "$@" > "$T/c"; gh "$_w" comment "$_n" -R $R --body-file "$T/c" > /dev/null; }
ask() { cm pr "$P" "vid: decide $H" 'by: MR'; }
AQ='Question: architecture — the digest splits into a module of its own? Default: it stays in the jobs module.'
cm issue 1 "$AQ"; K=1:$(ls "$FAKEGH/issues/1/comments" | grep -c .); ask
# the question and the ask read in the same step: not yet, its one line, every row as it would be
rd step; [ "$RC" = 0 ] || fail "the step failed: $RC"; ok "^decided $P $h ticket: not yet"
DF=.vid/decide/pr-$P-$h.txt; grep -qx "question open — $K: its answer waits" "$DF" || { cp "$DF" "$T/out"; fail 'the decision lacks the architecture line'; }
! awk 'NR > 2 && $1 ~ /^ROW-/ && $2 != "accepted"' "$DF" | grep -q . || { cp "$DF" "$T/out"; fail 'the architecture question changed a row'; }
# the owner's item at once, in GitHub auto; not RM's or a stand-in's
sh "$QS" list > "$T/ql" 2> "$T/out" || fail 'queue.sh list failed'; Q=$(awk -F'\t' -v k="question:$K" '$2 == k { print $1; exit }' "$T/ql"); [ -n "$Q" ] || { cp "$T/ql" "$T/out"; fail 'the architecture question is no Q line'; }
for b in RM stand-in; do ! sh "$QS" answer "$Q" --by "$b" 'it stays' > "$T/out" 2>&1 || fail "an architecture question was answered --by $b"; done
# a held head raises no devagent-quiet
awk -F'\t' -v OFS='\t' 'NR == 1 { $1 = "2020-01-01T00:00:00Z" } { print }' .vid/round/dev > "$T/dv"; cat "$T/dv" > .vid/round/dev; rd step; no '^flag devagent-quiet'
# there is refused while its comment is read
! sh "$QS" answer "$Q" there 'answered on GitHub' > "$T/out" 2>&1 || fail 'there was taken while the question is read'
# the team lead's ruling is ViD's recommendation; the same line from another watcher is not
sh "$CHECKS/planner.sh" setup team-lead lead --words 'the lead rules the architecture' > "$T/out" 2>&1 || fail 'setup team-lead was refused'
sh "$CHECKS/planner.sh" setup watcher 'eng | devagent: alpha | modules: jobs' --words 'eng watches' > "$T/out" 2>&1 || fail 'setup watcher was refused'
wf() { printf 'vid: watch finding\nkind: evidence\nstage: 1\nabout: q#%s\npromise: the digest stays one module\nbreaks-if: two modules split one job\nsaw: one job\nwhere: -\nevidence: -\nproposal: -\nsame-as: none\nhold: no\nruling: %s\n' "$K" "$2" > "$T/wb"
  _i=$(gh issue create -R $R --title 'a ruling' --body-file "$T/wb" --label watch | sed 's/.*\///'); echo "$1" > "$FAKEGH/issues/$_i/author"; }
wf eng 'split it at once'; rd step; sh "$QS" list > "$T/ql" 2> "$T/out" || fail 'queue.sh list failed'
! grep -q 'split it at once' "$T/ql" || fail "a watcher's ruling reads as the team lead's"
wf lead 'keep the one module'; rd step; sh "$QS" list > "$T/ql" 2> "$T/out" || fail 'queue.sh list failed'
grep -qF 'ViD recommends: keep the one module (the team lead'"'"'s ruling)' "$T/ql" || { cp "$T/ql" "$T/out"; fail "the lead's ruling is not ViD's recommendation"; }
# the answer: the door, a re-decision, the same head accepted
sh "$QS" answer "$Q" 'Keep it in the jobs module' > "$T/out" 2>&1 || fail 'the answer was refused'
grep -qxF "door: /vid fix — the architecture question $K: Keep it in the jobs module · draft ARCHITECTURE.md and DECISIONS.md with --for question:$K" "$T/out" || fail 'the answer prints no architecture door'
rd step; ok "^decided $P $h ticket: accepted"
# a question arriving after the acceptance, before the merge: not yet
cm pr "$P" 'Question: architecture — the mail sender becomes a seam? Default: no seam.'; K2=$P:$(ls "$FAKEGH/prs/$P/comments" | grep -c .); cm pr "$P" 'Question: may the footer name the team?'
rd step; ok "^decided $P $h ticket: not yet"
grep -qx "question open — $K2: its answer waits" "$DF" || { cp "$DF" "$T/out"; fail 'the late question does not hold'; }
# deleted before an answer, the ordinary question after it shifted into its place: it still holds
CD=$FAKEGH/prs/$P/comments; rm "$CD/${K2#*:}"; i=0; for f in $(ls "$CD" | sort -n); do i=$((i + 1)); [ "$f" = "$i" ] || mv "$CD/$f" "$CD/$i"; done
rd step; [ "$RC" = 0 ] || fail "the step failed: $RC"; grep -qx "question open — $K2: its answer waits" "$DF" || { cp "$DF" "$T/out"; fail 'a deleted architecture question stopped holding'; }
sh "$QS" list > "$T/ql" 2> "$T/out" || fail 'queue.sh list failed'; Q2=$(awk -F'\t' -v k="question:$K2" '$2 == k { print $1; exit }' "$T/ql"); [ -n "$Q2" ] || fail 'the deleted architecture question left the list'
grep -q 'architecture — the mail sender' "$T/ql" || fail 'the deleted architecture question lost its words'
# there closes it once gone, and the head is accepted again
sh "$QS" answer "$Q2" there 'No seam, said in the meeting' > "$T/out" 2>&1 || fail 'there was refused once the comment is gone'
# the ordinary question holds it alone now, till it is closed too
K3=$P:$((${K2#*:} + 1)); rd step; ! grep -q "^question open — $K2: " "$DF" && grep -qx "question open — $K3: its answer waits" "$DF" || { cp "$DF" "$T/out"; fail 'the ordinary question does not hold'; }
sh "$QS" answer "$K3" there 'It may' > "$T/out" 2>&1 || fail 'the ordinary question was not closed'; rd step; ok "^decided $P $h ticket: accepted"
# an ordinary question edited into an architecture question: the owner's at once, and the head not yet still
cm pr "$P" 'Question: may the digest name its sender?'; KE=$(ls "$FAKEGH/prs/$P/comments" | sort -n | tail -n 1); rd step; ok "^decided $P $h ticket: not yet"
printf 'Question: architecture — the sender becomes a module of its own? Default: it stays in the digest.\n' > "$FAKEGH/prs/$P/comments/$KE"
rd step; [ "$RC" = 0 ] && grep -qx "question open — $P:$KE: its answer waits" "$DF" || { cp "$DF" "$T/out"; fail 'the edited question does not hold'; }; sh "$QS" list > "$T/ql" 2> "$T/out" || fail 'queue.sh list failed'; grep -q 'architecture — the sender becomes' "$T/ql" || fail 'a question edited into an architecture question is not the owner'"'"'s item'
sh "$QS" answer "$(grep 'architecture — the sender becomes' "$T/ql" | cut -f1)" 'It stays in the digest' > "$T/out" 2>&1 || fail 'its answer was refused'; rd step; ok "^decided $P $h ticket: accepted"
# the door's draft: refused without ARCHITECTURE.md, made with both
printf 'none\n' > "$T/rv"; printf -- '- **D-005** the digest stays in the jobs module | why: the owner, the architecture question | enforced: convention\n' >> DECISIONS.md
! sh "$CHECKS/land.sh" draft --review "$T/rv" --why 'the architecture question' --for "question:$K" > "$T/out" 2>&1 || fail 'a draft for an architecture question without ARCHITECTURE.md was made'
grep -q 'ARCHITECTURE.md' "$T/out" || fail 'the refusal does not name ARCHITECTURE.md'
printf '\nThe digest stays in the jobs module.\n' >> ARCHITECTURE.md
sh "$CHECKS/land.sh" draft --review "$T/rv" --why 'the architecture question' --for "question:$K" > "$T/out" 2>&1 || fail "the draft with both files was refused: $(cat "$T/out")"
# GitHub manual: a question on a pull request already merged holds the ticket; its answer re-decides the ticket
. "$CHECKS/selftest/fixtures/accept.sh"
ac_project "$T/m" || fail 'the manual toy could not be made'; ac_red; ac_head "$AC_C"; ac_grade "$AC_C"
git -C "$T/dev" checkout -q -b unit-1 2>/dev/null; git -C "$T/dev" -c user.name=a -c user.email=a@b commit -q --allow-empty -m unit; git -C "$T/dev" push -q origin unit-1 2>/dev/null; UH=$(git -C "$T/dev" rev-parse HEAD); git -C "$T/dev" checkout -q main
MP=$(gh pr create -R $R --head unit-1 --base main --title unit --body "$(printf 'ticket: #%s\n\nDecisions: none' "$AC_N")" | sed 's/.*\///'); echo "$UH" > "$FAKEGH/prs/$MP/headoid"; echo "$AC_C" > "$FAKEGH/prs/$MP/merge"; echo MERGED > "$FAKEGH/prs/$MP/state"
printf 'Question: architecture — the store keeps one table per job? Default: one table.\n' > "$T/c"; gh pr comment "$MP" -R $R --body-file "$T/c" > /dev/null; MK=$MP:$(ls "$FAKEGH/prs/$MP/comments" | grep -c .)
ac_round accept "$AC_N" "$AC_C"; grep -q "^decided #$AC_N $(printf %.12s "$AC_C") ticket: not yet" "$T/out" || fail 'in GitHub manual the merged pull request'"'"'s architecture question did not hold the ticket'
grep -qx "question open — $MK: its answer waits" ".vid/decide/step-$AC_N-$(printf %.12s "$AC_C").txt" || fail 'the manual decision lacks the architecture line'
sh "$QS" list > "$T/ql" 2> "$T/out" || fail 'queue.sh list failed'; MQ=$(awk -F'\t' -v k="question:$MK" '$2 == k { print $1; exit }' "$T/ql"); [ -n "$MQ" ] || fail 'the manual architecture question is no Q line'
sh "$QS" answer "$MQ" 'One table per job' > "$T/out" 2>&1 || fail 'the manual answer was refused'
ac_round step; grep -q "^decide #$AC_N " "$T/out" || fail 'the answer does not re-decide the ticket in GitHub manual'
# a question on a sub-issue of the ticket holds it too, and its answer re-decides the ticket
SB=$(gh_issue 'A piece of S02'); gh_sub "$AC_N" "$SB"; printf 'Question: architecture — the piece keeps its own store? Default: it shares the ticket store.\n' > "$T/c"; gh issue comment "$SB" -R $R --body-file "$T/c" > /dev/null; SK=$SB:1
ac_round accept "$AC_N" "$AC_C"; grep -qx "question open — $SK: its answer waits" ".vid/decide/step-$AC_N-$(printf %.12s "$AC_C").txt" || fail "a sub-issue's architecture question does not hold the ticket"
sh "$QS" list > "$T/ql" 2> "$T/out" || fail 'queue.sh list failed'; SQ=$(awk -F'\t' -v k="question:$SK" '$2 == k { print $1; exit }' "$T/ql"); [ -n "$SQ" ] || fail "the sub-issue's question is no Q line"
sh "$QS" answer "$SQ" 'It shares the store' > "$T/out" 2>&1 || fail 'the sub-issue answer was refused'; ac_round step; grep -q "^decide #$AC_N " "$T/out" || fail "the sub-issue's answer does not re-decide the ticket"
exit 0
