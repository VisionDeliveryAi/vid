#!/bin/sh
# Purpose: selftest case — a ViD message that asks something, and any answer of ViD's, DevAgent's side (docs/specs/DEVAGENT-COMMS-DESIGN.md
# §3.3, §6.1 items 2 and 3), on the fake gh. A `vid: tell <k> — do` taken and not done keeps its issue `work`; a `Question: vid: tell <k> —`
# with no `RM:` answer makes the message wait, the issue its usual line; the answer makes it `work` until `DM: taken` quotes the RM: line and,
# for a `do`, `DM: done` quotes the message; a `go` or a `note` asks no done. An `RM:` answer to any `Question:` of a ticket, its pull request
# or an okay is `work` until taken, one given again after its taking too; a blocked label still holds an answer, and an `RM:` comment that
# quotes no question is no answer. A question taken back, `DM: withdrawn`, ends the message's wait. A ticket with work of its own goes on while a message's question waits. Skips where devagent/ is absent
# (a project's layout). Env: CHECKS.
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "dm-tell-do: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
gh_fake; g() { gh "$@" > /dev/null; }
W=$T/w; mkdir -p "$W/tickets"; printf 'repo: owner/code\nlabels-prefix: vid:\nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\n' "$W" > "$W/dm-note.txt"
cm() { printf '%s\n' "$2" > "$T/b"; g issue comment "$1" -R owner/code --body-file "$T/b"; }
is() { RC=0; DM_WORK=$W sh "$DM" next > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next failed ($RC)"; [ "$(cat "$T/out")" = "$1" ] || { echo "wanted: $1" >&2; fail "next printed the wrong line ($2)"; }; }
tell() { cm "$1" "$(printf 'vid: tell %s — %s\nThe words.\n\nby: RM' "$2" "$3")"; }
dm() { cm "$1" "$(printf 'DM: %s "%s"\nby: DM' "$2" "$3")"; }
H=$(printf '%040d' 7)
# an okay with nothing due: a do, taken, not done, done
printf 'okay: staging\ncommit: %s\n\nThe instruction.\n' "$H" > "$T/ob"; g issue create -R owner/code --title okay --body-file "$T/ob" --label vid:deploy; cm 1 'vid: started'; cm 1 'vid: reported d1-1'; is 'wait 1' 'nothing due'
tell 1 1 do; is 'work 1' 'a do not taken'; dm 1 taken 'vid: tell 1 — do'; is 'work 1' 'a do taken, not done'; dm 1 'done' 'vid: tell 12 — do'; is 'work 1' 'another do done'
dm 1 'done' 'vid: tell 1 — do'; is 'wait 1' 'the do done'
# a do that cannot be done: the question, its answer, the taking, the done
tell 1 2 do; dm 1 taken 'vid: tell 2 — do'; cm 1 "$(printf 'Question: vid: tell 2 — the host gives no log-in, so the deploy cannot run again\nby: DM')"; is 'wait 1' "a do's question with no answer"
cm 1 "$(printf 'RM: Question: vid: tell 20 — another\n\nYes.')"; cm 1 'DM: taken "RM: Question: vid: tell 20 — another"'; is 'wait 1' "an answer to another message's question"
cm 1 "$(printf 'RM: Question: vid: tell 2 — the host gives no log-in, so the deploy cannot run again\n\nLog in again, then deploy.')"; is 'work 1' 'the answer not taken'
dm 1 taken 'RM: Question: vid: tell 2 — the host gives no log-in, so the deploy cannot run again'; is 'work 1' 'the answer taken, the do not done'; dm 1 'done' 'vid: tell 2 — do'; is 'wait 1' 'the answered do done'
# the same question asked again waits again, and its second answer is work again
cm 1 "$(printf 'Question: the host log-in\nby: DP')"; is 'wait 1' 'a question of the okay'; cm 1 'RM: Question: the host log-in'; is 'work 1' 'its answer'; dm 1 taken 'RM: Question: the host log-in'; is 'wait 1' 'its answer taken'
cm 1 "$(printf 'Question: the host log-in\nby: DP')"; cm 1 'RM: Question: the host log-in'; is 'work 1' 'the second answer to the same words'; dm 1 taken 'RM: Question: the host log-in'; is 'wait 1' 'the second answer taken'
# a go asked about: it waits, and its taken answer ends it, no done asked
tell 1 3 go; dm 1 taken 'vid: tell 3 — go'; is 'wait 1' 'a go taken'; cm 1 'Question: vid: tell 3 — which hold is lifted?'; is 'wait 1' "a go's question"; cm 1 'RM: Question: vid: tell 3 — which hold is lifted?'; is 'work 1' "a go's answer"
dm 1 taken 'RM: Question: vid: tell 3 — which hold is lifted?'; is 'wait 1' "a go's answer taken"
# a question taken back (PT-21): the message waits no more
tell 1 9 do; dm 1 taken 'vid: tell 9 — do'; cm 1 'Question: vid: tell 9 — which host?'; is 'wait 1' "a do's question"; dm 1 withdrawn 'Question: vid: tell 9 — which host?'; is 'work 1' 'its question taken back'; dm 1 'done' 'vid: tell 9 — do'; is 'wait 1' 'that do done'
# words that quote no question are no answer, as before; a blocked label holds an answer while another question waits
cm 1 'RM: the release can start'; is 'wait 1' 'free words'; cm 1 'Question: one'; cm 1 'Question: two'; g issue edit 1 -R owner/code --add-label vid:blocked; cm 1 'RM: Question: one'; is 'blocked 1' 'one of two answered, blocked'
cm 1 'RM: Question: two'; g issue edit 1 -R owner/code --remove-label vid:blocked; is 'work 1' 'both answered'; dm 1 taken 'RM: Question: one'; is 'work 1' 'one taken'; dm 1 taken 'RM: Question: two'; is 'wait 1' 'both taken'
# a do on a blocked issue: work, done there, then its label's line
g issue edit 1 -R owner/code --add-label vid:blocked; tell 1 4 do; dm 1 taken 'vid: tell 4 — do'; is 'work 1' 'a do on a blocked issue, taken, not done'; cm 1 'Question: the missing host'; dm 1 'done' 'vid: tell 4 — do'; is 'blocked 1' 'done on a blocked issue'
g issue close 1 -R owner/code
# a ticket: the answer to a question of it, or of its pull request, while its head is asked; its own work goes on while a message waits
g issue create -R owner/code --title t2 --body x --label vid:ticket; cm 2 "$(printf 'vid: claimed\nby: DM')"; is 'work 2' 'a claimed ticket'
tell 2 5 do; dm 2 taken 'vid: tell 5 — do'; cm 2 'Question: vid: tell 5 — not here'; is 'work 2' "a ticket's own work, a message's question waiting"
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main HEAD:refs/heads/t-2; }
H=$(git -C "$T/s" rev-parse HEAD); g pr create -R owner/code --head t-2 --base main --title x --body 'ticket: #2'; cm 3 "vid: decide $H"; is 'wait 2' "the head asked, a message's question waiting"
cm 2 'RM: Question: vid: tell 5 — not here'; is 'work 2' 'its answer'; dm 2 taken 'RM: Question: vid: tell 5 — not here'; is 'work 2' 'its answer taken, the do not done'; dm 2 'done' 'vid: tell 5 — do'; is 'wait 2' 'the do done'
cm 2 'Question: ROW-001, how many to a page? The default: twenty.'; cm 2 'RM: Question: ROW-001, how many to a page? The default: twenty.'; is 'work 2' "a ticket's answer not taken"; dm 2 taken 'RM: Question: ROW-001, how many to a page? The default: twenty.'; is 'wait 2' "a ticket's answer taken"
cm 3 'TM: question: the store'"'"'s size'; cm 3 'RM: TM: question: the store'"'"'s size'; is 'work 2' "an answer on its pull request, its question under a role's label"; dm 3 taken 'RM: TM: question: the store'"'"'s size'; is 'wait 2' "its pull request's answer taken"
exit 0
