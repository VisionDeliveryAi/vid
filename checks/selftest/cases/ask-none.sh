#!/bin/sh
# Purpose: selftest case — with no `spec-writer:` line nothing differs (docs/specs/THREE-LAYERS-2-SPEC.md, R1). In GitHub auto a round's step and its wait, in GitHub manual the triggers of a call: checks/ask.sh is never started, no line of it is printed, nothing of a request is among the records, and no word of the setting is said;
# and with the line, but no request made yet, the same. Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/ into its scratch folder
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "ask-none: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask.sh"
mkdir -p "$T0/ck"; for f in "$CHECKS"/*; do [ "${f##*/}" = selftest ] || cp -R "$f" "$T0/ck/"; done; printf 'echo "$*" >> "%s/calls"\nexec sh "%s/ask.sh" "$@"\n' "$T0" "$CHECKS" > "$T0/ck/ask.sh"
quiet_() { [ ! -e "$T0/calls" ] || fail "$MODE, $1: ask.sh was started: $(cat "$T0/calls")"; [ ! -e .vid/tw/asks ] && [ ! -e .vid/ask.lock ] || fail "$MODE, $1: a record of a request"; ! grep -q 'ask-\(due\|ready\)\|spec-writer\|requests unread' "$T/out" || fail "$MODE, $1: a line of a request"; }
as_toy auto; as_noset; sh "$CHECKS/github.sh" lock-take t > "$T/out" 2>&1 || fail 'no lock'; run() { RC=0; VID_WAIT_TICK=1 VID_WAIT_MAX=1 sh "$T0/ck/$1.sh" $2 > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "$MODE: $1 $2 (exit $RC)"; }
for k in 'no line' 'a line, no request'; do run round step; quiet_ "$k, a step"; run round wait; quiet_ "$k, a wait"; echo 'spec-writer: helper' >> .vid/tw/settings; done
as_toy manual; as_noset; for k in 'no line' 'a line, no request'; do run next triggers; quiet_ "$k, a call"; echo 'spec-writer: helper' >> .vid/tw/settings; done
# and the case sees one that is made
as_rq fix a; sh "$CHECKS/ask.sh" new "$T/rq" > /dev/null; run next triggers; grep -q "^context	ask-due	*1 " "$T/out" && [ -s "$T0/calls" ] || fail 'manual: a request due is not among the lines of the call'
