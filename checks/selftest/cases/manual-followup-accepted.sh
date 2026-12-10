#!/bin/sh
# Purpose: selftest case — in GitHub manual, a later ticket of a step whose every row is accepted already is listed for a decision and
# accepted with nothing posted. On GitHub manual's toy and the fake gh (fixtures/accept.sh): step S02's first ticket holds a row, a second
# and a staging-owed one; its follow-up, published after it, holds the first and the staging-owed row. Before any acceptance the
# follow-up is not listed. The first ticket accepted outside ViD by the owner's words leaves the follow-up's rows accepted by ruling and
# owed: `round.sh step` then lists `decide #<follow-up> <main's newest, 12>`, at each step while it stays so, and lists none for a
# ticket with a row not yet accepted, one with a row newly owed, a withdrawn ticket whose rows are all accepted, one whose acceptance is on
# its accepted-at line, one whose ask names no commit (held undecided), or the first ticket
# (accepted). `decide.sh outside --ticket <n> --already --test` exits 0 for the follow-up and 1 for the others, writing nothing;
# `decide.sh outside … --already` on one with a row not so is refused, nothing written, and `round.sh accept` decides that one as
# today, the refusal naming the row; a commit off main records nothing. Words that read `--test` are words. A ticket whose one row is
# owed already is accepted already, one whose one row is a known limit is not. A second follow-up the team asks about is listed once, by its ask, and its acceptance answers the ask, once.
# `round.sh accept <follow-up> <c12>` prints `accepted #<n> <c12>, every row accepted already`, posts nothing, writes the
# accepted-at, merges and merged-prs lines and one `accepted-already ticket=<n> commit=<c12>` event, no `accepted-outside` event of it,
# and no row state, ruling, count or handed line. The step is then drawn Accepted (next-page.sh text), its close is owed, and the
# next step lists no decide for the follow-up. In GitHub auto, step lists none. Env: CHECKS.
# selftest-reads: its fixture alone — the toy, the fake gh and the reports it pushes
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/accept.sh"
fail() { echo "manual-followup-accepted: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
ac_project "$T/p" || fail 'the toy could not be made'; ac_plan || fail 'the plan could not be recorded'; c12=$(printf %s "$AC_C" | cut -c1-12); D=.vid/decide; W='accepted before this, by our own team'
wsum() { find .vid/decide .vid/tw .vid/metrics-events -type f ! -path '*/tmp.*' -exec cksum {} + | sort | cksum; }
# issue <n> <step> <row>…: a published ticket's writing and its log line
issue() { _n=$1; _s=$2; shift 2; { mn_ticket "$_n" "$_s" step "$@"; printf '\n## Engines\n\n- primary: alpha\n'; } > ".vid/tw/out/issue-$_n.md"; printf 'published %s kind=step step=%s rows=%s at=2026-11-18T10:00:00Z\n' "$_n" "$_s" "$(echo "$@" | tr ' ' ,)" >> .vid/tw/log; }
# fw <n> <earlier>: the ticket's `- follows: #<earlier>` line, after its header's rows, as a follow-up's writing carries it
fw() { awk -v f="$2" '{ print } /^- rows: / { print "- follows: #" f }' ".vid/tw/out/issue-$1.md" > "$T/fw" && cat "$T/fw" > ".vid/tw/out/issue-$1.md"; }
# the first ticket of S02 holds ROW-001, ROW-012 and DIF-002 (staging-owed)
{ mn_ticket "$AC_N" S02 step ROW-001 ROW-012 DIF-002; printf '\n## Engines\n\n- primary: alpha\n'; } > ".vid/tw/out/issue-$AC_N.md"
sed "s/^published $AC_N kind=step step=S02 rows=ROW-001,ROW-012 /published $AC_N kind=step step=S02 rows=ROW-001,ROW-012,DIF-002 /" .vid/tw/log > "$T/lg" && cat "$T/lg" > .vid/tw/log
printf 'engines alpha | stand-in: owner at 2026-11-18T09:00:00Z, words "alpha"\n' >> .vid/tw/handed
# its follow-up, published after it; controls: one with a row not yet accepted, one with a row newly owed, one withdrawn
F=$(gh_issue 'Follow-up S02'); issue "$F" S02 ROW-001 DIF-002; fw "$F" "$AC_N"
C1=$(gh_issue 'Step S03'); issue "$C1" S03 ROW-012 ROW-006
C2=$(gh_issue 'Step S03 again'); issue "$C2" S03 ROW-001 SEAM-001
C4=$(gh_issue 'Step S03 accepted'); issue "$C4" S03 ROW-001; mkdir -p .vid/decide; printf 'step-%s %s abcdef123456 at=2026-11-19T09:00:00Z\n' "$C4" "$C4" >> .vid/decide/accepted-at
C3=$(gh_issue 'Step S03 withdrawn'); issue "$C3" S03 ROW-001; printf 'withdrawn %s decision=abc at=2026-11-19T09:00:00Z\n' "$C3" >> .vid/tw/log
fc() { ls "$FAKEGH/issues/$F/comments" 2>/dev/null | grep -c . || true; }
nodec() { for _x; do ! grep -q "^decide #$_x " "$T/out" || fail "#$_x is listed for a decision"; done; }
# before any acceptance: none listed
ac_round step; [ "$RC" = 0 ] || fail "step: exit $RC"; nodec "$F" "$C1" "$C2" "$C3" "$AC_N"
# the first ticket accepted outside ViD, in the owner's words, leaves the follow-up's rows accepted by ruling and owed
ac_round accept "$AC_N" "$AC_C" --outside "$W"; grep -qx "accepted #$AC_N $c12, outside ViD, by the owner's words" "$T/out" || fail 'the first ticket was not accepted outside ViD'
grep -q '^row ROW-001 accepted-by-ruling ' .vid/tw/handed && grep -q '^row DIF-002 owed ' .vid/tw/handed || { cat .vid/tw/handed > "$T/out"; fail 'the toy rows are not accepted by ruling and owed'; }
sh "$CHECKS/close.sh" owed > "$T/out" 2>&1; ! grep -qx 'close S02' "$T/out" || fail "S02's close is owed while its follow-up has no acceptance"
# a ticket whose ask names no commit is held undecided, not listed besides
C5=$(gh_issue 'Step S03 asked'); issue "$C5" S03 ROW-001; printf 'vid: decide 0000000\nby: MR\n' > "$T/ask"; gh issue comment "$C5" -R owner/code --body-file "$T/ask" > /dev/null
# the listing: the follow-up alone, at main's newest, at each step while it stays so
for k in 1 2; do ac_round step; [ "$RC" = 0 ] || fail "step $k: exit $RC"; grep -qx "decide #$F $c12" "$T/out" || fail "step $k: the follow-up is not listed for a decision"
  [ "$(grep -c "^decide #$F " "$T/out")" = 1 ] || fail "step $k: the follow-up is listed more than once"; nodec "$C1" "$C2" "$C3" "$C4" "$C5" "$AC_N"; grep -q "^undecided #$C5 " "$T/out" || fail "step $k: the ask naming no commit is not held"; done
HOME=$T/home sh "$CHECKS/next-page.sh" text > "$T/out" 2>&1 || fail 'next-page.sh text failed'; grep -q '^S02 · ' "$T/out" && ! grep -q '^S02 · .* · Accepted · ' "$T/out" || fail 'S02 is drawn Accepted, or not drawn, before the follow-up is accepted'
# the read-only predicate, and the refusal
rm -f $D/analyst; w0=$(wsum); sh "$CHECKS/decide.sh" outside --ticket "$F" --already --test > "$T/out" 2>&1 || fail 'the predicate refuses the follow-up'; [ "$(wsum)" = "$w0" ] && [ ! -e $D/analyst ] || fail '--test wrote something'; touch $D/analyst
mv $D/rows "$T/rows0"; chmod a-w $D; r=0; sh "$CHECKS/decide.sh" outside --ticket "$F" --already --test > "$T/out" 2>&1 || r=$?; chmod u+w $D
[ "$r" = 0 ] && [ ! -e $D/rows ] || fail "--test needs to write under .vid/decide: exit $r"; mv "$T/rows0" $D/rows; w0=$(wsum)
for x in "$C1" "$C2"; do r=0; sh "$CHECKS/decide.sh" outside --ticket "$x" --already --test > "$T/out" 2>&1 || r=$?; [ "$r" = 1 ] || fail "--test on #$x: exit $r"
  r=0; sh "$CHECKS/decide.sh" outside --ticket "$x" --at "$AC_C" --already > "$T/out" 2>&1 || r=$?; [ "$r" = 1 ] && grep -q '^ViD decide: refused — ' "$T/out" || fail "--already on #$x: exit $r"; done
grep -qx "ViD decide: refused — ticket $C2 is not accepted already: SEAM-001 owed" "$T/out" || fail 'the refusal does not name the row not accepted already'
r=0; sh "$CHECKS/decide.sh" outside --ticket "$F" --already --test --words 'ours' > "$T/out" 2>&1 || r=$?; [ "$r" = 2 ] || fail "--already with words: exit $r"
r=0; sh "$CHECKS/decide.sh" outside --rows ROW-999 --words --test > "$T/out" 2>&1 || r=$?; [ "$r" = 1 ] && grep -q 'not in the inventory: ROW-999' "$T/out" || fail "words that read --test are not words: exit $r"
[ "$(wsum)" = "$w0" ] || fail 'a refused --already, or --test, wrote something'
ac_round accept "$F" "$AC_OFF"; ! grep -q 'every row accepted already' "$T/out" || fail 'a commit off main recorded the follow-up accepted'
ac_round accept "$C1" "$AC_C"; ! grep -q 'every row accepted already' "$T/out" && grep -q "^refused #$C1 no results at $c12" "$T/out" || fail 'a ticket with a row not yet accepted is not decided as today'
# the acceptance: nothing posted, no row moved, the merge lines and its own event
cp .vid/tw/handed "$T/h0"; cp $D/state "$T/s0"; cp $D/rulings "$T/r0"; cp $D/counts "$T/c0"; cp $D/record "$T/rc0"; n0=$(fc)
ac_round accept "$F" "$c12"; [ "$RC" = 0 ] && grep -qx "accepted #$F $c12, every row accepted already" "$T/out" || fail "the follow-up's acceptance: exit $RC"
[ "$(fc)" = "$n0" ] || fail 'the acceptance posted'
cmp -s "$T/h0" .vid/tw/handed && cmp -s "$T/s0" $D/state && cmp -s "$T/r0" $D/rulings && cmp -s "$T/c0" $D/counts && cmp -s "$T/rc0" $D/record || fail 'the acceptance moved a row, a ruling, a count or the record'
grep -q "^step-$F $F $c12 at=" $D/accepted-at && grep -qx "$(printf 'step-%s-%s\t%s\t%s\t%s' "$F" "$c12" "$F" "$AC_C" "$AC_C")" $D/merges && grep -qx "step-$F-$c12" $D/merged-prs || fail 'the accepted-at, merges or merged-prs line is not there'
[ "$(grep -c "^accepted-already ticket=$F commit=$c12 at=" .vid/metrics-events)" = 1 ] || fail 'the accepted-already event is not there, once'
! grep -q "^accepted-outside ticket=$F " .vid/metrics-events || fail 'an accepted-outside event was written for the follow-up'
# a second follow-up the team asks about: listed once, by its ask, and the ask answered at its acceptance
F3=$(gh_issue 'Follow-up S02 asked'); issue "$F3" S02 ROW-001 DIF-002; fw "$F3" "$AC_N"; printf 'vid: decide %s\nby: MR\n' "$AC_C" > "$T/ask"; gh issue comment "$F3" -R owner/code --body-file "$T/ask" > /dev/null
f3c() { ls "$FAKEGH/issues/$F3/comments" 2>/dev/null | grep -c . || true; }; k0=$(f3c)
ac_round step; [ "$(grep -c "^decide #$F3 " "$T/out")" = 1 ] && grep -qx "decide #$F3 $AC_C" "$T/out" || fail 'the asked follow-up is not listed once, by its ask'
ac_round accept "$F3" "$AC_C"; grep -qx "accepted #$F3 $c12, every row accepted already" "$T/out" && [ "$(f3c)" = $((k0 + 1)) ] || fail "the asked follow-up's acceptance did not answer its ask, once"
grep -qx "ticket: accepted at $c12; its close runs there" "$FAKEGH/issues/$F3/comments/$(ls "$FAKEGH/issues/$F3/comments" | sort -n | tail -n 1)" || fail 'the answer is not the acceptance'
# the step drawn Accepted, its close owed, the follow-ups no longer listed
ac_round step; [ "$RC" = 0 ] || fail "step after: exit $RC"; nodec "$F" "$F3"
HOME=$T/home sh "$CHECKS/next-page.sh" text > "$T/out" 2>&1 || fail 'next-page.sh text failed'; grep -q '^S02 · .* · Accepted · ' "$T/out" || fail 'S02 is not drawn Accepted'
sh "$CHECKS/close.sh" owed > "$T/out" 2>&1; grep -qx 'close S02' "$T/out" || fail "S02's close is not owed"
# GitHub auto: a ticket whose every row is accepted already is not listed
F2=$(gh_issue 'Follow-up S02 again'); issue "$F2" S02 ROW-001 DIF-002
# the sort's other verdicts: owed already alone is accepted already; a known limit alone is not
printf 'row ROW-015 known-limit | stand-in: decision\n' >> .vid/tw/handed; C6=$(gh_issue 'Step S03 owed'); issue "$C6" S03 DIF-002; fw "$C6" "$C1"; C7=$(gh_issue 'Step S03 limit'); issue "$C7" S03 ROW-015
sh "$CHECKS/decide.sh" outside --ticket "$C6" --already --test > "$T/out" 2>&1 || fail 'a ticket whose one row is owed already is not accepted already'
r=0; sh "$CHECKS/decide.sh" outside --ticket "$C7" --already --test > "$T/out" 2>&1 || r=$?; [ "$r" = 1 ] || fail "a ticket whose one row is a known limit: exit $r"
printf 'setup-answered key=github-mode value="auto" words="back to auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup
ac_round step; nodec "$F2"
exit 0
