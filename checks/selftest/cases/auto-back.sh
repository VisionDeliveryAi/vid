#!/bin/sh
# Purpose: selftest case — the owner takes back an answer given in their place (checks/queue.sh back <key> ["<words>"]). GitHub auto,
# fixtures/auto-scene.sh, automated mode on. With no words it changes no record and says what rests on the answer (a later answer that names
# its key, a draft made from it) and what undoing costs; the owner's own answer, one of nobody and a --by are refused. With their words and nothing landed: the
# question is open again, on no list of what was decided for them, ViD's first answer whole in answers-back with their words; a known
# finding's line is out of the known findings, kept while another known finding has the same words, one ViD did not add kept too; a finding moved is moved no more, one set aside is asked again;
# its draft is off the list, a draft made for another key too is to be drafted again for that one alone; no other finding of the ticket
# changes; no line is taken out of answers or rulings, which other scripts count. A held row is held again and its question open, until its ticket is accepted. Once
# something landed, was accepted or was posted: nothing opens again, the owner's words stand in ViD's place, and the change goes through the
# door. What is taken back is the owner's alone from then on: no answer to it in their place, by the mode or by the spec, under its key, under another number in a
# newer report, or by a ruling past the queue, until the owner has answered it. The list keeps its numbers. A late take-back, after the mode is off, does the same. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "auto-back: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/auto-scene.sh"; au_scene "$T/toy"; Q7=$(qof findings:7); KN=.vid/tw/known-findings; BK=$QD/answers-back
P='breaks REQ-001: a job is listed twice in one digest | no row: ROW-001, which compares one day with another | no answer against'
notown() { sh -c '. "$1/lib.sh"; notowner' x "$CHECKS" | cut -f2; }
recs() { cat "$QD/answers" "$QD/doors" "$QD/moves" "$BK" "$KN" .vid/decide/state .vid/decide/rulings .vid/decide/halted .vid/metrics-events 2>/dev/null | cksum; ls .vid/decide/drafts/* 2>/dev/null | cksum; }
alone() { cksum < "$QD/answers" > "$T/an0"; qs answer "$@"; [ "$RC" != 0 ] || fail "answered in the owner's place after a take-back: $*"; ok 'the owner took an answer back here, so it is theirs alone; nothing recorded'; cksum < "$QD/answers" | cmp -s - "$T/an0" || fail "a refusal was recorded: $*"; }
item() { qs keys; grep -q "^$1$TB" "$T/out"; }
au_on
qs answer own:1 --by delegate 'Monday, by REQ-001'; qs answer "$Q7" --by delegate 2 known 'the feature works; rests on own:1'; [ "$(ans finding:7:2)" = 'known delegate' ] || fail 'the scene is wrong: no known finding'
qs answer "$Q7" --by delegate 1 row "$P"; au_draft 1 finding:7:1 ROW-030; qs answer own:2 'Yes, both'; L7='rule medium — the export test is thin — the export — read it'; grep -qxF "$L7" "$KN" || fail 'the scene is wrong: the finding is not known'
# said first, nothing changed
recs > "$T/r0"; qs back own:1; [ "$RC" = 0 ] || fail 'the look was refused'; ok 'rests on it: finding:7:2 — the feature works'; ok 'undoing costs: nothing'; ok 'Nothing is changed'; qs back finding:7:1; ok 'draft 1'; ok 'undoing costs: draft 1 is thrown away'
qs back own:2 'no'; [ "$RC" != 0 ] || fail "the owner's own answer was taken back"; qs back own:7 'no'; [ "$RC" != 0 ] || fail 'an answer nobody gave was taken back'; qs back own:1 --by RM; [ "$RC" != 0 ] || fail 'taken back by RM'; ok "the owner's"; qs back own:1 ' '; [ "$RC" != 0 ] || fail 'taken back with empty words'
recs | cmp -s - "$T/r0" || fail 'a look or a refusal changed a record'
# known, moved, ruled: one finding each, the others as they were
n0=$(grep -c . "$QD/answers"); qs back finding:7:2 'No, that test matters'; [ "$RC" = 0 ] || fail 'the take-back was refused'; ok 'taken back'; item findings:7 || fail 'the finding is not open again'
[ "$(grep -c . "$QD/answers")" -ge "$n0" ] || fail 'a line of answers is gone'; ! grep -qxF "$L7" "$KN" || fail 'the finding is still known'; [ "$(ans finding:7:1)" = 'row delegate' ] && [ -z "$(ans finding:7:2)" ] || fail 'another finding changed, or this one is still answered'
! notown | grep -qx 'finding:7:2' || fail 'it is still said to be decided for the owner'; grep "${TB}finding:7:2${TB}undone${TB}No, that test matters${TB}" "$BK" | grep -q "the feature works; rests on own:1${TB}delegate" || fail "ViD's first answer or the owner's words are not kept"
# the owner's alone now, by its key, by its ticket, and under another number in a newer report
alone "$Q7" --by delegate 2 known 'the feature works'; alone "$Q7" --by RM 2 known 'by the spec'
cp -Rp .vid "$T/vid4"; printf 'finding: %s\n' "$L7" > .vid/results/pr-4-ffffffffffff.txt; touch -t 203501010000 .vid/results/pr-4-ffffffffffff.txt; grep -v "${TB}finding:7:1${TB}" "$QD/answers" > "$T/an"; cat "$T/an" > "$QD/answers"
item findings:7 && grep -q ' 0 high, 1 medium, 0 low ' "$T/out" || fail 'the scene is wrong: the finding is not alone in a newer report'; alone "$Q7" --by delegate 1 known 'the feature works'; alone "$Q7" --by RM 1 known 'by the spec'; rm -rf .vid; cp -Rp "$T/vid4" .vid
qs control auto off 'a look'; qs control auto on 'Go on'; ok "- $Q7 (yours alone, an answer taken back): "; rm -rf .vid; cp -Rp "$T/vid4" .vid
qs answer "$Q7" 2 known 'mine now'; [ "$(ans finding:7:2)" = 'known owner' ] || fail 'the owner could not answer it anew'
# two known with the same words
sed 's/^finding: bug high .*/finding: rule medium — the export test is thin — the export — read it/' .vid/results/pr-4-$AU_h.txt > "$T/rs"; cat "$T/rs" > .vid/results/pr-4-$AU_h.txt; qs answer "$Q7" --by delegate 3 known 'the same thing'; qs back finding:7:3 'no'; [ "$RC" = 0 ] || fail 'the second was refused'; grep -qxF "$L7" "$KN" || fail 'a finding still known by another answer is known no more'
printf '2026-11-10T09:00:00Z\tfinding:7:3\tlater 2\tno promise broken\tdelegate\tmoved to stage 2\n' >> "$QD/answers"; printf 'finding:7:3\t2\tx\tstage 1\n' >> "$QD/moves"; grep -q '^finding:7:3' "$QD/moves" || fail 'the scene is wrong: not moved'; qs back finding:7:3 'now, please'; ! grep -q '^finding:7:3' "$QD/moves" || fail 'the finding is still moved'
# its draft, and one it shares
au_draft 2 finding:7:1,finding:7:3 ROW-031; alone "$Q7" --by delegate 3 row "$P"; printf '2026-11-10T09:30:00Z\tfinding:7:3\trow\t%s\tdelegate\tto the door: SP drafts its row\n' "$P" >> "$QD/answers"; echo finding:7:3 >> "$QD/doors"; qs back finding:7:1 'not this'; [ "$RC" = 0 ] || fail 'a finding with a draft was refused'; [ -f .vid/decide/drafts/1/declined ] || fail 'its draft still asks'; [ -f .vid/decide/drafts/2/replaced ] && [ ! -f .vid/decide/drafts/2/declined ] || fail 'the shared draft still asks'
ok 'door: /vid fix'; ok 'finding:7:3'; [ "$(ans finding:7:3)" = 'row delegate' ] || fail 'the other finding of the shared draft changed'; ! grep -qxF finding:7:1 "$QD/doors" && grep -qxF finding:7:3 "$QD/doors" || fail 'the doors are wrong'; ! item draft:1 && ! item draft:2 || fail 'a draft is still a question'
# one set aside in their place: said as such, and open again
cp -Rp .vid "$T/vid3"; printf '4 7 %s open= at=2026-11-10T08:00:00Z\n' "$AU_h" > .vid/decide/accepted-at; echo 4 > .vid/decide/merged-prs; qs answer "$Q7" 1 no 'fine'; qs answer "$Q7" 3 no 'fine'; [ -z "$(ans finding:7:2)" ] || { grep -v "finding:7:2${TB}" "$QD/answers" > "$T/an"; cat "$T/an" > "$QD/answers"; }
qs answer "$Q7" --by delegate 2 waits 'only the test for it is thin'; [ "$RC" = 0 ] || fail 'a finding could not be set aside in their place'; qs sync; ! item findings:7 || fail 'a finding set aside is still asked'; qs control auto list; ok "only the test for it is thin — waits for its stage's end [finding:7:2]"
qs back finding:7:2; ok 'the question is open again'; qs back finding:7:2 'show me that one'; [ "$RC" = 0 ] && item findings:7 || fail 'a finding set aside is not open again'; grep -qxF "$Q7" "$QD/unsaid" || fail 'it is not in its turn to be said'; rm -rf .vid; cp -Rp "$T/vid3" .vid
# a held row
r0=$(grep -c . .vid/decide/rulings || :); qs answer held:ROW-001 --by delegate c 'only the test is thin'; [ "$(cut -f2 .vid/decide/state | head -n 1)" = 'known limit' ] || fail 'the scene is wrong: no known limit'
sed 's/^\(ROW-001	ROW-001	\)held/\1known limit/' .vid/decide/pr-4-$AU_h.rows > "$T/rw"; cat "$T/rw" > .vid/decide/pr-4-$AU_h.rows; cp -Rp .vid "$T/vid1"   # as the round's next decision writes it
qs back held:ROW-001 'show it to me'; [ "$RC" = 0 ] || fail 'a held row was not taken back'; item held:ROW-001 || fail 'the held row is no question again'; [ "$(cut -f2 .vid/decide/state | head -n 1)" = held ] && grep -q '^row ROW-001 held' .vid/tw/handed || fail 'the row is not held again'
[ "$(grep -c . .vid/decide/rulings)" -gt "$r0" ] && ! notown | grep -qx 'held:ROW-001' || fail 'the ruling still counts as decided for the owner'; cut -f2,3 .vid/decide/halted | grep -q '^ROW-001' || fail 'nothing holds the row at the next decision'
alone held:ROW-001 --by delegate c 'only the test is thin'; for b in delegate stand-in RM; do RC=0; sh "$CHECKS/decide.sh" rule ROW-001 limit --by "$b" > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] && [ "$(cut -f2 .vid/decide/state | head -n 1)" = held ] || fail "a row taken back was ruled past the queue by $b"; ok 'took a ruling back on ROW-001'; done
qs answer held:ROW-001 d 'say which export'; [ "$RC" = 0 ] || fail 'the owner could not rule it anew'
sed '1s/	[^	]*	/	held	/' .vid/decide/state > "$T/st"; cat "$T/st" > .vid/decide/state; qs answer held:ROW-001 --by delegate c 'only the test is thin'; [ "$RC" = 0 ] || fail "asked anew after the owner's answer, it takes none in their place"
rm -rf .vid; cp -Rp "$T/vid1" .vid; printf '4 7 %s open= at=2026-11-10T10:00:00Z\n' "$AU_h" > .vid/decide/accepted-at; qs back held:ROW-001; ok 'accepted'; qs back held:ROW-001 'show it to me'; [ "$RC" = 0 ] || fail 'an accepted one was refused'
[ "$(cut -f2 .vid/decide/state | head -n 1)" = 'known limit' ] || fail 'an accepted row was opened again'; ! notown | grep -qx 'held:ROW-001' || fail 'an accepted one still counts as decided for the owner'; ok 'door: /vid fix'; grep -q "${TB}held:ROW-001${TB}correction${TB}show it to me" "$BK" || fail 'the correction is not kept'
# landed
: > .vid/decide/drafts/2/landed; rm -f .vid/decide/drafts/2/replaced; qs back finding:7:3; ok 'draft 2 landed'; qs back finding:7:3 'take it out again'; [ "$RC" = 0 ] || fail 'a landed one was refused'; ok 'door: /vid fix'; [ "$(ans finding:7:3)" = 'row owner' ] || fail "the owner's words do not stand in its place"; item findings:7 && grep -q ' 0 high, 1 medium, 0 low ' "$T/out" || fail 'a landed one opened again'   # finding 1 alone, taken back above
# an answer posted on a watch issue is corrected, a watch finding moved to a later stage is open again
QW3=$(sh "$QS" ask own 'Is the digest sent at eight?' --for watch:61 2>&1 | sed -n 's/^asked \(Q[0-9]*\) own .*/\1/p'); KW=$(awk -F'\t' -v q="$QW3" '$2 == q { print $1 }' "$QD/ids"); [ -n "$KW" ] || fail 'the scene is wrong: no question for a watch finding'
printf '2026-11-10T10:00:00Z\t%s\t-\tAt eight\tdelegate\tanswered\n2026-11-10T10:00:00Z\twatch:62\tlater 2\tnext stage\tdelegate\tmoved\n' "$KW" >> "$QD/answers"
qs back "$KW"; ok 'posted on GitHub'; qs back "$KW" 'at nine'; ok 'door: /vid fix'; ok 'takes that back: at nine'; [ "$(ans "$KW")" = '- owner' ] || fail 'a posted answer opened again'; qs back watch:62 'now'; ok 'open again'; [ -z "$(ans watch:62)" ] || fail 'a watch finding is still moved'
# the list keeps its numbers, and one taken back is said as such; after the mode is off too
qs control auto list; grep -q '^1\. Monday, by REQ-001' "$T/out" && grep -q '^2\. taken back' "$T/out" || fail 'the list lost its numbers or a take-back'; qs control auto off 'back'; qs back own:1 'Sunday'; [ "$RC" = 0 ] && item own:1 || fail 'an answer was not taken back once the mode is off'
echo 'auto-back: ok'
