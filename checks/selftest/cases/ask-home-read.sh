#!/bin/sh
# Purpose: selftest case — the answers to a request in the spec's home, read (THREE-LAYERS-3, R4), in both GitHub modes. One read of GitHub brings the changes and the requests; ask.sh works from the file it leaves,
# with no call. An answer S-13 counts for the text sent last alone, the newest of them, from anybody: a question goes to the owner's list and back as words added, "nothing" is said till it is settled; for a disputed criterion it is
# refused. One of an older count, and one on an issue a stranger opened, count for nothing, and that issue is not touched. Out, a request is work left, holds none back, and in GitHub manual is told in one line, `ask-out`. An issue
# that is gone from GitHub does not end the read. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN VID_WAIT_TICK VID_WAIT_MAX 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "ask-home-read: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask-home.sh"
for m in auto manual; do T=$T0; ah_toy $m; Q=.vid/decide/queue; L() { AS list; [ "$(cat "$T/out")" = "$1" ] || fail "$m: the list is not '$1': $2"; }; w='fix what the item says'
  ah_ask fix finding:1:1 finding:1:1; A1=$I; O() { [ $m = auto ] || echo "ask-out $1 #$2 since $(sed -n "s/^out $1 at=\([^ ]*\).*/\1/p" .vid/tw/asks/log | tail -n 1) — $w"; }
  gh_wclear; : > "$T/gh/log"; CH read; [ "$RC" = 0 ] && [ ! -s "$T/out" ] && [ "$(grep -c 'api graphql' "$T/gh/log")" = 1 ] && [ "$(grep -c . "$T/gh/log")" -le 2 ] || fail "$m: more than one read: $(cat "$T/gh/log")"; grep -q "^wanted	$A1	toy	open	" .vid/tw/asks/issues || fail "$m: not kept"
  L "$(O 1 $A1)" 'out'; AS list --left; [ "$(cat "$T/out")" = "1 — $w" ] || fail "$m: not work left"; ah_ask fix b; A2=$I; [ "$(ah_open)" = "$A1 $A2" ] || fail "$m: one out holds the other back"
  # a stranger's issue; an answer in no form; one to another count
  mkdir -p "$HH/issues/90/comments"; ah_body "$A1" > "$HH/issues/90/body"; cp "$HH/issues/$A1/title" "$HH/issues/90/title"; echo OPEN > "$HH/issues/90/state"; echo eva > "$HH/issues/90/author"
  say() { printf '%s\n' "$3" > "$T/say"; FAKE_GH_LOGIN=$2 gh issue comment "$1" -R "$HOM" --body-file "$T/say" > /dev/null; }; say 90 eva "$(printf 'vid: answer nothing — REQ-012: so\nto: 1')"; say "$A1" ben 'A word from a person.'; say "$A1" ben "$(printf 'vid: answer question — Which one?\nto: 7')"; say "$A1" ben 'vid: answer question — Which one?'
  gh_wclear; CH read; CH read; [ "$(cat .vid/tw/asks/log | grep -c .)" = 4 ] && [ ! -s "$T/gh/writes" ] && [ "$(ah_open)" = "$A1 $A2 90" ] || fail "$m: what counts for nothing counted: $(tail -n 1 .vid/tw/asks/log)"
  # a question, by somebody not in charge; the newest counts
  say "$A1" ben "$(printf 'vid: answer nothing — REQ-1: so\nto: 1')"; say "$A1" eva "$(printf 'vid: answer question — May it be green?\nto: 1')"; CH read; : > "$T/gh/log"; X='ask-question 1 — May it be green?'; L "$X$(x=$(O 2 $A2); [ -z "$x" ] || printf '\n%s' "$x")" 'a question'; [ ! -s "$T/gh/log" ] || fail "$m: ask.sh called GitHub"
  printf '77\t2026-12-01T10:00:00Z\tROW-007\tMay it be green?\n' >> $Q/own; AS waits 1 own:77; [ "$RC" = 0 ] || fail "$m: waits"; CH read; L "$(O 2 $A2)" 'on the list'; printf '2026-12-01T10:01:00Z\town:77\t-\tGreen, and bold\towner\tanswered\n' >> $Q/answers; AS list; grep -qx "ask-due 1 — $w · own:77 is answered: Green, and bold" "$T/out" || fail "$m: the answer is lost"
  AS again 1 'Green, and bold'; K=1; ah_send; ah_body "$I" | grep -qx 'Green, and bold' || fail "$m: the words do not reach the home"; CH read; [ "$(as_st 1)" = out ] || fail "$m: an answer to the older text counts"
  say "$A1" ben "$(printf 'vid: answer nothing — REQ-012: the footer names the address\nto: 2')"; CH read; AS list; grep -qx 'ask-nothing 1 — REQ-012: the footer names the address' "$T/out" || fail "$m: nothing"; printf '2026-12-01T10:02:00Z\tfinding:1:1\tno\tit says it\towner\tanswered\n' >> $Q/answers; AS end 1 'it says it'; [ "$RC" = 0 ] || fail "$m: not settled (exit $RC)"
  # a disputed criterion is settled by a change alone
  mkdir -p $Q/dispute; echo 'criterion: ROW-007' > $Q/dispute/12-1; ah_ask fix question:12:1 question:12:1; say "$I" ben "$(printf 'vid: answer nothing — ROW-007: so\nto: 1')"; CH read; AS list; grep -q "^ask-back $K — a disputed criterion is settled by a draft alone" "$T/out" || fail "$m: nothing, for a disputed criterion"; rm -r $Q/dispute
  # one that is gone from GitHub
  rm -rf "$HH/issues/$A2"; CH read; [ ! -s "$T/out" ] || fail "$m: the read ends on an issue that is gone"; AS list; grep -qx 'ask-back 2 — it was closed on GitHub' "$T/out" || fail "$m: one that is gone is not said"; rm -rf "$HH/issues/90"; done
echo 'ask-home-read: ok'
