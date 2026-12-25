#!/bin/sh
# Purpose: selftest case — a task ticket written and published (the DevAgent communication design §4.2, §4.3, §6.4; writer.sh write task,
# github.sh tw-hand task), in GitHub auto on the messages' toy and the fake gh. The one unnamed DevAgent not yet shown to read messages: the
# task is held, a note says it is coming, nothing is made; with the note taken the next step publishes it. Its title, its header (kind task, step
# none, rows none, the stage of the issue it serves), its sections in order, its TASK- ids, its regression rows less a deploy-owed row and a
# known limit, its labels, its log line; its check passes. With the plan's ratification gone it still goes out, the settings alone its gate. The
# writer refuses a task with no done-when line, code, a file path outside a quoted line, a runner command, a pointer into ViD's records and a
# why not quoted, nothing posted. Amended after its file changed, refused when it did not, and withdrawn. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "task-publish: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/task.sh"
tk_toy "$T/toy"; A=$(mk 'a staging okay' deploy); rd step; m0=$(grep -c '^gh issue create' "$G/log")
tk_file t1 "#$A" 'Make the deploy finish its second step' 'A deploy of the staging site finishes every step.' 'A deploy that stops says which step stopped it.'
# held until the dev side has shown that it reads messages
tk_ok tw-hand task t1; grep -q '^held t1 why=form at=' "$LG" && [ -z "$(tk_n t1)" ] && [ "$(grep -c '^gh issue create' "$G/log")" = "$m0" ] && [ "$(ncom "$A")" = 1 ] || fail 'an unproved dev side: the task is not held, or not told of'
say "$A" 'DM: taken "vid: tell 1 — note"'; rd step; N=$(tk_n t1); [ -n "$N" ] && grep -qx "published $N" "$T/out" || fail 'the step that proves the form does not publish the held task'
L=$(grep "^published $N " .vid/tw/log); case $L in "published $N kind=task key=t1 serves=#$A to=- "*" at="*) ;; *) echo "$L" > "$T/out"; fail 'the log line' ;; esac
case $L in *' step='*|*' rows='*) echo "$L" > "$T/out"; fail 'the log line names a step or rows' ;; esac
[ "$(tk_lab "$N")" = ticket ] || { tk_lab "$N" > "$T/out"; fail 'the labels'; }; [ "$(cat "$G/issues/$N/title")" = 'Task ticket t1: Make the deploy finish its second step' ] || fail 'the title'
F=.vid/tw/out/issue-$N.md; tk_body "$N" | sed '1,2d' | cmp -s - "$F" || { tk_body "$N" > "$T/out"; fail 'the body is not the writing'; }
for x in "- number: $N" '- kind: task' '- step: none' '- stage: 1' '- rows: none' "- serves: #$A" '- TASK-1-1 marks: none' '- primary: chromium' '- also: firefox' '- ROW-003' '- ROW-004'; do [ "$x" != '- also: firefox' ] || continue; grep -qxF -- "$x" "$F" || { cat "$F" > "$T/out"; fail "no line: $x"; }; done
! grep -qE '^- (tooling|adopts):' "$F" || fail 'a header line this task has no cause for'
[ "$(sed -n 's/^## //p' "$F" | paste -sd '|' -)" = 'Header|The task|Why|Rows|Engines|Regression rows|Left to the closes|How it is decided|Further reading' ] || { grep '^## ' "$F" > "$T/out"; fail 'the sections'; }
grep -q '^> TASK-1-2 | A deploy that stops says which step stopped it\.$' "$F" && grep -qxF '> the deploy said: deploy/web/host.sh stopped at its second step' "$F" || fail 'a done-when line or the quote'
! grep -qE '^- (ROW-006|ROW-011)$' "$F" || fail 'a known limit or a deploy-owed row among the regression rows'
sh "$CHECKS/writer.sh" check "$F" > "$T/out" 2>&1 || fail 'its own check refuses it'
tk_do tw-hand task t1; [ "$RC" = 1 ] && [ "$(grep -c ' key=t1 ' .vid/tw/log)" = 1 ] || fail 'one key was published twice'
# what the writer refuses, nothing posted; a tooling task, the plan's ratification gone
m1=$(grep -c '^gh issue create' "$G/log"); no() { tk_do tw-hand task "$1"; [ "$RC" != 0 ] && grep -q "$2" "$T/out" && [ "$(grep -c '^gh issue create' "$G/log")" = "$m1" ] || fail "$1 was not refused for $2"; }
tk_file t2 none 'Make it so'; no t2 'done when'
tk_file t3 none 'Make it so' 'The line $(date) is printed.'; no t3 'code or a test'
tk_file t4 none 'Make it so' 'The file deploy/web/host.sh ends well.'; no t4 'a file path'
tk_file t5 none 'Make it so' 'A run with --fast passes.'; no t5 'a runner command'
tk_file t6 none 'Make it so' 'What .vid/tw/log says holds.'; no t6 "a pointer into ViD"
tk_file t7 none 'Make it so' 'It holds.'; sed 's/^> //' .vid/tw/tasks/t7.md > "$T/x" && cat "$T/x" > .vid/tw/tasks/t7.md; no t7 'quoted'
no t8 'no task file'; rm -f .vid/tw/tasks/t[2-8].md
mv .vid/plan/ratified "$T/rat"; tk_file t8 'stage 1' 'Let a deploy name its host' 'A deploy names its host.'; echo 'tooling: yes' >> .vid/tw/tasks/t8.md; sed '/^tooling: yes$/d' .vid/tw/tasks/t8.md > "$T/x"; { echo 'tooling: yes'; cat "$T/x"; } > .vid/tw/tasks/t8.md
tk_ok tw-hand task t8; M=$(tk_n t8); mv "$T/rat" .vid/plan/ratified; grep -qxF -- '- tooling: yes' ".vid/tw/out/issue-$M.md" && grep -qxF -- '- serves: stage 1' ".vid/tw/out/issue-$M.md" && grep -qxF -- '- stage: 1' ".vid/tw/out/issue-$M.md" && grep -q "^published $M kind=task key=t8 serves=stage-1 to=- tooling=yes " .vid/tw/log || fail 'a tooling task that serves a stage'
# amended and withdrawn
tk_do tw-hand amend "$N"; [ "$RC" != 0 ] && ! grep -q "^amended $N " .vid/tw/log || fail 'a task whose file did not change was amended'
tk_file t1 "#$A" 'Make the deploy finish its second step' 'A deploy of the staging site finishes every step.' 'A deploy that stops names the step and why.' 'A stopped deploy can be started again.'
tk_ok tw-hand amend "$N"; grep -q "^amended $N kind=task key=t1 " .vid/tw/log && grep -q '^> TASK-1-3 | ' "$F" || fail 'the amendment'; last "$N" > "$T/out"; head -n 1 "$T/out" | grep -q '^vid: amended .*Earlier results for TASK-1-.* do not count' && grep -q '^- added: TASK-1-3' "$T/out" && grep -q '^- changed: TASK-1-2' "$T/out" && ! grep -q 'TASK-1-1' "$T/out" || fail 'the amendment names not what changed'
tk_ok tw-hand withdraw "$M"; [ "$(cat "$G/issues/$M/state")" = CLOSED ] && grep -q "^withdrawn $M decision=none at=" .vid/tw/log && ! grep -q "^handover $M " .vid/tw/log || fail 'the withdrawal'
echo 'task-publish: ok'
