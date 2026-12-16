#!/bin/sh
# Purpose: selftest case — a tooling fault while a later stage's candidate is named (the DevAgent communication design §4.6, §5.3), checks/close.sh on stage 1's
# toy and the fake gh, in GitHub auto: stage 1 planted closed, its rehearsal okay out, then stage 2's one step merged and its candidate named. The rehearsal's
# report says change: tooling: its okay is closed and stage 1's candidate withdrawn, and the task serves stage 2, the stage whose candidate production takes next.
# While the task is open stage 2 gets no okay, though its full run passed; at its merge stage 2 is due a new candidate, stage 1 none. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}"' EXIT
fail() { echo "okay-tooling-later-stage: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/okay.sh"
ok_cl; c1=${K##*/}; mkdir -p "$K/d1" "$K/cs" "$K/w1"; : > "$K/d1/passed"; : > "$K/cs/passed"; : > "$K/cs/done"; : > "$K/w1/done"; tw_hand "stage-closed 1 | stand-in: RM at $(printf %.12s "$X") candidate $c1"
fet; cs okay --rehearsal 1; O=$(sed -n 's/^asked \([0-9]*\) okay rehearsal-1$/\1/p' "$T/out"); [ -n "$O" ] || fail 'no rehearsal okay'; proved "$O"
st2
cs owed; ok '^okay staging 2$'; no '^stage 2$'
CH='migrates: no
drops: none
services: none'; dep "$O" 1 'outcome: failed restore
change: tooling
The restore script lost its connection.'; say "$O" 'vid: reported rh-1'; dec; m=$(tn "$K/rh"); [ -n "$m" ] || fail 'no task'; ok "^rh-tooling 1 restore #$m\$"
grep -qx -- '- serves: stage 2' "$G/issues/$m/body" || fail 'the task does not serve stage 2'; [ "$(cat "$G/issues/$O/state")" = CLOSED ] && grep -q '^tooling rh ' "$K/withdrawn" && [ ! -f "$K2/withdrawn" ] || fail 'the okay, or which candidate is withdrawn'
cs owed; no '^okay staging'; no '^stage 2$'; cs deploy staging 2; ok '^refused staging: stage 2: its candidate 1 lacks a tooling fix'
mt "$m"; cs why; cs owed; ok '^stage 2$'; no '^okay staging'; no '^stage 1$'; no '^okay rehearsal'
echo 'okay-tooling-later-stage: ok'
