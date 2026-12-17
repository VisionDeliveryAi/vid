#!/bin/sh
# Purpose: selftest case — a task the owner has not sent can be dropped (docs/specs/R12-SMALL-SPEC.md, P9-12), checks/github.sh tw-hand withdraw t<k>, next-move.sh, queue.sh and
# close.sh in GitHub manual on stage 1's toy and the fake gh. A task of a tooling fault is written and held: its item names both moves. Dropped at the owner's word: one line
# in the log, nothing posted, its item gone, and what it held goes on (the next candidate after a staging fault; the okay after a production one). Its file stays, so its
# number is not used again; sent after the drop, it holds again, and then only `withdraw #<n>` takes it back. GitHub auto holds no task for the owner, and refuses it. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}" "$T.k" "$T.m"' EXIT
fail() { echo "task-dropped: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/okay.sh"
nis() { ls "$G/issues" | grep -c .; }
bl() { sh "$QS" sync > /dev/null 2>&1; awk -F'\t' -v k="tell-post:$k" '$2 == k { l = $3 "\t" $5 } END { print l }' .vid/decide/queue/backlog > "$T/out" 2> /dev/null; }
mv_move() { RC=0; sh "$CHECKS/next-move.sh" call "$@" > "$T/out" 2>&1 || RC=$?; }
drops() { grep -c "^task-dropped $k " .vid/tw/log || :; }
ok_cl; cp -pR "$T" "$T.m"; ok_okay 1; te_manual
dep "$O" 1 'outcome: failed push the image
change: tooling
The release script could not sign in.'; dec; ok '^d1-tooling 1 push the image held$'; k=$(cut -d' ' -f1 "$K/d1/task"); [ -n "$k" ] || fail 'the fixture: no task'
bl; ok "^waiting	.*the move task $k \"<your words>\", or withdraw $k \"<your words>\" to drop it; no okay goes out till its fix is merged or it is dropped\$"; cs owed; no '^stage 1$'; n0=$(nis); keep
# through github.sh: the owner's words, one line, nothing posted, the records saved
tk_do tw-hand withdraw "$k"; [ "$RC" != 0 ] || fail 'dropped with no words'; tk_do tw-hand withdraw t99 --words 'drop it'; [ "$RC" != 0 ] && [ "$(drops)" = 0 ] || fail 'a task with no file was dropped'; ok 't99'
tk_ok tw-hand withdraw "$k" --words 'the script is "fine" after all'; [ "$(drops)" = 1 ] && grep -q "^task-dropped $k words=\"the script is 'fine' after all\" at=20[0-9-]*T[0-9:]*Z\$" .vid/tw/log || { cp .vid/tw/log "$T/out"; fail 'the log'\''s line'; }
[ "$(nis)" = "$n0" ] || fail 'something was posted'; [ -s ".vid/tw/tasks/$k.md" ] || fail 'the file went'
bl; ok '^done	'; cs owed; ok '^stage 1$'; tk_do tw-hand withdraw "$k" --words 'again'; [ "$RC" != 0 ] && [ "$(drops)" = 1 ] || fail 'dropped twice'
# its number is not used again
printf '> the deploy said: another step\n' > "$T/wy"; echo 'It deploys.' > "$T/dn"; tk_ok tw-task --task 'Fix another script' --serves 'stage 1' --why "$T/wy" --done "$T/dn"; no "^task $k "; rm -f ".vid/tw/tasks/$(sed -n 's/^task \(t[0-9]*\) held$/\1/p' "$T/out").md"
# sent after the drop: published, and it holds again; withdraw t<k> names its number now
tk_ok tw-hand task "$k" --words 'send it after all'; m=$(tk_n "$k"); [ -n "$m" ] || fail 'not sent after a drop'; fet; cs owed; no '^stage 1$'
tk_do tw-hand withdraw "$k" --words 'drop it'; [ "$RC" != 0 ] && [ "$(drops)" = 1 ] || fail 'a sent task was dropped'; ok "withdraw #$m"
# a move of /vid next's, which no listing needs to have shown
back_; mv_move withdraw "$k" 'not worth a fix'; [ "$RC" = 0 ] || fail 'the move failed'; ok "^done withdraw $k: dropped, never sent, in the owner's words\$"; [ "$(drops)" = 1 ] && [ "$(nis)" = "$n0" ] || fail 'the move dropped nothing, or posted'; cs owed; ok '^stage 1$'
mv_move withdraw "$k" 'once more'; ok "^refused withdraw $k at the ticket path: "; [ "$(drops)" = 1 ] || fail 'the move dropped it twice'; mv_move withdraw tx 'no'; [ "$RC" = 2 ] || fail 'withdraw tx is no move'
# a production fault's: the okay at its candidate waits, and goes once the task is dropped
cd /; rm -rf "${T:?}"; cp -pR "$T.m" "$T"; cd "$T/toy"; te_manual; ok_prod 1; dp2 1 'outcome: failed deploy
change: tooling
The release script could not read its settings.'; dec; k=$(cut -d' ' -f1 "$D2/task"); say "$P" 'vid: recovered none — taken off'; dec; QR=$(qn 're-arms its okay'); sh "$QS" answer "$QR" again 'deploy it again' > "$T/out" 2>&1 || fail 'again refused'; dec
cs owed; no '^okay'; tk_ok tw-hand withdraw "$k" --words 'the script is fine'; bl; ok '^done	'; cs owed; ok '^okay rehearsal 1$'
# GitHub auto: no task waits there on the owner
grep -v 'key=github-mode' .vid/plan/setup > "$T/su"; cat "$T/su" > .vid/plan/setup; tk_file t77 'stage 1' 'Fix it' 'It deploys.'; tk_do tw-hand withdraw t77 --words 'drop it'; [ "$RC" != 0 ] && ! grep -q '^task-dropped t77 ' .vid/tw/log || fail 'GitHub auto dropped a task'
echo 'task-dropped: ok'
