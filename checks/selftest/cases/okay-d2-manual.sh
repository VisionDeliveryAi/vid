#!/bin/sh
# Purpose: selftest case — a production deploy stopped by the team's own tooling, in GitHub manual (the DevAgent communication design §5.1, §5.3, §8), checks/close.sh and queue.sh on stage 1's
# toy and the fake gh. The task is written and held: an item on the owner's list names the move. The owner rules the okay `again` before sending it: the item stands,
# marked done by hand too, and no okay goes out; it goes once the task is published, and a task sent and then withdrawn in the owner's words holds nothing more. Merged
# instead, a new candidate is due and no okay goes at the old one. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}" "$T.k"' EXIT
fail() { echo "okay-d2-manual: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/okay.sh"
ok_cl; te_manual; ok_prod 1; k0=$(ls "$G/issues" | grep -c .)
dp2 1 'outcome: failed deploy
change: tooling
The release script could not read its settings.'; dec; ok '^d2-tooling 1 deploy held$'; ok "^recovery-asked 1 #$P\$"; [ "$(ls "$G/issues" | grep -c .)" = "$k0" ] || fail 'a task was posted with no words of the owner'
k=$(cut -d' ' -f1 "$D2/task"); IT() { sh "$QS" sync > /dev/null 2>&1; awk -F'\t' -v k="tell-post:$k" '$2 == k { l = $3 "\t" $5 } END { print l }' .vid/decide/queue/backlog > "$T/out" 2> /dev/null; }
IT; ok "^waiting	.*the move task $k \"<your words>\""
say "$P" 'vid: recovered none — taken off'; dec; ok "^recovered 1 #$P at none\$"; QR=$(qn 're-arms its okay'); sh "$QS" answer "$QR" again 'deploy it again' > "$T/out" 2>&1 || fail 'again refused'; dec; ok '^d2-again 1$'; [ ! -d "$D2" ] || fail 'the fixture: the okay was not moved'
IT; ok "^waiting	.*the move task $k \"<your words>\".* no okay goes out till"; cs owed; no '^okay'; b=$(awk -F'\t' -v k="tell-post:$k" '$2 == k { print $1 }' .vid/decide/queue/backlog | tail -n 1); sh "$QS" backlog set "$b" --state done > /dev/null 2>&1 || fail 'the item could not be set'; IT; ok '^waiting	'
tk_ok tw-hand task "$k" --words 'send it'; m=$(tk_n "$k"); [ -n "$m" ] || fail 'the task was not published on the words'; IT; ok '^done	'; cs owed; no '^okay'; keep
# sent and withdrawn: the hold ends
tk_ok tw-hand withdraw "$m" --words 'the script is fine after all'; fet; cs owed; ok '^okay rehearsal 1$'
# sent and merged: a new candidate, no okay at the old one
back_; mt "$m"; cs owed; ok '^stage 1$'; no '^okay'
echo 'okay-d2-manual: ok'
