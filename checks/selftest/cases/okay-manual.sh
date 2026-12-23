#!/bin/sh
# Purpose: selftest case — the okay's protocol in GitHub manual (the DevAgent communication design §5.1, §8), checks/close.sh, queue.sh and next-move.sh's task on
# stage 1's toy and the fake gh. A pushed report no comment announces is read at the next call, not ten minutes on. A reading that leaves the okay open is said on it
# in a plain comment, with no message's form and no reply asked, once; an okay no report came for is asked again once, then said to stand, once. A tooling fault closes the okay and withdraws its candidate; its task is written and held, posted
# on the owner's words alone: an item on their list names the move, and goes once it is published; till its merge no candidate is due. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}"' EXIT
fail() { echo "okay-manual: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/okay.sh"
ok_cl; ok_real; ok_okay 1; te_manual; D1=$K/d1
# no report: asked again, then the plain comment, its words the contract's M-112
fet; quiet "$O" 700; cs decide --stage 1; ok '^close-again staging-1 d1$'; fet; quiet "$O" 700; cs decide --stage 1; ok '^d1-item 1 lost d1 '; last "$O" > "$T/l"
[ "$(sed -n 1p "$T/l")" = 'No report that can be read has come since ViD asked again, and the owner is told. This okay still stands: deploy it, and report as it asks.' ] && [ "$(sed -n 2p "$T/l")" = 'by: RM' ] || { cat "$T/l" > "$T/out"; fail 'the okay no report came for'; }
n1=$(ncom "$O"); fet; quiet "$O" 700; cs decide --stage 1; [ "$(ncom "$O")" = "$n1" ] || fail 'the okay said to stand twice'
n0=$(ncom "$O")
dep "$O" 1 'outcome: passed' "$ST
real: #$O-1 not done — the page did not answer"; fet; dec; ok "^d1-item 1 notreal 1 the real check #$O-1 is not done"; [ "$(ncom "$O")" = $((n0 + 1)) ] || fail 'not one comment'; last "$O" > "$T/l"
grep -qx 'Read d1-1: a real check is not done.' "$T/l" && ! grep -q 'vid: tell' "$T/l" && ! grep -q 'vid: reported' "$T/l" && grep -qx "> the real check #$O-1 is not done: the page did not answer" "$T/l" && [ ! -s .vid/tell/log ] || { cat "$T/l" > "$T/out"; fail 'the plain comment'; }
dec; [ "$(ncom "$O")" = $((n0 + 1)) ] || fail 'said twice'
k0=$(ls "$G/issues" | grep -c .); dep "$O" 2 'outcome: failed push the image
change: tooling
The release script could not sign in.'; dec; ok '^d1-tooling 1 push the image held$'; [ "$(ls "$G/issues" | grep -c .)" = "$k0" ] || fail 'a task was posted with no words of the owner'
last "$O" | grep -q 'It needs a tooling fix, by your report: a task for it comes as an issue of its own; a new okay follows' || fail 'the words on the okay'; [ "$(cat "$G/issues/$O/state")" = CLOSED ] && grep -q '^tooling ' "$K/withdrawn" || fail 'the okay or its candidate stands'
k=$(cut -d' ' -f1 "$D1/task"); bl() { sh "$QS" sync > /dev/null 2>&1; grep "tell-post:$k" .vid/decide/queue/backlog 2> /dev/null || :; }
case $(bl) in *"the move task $k \"<your words>\""*) ;; *) cat .vid/decide/queue/backlog > "$T/out" 2>&1; fail 'no item for the task' ;; esac; cs owed; no '^stage 1$'
tk_ok tw-hand task "$k" --words 'send it'; m=$(tk_n "$k"); [ -n "$m" ] || fail 'the task was not published on the words'; case $(bl) in *"	done	"*) ;; *) bl > "$T/out"; fail 'the item stays' ;; esac
cs owed; no '^stage 1$'; mt "$m"; cs owed; ok '^stage 1$'
ct_posts both   # each message left on GitHub has its form in the contract
echo 'okay-manual: ok'
