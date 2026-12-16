#!/bin/sh
# Purpose: selftest case — the proof that a DevAgent reads the messages, before a task is posted to it (the DevAgent communication design §6.4;
# checks/tell.sh form and hold), on the ticket writer's toy in GitHub auto and the fake gh. The one unnamed DevAgent: `form` fails until a
# `DM: taken "vid: tell …` line came. A task held: one `held <task> why=form` line, one note on the issue it serves that a task is coming, and
# nothing else posted, a second hold writing and posting nothing; the wait is on the owner's list under Waiting. With the note taken, the next
# step says `tell-form <task> proved` once, the item leaves the list, `form` passes and a hold is refused: the task is posted. A held task with
# no issue puts its note on the board. Named DevAgents and GitHub manual need no proof. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
fail() { echo "tell-form: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/tell.sh"
te_toy "$T/toy"; A=$(mk 'a staging okay' deploy); m0=$(grep -c '^gh issue create' "$G/log")
tl form; [ "$RC" = 1 ] || fail 'the form is proved before any message was taken'; tl form -; [ "$RC" = 1 ] || fail 'form - differs from form'
tl_ok hold fix-31 "$A"; [ "$(grep -c '^held fix-31 why=form at=' "$LG")" = 1 ] && [ "$(ncom "$A")" = 1 ] || fail 'no held line, or not one comment'
last "$A" > "$T/out"; grep -qx 'vid: tell 1 — note' "$T/out" && grep -q 'A task for the dev side is coming' "$T/out" || fail 'the note does not say a task is coming'
tl_ok hold fix-31 "$A"; [ "$(grep -c '^held ' "$LG")" = 1 ] && [ "$(ncom "$A")" = 1 ] || fail 'a task held twice is written or told twice'
tl_ok hold fix-32 board -; [ "$(grep -c '^gh issue create' "$G/log")" = $((m0 + 1)) ] && grep -q '^- [0-9]*$' .vid/tell/boards || fail 'a task with no issue does not go on the board, or an issue was made for it'
rd step; ! grep -q '^tell-form' "$T/out" || fail 'proved by nothing'; sh "$CHECKS/queue.sh" backlog > "$T/out" 2>&1; [ "$(awk '/^2 Waiting/ { on = 1 } /^3 Changed/ { on = 0 } on' "$T/out" | grep -c 'A task for the dev side waits until')" = 2 ] || fail 'the held tasks are not under Waiting'
say "$A" 'DM: taken "vid: tell 1 — note"'; rd step; grep -qx 'tell-form fix-31 proved' "$T/out" && grep -qx 'tell-form fix-32 proved' "$T/out" || fail 'the form proved is not said for each held task'
rd step; ! grep -q '^tell-form' "$T/out" || fail 'said twice'; sh "$CHECKS/queue.sh" backlog > "$T/out" 2>&1; ! grep -q 'A task for the dev side waits' "$T/out" || fail 'a released task stays on the list'
tl_ok form; tl hold fix-33 "$A"; [ "$RC" = 1 ] && grep -q 'post fix-33' "$T/out" || fail 'a task is held with the form proved'
# GitHub manual and named DevAgents: no proof asked
cp "$LG" "$T/lg"; cp .vid/plan/setup "$T/su"; : > "$LG"; tl form; [ "$RC" = 1 ] || fail 'a form with no message taken: nothing is proved below'; te_manual; tl form; [ "$RC" = 0 ] || fail 'GitHub manual asks the proof'; cp "$T/su" .vid/plan/setup
printf 'devagent: Ada | lanes: devagent | stage | engineer: eng-a\n' >> .vid/tw/settings; tl form ada; [ "$RC" = 0 ] || fail 'a named DevAgent, whose form the registry covers, is asked the proof'
echo 'tell-form: ok'
