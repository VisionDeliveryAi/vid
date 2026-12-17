#!/bin/sh
# Purpose: selftest case — ENGINEERS-WATCH EW-6's file, the console's `.vid-watch/console.json`, as checks/watch.sh writes it on
# watch-cards' fixture (fixtures/watch-project.sh): format 1, the common form's keys; its cards are `list --all`'s, in that order,
# each with its fields, flags, decisions, probes and commit; its DevAgent part holds only this DevAgent's tickets, each with its eleven
# rungs in DevAgent's order and a rung with no record not done; the board parsed; with the board unreadable, board is null and refresh
# says so in one line; `form <id> <fields file>` puts the form's draft and its check marks in the file; mode manual is carried.
# Each card's trace and questions are in its own file (LIVE-PANELS §7). Needs jq to read the file (skips without it). Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
command -v jq > /dev/null 2>&1 || { echo 'watch-console: needs jq'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "watch-console: $*" >&2; [ ! -f "$T/out" ] || sed -n 1,30p "$T/out" >&2; exit 1; }
WS=$CHECKS/watch.sh; [ -f "$WS" ] || fail 'there is no checks/watch.sh'
. "$CHECKS/selftest/fixtures/watch-project.sh"; HOME=$T/home; mkdir -p "$HOME"; export HOME
wp_build
ws() { RC=0; ( cd "$T/w" && FAKE_GH_LOGIN=$(sed -n 's/^login: //p' watch-note.txt) sh "$WS" "$@" ) > "$T/out" 2>&1 < /dev/null || RC=$?; }
J=$T/w/.vid-watch/console.json
ws refresh; [ "$RC" = 0 ] || fail "refresh exited $RC"; [ -f "$J" ] || fail 'refresh wrote no console.json'
jq -e . "$J" > /dev/null 2>&1 || fail 'console.json does not parse'
q() { jq -r "$1" "$J"; }
[ "$(q .format)" = 1 ] || fail 'format is not 1'
for k in written mode name login lanes keeps project stage about projectRight notes counts now next tickets agents runs log logMore questions questionsMore standIns hours cards board form; do
  [ "$(jq --arg k "$k" 'has($k)' "$J")" = true ] || fail "console.json has no $k"; done
[ "$(q .mode)" = auto ] && [ "$(q .name)" = s ] && [ "$(q .login)" = ana-eng ] && [ "$(q .keeps)" = ana-eng ] && [ "$(q .projectRight)" = true ] || fail 'the head (mode, name, login, keeps, projectRight) is not as the records'
[ "$(q '.notes.behind')" = true ] && q '.notes.why' | grep -q 'tickets/10.txt' && [ -n "$(q '.notes.saved')" ] || fail 'the notes chip does not say the failed save standing'
for k in held open merged mergedOf agents runs testMinutes questions answered lost newForYou; do [ "$(jq -r --arg k "$k" '.counts[$k] | type' "$J")" = number ] || fail "counts.$k is no number"; done
[ "$(q '.counts.held')" = 3 ] && [ "$(q '.counts.open')" = 1 ] && [ "$(q '.counts.merged')" = 2 ] && [ "$(q '.counts.agents')" = 3 ] || fail "the counts are not the records': $(q .counts)"
# the cards are list --all's, in order
ws list --all; sed -n 's/^[0-9]*\. \([^|]*[^| ]\) |.*/\1/p' "$T/out" > "$T/ids"; q '.cards[].id' > "$T/cids"
cmp -s "$T/ids" "$T/cids" || fail 'the cards of console.json are not list --all'"'"'s, in order'
for k in id family what who why when binds held undo moved overlaps struggle checked flags module size isNew mine thisDevAgent allLanes checkedState decide k reach decisions probes commit; do
  [ "$(jq --arg k "$k" '[.cards[] | has($k)] | all' "$J")" = true ] || fail "a card has no $k"; done
[ "$(jq -r '.cards[] | select(.id == "ac#11.1") | [.flags[].n] | map(tostring) | join(",")' "$J")" = 4 ] || fail 'ac#11.1 does not carry flag 4 alone'
[ "$(jq -r '.cards[] | select(.id == "pr#11.1") | .decide.ok' "$J")" = true ] || fail 'Decide is not on for a card of her own open ticket'
[ "$(jq -r '.cards[] | select(.id == "ac#13") | .decide.ok' "$J")" = false ] || fail "Decide is on for another DevAgent's ticket"
[ "$(jq -r '.cards[] | select(.id == "ac#4") | .decide.ok' "$J")" = false ] || fail 'Decide is on for a merged ticket'
[ "$(jq -r '.cards[] | select(.id == "si ROW-1@#4") | .checkedState' "$J")" = doubt ] || fail "ben-eng's doubt is not the card's checked state"
[ "$(jq -r '.cards[] | select(.id == "si ROW-1@#4") | .reach.onStandIn' "$J")" = 1 ] || fail 'the reach of si ROW-1@#4 is not in the file'
# LIVE-PANELS §7: a card's trace and questions are in a file of their own, <cardsDir>/<k>.json beside console.json
tr_() { cat "$T/w/.vid-watch/$(q .cardsDir)/$(jq -r --arg i "$1" '.cards[] | select(.id == $i) | .k' "$J").json"; }
[ "$(tr_ D-004 | jq '.trace | length')" -ge 5 ] || fail 'the trace of D-004 is not in its file'
[ "$(jq -r '.cards[] | select(.id == "pr#11.1") | .commit' "$J")" = "$WP_C2" ] || fail "pr#11.1's commit is not its head's line's commit"
[ "$(tr_ D-002 | jq '.questions | length')" = 3 ] || fail 'a P card does not carry its family'"'"'s three questions'
# the DevAgent tab: only this DevAgent's tickets, eleven rungs each, in order
[ "$(q '[.tickets[].ticket] | sort | map(tostring) | join(",")')" = 3,6,10 ] || fail "the DevAgent tab holds tickets $(q '[.tickets[].ticket] | map(tostring) | join(",")')"
[ "$(q '[.tickets[] | .rungs | length] | unique | map(tostring) | join(",")')" = 11 ] || fail 'a ticket has not eleven rungs'
[ "$(q '.tickets[0].rungs | map(.name) | join(",")')" = 'Claimed,Environment,Tests first,Red run,Builder,Tests untouched,Head run,Planted fault,Grade,Ask,Merged' ] || fail "the rungs are not in DevAgent's order: $(q '.tickets[0].rungs | map(.name) | join(",")')"
[ "$(q '.tickets[] | select(.ticket == 10) | .rungs[] | select(.name == "Planted fault") | .done')" = false ] || fail 'a rung with no record is drawn done'
[ "$(q '.tickets[] | select(.ticket == 10) | .rungs[] | select(.name == "Red run") | .done')" = true ] || fail "#10's red run, on record, is not done"
[ "$(q '.tickets[] | select(.ticket == 10) | .pr')" = 11 ] && [ "$(q '.tickets[] | select(.ticket == 3) | .state')" = merged ] || fail 'a ticket card does not carry its pull request or state'
q '.agents[].agent' | grep -q . || fail 'no agent rows from agents.txt'
q '.standIns[] | select(.kind == "workaround") | .text' | grep -q 'mail sender writes a file' || fail "the notes' workaround is not a stand-in note"
q '.questions[] | .state' | sort -u | paste -sd ',' - | grep -qx 'answered,waiting' || fail 'the questions posted do not carry answered and waiting'
# the board
[ "$(q '.board.counts.stage')" = 1 ] && [ "$(q '.board.counts.steps')" = 5 ] && [ "$(q '.board.counts.devagents | join(",")')" = s,t ] || fail "the board's counts are not its line's: $(q .board.counts)"
[ "$(q '.board.stages | length')" = 2 ] && [ "$(q '.board.questions[] | select(.q == "Q2") | .open')" = true ] || fail "the board's stages or questions are not its lines'"
[ "$(q '[.board.stages[] | select(.n == 1) | .waves[].steps[].id] | join(",")')" = S1.0,S1.1,S1.2,S1.3 ] || fail "the current stage's steps by wave are not the board's step lines"
# the form: its draft and its check marks
printf '%s\n' 'kind: defect' 'stage: 1' 'about: ac#11.1, ROW-3' 'promise: a long title is never cut without a word' 'breaks-if: a person loses words of a title' \
  'saw: the page prints {title}' 'where: the list page' 'evidence: ' 'proposal: ' 'same-as: none' 'hold: no' > "$T/ff"
ws form 'ac#11.1' "$T/ff"; [ "$RC" = 0 ] || fail "form exited $RC"
[ "$(q .form.id)" = ac#11.1 ] && [ "$(q .form.state)" = drafted ] || fail "the form is not ac#11.1's draft: $(q .form)"
[ "$(q '.form.marks.saw.ok')" = false ] && [ "$(q '.form.marks.evidence.ok')" = false ] && [ "$(q '.form.marks.kind.ok')" = true ] && [ "$(q .form.toFix)" = 2 ] || fail "the form's marks are not check's: $(q .form.marks)"
[ "$(q '.form.fields.about | join(";")')" = 'ac#11.1;ROW-3' ] && [ "$(q '.form.fields.breaksIf')" = 'a person loses words of a title' ] || fail "the form's fields are not the draft's: $(q .form.fields)"
[ "$(q '.cards | length')" -gt 10 ] || fail 'form dropped the cards'
# the team lead's Project tab: the board's team-lead: login has the project right too
wp_note lead-eng s "$T/wl"; ( cd "$T/wl" && FAKE_GH_LOGIN=lead-eng sh "$WS" refresh ) > "$T/out" 2>&1 < /dev/null || fail 'refresh in the lead'"'"'s folder failed'
[ "$(jq -r .projectRight "$T/wl/.vid-watch/console.json")" = true ] || fail "the board's team lead has no Project tab"
# the board unreadable: null, said in one line
echo CLOSED > "$T/gh/issues/2/state"; rm -f "$T/w/.vid-watch/board-number"; ws refresh; [ "$RC" = 0 ] || fail "refresh with no board exited $RC"
[ "$(grep -c '^board unread — ' "$T/out")" = 1 ] || fail 'refresh did not say the board unread in one line'
[ "$(q .board)" = null ] || fail 'board is not null with the board unreadable'
echo 'watch-console: ok'
