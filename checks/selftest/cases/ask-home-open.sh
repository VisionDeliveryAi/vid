#!/bin/sh
# Purpose: selftest case — a request sent to the spec's home (THREE-LAYERS-3, R3). `ask.sh open` with `spec-writer: home` saves the records first, so the home's main holds what the request
# names and the saved records hold the request; then one issue, S-12, by its number, its count and the commit; then its line. Refused by the save, or GitHub away at the post, nothing is
# lost and it stays due. Stopped after the post, here or with the records restored in another folder, the same call writes that issue and makes no second, and a read of the home alone knows it is out. Two go out at once, beside each other; another
# session, or an hour, sends none again. Words added go out as the same issue, one count higher, opened again when it was closed; a stranger's issue with its line is not taken for it. One too long for GitHub is refused. Env: CHECKS.
# selftest-reads: the files checks/lib.sh — the spec contract's number
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "ask-home-open: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask-home.sh"
for m in auto manual; do T=$T0; ah_toy $m; CLAUDE_CODE_SESSION_ID=s1; export CLAUDE_CODE_SESSION_ID; printf 'the finding\n' > record.txt; git add record.txt; ch_quick 'a record'; HD=$(git rev-parse HEAD); [ "$(hm_h)" != "$HD" ] || fail "$m: the toy's home is not behind"
  # GitHub away at the post; the save refused
  mkdir -p "$T/bin2"; g=$(command -v gh); cat > "$T/bin2/gh" <<X
#!/bin/sh
case "\$1 \$2" in 'issue create') [ ! -f "$T/away" ] || { echo 'HTTP 502' >&2; exit 1; } ;; esac
exec "$g" "\$@"
X
  chmod +x "$T/bin2/gh"; PATH=$T/bin2:$PATH; export PATH; : > "$T/away"; as_rq fix finding:1:1 finding:1:1; AS new "$T/rq"; K=1; AS open 1; [ "$RC" = 1 ] && [ "$(as_st 1)" = open ] && [ -z "$(ah_open)" ] || fail "$m: GitHub away (exit $RC)"
  [ "$(hm_h)" = "$HD" ] && git --git-dir="$(rr_at "$STR")" show vid-state/records:tw/asks/log | grep -q '^open 1 ' || fail "$m: the records were not saved before the post"; AS list; [ "$(cat "$T/out")" = 'ask-due 1 — fix what the item says' ] || fail "$m: not due again"; rm "$T/away"
  hm_no "$STR"; echo x > .vid/VID-FINDINGS.md; AS open 1; [ "$RC" = 1 ] && [ -z "$(ah_open)" ] || fail "$m: posted with the records not saved (exit $RC)"; hm_yes "$STR"
  # sent
  ah_send; T1=$(sed -n 's/^open 1 at=//p' .vid/tw/asks/log); [ "$(ah_open)" = "$I" ] && [ "$(cat "$HH/issues/$I/title")" = 'vid: wanted — fix what the item says' ] || fail "$m: no one issue"
  printf 'vid: wanted — fix what the item says\nspec-contract: %s\nrequest: 1 %s\nsent: 1\nat: %s\n\n' "$(sed -n 's/^SPECCONTRACT=//p' "$CHECKS/lib.sh")" "$T1" "$HD" | cat - "$T/rq" > "$T/w1"; ah_body "$I" | head -n "$(grep -c '' "$T/w1")" | cmp -s - "$T/w1" && ah_body "$I" | tail -n 1 | grep -q 'update it' || fail "$m: its text: $(ah_body "$I")"
  tail -n 1 .vid/tw/asks/log | grep -qE "^out 1 at=[^ ]+ session=s1 writer=home issue=$I sent=1$" || fail "$m: the log: $(tail -n 1 .vid/tw/asks/log)"
  # stopped after the post: the same issue, and with the saved records alone, elsewhere
  grep -v '^out ' .vid/tw/asks/log > "$T/l"; cat "$T/l" > .vid/tw/asks/log; J=$I; ah_send; [ "$I" = "$J" ] && [ "$(ah_open)" = "$J" ] && ah_body "$I" | grep -qx 'sent: 1' || fail "$m: a second issue after a stop"
  grep -v '^out ' .vid/tw/asks/log > "$T/l"; mkdir "$T/m2"; cp -R "$P" "$T/m2/p"; git --git-dir="$(rr_at "$STR")" show vid-state/records:tw/asks/log > "$T/m2/p/.vid/tw/asks/log"; cd "$T/m2/p"; rm -rf "$T/away2"; mv "$P" "$T/away2"; AS list; [ "$(cat "$T/out")" = 'ask-due 1 — fix what the item says' ] || fail "$m: restored, and not due"
  cp .vid/tw/asks/log "$T/l1"; CH read; [ "$(tail -n 1 .vid/tw/asks/log | cut -d' ' -f1,2,5-)" = "out 1 writer=home issue=$J sent=1" ] || fail "$m: restored, and the issue that is there is not known: $(tail -n 1 .vid/tw/asks/log)"; cp "$T/l1" .vid/tw/asks/log; rm -f .vid/tw/asks/issues
  ah_send; [ "$I" = "$J" ] && [ "$(ah_open)" = "$J" ] || fail "$m: restored elsewhere, a second issue"; mv "$T/away2" "$P"; cd "$P"; cp "$T/m2/p/.vid/tw/asks/log" .vid/tw/asks/log; cp "$T/m2/p/.vid/state-at" .vid/state-at; cp "$T/m2/p/.vid/home-at" .vid/home-at
  # beside each other, another session, an hour
  ah_ask fix b; [ "$K $(ah_open)" = "2 $J $I" ] || fail "$m: two at once"; CLAUDE_CODE_SESSION_ID=s2; sed 's/^\(out . at=\)[^ ]*/\12026-01-02T03:04:05Z/' .vid/tw/asks/log > "$T/l"; cat "$T/l" > .vid/tw/asks/log; AS list; ! grep -q ask-due "$T/out" || fail "$m: due again for another session, or by time"; CLAUDE_CODE_SESSION_ID=s1
  AS open 2; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = "ask-sent 2 #$I" ] && [ "$(ah_open)" = "$J $I" ] || fail "$m: opened twice"
  # words added before the post was known: another count than the one S may have read; the same words again keep theirs
  L=$(cat .vid/tw/asks/log); printf '%s\n' "$L" | grep -v '^out 2 ' > .vid/tw/asks/log; ah_send; ah_body "$I" | grep -qx 'sent: 1' || fail "$m: the same words, and another count"; printf '%s\n' "$L" | grep -v '^out 2 ' > .vid/tw/asks/log; AS again 2 'at the top'; X=$I; ah_send; [ "$I" = "$X" ] && ah_body "$I" | grep -qx 'sent: 2' && tail -n 1 .vid/tw/asks/log | grep -q ' sent=2$' || fail "$m: other words under the count sent already"
  # words added; closed by hand; a stranger's with the same line
  AS again 2 'and in bold'; echo CLOSED > "$HH/issues/$I/state"; X=$I; mkdir -p "$HH/issues/90/comments"; cp "$HH/issues/$I/body" "$HH/issues/$I/title" "$HH/issues/90/"; echo OPEN > "$HH/issues/90/state"; echo eva > "$HH/issues/90/author"; ah_send; [ "$I" = "$X" ] && [ "$(ah_open)" = "$J $X 90" ] && ah_body "$X" | grep -qx 'sent: 3' && ah_body "$X" | grep -qx 'and in bold' || fail "$m: words added"
  ah_body 90 | grep -qx 'sent: 2' || fail "$m: a stranger's issue was written"
  # too long
  as_rq fix c '' "$(awk 'BEGIN { for (i = 0; i < 6200; i++) print "stays the" }')"; AS new "$T/rq"; AS open 3; [ "$RC" = 1 ] && grep -q '60,000' "$T/err" && [ "$(as_st 3)" = open ] || fail "$m: too long (exit $RC)"
  rm -rf "$HH/issues/90"; ch_posts; done
echo 'ask-home-open: ok'
