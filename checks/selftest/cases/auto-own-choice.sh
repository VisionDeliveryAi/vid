#!/bin/sh
# Purpose: selftest case — automated mode settles what ViD may settle without it: a choice the spec is silent on. GitHub auto, the ticket writer's toy, a question
# of the team's on a ticket. With the mode off ViD's own `--by RM` with `new choice` is posted, as before. While it is on, a choice of ViD's own by RM is refused,
# nothing posted or recorded, and says how: by delegate, so it is on the owner's list; an answer by a text of the spec stays RM's. By delegate `new choice`
# alone, which may add a promise, is refused, the question still open; with the words that say it adds none it is posted, on the list with its
# key, and the owner takes it back. An own question the same. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "auto-own-choice: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/auto-scene.sh"; au_scene "$T/toy"; R=$(sed -n 's/^code-repo: *//p' .vid/tw/settings)
N=$(gh issue create -R "$R" --title t --body b | sed 's/.*\///'); for q in 'where does the date stand?' 'how large is the line?' 'which mark has a link?' 'may a visitor pay?'; do printf 'Question: %s\n' "$q" > "$T/c"; gh issue comment "$N" -R "$R" --body-file "$T/c" > /dev/null; done
{ cat .vid/round/read; printf 'issue\t%s\t\tQuestion: where does the date stand?\001Question: how large is the line?\001Question: which mark has a link?\001Question: may a visitor pay?\n' "$N"; } > "$T/rd"; cat "$T/rd" > .vid/round/read
qs sync; for i in 1 2 3 4; do [ "$(awk -F'\t' -v k="$N:$i" '$1 == k { n++ } END { print n + 0 }' "$QD/questions")" = 1 ] || { cat "$QD/questions" > "$T/out"; fail "the scene is wrong: no question $i"; }; done
posts() { gh issue view "$N" -R "$R" --json comments | grep -c '"id": "IC_'; }; P0=$(posts)
# off: as before
qs answer "$N:1" --by RM 'Above the list, a new choice.'; [ "$RC" = 0 ] || fail 'the mode off: a choice of ViD'"'"'s own by RM was refused'; [ "$(posts)" = $((P0 + 1)) ] && [ "$(ans "question:$N:1")" = '- RM' ] || fail 'the mode off: not posted or not recorded'
# on: ViD's own choice is the list's, never RM's
au_on; P0=$(posts); refused 'a choice of its own by RM' '--by delegate' "$N:2" --by RM 'As the rest, a new choice, adds no promise.'; refused 'an own question the same' '--by delegate' own:1 --by RM 'Monday: new choice'; refused 'an own question, no text named' '--by delegate' own:1 --by RM 'Monday'; [ "$(posts)" = "$P0" ] || fail 'a refused answer was posted'
qs answer "$N:3" --by RM 'The mark REQ-001 names.'; [ "$RC" = 0 ] && [ "$(ans "question:$N:3")" = '- RM' ] || fail 'an answer by the spec is not RM'"'"'s any more'; P0=$(posts)
# one that may add a promise
refused 'a choice that adds a promise' 'adds to the spec' "$N:4" --by delegate 'Yes, by card: a new choice.'; ok 'new choice, adds no promise'; [ "$(posts)" = "$P0" ] || fail 'a refused answer was posted'; [ -z "$(ans "question:$N:4")" ] || fail 'the refused one is not open any more'
# one that adds none: posted, listed, taken back
qs answer "$N:2" --by delegate 'As the rest of the text, read with ease. A new choice: REQ-001 leaves it open; new choice, adds no promise.'; [ "$RC" = 0 ] && [ "$(posts)" = $((P0 + 1)) ] && [ "$(ans "question:$N:2")" = '- delegate' ] || fail 'a choice the spec is silent on was refused'
qs answer own:1 --by delegate 'Monday, as most calendars here; new choice, adds no promise'; [ "$RC" = 0 ] || fail 'an own question was refused'
qs control auto list; ok 'Decided for you: 2'; grep -q "^1\. As the rest of the text.*\[question:$N:2\]" "$T/out" || fail 'it is not on the list'
qs back "question:$N:2"; ok 'the answer is posted on GitHub'; ok 'Nothing is changed'; qs back "question:$N:2" 'Smaller, please'; [ "$RC" = 0 ] || fail 'it could not be taken back'; ok 'door: /vid fix'; ok 'Smaller, please'; [ "$(ans "question:$N:2")" = '- owner' ] || fail "the owner's words do not stand in its place"
qs back own:1 'Sunday'; ok 'open again'; qs control auto list; ok 'Decided for you: nothing'
echo 'auto-own-choice: ok'
