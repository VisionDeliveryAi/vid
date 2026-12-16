#!/bin/sh
# Purpose: selftest case — a production deploy stopped by the dev side's own tooling (the DevAgent communication design §5.1, §5.3), checks/close.sh on stage 1's
# toy and the fake gh, in GitHub auto, its stage planted closed and its production okay posted on the owner's yes. The recovery is asked first, as ever, the task
# issued beside it; the okay stays open and its candidate stands. The recovery read, the okay closes. At the task's merge a new candidate is due; no production
# okay is posted on the old yes. Before that: a passed deploy's okay is told it waits on production's own run, and a recovery naming no commit is asked again, as a
# do, each once. The same fault while stage 2's candidate is named: the task serves stage 2, and still stage 1 gets no rehearsal or production okay on `again`, with
# a rehearsal and a yes of its own standing, while the task is open, nor at that commit once the fix is merged, here by a pull request merged on GitHub with no
# decision of ViD's, which the round reads as merged, as it does a ticket's. And a recovery to the okay's own commit with no comment that its report is there is said
# as a do that asks for one, so the dev side's loop waits after it. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}" "$T.k"' EXIT
fail() { echo "okay-d2-tooling: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/okay.sh"
ok_cl; ok_okay 1; proved "$O"; dep "$O" 1 'outcome: passed' "$ST"; dec; ok '^d1 1 passed$'
ok_prod 1
keep; n0=$(ncom "$P"); say "$P" 'vid: started'; say "$P" 'vid: reported d2-1'
cp -R .vid "$T/vid0"; dp2 1 'outcome: passed
production: http://127.0.0.1:5201
logs: the host'"'"'s own page'; dec; ok '^d2 1 passed$'; last "$P" > "$T/l"; grep -q '^vid: tell [0-9]* — note$' "$T/l" && grep -qx 'Read d2-1: passed.' "$T/l" && grep -q "^This okay stays open until production's own run is read; nothing to do until ViD's next word" "$T/l" || { cat "$T/l" > "$T/out"; fail 'a passed production deploy is not said on its okay'; }
  n1=$(ncom "$P"); dec; [ "$(ncom "$P")" = "$n1" ] || fail 'said twice'; tkn "$P"; rm -rf .vid; cp -R "$T/vid0" .vid; echo 9 > .vid/tell/last   # the records as they stood before that report, no message number used twice
dp2 2 'outcome: failed deploy
change: tooling
The release script could not read its settings.'; say "$P" 'vid: reported d2-2'; dec; m=$(tn "$D2"); [ -n "$m" ] || fail 'no task'; ok "^recovery-asked 1 #$P\$"; ok "^d2-tooling 1 deploy #$m\$"
grep -qx -- '- tooling: yes' "$G/issues/$m/body" && grep -q '^> The release script could not read its settings' "$G/issues/$m/body" || fail 'the task'; [ "$(cat "$G/issues/$P/state")" != CLOSED ] && [ ! -f "$K/withdrawn" ] || fail 'the okay closed or its candidate withdrawn'; dmis "$P" work 'the recovery'
k0=$(ls "$G/issues" | grep -c .); dec; no 'd2-tooling'; [ "$(ls "$G/issues" | grep -c .)" = "$k0" ] || fail 'a second task'
# the words that ask for it again cannot be posted at first, and go out at a later read
mkdir -p "$T/b1"; printf '#!/bin/sh\n[ ! -f "%s" ] || [ "$1 $2" != "issue comment" ] || { echo "HTTP 502" >&2; exit 1; }\nexec "%s" "$@"\n' "$T/nocom" "$(command -v gh)" > "$T/b1/gh"; chmod +x "$T/b1/gh"; PATH=$T/b1:$PATH; export PATH
say "$P" 'vid: recovered the last good one — put back'; : > "$T/nocom"; dec; rm -f "$T/nocom"; ok "^recovered-unread 1 #$P: no commit named"; ok 'could not be said'; awk -F'\t' -v OFS='\t' -v u="$(ago 60)" '{ $5 = u; print }' .vid/tell/pending > "$T/pe"; cat "$T/pe" > .vid/tell/pending; sleep 1; fet; tl_ok read; dec; last "$P" > "$T/l"; grep -q '^vid: tell [0-9]* — do$' "$T/l" && grep -q '^> vid: recovered <the commit' "$T/l" || { cat "$T/l" > "$T/out"; fail 'the recovery is not asked again'; }; n1=$(ncom "$P"); dec; [ "$(ncom "$P")" = "$n1" ] || fail 'asked twice'
say "$P" 'vid: recovered none — taken off'; dec; ok "^recovered 1 #$P at none\$"; [ "$(cat "$G/issues/$P/state")" = CLOSED ] || fail 'the okay stands once recovered'
# ruled again before the fix is merged: neither a rehearsal nor a production okay goes at the candidate that lacks it
QR=$(qn 're-arms its okay'); [ -n "$QR" ] || fail 'no item for the recovery'; sh "$QS" answer "$QR" again 'deploy it again' > "$T/out" 2>&1 || fail 'again refused'; dec; ok '^d2-again 1$'
cs owed; no '^okay'; no '^stage 1$'; mt "$m"; cs owed; ok '^stage 1$'; no '^okay production'
# a later stage's candidate named: the task serves it, and stage 1 is held all the same
back_; st2; dp2 1 'outcome: failed deploy
change: tooling
The release script could not read its settings.'; dec; m=$(tn "$D2"); [ -n "$m" ] || fail 'no task'; grep -qx -- '- serves: stage 2' "$G/issues/$m/body" || fail 'the task does not serve stage 2'
say "$P" 'vid: recovered none — taken off'; dec; ok "^recovered 1 #$P at none\$"; QR=$(qn 're-arms its okay'); sh "$QS" answer "$QR" again 'deploy it again' > "$T/out" 2>&1 || fail 'again refused'; dec; ok '^d2-again 1$'
cs owed; no '^okay'; cs okay --rehearsal 1; [ "$RC" != 0 ] || fail 'a rehearsal okay went out with the task open'
reh 1; cs owed; no '^okay'; cs okay --production 1; [ "$RC" != 0 ] || fail 'a production okay went out with the task open'; cs deploy production 'go'; ok '^refused production: .*lacks a tooling fix'
mtu "$m"; rd step; ok "^merged $FP, no decision\$"; [ "$(cat "$G/issues/$m/state")" = CLOSED ] || fail 'the merged task stands open'; fet; cs why; cs owed; ok '^stage 2$'; no '^okay'; no '^stage 1$'; cs okay --production 1; [ "$RC" != 0 ] || fail 'a production okay went out at the old commit'
sh "$QS" sync > /dev/null 2>&1; grep "tell-task:$m	" .vid/decide/queue/backlog > "$T/out"; ok '	done	'
# recovered to the okay's own commit, no comment saying a report is there: a do that asks for it
back_; mkdir -p "$K/d2-1"; printf 'production\thttp://127.0.0.1:5201\n' > "$K/d2-1/read"; dec; grep -q '^d2	absent	-' "$D2/read" || fail 'the fixture: no absent report was read'; say "$P" "vid: recovered $X — put back by hand"; dec; ok "^recovered 1 #$P at $X\$"; last "$P" > "$T/l"; grep -q '^vid: tell [0-9]* — do$' "$T/l" && grep -q '^> vid: reported d2-1$' "$T/l" && grep -q 'Do not deploy this okay again' "$T/l" || { cat "$T/l" > "$T/out"; fail 'the recovery to its own commit is not said as a do'; }
dmis "$P" work 'the do'; tkn "$P"; dmis "$P" wait 'the do done'; n1=$(ncom "$P"); dec; [ "$(ncom "$P")" = "$n1" ] || fail 'said twice'
echo 'okay-d2-tooling: ok'
