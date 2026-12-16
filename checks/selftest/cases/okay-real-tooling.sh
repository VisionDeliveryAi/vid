#!/bin/sh
# Purpose: selftest case — a real check the dev side's own tooling kept from running (the DevAgent communication design §5.3): a passed staging deploy whose line
# reads `real: #<okay>-1 not done — tooling: <why>`, checks/close.sh on stage 1's toy and the fake gh, in GitHub auto. It is no item of the owner's and no
# report is asked again: a task goes out, its why that line; the okay is closed and the candidate withdrawn. Ruled known before it, the line stops nothing,
# as any the owner ruled. A line that says not done with no tooling stays the owner's. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}"' EXIT
fail() { echo "okay-real-tooling: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/okay.sh"
ok_cl; ok_real; ok_okay 1; proved "$O"; D1=$K/d1; RL="real: #$O-1 not done — tooling: the check's script needs a newer browser"
grep -q "^real$TAB" "$D1/ask" || fail 'the okay asks no real check'
dep "$O" 1 'outcome: passed' "$ST
$RL"; fet; sh "$RS" deploy --stage 1 > "$T/out" 2>&1 || :; ok "^d1${TAB}failed${TAB}1${TAB}the real check #$O-1${TAB}tooling\$"
dec; m=$(tn "$D1"); [ -n "$m" ] || fail 'no task'; ok "^d1-tooling 1 the real check #$O-1 #$m\$"; no '^d1-item'; no '^d1-refused'; no '^d1 1 passed'
grep -q "^> $RL" "$G/issues/$m/body" || { cat "$G/issues/$m/body" > "$T/out"; fail 'the task'; }; last "$O" | grep -qx "vid: failed at the real check #$O-1" || fail 'the words on the okay'
[ "$(cat "$G/issues/$O/state")" = CLOSED ] && grep -q '^tooling ' "$K/withdrawn" || fail 'the okay or its candidate stands'
echo 'okay-real-tooling: ok'
