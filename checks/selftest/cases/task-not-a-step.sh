#!/bin/sh
# Purpose: selftest case — a task is no plan step (the DevAgent communication design §4.3, §4.7), on the messages' toy with a task open. writer.sh due
# owes it nothing, before and after a re-plan of the steps; open-tickets: 2 lets the two next steps out beside it, and the round's own count and
# its lines of the plan's tickets leave it out; the step's close counts its own ticket alone; what is not yet with the team, the triggers and the
# progress name it nowhere; the tickets read prints it as a task. On the owner's list it stands under Waiting, what ViD asked of whom, and is
# never the owner's to do. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "task-not-a-step: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/task.sh"
tk_toy "$T/toy"; tk_proved; tk_file t1 none 'Give the deploy a host' 'A deploy names its host.'; tk_ok tw-hand task t1; N=$(tk_n t1); [ -n "$N" ] || fail 'no task'
due() { sh "$CHECKS/writer.sh" due > "$T/out" 2>&1 || fail 'due failed'; ! grep -qE "(^| )#?$N( |\$)" "$T/out" || fail "due owes the task something ($1)"; }; due 'beside the skeleton'
# the skeleton's merge and close: the step's own ticket alone is counted
M=$(git --git-dir="$T/code.git" rev-parse main); mkdir -p .vid/decide; echo 900 >> .vid/decide/merged-prs; printf '900\t1\t%s\t%s\n' "$M" "$M" >> .vid/decide/merges; tw_close 1
rd step; grep -qx 'stage 0' "$T/out" || fail 'the open task holds the run of a stage whose one step is merged'
tw_hand 'closed S01'; tw_hand 'candidate 0'; tw_hand 'staged 0'; tw_ready || fail 'the steps were not made ready'
rd next; [ "$(grep -c '^published ' "$T/out")" = 2 ] || fail 'open-tickets: 2 counts the task: the two next steps did not go out'; due 'beside two steps'
pt_rs 's/^\(step S02 .*\)ROW-012 /\1/'; pt_rs 's/^\(step S04 .*rows: \)/\1ROW-012 /'; sh "$CHECKS/plan.sh" change rows 'ROW-012 waits for S04' --trigger scope-change --evidence step:S02 --expect 'S02 ships without it' > "$T/out" 2>&1 || fail 'the plan change was refused'; tw_ratify 'Yes, again'; due 'after a re-plan'
rd next; ! grep -qE "#?$N( |\$)" "$T/out" || fail 'the round names the task among what it changes'
for v in triggers; do sh "$CHECKS/next.sh" $v > "$T/out" 2>&1 || :; ! grep -qE "#$N( |\$|:)" "$T/out" || fail "next.sh $v names the task"; done
sh "$CHECKS/github.sh" tickets > "$T/out" 2>&1 || fail 'tickets failed'; grep -qx "task $N open" "$T/out" && ! grep -q "^ticket $N " "$T/out" || fail 'the tickets read does not print it as a task'
# the owner's list
sh "$CHECKS/queue.sh" sync > "$T/out" 2>&1 || fail sync; sh "$CHECKS/queue.sh" backlog > "$T/out" 2>&1 || fail 'the list'
awk '/^2 Waiting/ { on = 1 } /^3 Changed/ { on = 0 } on' "$T/out" | grep -qF "ViD asked the DevAgent to give the deploy a host, #$N" || fail 'not under Waiting'
! awk '/^1 / { on = 1 } /^2 Waiting/ { on = 0 } on' "$T/out" | grep -q "#$N" || fail 'it is the owner'"'"'s to do'
echo 'task-not-a-step: ok'
