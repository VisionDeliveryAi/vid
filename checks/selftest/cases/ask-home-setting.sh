#!/bin/sh
# Purpose: selftest case — the setting `spec-writer: home` (THREE-LAYERS-3, R1). Refused while the spec has no home on GitHub in use, naming `setup spec-home`, nothing written; taken once
# it is. A request already out stays as it is when the setting changes: one in the home is not sent again by another writer's setting, holds none back, and one at a helper is not
# posted. With a helper named, or nobody, no call to GitHub is made for a request. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "ask-home-setting: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask-home.sh"
ar_toy auto; P=$PWD; st() { RC=0; sh "$CHECKS/planner.sh" setup spec-writer "$1" --words 'on the other computer' > "$T/out" 2>&1 || RC=$?; }; as_noset; cp .vid/tw/settings "$T/s0"
st home; [ "$RC" = 1 ] && grep -q 'setup spec-home' "$T/out" && cmp -s "$T/s0" .vid/tw/settings || fail "taken with no home (exit $RC)"
echo "spec-home: owner/shop-vid-home" >> .vid/tw/settings; st home; [ "$RC" = 1 ] || fail 'taken with a home named and not in use'
T=$T0/x; mkdir "$T"; T0=$T; ah_toy auto; as_noset; st home; [ "$RC" = 0 ] && [ "$(sed -n 's/^spec-writer: //p' .vid/tw/settings)" = home ] || fail "not taken with a home in use (exit $RC)"
ah_ask fix a; [ "$K $(ah_open)" = "1 $I" ] || fail 'not sent'; st helper; [ "$RC" = 0 ] || fail 'helper'
gh_wclear; n() { grep -c . "$T/gh/log" || :; }; N=$(n); as_rq fix b; AS new "$T/rq"; K=2; as_folder; AS list; as_says 'nothing REQ-012: so'; AS take 2; [ "$(as_st 2)" = nothing ] && [ "$(n)" = "$N" ] || fail 'a helper'"'"'s request called GitHub, or was held back'
[ "$(as_st 1)" = out ] && [ "$(ah_open)" = "$I" ] || fail 'the one that is out moved'; AS open 1; [ "$(cat "$T/out")" = "ask-sent 1 #$I" ] && [ "$(n)" = "$N" ] || fail 'the one that is out was sent another way'
as_rq fix c; AS new "$T/rq"; K=3; as_folder; st home; AS list; ! grep -q ' 3' "$T/out" && [ -d "$F" ] && [ "$(ah_open)" = "$I" ] || fail 'the one at a helper was taken from it'
CLAUDE_CODE_SESSION_ID=s9; export CLAUDE_CODE_SESSION_ID; AS open 3; grep -q '^ask-folder 3 ' "$T/out" && [ "$(ah_open)" = "$I" ] && tail -n 1 .vid/tw/asks/log | grep -q ' writer=helper ' || fail 'one at a helper went to the home in another session'
echo 'ask-home-setting: ok'
