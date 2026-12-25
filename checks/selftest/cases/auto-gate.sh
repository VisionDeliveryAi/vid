#!/bin/sh
# Purpose: selftest case — no answer in the owner's place while automated mode is off, and none of what is the owner's alone while it is on. GitHub auto,
# fixtures/auto-scene.sh. Off: `--by delegate` is refused by queue.sh answer, land.sh, decide.sh rule and change.sh land, each saying in one
# line how to switch it on, nothing recorded; RM's answers by the spec go on. On, refused, nothing recorded and the question still open: the production yes;
# an answer the owner took back; two stages at once (the setup hold, and the question of the next stage beside this one, with the mode off too); a stage's end list that holds findings set aside; more rounds, or a known limit, for a row its step's stop holds with the product at fault; a close's limit; a finding made work with no broken promise named,
# or one the PRD lacks; a finding of a stage's low ones chosen; a draft that adds a row nobody's broken promise asks for, changes or takes out a row, or a requirement of the PRD, or deletes; a
# change to the spec somebody handed in; an answer that adds to or changes a test, or is a new choice. Taken: a known limit for a weak test, a finding that breaks a promise made a row and its draft landed as far as
# its landing goes. In GitHub manual the mode is none, so each is refused. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "auto-gate: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/auto-scene.sh"; au_scene "$T/toy"; Q7=$(qof findings:7); HOW='sh checks/queue.sh control auto on'
# off
refused 'a question of ViD'"'"'s own' "$HOW" own:1 --by delegate 'Monday'; refused 'a held row' "$HOW" held:ROW-001 --by delegate c 'thin'; refused 'a finding' "$HOW" "$Q7" --by delegate 2 known 'thin'
[ "$(grep -c . "$T/out")" = 1 ] || fail 'the refusal is not one line'
au_draft 1 finding:7:1 ROW-030; H0=$(git rev-parse HEAD); for c in "land.sh 1 --words yes --by delegate" "decide.sh rule ROW-001 limit --by delegate" "change.sh land 7 --words yes --by delegate"; do
  set -- $c; s=$1; shift; RC=0; sh "$CHECKS/$s" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] || fail "$s took an answer in the owner's place"; ok "$HOW"; done
[ "$(git rev-parse HEAD)" = "$H0" ] && [ ! -s .vid/decide/rulings ] || fail 'something landed or was ruled'
P='breaks REQ-001: a job is listed twice in one digest | no row: ROW-001, which compares one day with another | no answer against'
cp -Rp .vid "$T/vid0"; qs answer "$Q7" --by RM 1 row "$P"; [ "$RC" = 0 ] || fail "ViD's own ruling by the spec was refused while the mode is off"; rm -rf .vid; cp -Rp "$T/vid0" .vid
# on: what stays the owner's
au_on; X0=$(git --git-dir="$T/code.git" rev-parse main); C12=$(printf %.12s "$X0"); F=.vid/decide/stage/1/1; mkdir -p "$F/d1" "$F/cs"; cp -Rp .vid "$T/vid1"
printf 'issue\t1\ncommit\t%s\nasked\t2026-11-09T11:00:00Z\n' "$X0" > "$F/ask"; echo "$X0" > "$F/commit"; : > "$F/named"; : > "$F/passed"; tw_hand 'candidate 1'
tw_hand "stage-closed 1 | stand-in: RM at $C12 candidate 1"; printf 'production:1:1:7\tDeploy to production? yes or no\n' > "$F/yes"; qs sync
refused 'the production yes' "owner's alone" "$(qof production:1:1:7)" --by delegate yes 'go live'
refused 'two stages at once' 'two stages at once' "$(qof hold:1)" --by delegate continue 'build on'
rm -rf .vid; cp -Rp "$T/vid1" .vid
sed 's/^stage: .*/stage: 1/' .vid/RUN-STATE.md > "$T/rs"; cat "$T/rs" > .vid/RUN-STATE.md; qs ask own 'Shall the next stage start now, beside this one?' --gates nothing --for beside:1; QB=$(sed -n 's/^asked \(Q[0-9]*\) own .*/\1/p' "$T/out"); [ -n "$QB" ] || fail 'the scene is wrong: no question of two stages at once'
refused 'the next stage beside this one' "two stages at once is the owner's alone" "$QB" --by delegate 'yes, start it'; qs control auto off 'a look'; refused 'the same, the mode off' "two stages at once is the owner's alone" "$QB" --by delegate 'yes, start it'; no "$HOW"
qs control auto on 'Go on'; ok "- $QB (yours alone, running two stages at once): "
rm -rf .vid; cp -Rp "$T/vid1" .vid
# a stage's end list that holds findings set aside is the owner's to choose from; one of low findings alone is not
mkdir -p "$F/w1"; printf 'issue\t1\ncommit\t%s\nasked\t2026-11-09T11:00:00Z\n' "$X0" > "$F/ask"; echo "$X0" > "$F/commit"; : > "$F/named"; : > "$F/w1/done"; printf '1\tfinding:7:2\trule medium — the export test is thin — the export — read it\n2\tstage:1:1:1\tfinding: bug low — a wide margin — the digest — look\n' > "$F/lows"; printf 'finding: bug low — a wide margin — the digest — look\n' > "$F/findings"
cp -Rp .vid "$T/vid2"; printf '2026-11-10T09:00:00Z\tfinding:7:2\twaits\tonly the test is thin\tRM\twaits for the end of stage 1: finding: rule medium — the export test is thin — the export — read it\n' >> "$QD/answers"; qs sync; QL=$(qof stage:1:1:lows); [ -n "$QL" ] || fail "the scene is wrong: no list at the stage's end"
refused 'a list that holds findings set aside' 'set aside' "$QL" --by delegate act none 'all of them can stay'; qs answer "$QL" act none 'leave them'; [ "$RC" = 0 ] || fail 'the owner could not choose'
rm -rf .vid; cp -Rp "$T/vid2" .vid; sed 1d "$F/lows" > "$T/lw"; cat "$T/lw" > "$F/lows"; qs sync; refused 'low findings chosen' 'no promise asks for' "$(qof stage:1:1:lows)" --by delegate act 2 'the margin'; qs answer "$(qof stage:1:1:lows)" --by delegate act none 'only a margin'; [ "$RC" = 0 ] || fail 'low findings alone were refused'; qs back stage:1:1:1 'ask me again'; [ "$RC" = 0 ] && grep -qxF "$(qof stage:1:1:lows)" "$QD/unsaid" || fail 'a low finding taken back does not bring its list up again'
refused "a stage's list with an answer taken back" 'the owner took an answer back here' "$(qof stage:1:1:lows)" --by delegate act none 'only a margin'
# and a list that holds a finding of a ticket where the owner took one back
rm -rf .vid; cp -Rp "$T/vid2" .vid; printf '2026-11-10T09:00:00Z\tback:finding:7:2\tknown\tthe feature works\towner\truled\n' >> "$QD/answers"; qs sync; QL=$(qof stage:1:1:lows); [ -n "$QL" ] || fail 'the scene is wrong: no list with a finding taken back'
for b in delegate RM; do refused "a list with a finding taken back, by $b" 'the owner took an answer back here' "$QL" --by "$b" act none 'all can stay'; done
rm -rf .vid; cp -Rp "$T/vid1" .vid
refused 'a broken promise set aside' 'weaker promise' "$Q7" --by delegate 1 waits 'breaks REQ-001, and it can wait'
refused "more rounds past the step's stop" "its step's stop" held:ROW-002 --by delegate b 2 'once more'
refused 'a known limit where the product fails' 'weaker promise' held:ROW-002 --by delegate c 'leave it'
refused 'a test changed' 'changes a test or adds one' held:ROW-001 --by delegate d 'say which export'; refused 'a follow-up test' 'changes a test or adds one' held:ROW-001 --by delegate e 'carry it'; refused 'a new choice' 'adds to the spec' own:2 --by delegate 'Two languages; new choice'
refused 'a finding made work, no promise named' 'breaks <id>' "$Q7" --by delegate 1 row 'fix it, it is better so'
refused 'a finding made work, no such promise' 'REQ-999' "$Q7" --by delegate 1 fix 'breaks REQ-999: x | no row: none near | no answer against'
refused 'a broken promise left as a known limit' 'weaker promise' "$Q7" --by delegate 1 known 'breaks REQ-001, and we leave it'
cp -Rp .vid "$T/vid2"; printf 'ROW-002\tROW-002\theld\tevidence missing\tnot-proven\theld — accepted by ruling\t2\tpassed\tw\t1\tw\n' > .vid/decide/pr-4-$AU_h.rows; refused "more rounds for a row its step's stop holds, its line saying another reason" "its step's stop" held:ROW-002 --by delegate b 2 'again'; rm -rf .vid; cp -Rp "$T/vid2" .vid
qs keys; grep -q "^finding:7:3$TB\|^findings:7$TB" "$T/out" || fail 'a refused finding is not open any more'
# the drafts
au_draft 1 - ROW-030; refused 'a row nobody asked for' 'a new promise' draft:1 --by delegate yes 'land it'
au_draft 2 finding:7:1 ROW-030; refused 'a row for a finding not ruled' 'a new promise' draft:2 --by delegate yes 'land it'
cp -Rp .vid "$T/vid2"; qs answer "$Q7" 1 no 'do not add this'; au_draft 2 finding:7:1 ROW-030; refused 'a row for a finding the owner turned down' 'a new promise' draft:2 --by delegate yes 'land it'; rm -rf .vid; cp -Rp "$T/vid2" .vid
au_draft 3 finding:7:1 -; grep -v '^ROW-019 ' INVENTORY.md > "$X/files/INVENTORY.md"; refused 'a row taken out' 'changes or takes out' draft:3 --by delegate yes 'land it'
au_draft 4 finding:7:1 -; sed 's/^\(REQ-001 .*\)$/\1 and more/' PRD.md > "$X/files/PRD.md"; ! cmp -s PRD.md "$X/files/PRD.md" || fail 'the scene is wrong: no REQ-001 line'; refused 'a requirement changed' 'PRD.md' draft:4 --by delegate yes 'land it'
au_draft 6 finding:7:1 -; { cat PRD.md; echo 'A-309 | human | 2026-11-16 | Q: which day? | A: Monday | settles: REQ-001'; } > "$X/files/PRD.md"; refused 'an answer put in the spec' 'changes PRD.md' draft:6 --by delegate yes 'land it'
au_draft 5 finding:7:1 -; echo STAGES.md > "$X/deleted"; refused 'a file deleted' 'deletes' draft:5 --by delegate yes 'land it'
RC=0; sh "$CHECKS/land.sh" 4 --words 'land it' --by delegate > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] || fail 'land.sh took it'; ok 'PRD.md'; [ "$(git rev-parse HEAD)" = "$H0" ] || fail 'something landed'
# taken
qs answer held:ROW-001 --by delegate c 'the feature works, only the test is thin'; [ "$RC" = 0 ] && [ "$(ans held:ROW-001)" = 'c delegate' ] || fail 'a known limit for a weak test was refused'
qs answer "$Q7" --by delegate 1 row "$P"; [ "$RC" = 0 ] && [ "$(ans finding:7:1)" = 'row delegate' ] || fail 'a finding that breaks a promise was refused'
qs answer draft:2 --by delegate yes 'land it'; no 'a new promise'
# GitHub manual: every question is the owner's
printf 'setup-answered key=github-mode value="manual" words="manual" at=2026-11-03T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied; refused 'GitHub manual' "GitHub auto's alone" own:2 --by delegate 'yes'; no "$HOW"
echo 'auto-gate: ok'
