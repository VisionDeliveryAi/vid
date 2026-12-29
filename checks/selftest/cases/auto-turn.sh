#!/bin/sh
# Purpose: selftest case — automated mode and one question at a time (checks/queue.sh sync --say, ask, turn, back). GitHub auto, fixtures/auto-scene.sh.
# While the mode is on no command gives a question to say to the owner: each is printed to be read first, `read before asking: Q<n>`, and one
# still open at the next wait is named there, in its turn. One answered in their place is named by no wait and frees the place for the next. One
# they take back is named again, once, in its turn, though it was said before, with the mode on and off; so is one that is out and whose words changed. A question whose last part was answered
# since the list was made (AUTO-START, F-017) is named by no wait, and what the next step says once is still said. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "auto-turn: $*" >&2; for f in "$T/out" "$QD/asking" "$QD/unsaid"; do echo "-- $f"; cat "$f"; done >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/auto-scene.sh"; au_scene "$T/toy"; W='say to the owner now, as text: '
first() { qs turn; [ "$(sed -n 1p "$T/out")" = "$1" ] || fail "$2: the wait does not name $1"; }; nofirst() { qs turn; ! sed -n 1p "$T/out" | grep -q '^Q' || fail "$1: the wait names one"; }
own() { qs ask own "$1" --gates "$2"; N=$(sed -n 's/^asked \(Q[0-9]*\) own .*/\1/p' "$T/out"); }
A=$(qof own:1); B=$(qof own:2); [ "$(cat "$QD/asking")" = "$A" ] || fail 'the scene is wrong: the first is not out'
# answered since the list was made: no wait names it; what a sync says once is still said by the next
F=$(qof findings:7); cp -R .vid "$T/v"; for i in 1 2 3; do qs answer "$F" $i no 'fine'; done; cp "$T/v/decide/queue/items" "$QD/items"; touch -t 202601010000 "$QD/items"; : > "$QD/seen"; : > "$QD/asking"; echo "$F" > "$QD/unsaid"; nofirst 'one answered already'; touch -t 202601010000 "$QD/answers"; echo x >> "$QD/items"; qs turn; grep -qx x "$QD/items" || fail 'the list was made again with no new answer'; qs sync; ok 'finding 7 '; rm -rf .vid; mv "$T/v" .vid
for k in findings:7 held:ROW-001 held:ROW-002; do [ "$k" != findings:7 ] || for i in 1 2 3; do qs answer "$(qof findings:7)" $i no 'fine'; done; qs backlog set "$(qof $k)" --state aside; done
# on: the one out is answered in their place; a command says none, the wait names the next
au_on; qs sync --say; no "$W"; qs answer "$A" --by delegate 'Monday, by REQ-001'; ! grep -qxF "$A" "$QD/asking" "$QD/unsaid" || fail 'one answered in their place is still to be said'
own 'Which colour has the header?' 'all remaining work'; C=$N; no "$W"; ok "read before asking: $C: "; qs sync --say; no "$W"; no "read before asking: $C"
qs answer "$C" --by delegate 'As the footer, by REQ-001'; first "$B" 'the next, the others answered in their place'; nofirst 'named already'
# taken back: said again, in its turn, once; and no command says it first
KC=$(awk -F'\t' -v q="$C" '$2 == q { print $1 }' "$QD/ids"); qs back "$KC" 'No, ask me'; [ "$RC" = 0 ] || fail 'the take-back was refused'; no "$W"; nofirst 'one is out'
qs answer "$B" 'yes, both'; qs sync --say; no "$W"; first "$C" 'the one taken back'; nofirst 'the one taken back, named once'
printf '%s\tits words changed: Which blue?\n' "$C" >> "$QD/say"; qs sync --say; no "$W"; ok "read before asking: $C: its words changed"; first "$C" 'the one out, its words changed'; nofirst 'its new words named'
qs back own:1 'Ask me this too'; [ "$RC" = 0 ] || fail 'the second take-back was refused'; qs answer "$C" 'blue'; qs control auto off 'I am back'; qs sync --say; ok "$W$A: "; first "$A" 'one taken back, the mode off'; nofirst 'said and named'
echo 'auto-turn: ok'
