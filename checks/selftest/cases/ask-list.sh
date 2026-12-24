#!/bin/sh
# Purpose: selftest case — nothing of a request is lost (docs/specs/THREE-LAYERS-2-SPEC.md, R8). ask.sh list, by the records and the folder: due to be sent, the lowest number alone, and none beside one that is out; out in this session, nothing; its answer there, ready, whatever session; out from another session, or from this one
# with its folder gone, as on another machine, due again; out over an hour, due with since when; asked, read, placed, stale, each until done; a draft that waits for the owner, a paused run, no request: nothing, but a hold asked for after the stage is no pause. --left names what is work left, the one that is out among them.
# A session that ended between the owner's answer and `again` finds it. The records alone, restored in another folder, go on to one draft. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "ask-list: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask.sh"
as_toy manual; w='fix what the item says'; L() { AS list; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = "$1" ] || fail "the list is not '$1': $2"; }; F_() { AS list --left; [ "$(cat "$T/out")" = "$1" ] || fail "what is left is not '$1': $2"; }; CLAUDE_CODE_SESSION_ID=s1; export CLAUDE_CODE_SESSION_ID
L '' 'no request'; [ ! -e .vid/tw/asks ] || fail 'the list made a record'; as_rq fix a; AS new "$T/rq"; as_rq fix b; AS new "$T/rq"; L "ask-due 1 — $w" 'the first alone'; F_ "1 — $w
2 — $w" 'both are left'
K=1; as_folder; L '' 'one at work'; F_ "1 — $w
2 — $w" 'the one at work'
CLAUDE_CODE_SESSION_ID=s2; L "ask-due 1 — $w" 'another session'; as_says 'nothing REQ-1 so'; L 'ask-ready 1' 'its answer came all the same'; rm "$F/.vid/asked/answer"; CLAUDE_CODE_SESSION_ID=s1; L '' 'the session that sent it'
mv "$F" "$F.x"; L "ask-due 1 — $w" 'its folder is gone'; mv "$F.x" "$F"; sed 's/^\(out 1 at=\)[^ ]*/\12026-01-02T03:04:05Z/' .vid/tw/asks/log > "$T/l"; cp .vid/tw/asks/log "$T/l0"; cat "$T/l" > .vid/tw/asks/log; L "ask-due 1 — $w · since 2026-01-02T03:04:05Z" 'out for over an hour'; cat "$T/l0" > .vid/tw/asks/log
# the pause
cp .vid/RUN-STATE.md "$T/rs"; as_says 'nothing REQ-1 so'; rs() { sed "s/^run:.*/run: $1/" "$T/rs" > .vid/RUN-STATE.md; grep -q "^run: $1" .vid/RUN-STATE.md || echo "run: $1" >> .vid/RUN-STATE.md; }; rs 'stopped owner asked to pause'; L '' 'a paused run'; F_ "1 — $w
2 — $w" 'paused, still left'; rs 'stopped owner asked to hold after stage 1'; L 'ask-ready 1' 'a hold after the stage'; cp "$T/rs" .vid/RUN-STATE.md
# asked: on no list, waiting, answered while no session was there
AS take 1; L "ask-nothing 1 — REQ-1 so
ask-due 2 — $w" 'nothing, and the next is due'; AS again 1 'not so'; K=1; as_folder; as_says 'question green?'; AS take 1; printf '5\tx\tx\tgreen?\n' >> .vid/decide/queue/own; AS waits 1 own:5; L "ask-due 2 — $w" 'it waits for the owner'; F_ "2 — $w" 'one that waits for the owner is not left'; printf '2026-12-01T10:00:00Z\town:5\t-\tyes, green\towner\tanswered\n' >> .vid/decide/queue/answers; CLAUDE_CODE_SESSION_ID=s3; AS list; grep -qx "ask-due 1 — $w · own:5 is answered: yes, green" "$T/out" || fail 'the answer is lost with the session'
# the records alone on another machine
AS again 1 'yes, green'; as_folder; rm -rf "$F"; mkdir "$T/m2"; git clone -q "$P" "$T/m2/p" 2> /dev/null; cp -R .vid "$T/m2/p/"; P=$T/m2/p; cd "$P"; git config user.email vid@selftest; git config user.name vid; L "ask-due 1 — $w" 'restored without its folder'; as_folder; grep -q 'yes, green' "$F/.vid/asked/request" || fail 'the words added are lost'; as_does "ch_row 'with no sign-in' 'at once, with no sign-in'" "$W"; L 'ask-ready 1' 'its answer there'
printf -- '- **D-954** red | why: z | enforced: convention\n' >> DECISIONS.md; ch_quick d; AS take 1; [ "$RC" = 3 ] || fail "not to be read (exit $RC)"; L "ask-review 1 .vid/tw/asks/1
ask-due 2 — $w" 'to be read'; AS reviewed 1 "$T/rv"; L "ask-ready 1
ask-due 2 — $w" 'read'; AS take 1; [ "$RC" = 0 ] || fail "not drafted (exit $RC)"; N=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); L "ask-ready 1
ask-due 2 — $w" 'a draft nobody was asked of'; : > ".vid/decide/drafts/$N/asked"; L "ask-due 2 — $w" 'a draft that waits for the owner'; AS here 2; F_ '' 'a draft that waits is not left'
echo 'stale: HEAD moved' > ".vid/decide/drafts/$N/state"; L "ask-stale 1 $N" 'stale'; rm ".vid/decide/drafts/$N/state"; echo 'no' > ".vid/decide/drafts/$N/declined"; L '' 'declined'; [ "$(as_st 1)" = 'done' ] && [ ! -d "$F" ] && [ ! -d .vid/tw/asks/1/draft ] && [ -f .vid/tw/asks/1/request ] || fail 'declined, and not over'
