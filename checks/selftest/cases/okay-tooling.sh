#!/bin/sh
# Purpose: selftest case — a staging deploy stopped by the dev side's own tooling (the DevAgent communication design §4.6, §5.3), checks/close.sh on stage
# 1's toy and the fake gh, in GitHub auto. The report says change: tooling: one task goes out to the DevAgent that holds the okay, serving the stage, its
# why the report's own lines; the okay says so, is closed, and its candidate is withdrawn; one line to the owner. Read again, no second task. While the
# task is open no candidate is named and no okay posted, and the status says why. At its merge a new candidate is due, at a commit that holds it. A
# report that names neither a product change nor tooling is refused, saying both. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}"' EXIT
fail() { echo "okay-tooling: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/okay.sh"
ok_cl; ok_okay 1; proved "$O"; D1=$K/d1
dep "$O" 1 'outcome: failed push the image'; sh "$RS" deploy --stage 1 > "$T/out" 2>&1 || :; fet; sh "$RS" deploy --stage 1 > "$T/out" 2>&1 || :; ok 'a failed deploy has no product change: yes or no line, nor change: tooling$'
dep "$O" 1 'outcome: failed push the image
change: tooling
The release script could not sign in: its token had ended.'; dec; m=$(tn "$D1"); [ -n "$m" ] || fail 'no task'
ok "^published $m\$"; [ "$(grep -c "^d1-tooling 1 push the image #$m\$" "$T/out")" = 1 ] || fail 'no line to the owner'
grep -qx -- '- serves: stage 1' "$G/issues/$m/body" && grep -qx -- '- tooling: yes' "$G/issues/$m/body" && grep -q '^> The release script could not sign in: its token had ended' "$G/issues/$m/body" && grep -q '^> outcome: failed push the image' "$G/issues/$m/body" || { cat "$G/issues/$m/body" > "$T/out"; fail 'the task'; }
last "$O" > "$T/l"; grep -qx 'vid: failed at push the image' "$T/l" && grep -q "It needs a tooling fix, by your report: task #$m is issued for it; a new okay follows at a commit that holds it." "$T/l" || { cat "$T/l" > "$T/out"; fail 'the words on the okay'; }
[ "$(cat "$G/issues/$O/state")" = CLOSED ] || fail 'the okay is open'; grep -q '^tooling d1 #' "$K/withdrawn" || fail 'the candidate is not withdrawn'; dmis "$m" claim 'the task'
k0=$(ls "$G/issues" | grep -c .); dec; no 'tooling'; cs owed; no '^okay staging'; no '^stage 1$'; [ "$(ls "$G/issues" | grep -c .)" = "$k0" ] || fail 'a second task'
cs why; ok 'tooling tasks open 1'; VID_STATUS_KEEP=1 sh "$QS" status > "$T/out" 2>&1; ok 'C3 withdrawn for a tooling fix.* D1 failed'; cs deploy staging 1; ok '^refused staging: stage 1: its candidate [0-9]* was withdrawn for a tooling fix'
mt "$m"; cs owed; ok '^stage 1$'; no '^okay staging'; cs ask --stage 1; ok '^candidate 1 '; c2=$(sed -n 's/^candidate 1 //p' "$T/out"); K2=.vid/decide/stage/1/$c2; [ "$c2" != "${K##*/}" ] && [ "$(cat "$K2/commit")" = "$MC" ] || fail 'the new candidate does not hold the fix'
cs owed; no '^okay staging'; : > "$K2/passed"; : > "$K2/done"; cs owed; ok '^okay staging 1$'   # its full run first
# a tooling task that serves an issue of the stage's, not the stage by name, holds its okay and renews its candidate the same
tk_file t7 "#$O" 'Make the release script keep its log' 'The deploy log of the candidate is kept.'; sed "s/^serves: .*/&\\
tooling: yes/" .vid/tw/tasks/t7.md > "$T/t7"; cat "$T/t7" > .vid/tw/tasks/t7.md; tk_ok tw-hand task t7; m=$(tk_n t7); grep -qx -- '- stage: 1' "$G/issues/$m/body" || fail 'the task is of no stage'
fet; cs owed; no '^okay staging'; cs deploy staging 1; ok 'lacks a tooling fix'; mt "$m"; cs owed; ok '^stage 1$'; no '^okay staging'
echo 'okay-tooling: ok'
