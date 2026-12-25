#!/bin/sh
# Purpose: selftest case — the owner gets one question at a time (GitHub auto, on the ticket writer's toy and the fake gh). With one out, a new
# one is kept, `wait their turn (<k>): …`, and said by the next step once the one out is answered, by whatever way, withdrawn or set aside, the
# one that holds up the most first; the wait names the one out once more, then waits though others are kept; with none out it names the next.
# A finding is printed to be read at once, takes no place, and is said in its turn. No question is lost or said twice as new: over a call cut
# off before it wrote, a restart, a restore of the saved records, and a project of the version before, whose questions said already are not said
# again. `said` records those said together, two or all; the status says which is out and which wait. GitHub manual keeps none back. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "question-one-out: $*" >&2; cat "$T/out" >&2 2>/dev/null; for f in asking unsaid lines; do echo "-- $f" >&2; cat ".vid/decide/queue/$f" >&2 2>/dev/null || :; done; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; QS=$CHECKS/queue.sh; W='say to the owner now, as text: '; QD=.vid/decide/queue; TB=$(printf '\t')
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $* exited $RC"; }
q() { sh "$QS" "$@" > "$T/out" 2>&1 || fail "queue.sh $* failed"; }
own() { q ask own "$1" --gates "$2"; N=$(sed -n 's/^asked \(Q[0-9]*\) own .*/\1/p' "$T/out"); }
# now <Q n>: that one alone is given to say; none: none is
now() { [ "$(grep -cF -- "$W" "$T/out")" = 1 ] && grep -qF -- "$W$1: " "$T/out" || fail "$2: $1 alone is not given to say"; }
none() { ! grep -qF -- "$W" "$T/out" || fail "$1: a question is given to say"; }
turns() { grep -qxF "wait their turn ($1): $2" "$T/out" || fail "$3: not said to wait: $2"; }
first() { [ "$(sed -n 1p "$T/out")" = "say first: $1" ] && ! grep -qE '^(new|timeout)$' "$T/out" || fail "$2: the wait does not name $1 alone, at once"; }
waits() { ! grep -q '^say first' "$T/out" && grep -qE '^(new|timeout)$' "$T/out" || fail "$1: the wait did not wait"; }
VID_WAIT_TICK=1; VID_WAIT_MAX=2; export VID_WAIT_TICK VID_WAIT_MAX
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=33'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_ready || fail 'the steps were not made ready for the round'; rd next; rd step
# said by ViD's text and recorded, one alone: the wait after it waits and names nothing; one no record was made of is named by it, then waited on
own 'Is there a footer?' ROW-001; A=$N; now "$A" 'the first of all'; q said "$A"; none 'the record of what was said'; rd wait; waits 'the one out, recorded as said'; q answer "$A" yes Yes
own 'Is there a title?' ROW-001; A=$N; now "$A" 'one not recorded'; rd wait; first "$A" 'one not recorded'; rd wait; waits 'one not recorded, named'; q answer "$A" yes Yes
# one out, three kept
own 'Which colour is the footer?' ROW-001; A=$N; now "$A" 'the first'; own 'Which font has the title?' nothing; B=$N; none 'the second, with one out'; turns 1 "$B" 'the second'
own 'May the bill round down?' 'all remaining work'; C=$N; none 'the third'; turns 2 "$B $C" 'the third'; own 'Which day starts the week?' ROW-002; D=$N; none 'the fourth'; turns 3 "$B $C $D" 'the fourth'
rd wait; first "$A" 'the first wait'; turns 3 "$B $C $D" 'the first wait'; rd wait; waits 'the one out named already, three kept'; q sync --say; none 'a step with one out'
q status; grep -qxF "asked now: $A · wait their turn: $B $C $D" "$T/out" || fail 'the status does not say which is out and which wait'
# answered: the next step gives the one that holds up the most, and the wait names it once
q answer "$A" 'blue' 'Blue'; rd step; now "$C" 'the one answered'; turns 2 "$B $D" 'the one answered'; rd wait; first "$C" 'the next'; rd wait; waits 'the next, named'
# set aside by the owner, then withdrawn: the place is free each time, and a kept one set aside is passed over and keeps its turn
q backlog set "$C" --state aside; q backlog set "$D" --state aside; q sync --say; now "$B" 'one out set aside, one kept set aside'; ! grep -q '^wait their turn' "$T/out" || fail 'one set aside is said to wait its turn'; q backlog set "$D" --state 'to do'; rd wait; first "$B" 'after the setting aside'; turns 1 "$D" 'after the setting aside'
grep -v 'Which font' "$QD/own" > "$T/own"; cat "$T/own" > "$QD/own"; q sync; rd wait; first "$D" 'the one out withdrawn, seen by the wait'; rd wait; waits 'the one the wait named'
# one set aside before any wait named it was said: put back, it is not new
own 'Which icon has the bill?' nothing; X=$N; none 'one more, with one out'; q answer "$D" 'monday' 'Monday'; q sync --say; now "$X" 'the next'; own 'Which day starts the week, then?' ROW-002; D=$N; q backlog set "$X" --state aside; q sync --say; now "$D" 'one said and set aside'; q backlog set "$X" --state 'to do'; rd wait; first "$D" 'one put back'; rd wait; waits 'one said, set aside and put back'; q answer "$X" 'a coin' 'A coin'
# a call cut off before it wrote names it again; the one out stands over a restart, and over a restore of the records as they were saved
own 'Is a half day a day?' nothing; E=$N; none 'one more, with one out'; rm -rf "$T/saved"; cp -R .vid/decide "$T/saved"; q answer "$D" 'monday' 'Monday'; rd wait; first "$E" 'answered, before any step'
rm -rf .vid/decide; cp -R "$T/saved" .vid/decide; q sync --say; none 'restored: the one out is still out'; [ "$(cat "$QD/asking")" = "$D" ] || fail 'a restore lost which one is out'
q answer "$D" 'monday' 'Monday'; cp "$QD/asking" "$T/a0"; cp "$QD/unsaid" "$T/u0"; rd wait; first "$E" 'the next'; cat "$T/a0" > "$QD/asking"; cat "$T/u0" > "$QD/unsaid"; rd wait; first "$E" 'after a wait cut off before it wrote'
# as a new conversation's start leaves them: the one out is named once more, alone, and the one that waits keeps its turn
own 'Which week is the first?' nothing; X=$N; none 'one more, with one out'; printf '%s\n' "$E" "$X" > "$QD/unsaid"; rd wait; first "$E" 'a new conversation'; turns 1 "$X" 'a new conversation'; rd wait; waits 'a new conversation, the one out named'; q answer "$X" one One
# two about one thing, said together; the place is free once both are over
own 'Which size has the logo?' nothing; F=$N; own 'And on a phone?' nothing; G=$N; own 'Which name has the button?' nothing; H=$N; q said "$F"; q answer "$E" 'yes' 'Yes'; q sync --say; none 'one of two said together is answered'; q answer "$F" 'small' 'Small'; q sync --say; now "$G" 'both answered'
# all of them, at the owner's word: none is new after it
q said all; rd wait; waits 'every one was said'; q answer "$G" 'smaller' 'Smaller'; q sync --say; none 'every one was said'; own 'Which sound has it?' nothing; Y=$N; printf 'z9\t2026-11-25T10:00:00Z\tnothing\tAnd which light?\n' >> "$QD/own"; q sync; q said all; q sync --say; none 'said before any line gave it'; q answer "$Y" none None; q answer "$(sed -n 's/^- \(Q[0-9]*\) .*which light.*/\1/p' "$QD/lines")" none None; RC=0; sh "$QS" said Q999 > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] || fail 'a number that is no question is recorded as said'
q answer "$H" 'send' 'Send'; q answer "$C" 'no' 'No'
# one a sync raised by itself
printf 'z1\t2026-11-25T10:00:00Z\tnothing\tWhich unit has the weight?\n' >> "$QD/own"; rd step; I=$(sed -n "s/^$W\(Q[0-9]*\): .*unit has the weight.*/\1/p" "$T/out"); [ -n "$I" ] || fail 'one a step raised is not said'; now "$I" 'one a step raised'
# a project of the version before: no `asking`; those said and named, and those said and not named yet, are never new
own 'Which end has the list?' nothing; J=$N; rm -f "$QD/asking"; : > "$QD/unsaid"; own 'Which order has it?' nothing; now "$N" 'an older project, its first new question'; K=$N; rd wait; first "$K" 'an older project'; rd wait; waits 'an older project'; q answer "$K" up Up; q sync --say; none 'an older project: what it said already'
rm -f "$QD/asking"; printf '%s\n' "$I" "$J" > "$QD/unsaid"; rd wait; first "$I $J" 'an older project with two said and not named yet'; rd wait; waits 'an older project, both named'
# a finding: printed to be read at once, takes no place, and is said in its turn; one ruled before its turn is not
q answer "$I" kg 'Kilos'; q answer "$J" top 'Top'; F1=.vid/decide/stage/1/1; mkdir -p "$F1"; : > "$F1/named"; echo 0123456789abcdef0123456789abcdef01234567 > "$F1/commit"
printf 'finding: bug medium — a job comes twice — the digest — two feeds\nfinding: bug medium — a mail has no address — the digest — open it\n' > "$F1/findings"
q sync --say; none 'two findings'; [ "$(grep -c '^read before asking: Q[0-9]*: stage 1' "$T/out")" = 2 ] || fail 'the findings are not given to be read'; L=$(sed -n 's/^read before asking: \(Q[0-9]*\): .*comes twice.*/\1/p' "$T/out"); M=$(sed -n 's/^read before asking: \(Q[0-9]*\): .*no address.*/\1/p' "$T/out")
q sync --say; now "$L" 'a finding read before'; turns 1 "$M" 'a finding read before'; q answer "$M" no 'Leave it'; q answer "$L" no 'Leave it'; q turn; [ ! -s "$T/out" ] || fail 'a finding ruled before its turn is said'
# a stage's hold ends by itself: once a wait has named it, it gives up the place, though it stays open
own 'Which tone has the bell?' nothing; Z=$N; now "$Z" 'the bell'; printf 'hold:1\tQ98\t2026-11-25T10:00:00Z\n' >> "$QD/ids"; printf 'hold:1\tstage 2\tstage 2 waits until staging has passed once\n' >> "$QD/items"
echo Q98 > "$QD/asking"; printf 'Q98\n%s\n' "$Z" > "$QD/unsaid"; q turn; [ "$(sed -n 1p "$T/out")" = Q98 ] || fail 'the hold is not named'; turns 1 "$Z" 'the hold, not named yet'; q turn; [ "$(cat "$T/out")" = "$Z" ] || fail 'a hold named keeps the place'
# GitHub manual keeps none back, and gives none to say
printf 'setup-answered key=github-mode value="manual" words="the toy" at=2026-11-25T09:00:00Z\n' >> .vid/plan/setup; cp "$QD/unsaid" "$T/u0"; own 'In manual, which holidays?' ROW-002; none 'GitHub manual'; ! grep -q '^wait their turn' "$T/out" && cmp -s "$T/u0" "$QD/unsaid" || fail 'GitHub manual keeps a question back'
echo 'question-one-out: ok'
