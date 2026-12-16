#!/bin/sh
# Purpose: selftest case — a task with no holder takes the stage holder (the DevAgent communication design §4.3), on the messages' toy with
# DevAgents a and b and s the stage holder, routing begun. A tooling task that serves the stage, issued through the one entry others use
# (github.sh tw-task), is logged to=-, labelled for s as the post returns and after a label pass; the entry prints `task <key> #<n>`, makes the
# next key, and run again with the same words issues none. A task issued to b, unclaimed, is the stage holder's once b has left the registry. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "task-holder-stage: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/task.sh"
tk_toy "$T/toy"; tk_names; printf 'the report said: scripts/up.sh found no host\nand stopped\n' > "$T/why"; printf 'A deploy finds its host.\nA deploy with no host says so.\n' > "$T/done"
go() { tk_ok tw-task --task 'Make the deploy find its host' --serves 'stage 1' --why "$T/why" --done "$T/done" --tooling; }
go; N=$(tk_n t1); [ "$(tail -n 1 "$T/out")" = "task t1 #$N" ] || fail 'the entry names not what it issued'; grep -q "^published $N kind=task key=t1 serves=stage-1 to=- tooling=yes " .vid/tw/log || fail 'the log line'
[ "$(tk_lab "$N")" = 'dev-s ticket' ] || { tk_lab "$N" > "$T/out"; fail 'not the stage holder'"'"'s as the post returns'; }; rd step; [ "$(tk_lab "$N")" = 'dev-s ticket' ] || fail 'the label pass changed it'
grep -qxF '> and stopped' ".vid/tw/out/issue-$N.md" && grep -q '^> TASK-1-2 | A deploy with no host says so' ".vid/tw/out/issue-$N.md" || fail 'the quotes or the lines'
go; [ "$(tail -n 1 "$T/out")" = "task t1 #$N" ] && [ "$(grep -c ' kind=task ' .vid/tw/log)" = 1 ] || fail 'the same task was issued twice'
printf 'A deploy says which host it found.\n' > "$T/done"; go; M=$(tk_n t2); [ -n "$M" ] && [ "$(tail -n 1 "$T/out")" = "task t2 #$M" ] || fail 'another task took no new key'
# b leaves: its declaration out of the setup, then its word on the registry issue; a claimed task stays its claimer's
tk_file t3 none 'Name the host in the notice' 'The notice names the host.'; tk_ok tw-hand task t3 --to b; K=$(tk_n t3); tk_file t4 none 'Name the port' 'The notice names the port.'; tk_ok tw-hand task t4 --to b; J=$(tk_n t4); say "$J" 'vid: claimed b'; rd step
[ "$(tk_lab "$K")" = 'dev-b ticket' ] && [ "$(tk_lab "$J")" = 'dev-b ticket' ] || fail 'the fixture: not b'"'"'s'
sed '/^devagent: b /d' .vid/tw/settings > "$T/s"; cat "$T/s" > .vid/tw/settings; say "$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log)" 'vid: retired b'; rd step
[ "$(tk_lab "$K")" = 'dev-s ticket' ] || { tk_lab "$K" > "$T/out"; fail 'the task of a DevAgent that left is not the stage holder'"'"'s'; }; [ "$(tk_lab "$J")" = 'dev-b ticket' ] || fail 'a claimed task moved'
echo 'task-holder-stage: ok'
