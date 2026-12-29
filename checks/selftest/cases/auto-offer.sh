#!/bin/sh
# Purpose: selftest case — ViD's one offer of automated mode a project (AUTO-START R9; checks/round.sh step, checks/queue.sh ask own … --for auto,
# answer, turn, checks/close-end.sh), on the ticket writer's toy and the fake gh. In GitHub auto, its plan ratified, a step asks it once in its own
# fixed words, after any other question of the step; never before the plan is ratified, never where the mode was ever switched, never in GitHub manual.
# It gates nothing; once a wait has named it the next question is still asked, and the project's end does not wait for it. Nobody but the owner
# answers it, in automated mode neither. Their yes switches the mode on in their words; their no is recorded, and neither is asked again; a switch
# said elsewhere closes it. It is no item of the owner's list. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
fail() { echo "auto-offer: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/tell.sh"
QS=$CHECKS/queue.sh; QD=.vid/decide/queue; W0='**May I run in automated mode?** Then I answer the questions that would be yours, go on, and keep a list you can take answers back from. I still leave to you: going live, taking a site down, publishing, money and accounts, new repositories, deleting data, running two stages at once, and any change that weakens a promise of your product or adds a new one. **Yes:** I switch it on now. **No:** I ask you each question, as today. You can say "automated mode on" or "automated mode off" at any time.'
qs() { RC=0; sh "$QS" "$@" > "$T/out" 2>&1 || RC=$?; }
ok() { grep -qF -- "$1" "$T/out" || fail "no line: $1"; }
no() { ! grep -qF -- "$1" "$T/out" || fail "a line: $1"; }
offers() { cut -f4- "$QD/own" 2>/dev/null | grep -cxF "$W0${TB}auto" || :; }
none() { [ "$(offers)" = 0 ] || fail "it was offered: $1"; }
keep() { cd "$T"; rm -rf "$1"; mkdir "$1"; for f in toy gh *.git; do cp -R "$f" "$1/$f"; done; cd "$T/toy"; }   # the project and its GitHub, kept as they are
back() { cd "$T"; for f in toy gh *.git; do rm -rf "${T:?}/$f"; cp -R "$1/$f" "$f"; done; cd "$T/toy"; }
te_toy "$T/toy"; none 'the setup names no mode'
printf 'setup-answered key=github-mode value="auto" words="auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup; keep v0
# nowhere it may not be
mv .vid/plan/ratified "$T/rat"; rd step; none 'the plan is not ratified'
back v0; te_manual; rd step; none 'GitHub manual'; qs ask own "$W0" --gates nothing --for auto; [ "$RC" != 0 ] || fail 'asked in GitHub manual'; ok "GitHub auto's alone"
for s in 'on' 'on off'; do back v0; mkdir -p "$QD"; for v in $s; do printf '2026-11-20T09:00:00Z\tcontrol:auto\t%s\ttheir words\towner\tdone\n' "$v" >> "$QD/answers"; done; rd step; none "the mode was switched before ($s)"; done
# once: asked by a step, after a question the step found, its words fixed, gating nothing
back v0; rd step; [ "$(offers)" = 1 ] || fail 'not offered, or in other words'; K=own:$(awk -F'\t' '$5 == "auto" { print $1 }' "$QD/own"); Q=$(awk -F'\t' -v k="$K" '$1 == k { print $2 }' "$QD/ids"); ok "$Q"
[ "$(awk -F'\t' -v k="$K" '$1 == k { print $2 }' "$QD/items")" = nothing ] || fail 'it gates something'; rd step; [ "$(offers)" = 1 ] || fail 'offered twice'; no "$Q"
qs ask own "$W0" --gates nothing --for auto; [ "$RC" != 0 ] || fail 'queue.sh asked it twice'; ok 'asked already'
qs list; ok 'yes|no "<words>"'
# no item of the owner's list (AUTO-START-FIXES 6): never in sorted or open, no sort is refused for lack of it, one that names it is; an older
# list that held it, sorted, drops it at the next sync; its Q number, its words and its answers stay
BL=$QD/backlog; SO=$QD/sorted; notin() { cut -f1,2 "$BL" 2>/dev/null | grep -qxF "$Q$TB$K" && awk -F'\t' -v q="$Q" '$1 == q && $3 != "done" { f = 1 } END { exit !f }' "$BL" && fail "the offer is an item: $1"
  for v in sorted open; do qs $v; [ "$RC" = 0 ] || fail "$v failed: $1"; ! grep -qE "(^| |,)$Q([^0-9]|\$)|automated mode" "$T/out" || fail "the offer is in $v: $1"; done; qs list; ok "$Q"; ok 'yes|no "<words>"'; [ "$(awk -F'\t' -v k="$K" '$1 == k { print $2 }' "$QD/ids")" = "$Q" ] || fail "its number changed: $1"; }
notin 'never sorted'; qs backlog add 'call the bank'; B1=$(sed -n 's/^added //p' "$T/out"); notin 'with an item beside it'
todo() { printf 'line todo %s\ntitle Pick one\ndo Say which\nwhat The team waits for this.\nask Which one?\nchoice The first\nchoice The second\nthen The team is told.\n\n' "$1"; }
rest() { qs open; awk -F'\t' 'NF > 5 { print $1 }' "$T/out" | while read -r i; do printf 'line later %s\nwhat some day\nthen in spring\n\n' "$i"; done; }
rest > "$T/s"; grep -q "^line later $B1\$" "$T/s" || fail 'the toy has no open item'; qs sort "$T/s"; [ "$RC" = 0 ] || fail 'a sort without the offer is refused'; notin 'after a sort'
{ rest; todo "$Q"; } > "$T/s"; qs sort "$T/s"; [ "$RC" != 0 ] || fail 'a sort that names the offer is taken'; ok "$Q is not open"
printf '%s\t%s\tto do\tyou\t%s\tyes|no "<words>"\t-\t2026-11-20T09:00:00Z\t-\n' "$Q" "$K" "$(sed -n "s/^$K$TB[^$TB]*$TB//p" "$QD/items")" >> "$BL"; { todo "$Q"; printf 'sum %s 1.1 to-do\n' "$Q"; } >> "$SO"
qs sync; [ "$RC" = 0 ] || fail 'the sync of an older list failed'; notin 'an older list that held it'; rest > "$T/s"; qs sort "$T/s"; [ "$RC" = 0 ] || fail 'a sort of an older list is refused'; notin 'an older list sorted again'
# held in one line with another item: the line goes, that item is to sort again, the other lines keep their numbers
old() { awk -F'\t' -v q="$Q" -v OFS='\t' '$1 == q { $3 = "to do"; $7 = "-"; $9 = "-" } { print }' "$BL" > "$T/bl"; cat "$T/bl" > "$BL"; }
qs backlog add 'call the shop'; B2=$(sed -n 's/^added //p' "$T/out"); { rest | awk -v a="$B1" -v b="$B2" '$1 == "line" { x = ($3 == a || $3 == b) } !x'; todo "$B1"; todo "$B2"; } > "$T/s"; qs sort "$T/s"; [ "$RC" = 0 ] || fail 'the sort before the mixed line'; old
sed -e "s/^line todo $B1\$/line todo $Q,$B1/" -e "s/^sum $B1 .*/&\\
new May I run in automated mode?/" "$SO" > "$T/so"; cat "$T/so" > "$SO"; grep -q "^line todo $Q,$B1\$" "$SO" && grep -q '^new May I run in automated mode' "$SO" || fail 'no mixed line made'
qs sync; notin 'one line with another item'; qs sorted; ok "unsorted $B1"; ok "line todo 1.2 $B2"; no "unsorted $B2"
# in nobody's way: open and named, the next question is still asked; it holds no end
rm -f "$QD/asking" "$QD/unsaid"; qs ask own 'Which day does the week start on?' --gates ROW-005; A=$(sed -n 's/^asked \(Q[0-9]*\) own .*/\1/p' "$T/out")
printf '%s\n%s\n' "$Q" "$A" > "$QD/unsaid"; : > "$QD/asking"; qs turn; [ "$(sed -n 1p "$T/out")" = "$A" ] || fail 'the offer went before a question that holds work'
qs answer "$A" 'Monday'; [ "$RC" = 0 ] || fail 'the question was not answered'; qs turn; [ "$(sed -n 1p "$T/out")" = "$Q" ] || fail 'the offer is not named in its turn'
qs ask own 'Is the footer in two languages?' --gates ROW-006; B=$(sed -n 's/^asked \(Q[0-9]*\) own .*/\1/p' "$T/out"); ok "say to the owner now, as text: $B: "
sh "$CHECKS/close.sh" endconds > "$T/out" 2>&1 || :; no "$Q open"; ok "$B open"
# the owner's alone, the mode off or on
cp "$QD/answers" "$T/a0"; for b in delegate RM owner; do qs answer "$Q" --by $b yes 'go on'; [ "$RC" != 0 ] || fail "$b answered it"; cmp -s "$T/a0" "$QD/answers" || fail "an answer of $b's was recorded"; done
qs answer "$Q" 'go on then'; [ "$RC" != 0 ] || fail 'an answer that is neither yes nor no was taken'; cmp -s "$T/a0" "$QD/answers" || fail 'it was recorded'
keep v1
# no: recorded, never asked again
qs answer "$Q" no "$(printf 'ask me\neach time')"; [ "$RC" = 0 ] || fail 'the no was refused'; grep -q "${TB}$K${TB}no${TB}ask me each time${TB}owner${TB}" "$QD/answers" || fail 'the no is not on record'; ! grep -q '^answers: auto' .vid/RUN-STATE.md || fail 'a no switched it on'
rd step; [ "$(offers)" = 1 ] || fail 'asked again after a no'; qs keys; no "$K"
# yes: the mode is on, in their words
back v1; qs answer "$Q" yes 'yes, go on alone'; [ "$RC" = 0 ] || fail 'the yes was refused'; ok 'Automated mode is on.'; grep -q '^answers: auto 20' .vid/RUN-STATE.md || fail 'the yes did not switch it on'
grep -q "${TB}control:auto${TB}on${TB}yes, go on alone${TB}owner${TB}done" "$QD/answers" || fail 'the switch is not in their words'; qs keys; no "$K"; rd step; [ "$(offers)" = 1 ] || fail 'asked again after a yes'
# said elsewhere: closed by the switch; and automated mode never answers it
back v1; qs control auto on 'automated mode on'; [ "$RC" = 0 ] || fail 'the switch was refused'; qs keys; no "$K"
cp "$QD/answers" "$T/a0"; qs answer "$Q" --by delegate yes 'go on'; [ "$RC" != 0 ] || fail 'automated mode answered it'; cmp -s "$T/a0" "$QD/answers" || fail 'its answer was recorded'
echo 'auto-offer: ok'
