#!/bin/sh
# Purpose: selftest case — in GitHub auto a ticket the owner accepted outside ViD is closed on GitHub, with one comment (PH-8), on the fake gh
# (fixtures/ask-pull.sh), by the record .vid/decide/outside. In GitHub manual the record is written and nothing is closed or posted. The
# switch to auto, at its first step: one accepted before ViD kept that record is closed from its event; one accepted the ordinary way in
# manual is untouched; one whose recorded commit lacks its work stays open, said once. A close GitHub refuses: no comment, tried again at
# the next step, one comment in all, and the acceptance is in the saved records before it. The folder lost and restored from the records saved
# before the close: no second comment; the issue reopened by then: left open. A pull-request list that fails: nothing closed. Six
# left by an older ViD: a close refused ends the call's closes and goes last, then five a step, each with its one comment.
# AUTO-START-FIXES 8: one accepted the ordinary way, with a row of it recorded so later, is neither closed nor commented, then or at the next step. Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/ask-pull.sh"
fail() { echo "accept-outside-close: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
ac_project "$T/p" || fail 'the toy could not be made'; ac_plan || fail 'the plan could not be recorded'; D=.vid/decide; W='our own team accepted it'; c12=$(printf %.12s "$AC_C")
printf 'engines alpha | stand-in: owner at 2026-11-18T09:00:00Z, words "alpha"\n' >> .vid/tw/handed
# the fake gh behind one more: at each `issue close`, the saved records' decide/outside kept in $T/at-close; refused while $T/no-close is there, for the
# one issue it names when it names one
mv "$T/bin/gh" "$T/bin/gh-fake"; SU=$(FAKEGH=$T/gh "$T/bin/gh-fake" repo view owner/vid-state --json url --jq .url); SU=${SU#file://}
cat > "$T/bin/gh" <<G
#!/bin/sh
if [ "\$1 \$2" = 'issue close' ]; then git --git-dir='$SU' show refs/heads/vid-state/records:decide/outside > '$T/at-close' 2>/dev/null || :; [ ! -f '$T/no-close' ] || { [ -s '$T/no-close' ] && [ "\$(cat '$T/no-close')" != "\$3" ]; } || { echo 'HTTP 502: Bad Gateway' >&2; exit 1; }; fi
exec '$T/bin/gh-fake' "\$@"
G
chmod +x "$T/bin/gh"
tkt() { N=$(gh_issue "Step $1"); { mn_ticket "$N" "$1" step "$2"; printf '\n## Engines\n\n- primary: alpha\n'; } > ".vid/tw/out/issue-$N.md"; printf 'published %s kind=step step=%s rows=%s at=2026-11-18T09:00:00Z\n' "$N" "$1" "$2" >> .vid/tw/log; }
said() { grep -l '^vid: accepted — the owner accepted this ticket outside ViD, at ' "$FAKEGH/issues/$1/comments"/* 2>/dev/null | grep -c . || true; }
st() { cat "$FAKEGH/issues/$1/state"; }; rec() { sed -n "s/^$1 //p" $D/outside 2>/dev/null; }
step() { ac_round step; [ "$RC" = 0 ] || fail "$1: the step exited $RC"; }
out() { ac_round accept "$1" "$AC_C" --outside "$W"; [ "$RC" = 0 ] && grep -qx "accepted #$1 $c12, outside ViD, by the owner's words" "$T/out" || fail "#$1 was not recorded"; }
# GitHub manual: the record alone
O=$AC_N; ac_good "$AC_C"; ac_round accept "$O" "$AC_C"; grep -qx "accepted #$O $c12" "$T/out" || fail 'the toy ticket was not accepted the ordinary way'; c0=$(ac_comments)
tkt S03 ROW-006; E=$N; gh_wclear; out "$E"; [ "$(rec "$E")" = accepted ] && [ "$(st "$E")" = OPEN ] && ! grep -q '^owner/code issue' "$FAKEGH/writes" || fail 'in GitHub manual the record is not written, or something was closed or posted'
[ -z "$(rec "$O")" ] || fail 'an ordinary acceptance is on the record of those outside'
# as an older ViD left them: no such record, and one accepted at a commit without its work
rm $D/outside; tkt S03 ROW-007; V=$N; ap_pull victim "$(printf 'ticket: #%s\n\nDecisions: none' "$V")"; VP=$AP_P
printf 'step-%s-%s\t%s\t%s\t%s\n' "$V" "$c12" "$V" "$AC_C" "$AC_C" >> $D/merges; echo "step-$V-$c12" >> $D/merged-prs; printf 'accepted-outside ticket=%s rows=ROW-007 commit=%s words="%s" at=2026-11-19T09:00:00Z\n' "$V" "$c12" "the ticket=999 one" >> .vid/metrics-events
printf 'setup-answered key=github-mode value="auto" words="to auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup
echo 'HTTP 502: Bad Gateway' > "$FAKEGH/pr-list-fail"; ac_round step; [ "$(st "$E")" = OPEN ] && [ "$(said "$E")" = 0 ] || fail 'closed on a read that failed'; rm "$FAKEGH/pr-list-fail"
step 'the first in auto'; [ "$(st "$E")" = CLOSED ] && [ "$(said "$E")" = 1 ] && [ "$(rec "$E")" = closed ] || fail 'an earlier acceptance is not closed from its event, with one comment'
grep -qx "vid: accepted — the owner accepted this ticket outside ViD, at $c12. Nothing more is asked of it." "$FAKEGH/issues/$E/comments"/* || fail 'the comment is not in the words agreed'
! grep -q '^closed-outside' "$T/out" && ! grep -q "^withdrawn $E " .vid/tw/log || fail 'its closing is read as closed outside ViD'
[ "$(st "$O")" = OPEN ] && [ "$(said "$O")" = 0 ] && [ "$(AC_N=$O; ac_comments)" = "$c0" ] && [ -z "$(rec "$O")" ] || fail 'a ticket accepted the ordinary way was touched'
[ -z "$(rec 999)" ] || fail "the owner's words were read as a ticket"
s="#$V stays open: its pull request #$VP is open and $c12 does not hold its work: merge it, then accept at its merge; or close it, if the work came another way"
grep -qxF "$s" "$T/out" && [ "$(st "$V")" = OPEN ] && [ "$(said "$V")" = 0 ] && [ "$(rec "$V")" = left ] || fail 'one accepted without its work is closed, or not said'
step 'the second in auto'; ! grep -q 'stays open' "$T/out" && [ "$(said "$E")" = 1 ] && ! grep -q '^closed-outside' "$T/out" || fail 'said or closed again'
# a row of the one accepted the ordinary way, its acceptance taken away, recorded at the owner's word: the ticket stays untouched
reset_() { grep -v "^row $1 " .vid/tw/handed > "$T/rh"; cat "$T/rh" > .vid/tw/handed; awk -F'\t' -v r="$1" '$1 != r && index($1, r "-T") != 1' $D/state > "$T/rs"; cat "$T/rs" > $D/state; printf '2026-11-20T09:00:00Z\t%s\treset\tthe spec changed\tlanding\n' "$1" >> $D/rulings; }
reset_ ROW-001; ac_round accept "$O" "$AC_C" --outside "$W"; grep -qx "recorded 1 rows accepted outside ViD, by the owner's words — ROW-001" "$T/out" || fail 'the row of an accepted ticket is not recorded in GitHub auto'
same() { [ "$(st "$O")" = OPEN ] && [ "$(said "$O")" = 0 ] && [ "$(AC_N=$O; ac_comments)" = "$c0" ] && [ -z "$(rec "$O")" ]; }; same || fail 'its ticket was closed or commented'; step 'after that row'; same || fail 'its ticket was closed or commented at the next step'
# a close GitHub refuses: the acceptance on record and saved, no comment; tried again at each step, one comment in all
tkt S04 ROW-009; F=$N; : > "$T/no-close"; out "$F"; grep -qx "$F accepted" "$T/at-close" || fail 'the close came before the acceptance was saved'
[ "$(st "$F")" = OPEN ] && [ "$(said "$F")" = 0 ] && [ "$(rec "$F")" = accepted ] || fail 'a refused close left a comment, or no line to try again'
S1=$(git --git-dir="$SU" rev-parse refs/heads/vid-state/records); step 'refused again'; [ "$(said "$F")" = 0 ] && [ "$(rec "$F")" = accepted ] || fail 'a close refused twice left a comment, or no line'
rm "$T/no-close"; step 'closed'; [ "$(st "$F")" = CLOSED ] && [ "$(said "$F")" = 1 ] && [ "$(rec "$F")" = closed ] || fail 'the close was not tried again'
# the folder lost, its records restored as saved before the close; then the same with the issue reopened meanwhile
back() { sh "$CHECKS/github.sh" lock-free > "$T/out" 2>&1 || fail 'the lock could not be freed'; git --git-dir="$SU" update-ref refs/heads/vid-state/records "$S1"; cd "$T"; mkdir "$T/$1"; cd "$T/$1"
  sh "$CHECKS/github.sh" state-restore owner/vid-state > "$T/out" 2>&1 || fail 'the restore failed'; sh "$CHECKS/github.sh" lock-take ac > "$T/out" 2>&1 || fail 'no lock in the restored project'; [ "$(rec "$F")" = accepted ] || fail 'the toy: the restored record is not the one before the close'; }
back b1; step restored; [ "$(st "$F")" = CLOSED ] && [ "$(said "$F")" = 1 ] && [ "$(rec "$F")" = closed ] || fail 'a restored folder posted a second comment'
echo OPEN > "$FAKEGH/issues/$F/state"; back b2; step reopened; [ "$(st "$F")" = OPEN ] && [ "$(said "$F")" = 1 ] && [ "$(rec "$F")" = closed ] || fail 'one reopened since was closed again, or got a second comment'
# six at once, the first of them refused
L6=''; for i in 1 2 3 4 5 6; do tkt S04 "ROW-01$i"; L6="$L6 $N"; printf 'step-%s-%s\t%s\t%s\t%s\n' "$N" "$c12" "$N" "$AC_C" "$AC_C" >> $D/merges; echo "step-$N-$c12" >> $D/merged-prs; printf 'accepted-outside ticket=%s rows=- commit=%s words="%s" at=2026-11-19T09:00:00Z\n' "$N" "$c12" "$W" >> .vid/metrics-events; done
set -- $L6; F=$1; shift; done6() { k=0; for i in $L6; do [ "$(st "$i")$(said "$i")$(rec "$i")" != CLOSED1closed ] || k=$((k + 1)); done; echo $k; }
echo "$F" > "$T/no-close"; step 'six, the first refused'; [ "$(done6)" = 0 ] && [ "$(awk '$2 == "accepted" { n = $1 } END { print n }' $D/outside)" = "$F" ] || fail 'a close refused does not end the closes of the call, or does not go last'
step 'the five others'; [ "$(done6)" = 5 ] && [ "$(rec "$F")" = accepted ] && ! grep -q "#$F, accepted outside ViD, could not be closed" "$T/out" || fail "not five closed in one step: $(done6)"
rm "$T/no-close"; step 'the last'; [ "$(done6)" = 6 ] || fail 'the one left was not closed'
exit 0
