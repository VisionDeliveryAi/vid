#!/bin/sh
# Purpose: selftest case — a message posted (checks/tell.sh post, the DevAgent communication design §3.1, §3.5), on the ticket writer's toy
# in GitHub auto and the fake gh. Its first line is `vid: tell <k> — <kind>` exactly, then the words, then `by: RM` last; k is one series,
# whatever the issue, and a number once used is never used again, its post failed or its log lost. The `told` line, with the issue, the kind,
# the time and the comment's address, is written once the post is read back; a post GitHub took and the read-back did not show gets it at the
# next round's read. The words are kept as posted in .vid/tell/<k>.md. Refused, nothing posted and no number used: words the ticket writer's
# check refuses (code, a path outside a quoted line, a pointer into ViD's records), none, a kind that is none, a closed issue, a pull
# request. A path in a quoted line passes. The log, the words and the number are saved with the records and restored. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
fail() { echo "tell-post: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/tell.sh"
te_toy "$T/toy"; A=$(mk 'a staging okay' deploy)
words 'The release can start: what it waited on is settled.'; tl_ok post "$A" go --file "$T/w"
printf 'vid: tell 1 — go\nThe release can start: what it waited on is settled.\nby: RM\n' > "$T/want"; last "$A" > "$T/got"; cmp -s "$T/want" "$T/got" || { cp "$T/got" "$T/out"; fail 'the comment is not the form, to the letter'; }
grep -q "^told 1 #$A go at=20[0-9-]*T[0-9:]*Z url=https://github.com/$R/issues/$A#issuecomment-[0-9]*\$" "$LG" || { cp "$LG" "$T/out"; fail 'no told line with the issue, the kind, the time and the address'; }
cmp -s .vid/tell/1.md "$T/want" || fail 'the words are not kept as posted'
# one series, on another issue; two lines of words, one of them a quoted report line that names a path
printf 'Push the report again: its last file is missing.\n\n> results/step-1.txt is not there\n' > "$T/w"; tl_ok post 1 do --file "$T/w"; last 1 > "$T/out"
[ "$(head -n 1 "$T/out")" = 'vid: tell 2 — do' ] && [ "$(tail -n 1 "$T/out")" = 'by: RM' ] && grep -qx '> results/step-1.txt is not there' "$T/out" || fail 'the second message'
# refused: nothing posted, no line, no number used
no() { n0=$(ncom "$A"); g0=$(grep -c '^gh issue comment ' "$G/log"); w=$1; shift; tl "$@"; [ "$RC" != 0 ] || fail "posted: $w"; [ "$(grep -c '^gh issue comment ' "$G/log")" = "$g0" ] && [ "$(ncom "$A")" = "$n0" ] && [ "$(grep -c '^told ' "$LG")" = 2 ] || fail "a refused post left something: $w"; }
words 'Run `make deploy` again.'; no 'code' post "$A" do --file "$T/w"; grep -q 'code or a test' "$T/out" || fail 'the refusal does not name the shape'
words 'The fault is in src/app/main.ts, at its end.'; no 'a path' post "$A" do --file "$T/w"; grep -q 'a file path' "$T/out" || fail 'the refusal does not name the path'
words 'See .vid/decide/merges for why.'; no 'a pointer' post "$A" note --file "$T/w"; grep -q 'a pointer into ViD' "$T/out" || fail 'the refusal does not name the pointer'
: > "$T/w"; no 'no words' post "$A" note --file "$T/w"; words 'A word.'; no 'no such kind' post "$A" ask --file "$T/w"
C=$(mk 'a closed one' deploy); echo CLOSED > "$G/issues/$C/state"; no 'a closed issue' post "$C" note --file "$T/w"; grep -q "#$C is closed" "$T/out" || fail 'the refusal does not say the issue is closed'
D=$T/g; git clone -q "$T/code.git" "$D" 2>/dev/null; git -C "$D" checkout -q -b t1; git -C "$D" -c user.name=a -c user.email=a@b commit -q --allow-empty -m t; git -C "$D" push -q origin t1 2>/dev/null
P=$(gh pr create -R "$R" --head t1 --base main --title t --body 'ticket: #1' | sed 's/.*\///'); no 'a pull request' post "$P" note --file "$T/w"; grep -q "#$P is a pull request" "$T/out" || fail 'the refusal does not say it is a pull request'
tl_ok post "$A" note --file "$T/w"; [ "$(last "$A" | head -n 1)" = 'vid: tell 3 — note' ] || fail 'a refused post used a number'
# taken by GitHub, not shown by the read-back: no told line yet; the round's read finds it, and the number is not used again
RG=$(command -v gh); mkdir -p "$T/shim"; printf '#!/bin/sh\ncase "$*" in *"issue view"*comments*) exit 0 ;; esac\nexec "%s" "$@"\n' "$RG" > "$T/shim/gh"; chmod +x "$T/shim/gh"
words 'One more word.'; RC=0; PATH="$T/shim:$PATH" sh "$TL" post "$A" note --file "$T/w" > "$T/out" 2>&1 || RC=$?; [ "$(last "$A" | head -n 1)" = 'vid: tell 4 — note' ] || fail 'the post did not go out: nothing is proved'
! grep -q '^told 4 ' "$LG" || fail 'told is written before the post is read back'; grep -q 'not read back' "$T/out" || fail 'nothing says the post was not read back'
rd read; tl_ok read; grep -q "^told 4 #$A note at=.* url=https://github.com/$R/issues/$A" "$LG" || { cp "$LG" "$T/out"; fail 'the next read does not write told'; }
tl_ok post "$A" note --file "$T/w"; [ "$(last "$A" | head -n 1)" = 'vid: tell 5 — note' ] || fail 'the series did not go on'
# saved and restored with the records; the series goes on after them
CLAUDE_CODE_SESSION_ID=t sh "$CHECKS/github.sh" state-save > "$T/out" 2>&1 || fail 'the records were not saved'; cp "$LG" "$T/lg0"; rm -rf .vid/tell; echo x > .vid/state-at
CLAUDE_CODE_SESSION_ID=t sh "$CHECKS/github.sh" state-restore > "$T/out" 2>&1 || fail 'the records were not restored'; cmp -s "$LG" "$T/lg0" && cmp -s .vid/tell/1.md "$T/want" || fail 'the messages did not come back with the records'
tl_ok post 1 note --file "$T/w"; [ "$(last 1 | head -n 1)" = 'vid: tell 6 — note' ] || fail 'the series did not go on after a restore'
# the list for a person: newest first, each with its words, its state, its time and its link; those of one issue alone
tl_ok list; [ "$(grep -c '^[0-9]' "$T/out")" = 6 ] && [ "$(grep '^[0-9]' "$T/out" | head -n 1 | cut -d' ' -f1)" = 6 ] && grep -q 'The release can start: what it waited on is settled' "$T/out" && grep -q "https://github.com/$R/issues/$A#issuecomment-" "$T/out" || fail 'tell.sh list'
tl_ok list 1; [ "$(grep -c '^[0-9]' "$T/out")" = 2 ] || fail 'tell.sh list 1 does not hold its two messages alone'
echo 'tell-post: ok'
