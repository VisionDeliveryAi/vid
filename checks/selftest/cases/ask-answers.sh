#!/bin/sh
# Purpose: selftest case — the other two answers, and sending back (docs/specs/THREE-LAYERS-2-SPEC.md, R7). A question: kept, said until it is on the owner's list; then no work, and other requests go out; answered there, it is due with their words, and `again` sends them on. Nothing: the line of the
# spec, said until it is settled; `end` is refused while the item's newest answer asks for a change, whoever gave it, for a disputed criterion, and for an item nobody answered, naming `again` and `here`; it takes one after a `no`, after an answer whose draft landed, and for free words. Back twice: the
# proposal to write it here, once. `here` at any time, what was drafted left to be read. The project's end counts an item by its newest answer, and names a request that is open. Env: CHECKS.
# selftest-reads: the files checks/close-end.sh — the last condition of the project's end, run alone
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "ask-answers: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask.sh"
as_toy auto; Q=.vid/decide/queue; ans() { printf '2026-12-01T10:0%s:00Z\t%s\t%s\t%s\t%s\tanswered\n' "$((n = n + 1))" "$@" >> $Q/answers; }; n=0; L() { AS list; [ "$(cat "$T/out")" = "$1" ] || fail "the list: $2"; }
# a question
as_open fix 'finding:12:1' 'finding:12:1'; as_says 'question May the footer be "green"?
I would say yes'; AS take 1; X='ask-question 1 — May the footer be '"'green'"'? I would say yes'; [ "$RC" = 1 ] && [ "$(cat "$T/out")" = "$X" ] || fail "the question (exit $RC)"; L "$X" 'a question on no list'; AS take 1; [ "$(cat "$T/out")" = "$X" ] || fail 'said again'
AS waits 1 own:77; [ "$RC" = 1 ] || fail 'a question that is not on the list'; AS waits 1 finding:1; [ "$RC" != 0 ] || fail 'waits for what is no own question'; printf '77\t2026-12-01T10:00:00Z\tROW-007\tMay it be green?\n' >> $Q/own; AS waits 1 own:77; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail 'waits'; L '' 'a question on the owner'"'"'s list'
as_rq fix 'other'; AS new "$T/rq"; L 'ask-due 2 — fix what the item says' 'another goes out meanwhile'; ans own:77 answer 'Green, and bold' owner; AS list; grep -qx 'ask-due 1 — fix what the item says · own:77 is answered: Green, and bold' "$T/out" || fail 'the answer is not said'; AS again 1 'Green, and bold'; [ "$(as_st 1)" = open ] || fail 'again'; as_folder; grep -q 'Green, and bold' "$F/.vid/asked/request" || fail 'the words do not reach the writer'; AS here 2
# nothing to change
ends() { AS end 1 "$1"; [ "$RC" = 1 ] && grep -q 'again 1 .*here 1' "$T/err" && [ "$(as_st 1)" = nothing ] || fail "ended: $2 (exit $RC)"; }
as_says 'nothing REQ-012: the footer names the address'; AS take 1; X='ask-nothing 1 — REQ-012: the footer names the address'; [ "$RC" = 1 ] && [ "$(cat "$T/out")" = "$X" ] || fail "nothing (exit $RC)"; L "$X" 'nothing is not said till it is settled'
ends 'it is there' 'an item nobody answered'; ans finding:12:1 row 'breaks REQ-012' RM; ends 'it is there' "ViD's own ruling"; ans finding:12:1 fix 'mend it' owner; ends 'it is there' "the owner's"; ans finding:12:1 no 'the spec says it already: REQ-012' RM; AS end 1 'REQ-012 says it'; [ "$RC" = 0 ] && [ "$(as_st 1)" = 'done' ] && [ ! -d "$F" ] || fail "an item settled does not end (exit $RC)"; L '' 'over'
it() { as_open fix "$1" "$2"; as_says 'nothing REQ-012: so'; AS take "$K"; }
it held:ROW-7 held:ROW-7; ans held:ROW-7 d 'amend it' owner; AS end "$K" x; [ "$RC" = 1 ] || fail 'a held row to amend'; ans held:ROW-7 c 'a limit' owner; AS end "$K" x; [ "$RC" = 0 ] || fail 'a held row answered otherwise'
it own:78 own:78; ans own:78 - 'green' owner; AS end "$K" x; [ "$RC" = 1 ] || fail 'an own question, answered in words'; mkdir -p .vid/decide/drafts/90; echo own:78 > .vid/decide/drafts/90/for; echo x > .vid/decide/drafts/90/landed; AS end "$K" x; [ "$RC" = 0 ] || fail "an answer whose draft landed (exit $RC)"
it 'the owner: the footer in green'; AS end "$K" 'REQ-012 says it'; [ "$RC" = 0 ] || fail 'free words'
# back twice, the proposal once; here, its draft left
as_open fix z; k=$K; for i in 1 2 3; do echo gone > "$F/.vid/asked/answer"; AS take "$k"; [ "$RC" = 1 ] && [ "$(cat "$T/out")" = "ask-failed $k $i" ] || fail "failed $i (exit $RC)"; AS take "$k"; [ "$RC" = 1 ] && [ ! -s "$T/out" ] || fail 'taken with nothing sent'; as_folder; done
as_does "ch_row 'with no sign-in' 'at once, with no sign-in'" "$W"; ch_row 'with no sign-in' 'by itself, with no sign-in'; ch_quick other; AS take "$k"; grep -q '^ask-back' "$T/out" && ! grep -q 'written here' "$T/out" || fail 'proposed more than once'; AS here "$k"; [ -s ".vid/tw/asks/$k/draft/files/INVENTORY.md" ] && [ ! -d "$F" ] || fail 'here leaves nothing to read'
as_open fix y; for i in 1 2; do as_does "echo x >> NOTES.md" "$W"; echo z > "$F/.vid/decide/drafts/$(sed 's/draft //' "$F/.vid/asked/answer")/files/z"; AS take "$K"; if [ $i = 1 ]; then ! grep -q 'propose to the owner' "$T/out" || fail 'proposed at the first'; as_folder; else grep -q "^ask-back $K — .*the second time: propose to the owner that it is written here$" "$T/out" || fail 'not proposed at the second'; fi; done
# the project's end
awk '/^endconds\(\)/, /^  \[ ! -s "\$U" \]; }/' "$CHECKS/close-end.sh" | grep 'AS=' > "$T/e1"; awk '/^endconds\(\)/, /^  \[ ! -s "\$U" \]; }/' "$CHECKS/close-end.sh" | grep -A1 'AS=' > "$T/e2"; printf 'finding:12:1\nstage:1:1:1\n' >> $Q/doors; ans stage:1:1:1 row 'so' RM; HERE=$CHECKS; U=$T/U; : > "$U"; D=.vid/decide; . "$T/e2"
grep -qx '6 stage:1:1:1 ruled, its draft not landed or declined' "$U" && ! grep -q '^6 finding:12:1 ' "$U" && grep -q "^5 a request to who writes the spec is open: $K — fix what" "$U" || { cp "$U" "$T/out"; fail "the project's end"; }
rm .vid/tw/asks/log; : > "$U"; . "$T/e2"; grep -q '^6 finding:12:1 ' "$U" && ! grep -q '^5 ' "$U" || { cp "$U" "$T/out"; fail 'with no request the end reads otherwise than before'; }
