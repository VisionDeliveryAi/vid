#!/bin/sh
# Purpose: selftest case — a named DevAgent's task keeps its holder (the DevAgent communication design §4.3; github.sh tw-hand task, round.sh
# holders_), on the messages' toy with DevAgents a and b and s the stage holder, routing begun. A task that serves an issue b claimed, after
# a released it, goes to b, with no --to: its label as the post returns, its log line, and the same after two label passes; --to a goes to a; a DevAgent the registry
# does not hold is refused, nothing posted. No form is asked of a named DevAgent. An amendment leaves the holder as it was. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "task-holder-kept: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/task.sh"
tk_toy "$T/toy"; tk_names
A=$(mk 'a staging okay' deploy); say "$A" 'vid: claimed a'; say "$A" 'vid: released a'; say "$A" 'vid: claimed b'; rd step
tk_file t1 "#$A" 'Make the deploy finish' 'A deploy finishes.'; tk_ok tw-hand task t1; N=$(tk_n t1); [ "$(tk_lab "$N")" = 'dev-b ticket' ] || { tk_lab "$N" > "$T/out"; fail "not b's as the post returns"; }
grep -q "^published $N kind=task key=t1 serves=#$A to=b " .vid/tw/log && grep -q "^holder $N b at=" .vid/decide/holders || fail 'the records do not name b'; [ ! -s "$LG" ] || ! grep -q '^held ' "$LG" || fail 'a named DevAgent was asked its form'
for i in 1 2; do rd step; [ "$(tk_lab "$N")" = 'dev-b ticket' ] || { tk_lab "$N" > "$T/out"; fail "the label pass $i took the label"; }; done
tk_file t2 none 'Name the host' 'A deploy names its host.'; tk_ok tw-hand task t2 --to a; M=$(tk_n t2); rd step; [ "$(tk_lab "$M")" = 'dev-a ticket' ] || { tk_lab "$M" > "$T/out"; fail 'not a'"'"'s'; }
tk_file t3 none 'Name the port' 'A deploy names its port.'; tk_do tw-hand task t3 --to zed; [ "$RC" != 0 ] && [ -z "$(tk_n t3)" ] || fail 'a DevAgent the registry does not hold was given a task'
tk_file t1 "#$A" 'Make the deploy finish' 'A deploy finishes in ten minutes.'; tk_ok tw-hand amend "$N"; grep -q "^amended $N kind=task key=t1 serves=#$A to=b " .vid/tw/log || fail 'the amendment lost the holder'; rd step; [ "$(tk_lab "$N")" = 'dev-b ticket' ] || fail 'the amendment lost the label'
echo 'task-holder-kept: ok'
