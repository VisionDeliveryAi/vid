#!/bin/sh
# Purpose: selftest case — a change another tool wrote (THREE-LAYERS-3, R6), `tool: other` in its text, answering a request or not: a fresh agent reads the whole of it, once, before the owner is asked, whatever yes was given
# beforehand; `tool: claude-code`, and a text with no such line, as a ViD before this one writes it, go on as before. `hand-in` writes the line by CLAUDECODE. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "change-tool: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask-home.sh"
ah_toy auto; one_() { ah_w "$1" toy; git checkout -q -- .; ch_row "$2" "$3"; ch_draft "$W"; CH hand-in "$DN"; [ "$RC" = 0 ] || fail "not handed in (exit $RC)"; C=$(sed -n 's/^change #\([0-9]*\) .*/\1/p' "$T/out"); CH yes "$C" 'yes, that'; [ "$RC" = 0 ] || fail 'the yes'; }
unset CLAUDECODE; one_ a 'with no sign-in' 'at once, with no sign-in'; A=$C; grep -qx 'tool: other' "$HH/prs/$A/body" || fail 'the tool is not said'; CLAUDECODE=1; export CLAUDECODE; one_ b 'opens the unsubscribe' 'shows the unsubscribe'; B=$C; one_ c 'opens the unsubscribe' 'brings the unsubscribe'; O=$C; grep -v '^tool: ' "$HH/prs/$O/body" > "$T/bd"; cat "$T/bd" > "$HH/prs/$O/body"
ch_p; CH read; CH check "$A"; grep -q "^change-review $A " "$T/out" || fail 'another tool'"'"'s is asked unread'; CH reviewed "$A" "$T/rv"; [ "$(cat "$T/out")" = "asked $A" ] || fail 'read, and not asked, or taken on the yes given before it was read'; CH check "$A"; [ "$(cat "$T/out")" = "asked $A" ] || fail 'read twice'
for n in $B $O; do CH check "$n"; [ "$(cat "$T/out")" = "change-yes $n" ] || fail "#$n does not go on as before"; done
ah_ask fix a; ah_w d ben; CH request "$I"; unset CLAUDECODE; ah_change 'with no sign-in' 'late, with no sign-in' "$I"; ch_p; CH read; CH check "$C"; grep -q "^change-review $C " "$T/out" || fail 'another tool'"'"'s answer to a request is asked unread'
echo 'change-tool: ok'
