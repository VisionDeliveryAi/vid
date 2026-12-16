#!/bin/sh
# Purpose: selftest case — a DevAgent's board (the DevAgent communication design §3.7; checks/tell.sh post board, github.sh board-open and
# board-close), on the ticket writer's toy in GitHub auto and the fake gh. The first message for the one unnamed DevAgent makes one issue,
# "ViD's messages", labelled board, kept in .vid/tell/boards; the second goes on it too; with the record lost, the open board is found by its
# label and none is made. Named DevAgents: a board each, "ViD's messages to <name>", with its holder label, which the label pass keeps while other
# untaken work moves; a name not in the registry is refused, and `-` too. A board is no ticket: no stray, no step of its own. It stays open while
# its DevAgent is registered, and is closed once, with one comment, after that DevAgent retired. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
fail() { echo "tell-board: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/tell.sh"
te_toy "$T/toy"; BF=.vid/tell/boards; words 'The next stage starts tomorrow.'; made() { grep -c '^gh issue create' "$G/log" || true; }; st_() { cat "$G/issues/$1/state" 2>/dev/null || echo OPEN; }
m0=$(made); tl_ok post board - note --file "$T/w"; B=$(sed -n 's/^- \([0-9]*\)$/\1/p' "$BF"); [ -n "$B" ] && [ "$(made)" = $((m0 + 1)) ] || fail 'the first message made no board, or more than one issue'
[ "$(cat "$G/issues/$B/title")" = "ViD's messages" ] && [ "$(labs "$B")" = board ] || fail "the board is '$(cat "$G/issues/$B/title")', labelled $(labs "$B")"; [ "$(ncom "$B")" = 1 ] && last "$B" | grep -qx 'vid: tell 1 — note' || fail 'the message is not on it'
tl_ok post board - do --file "$T/w"; [ "$(made)" = $((m0 + 1)) ] && [ "$(ncom "$B")" = 2 ] || fail 'the second message made another board'
rd step; rm "$BF"; tl_ok post board - note --file "$T/w"; [ "$(made)" = $((m0 + 1)) ] && [ "$(ncom "$B")" = 3 ] && grep -qx -- "- $B" "$BF" || fail 'with the record lost, the open board was not found by its label'
tl post board zed note --file "$T/w"; [ "$RC" = 1 ] || fail 'a name not in the registry has a board'
# named DevAgents, routing begun
printf 'devagent: Ada | lanes: devagent | stage | engineer: eng-a\ndevagent: Bea | lanes: - | engineer: eng-b\n' >> .vid/tw/settings; D=$(mk 'a staging okay' deploy); rd step; RN=$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log); [ -n "$RN" ] || fail 'no registry issue'
say "$RN" 'vid: devagent ada | engineer: eng-a'; say "$RN" 'vid: devagent bea | engineer: eng-b'; rd step; [ "$(labs "$D")" = 'deploy dev-ada' ] || fail "the label pass is not on, so nothing is proved: $(labs "$D")"
tl post board - note --file "$T/w"; [ "$RC" = 1 ] || fail 'a board for the unnamed DevAgent beside named ones'
tl_ok post board bea note --file "$T/w"; N=$(sed -n 's/^bea \([0-9]*\)$/\1/p' "$BF"); [ -n "$N" ] && [ "$(cat "$G/issues/$N/title")" = "ViD's messages to Bea" ] && [ "$(labs "$N")" = 'board dev-bea' ] || fail "Bea's board is #$N, labelled $(labs "${N:-0}")"
grep -q "^holder $N bea at=" .vid/decide/holders || fail 'the board has no holder line'
# the stage moves to Bea, Bea's lanes to none: the okay moves, the board does not, whatever marks it carries
say "$N" 'vid: started'; sed 's/^devagent: Ada .*/devagent: Ada | lanes: devagent | engineer: eng-a/; s/^devagent: Bea .*/devagent: Bea | lanes: - | stage | engineer: eng-b/' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings
rd step; rd step; [ "$(labs "$D")" = 'deploy dev-bea' ] && [ "$(labs "$N")" = 'board dev-bea' ] && [ "$(labs "$B")" = board ] || fail "after the move the okay is $(labs "$D"), the boards $(labs "$N") and $(labs "$B")"
[ "$(st_ "$N")" = OPEN ] || fail 'a board was closed while its DevAgent is registered'; grep -q "^told 4 #$N note " "$LG" && grep -q "^4${TB}Bea$" .vid/tell/who || fail 'the message to Bea is not on record by name'
# retired: closed once, with one comment
sed '/^devagent: Bea /d; s/^devagent: Ada .*/devagent: Ada | lanes: devagent | stage | engineer: eng-a/' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; printf 'Bea\tbea\n' >> .vid/tw/devagents-dropped; rd step; [ "$(st_ "$N")" = OPEN ] || fail 'the board was closed before its DevAgent signed off'
c0=$(ncom "$N"); say "$RN" 'vid: retired bea'; rd step; rd step; [ "$(st_ "$N")" = CLOSED ] && [ "$(ncom "$N")" = $((c0 + 1)) ] || fail "the retired DevAgent's board is $(st_ "$N"), with $(($(ncom "$N") - c0)) comments"
rd step; [ "$(ncom "$N")" = $((c0 + 1)) ] && ! grep -q '^bea ' "$BF" || fail 'it is closed twice'; [ "$(st_ "$B")" = OPEN ] || fail 'another board was closed'; grep -q '^ended 4 at=' "$LG" || fail 'the message on the closed board is not ended'
echo 'tell-board: ok'
