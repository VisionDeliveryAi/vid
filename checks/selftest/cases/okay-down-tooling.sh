#!/bin/sh
# Purpose: selftest case — a take-down stopped by the dev side's own tooling (the DevAgent communication design §5.3), checks/close.sh and queue.sh on stage
# 1's toy and the fake gh, in GitHub auto: the failure stays `down-failed`, the owner's, its issue closed; beside it one task, with no tooling: yes, so
# no candidate is touched or named for it. At the task's merge one item on the owner's list says it can be asked for again in their words; asked again,
# the item goes. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}"' EXIT
fail() { echo "okay-down-tooling: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/okay.sh"
ok_cl; ok_okay 1; proved "$O"; dep "$O" 1 'outcome: passed' "$ST"; dec; ok '^d1 1 passed$'; mkdir -p "$K/cs" "$K/w1"; printf 'issue\t92\n' > "$K/cs/ask"; : > "$K/cs/passed"; : > "$K/cs/done"; : > "$K/w1/done"
cs deploy down staging 'Take the test site down'; I=$(sed -n 's/^asked \([0-9]*\) down staging$/\1/p' "$T/out"); [ -n "$I" ] || fail 'no take-down posted'
dep "$I" 1 'outcome: failed down — the stop script names a host that moved
change: tooling'; fet; cs decide down-staging; K9=$K/dn-staging; m=$(tn "$K9"); [ -n "$m" ] || fail 'no task'; ok '^down-failed staging: the stop script names a host that moved$'; ok "^dn-tooling 1 down #$m\$"
[ "$(cat "$G/issues/$I/state")" = CLOSED ] || fail 'the take-down is open'; ! grep -q 'tooling: yes' "$G/issues/$m/body" && grep -q 'the stop script names a host that moved' "$G/issues/$m/body" || fail 'the task'; [ ! -f "$K/withdrawn" ] || fail 'a candidate was withdrawn'
bl() { sh "$QS" sync > /dev/null 2>&1; grep "tell-again:staging" .vid/decide/queue/backlog 2> /dev/null || :; }
[ -z "$(bl)" ] || fail 'the item before the merge'; mt "$m"; cs owed; no '^stage 1$'; case $(bl) in *"you"*"the take-down of the test site is merged, #$m: ask for it again in your words"*) ;; *) bl > "$T/out"; fail 'no item at the merge' ;; esac
sleep 1; cs deploy down staging 'Take it down now'; ok '^asked [0-9]* down staging$'; case $(bl) in *"	done	"*) ;; *) bl > "$T/out"; fail 'the item stays once asked again' ;; esac
echo 'okay-down-tooling: ok'
