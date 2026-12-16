#!/bin/sh
# Purpose: selftest case — a task ticket on the dev side (docs/specs/DEVAGENT-COMMS-DESIGN.md §4.2, §4.4, §6.1 item 5, §6.3), on the fake gh: a
# ticket of the form ViD's writer gives a task (`kind: task`, `stage: none`, rows none, `TASK-<j>-<i>` lines) is `claim`, then `work`, before a
# step's ticket of stage 2; with `- adopts: #<p>` its pull request still names an okay, and the `do` that says so makes the task `work` until it is
# taken and done, while that okay stays as it was; once the pull request's first line is the task's, its head's ask reads `wait`, a decision's
# `TASK-<j>-<i> failing, …`, `evidence missing` and `decisions missing` lines `not-yet`, and `ticket: accepted` `merge`. The runner's script takes
# TASK-<j>-<i> as a row id on a retested: line. The role files say how a task is worked: the test author's cases for its lines, the builder's note,
# the head run's selection, no red run, the roles apart, every commit under a ticket. Skips where devagent/ is absent (a project's layout).
# Env: CHECKS.
# selftest-reads: the files devagent/agents/dev-manager.md, devagent/agents/test-author.md, devagent/test-manager/SKILL.md — the documents it reads by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); DM=$RT/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "dm-task: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; g() { gh "$@" > /dev/null; }
W=$T/w; mkdir -p "$W/tickets"; printf 'repo: owner/code\nlabels-prefix: vid:\nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\n' "$W" > "$W/dm-note.txt"
cm() { printf '%s\n' "$2" > "$T/b"; g issue comment "$1" -R owner/code --body-file "$T/b"; }
is() { RC=0; DM_WORK=$W sh "$DM" next > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next failed ($RC)"; [ "$(cat "$T/out")" = "$1" ] || { printf 'wanted:\n%s\n' "$1" >&2; fail "next printed the wrong lines ($2)"; }; }
br() { git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m "$1"; git -C "$T/s" push -q -f "$T/code.git" "HEAD:refs/heads/$1"; git -C "$T/s" rev-parse HEAD; }
# an okay whose pull request names it, a step's ticket of stage 2, and the task that adopts the pull request
C=$(git -C "$T/s" rev-parse HEAD); printf 'okay: staging\ncommit: %s\n\nThe instruction.\n' "$C" > "$T/ob"; g issue create -R owner/code --title okay --body-file "$T/ob" --label vid:deploy; cm 1 'vid: started'; cm 1 'vid: reported d1-1'
H=$(br check-fix); g pr create -R owner/code --head check-fix --base main --title 'the check script' --body 'ticket: #1'; cm 2 "vid: decide $H"
printf '# Ticket\n\n## Header\n\n- number: 3\n- stage: 2\n' > "$T/sb"; g issue create -R owner/code --title 'a step' --body-file "$T/sb" --label vid:ticket
cat > "$T/tb" <<X
# Task ticket t1: the staging check signs in before it reads the page

## Header

- number: 4
- kind: task
- step: none
- stage: none
- plan: 0123456789ab
- base: $C
- export: 89abcdef0123
- rows: none
- serves: #1
- adopts: #2

## The task

The check signs in before it reads the page.

## Why

> real: #1-1 not done — tooling: the check exits before it signs in

## Rows

- TASK-1-1: the check passes on a signed-in page
- TASK-1-2: the check fails, naming the page, when the sign-in fails

## Engines

alpha beta

## Regression rows

ROW-001
X
g issue create -R owner/code --title 'Task ticket t1: the staging check' --body-file "$T/tb" --label vid:ticket
is 'wait 1
claim 4
claim 3' 'the task unclaimed, before a step of stage 2'
(DM_WORK=$W sh "$DM" mark 4 claimed) > "$T/out" 2>&1 && grep -qx mine "$T/out" || fail 'the task could not be claimed'; g issue close 3 -R owner/code
is 'wait 1
work 4' 'the task claimed, its pull request still an okay'"'"'s'
cm 4 "$(printf 'vid: tell 1 — do\nPull request #2 is this task'"'"'s: make its first line `ticket: #4` and ask again.\n\nby: RM')"; cm 4 "$(printf 'DM: taken "vid: tell 1 — do"\nby: DM')"
g pr edit 2 -R owner/code --body 'ticket: #4'; cm 2 "vid: decide $H"; is 'wait 1
work 4' 'the pull request is the task'"'"'s and asked, the do not said done'
cm 4 "$(printf 'DM: done "vid: tell 1 — do"\nits first line is ticket: #4\nby: DM')"; is 'wait 1
wait 4' 'asked'
n=0; for l in 'TASK-1-2 failing, a product failure — vid-results/pr-2-x: it passed with no sign-in' 'TASK-1-1 evidence missing — no case of it' 'ROW-001 failing, a product failure — vid-results/pr-2-x: gone' 'decisions missing'; do n=$((n + 1))
  H=$(br check-fix); cm 2 "vid: decide $H"; is 'wait 1
wait 4' "asked at head $n"; cm 2 "$(printf 'vid: decision %s\nticket: not yet\n%s' "$H" "$l")"; is 'wait 1
not-yet 4' "a not yet: $l"; done
H=$(br check-fix); cm 2 "vid: decide $H"; cm 2 "$(printf 'vid: decision %s\nticket: accepted' "$H")"; is 'wait 1
merge 4' 'accepted'
# the runner's script reads the id as a row's
RC=0; sh "$RT/devagent/test-manager/run.sh" start --setup "$T/none.txt" --ask pr-2-000000000000 --commit "$H" --line 'retested: TASK-1-2' > "$T/out" 2>&1 || RC=$?; ! grep -q 'row ids alone' "$T/out" || fail 'run.sh takes no TASK-<j>-<i> on a retested: line'
# the role files
j() { tr -s '[:space:]' ' ' < "$1"; }
has() { j "$RT/devagent/$1" | grep -qF -- "$2" || fail "$1 lacks: $2"; }
for l in '**A task ticket** (its header says `kind: task`)' '`TASK-<j>-<i>`' '- adopts: #<p>' 'whose job note quotes the task whole' 'There is no red run and no needed fault' 'in each of its *Engines*' 'The roles stay apart' \
  '**Every commit goes under a ticket:**' 'never names a deploy okay, a close run, a grade or a board' 'never a line that tells ViD what comment to write' \
  '`vid: tell <k> — go`' 'DM: done "vid: tell <k> — do"' '`Question: vid: tell <k> —`' 'say the message to your user once, word for word' '<prefix>board'; do has agents/dev-manager.md "$l"; done
for l in '**On a task ticket** (its header says `kind: task`)' 'at least one case for each, its name carrying that id'; do has agents/test-author.md "$l"; done
for l in 'On a task ticket' 'selected by those ids beside its regression rows' 'no red run'; do has test-manager/SKILL.md "$l"; done
has agents/deployer.md 'never a line that tells ViD what comment to write'
exit 0
