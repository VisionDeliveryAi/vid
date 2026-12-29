#!/bin/sh
# Purpose: selftest case — ViD's messages to its DevAgents, DevAgent's side (docs/specs/DEVAGENT-COMMS-DESIGN.md §3, §6.1 item 1), on the
# fake gh: a comment whose first line is `vid: tell <k> — go|do|note` makes next print `work` for its issue until a `DM: taken` quotes that line
# whole, then its usual line: on a ticket whose head is asked, on an accepted one (work, then merge; a `note` alone holds no merge due, and is `work` once it is merged, AUTO-START F-012), on one labelled blocked, on one left, on a
# close run, a stage grade and a deploy okay with nothing due and before its `quiet` line, and as an issue's 101st comment. Another form (a
# plain dash, no number, an `RM:` comment in free words) is no message, and a `DM: taken` of another message takes nothing. A ticket ViD moved
# is its old holder's `release` and its new holder's `work`. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "dm-tell-work: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
gh_fake; g() { gh "$@" > /dev/null; }
W=$T/w; mkdir -p "$W/tickets"; printf 'repo: owner/code\nlabels-prefix: vid:\nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\n' "$W" > "$W/dm-note.txt"
cm() { printf '%s\n' "$2" > "$T/b"; g issue comment "$1" -R owner/code --body-file "$T/b"; }
is() { RC=0; DM_WORK=$W sh "$DM" next > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next failed ($RC)"; [ "$(cat "$T/out")" = "$1" ] || { echo "wanted: $1" >&2; fail "next printed the wrong line ($2)"; }; }
tell() { cm "$1" "$(printf 'vid: tell %s — %s\nThe words.\n\nby: RM' "$2" "$3")"; }
took() { cm "$1" "$(printf 'DM: taken "vid: tell %s — %s"\nby: DM' "$2" "$3")"; }
H=$(printf '%040d' 7)
# a claimed ticket, its pull request's head asked: nothing to do, until a message
g issue create -R owner/code --title t1 --body x --label vid:ticket; cm 1 "$(printf 'vid: claimed\nby: DM')"
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main HEAD:refs/heads/t-1; }
H=$(git -C "$T/s" rev-parse HEAD); g pr create -R owner/code --head t-1 --base main --title x --body 'ticket: #1'; cm 2 "vid: decide $H"
is 'wait 1' 'asked, no message'
for k in go note; do tell 1 "1$k" "$k"; done; is 'wait 1' 'a message with no whole number'
tell 1 4 note; is 'work 1' 'a note not taken'
took 1 5 note; took 1 4 go; is 'work 1' 'another message taken'
took 1 4 note; is 'wait 1' 'the note taken'
tell 1 5 go; tell 1 6 note; took 1 6 note; is 'work 1' 'one of two taken'
took 1 5 go; cm 1 'vid: tell 7 - go'; cm 1 'vid: tell 7 — hint'; cm 1 'RM: the release can start'; is 'wait 1' 'no message: another form'
# an accepted ticket: the message first, then the merge
cm 2 "$(printf 'vid: decision %s\nticket: accepted' "$H")"; is 'merge 1' 'accepted'; tell 1 8 note; is 'merge 1' 'a note alone holds an accepted merge (AUTO-START F-012)'
tell 1 11 go; is 'work 1' 'a go at an accepted head'; took 1 11 go; is 'merge 1' 'the go taken, the note not'; cm 1 "$(printf 'Question: ROW-001, how many?\nby: DM')"; cm 1 'RM: Question: ROW-001, how many?'; is 'work 1' "an answer not taken beside the note"; cm 1 'DM: taken "RM: Question: ROW-001, how many?"'
g issue edit 1 -R owner/code --add-label vid:blocked; is 'work 1' 'a note on a blocked ticket, accepted'; g issue edit 1 -R owner/code --remove-label vid:blocked; echo MERGED > "$T/gh/prs/2/state"; is 'work 1' 'the note, once its ticket is merged'; echo OPEN > "$T/gh/prs/2/state"
took 1 8 note; is 'merge 1' 'the message taken at an accepted head'
# blocked, then left
g issue edit 1 -R owner/code --add-label vid:blocked; is 'blocked 1' 'blocked'; tell 1 9 go; is 'work 1' 'a message on a blocked ticket'; took 1 9 go; is 'blocked 1' 'taken on a blocked ticket'
g issue edit 1 -R owner/code --remove-label vid:blocked; echo 'left: stopped twice' > "$W/tickets/1.txt"; is 'left 1' 'left'; tell 1 10 note; is 'work 1' 'a message on a left ticket'; took 1 10 note; is 'left 1' 'taken on a left ticket'
g issue close 1 -R owner/code
# a deploy okay, a close run and a stage grade, each with nothing due
printf 'okay: staging\ncommit: %s\n\nThe instruction.\n' "$H" > "$T/ob"; printf 'close: A\ncommit: %s\n\n- chunk p1c1, alpha: ROW-001\n' "$H" > "$T/rb"; printf 'grade: stage-1\ncommit: %s\nrequirements: REQ-a\n' "$H" > "$T/gb"
j=2; k=20; for x in deploy:ob:d1 run:rb:p1c1 grade:gb:s1; do j=$((j + 1)); k=$((k + 1)); l=${x%%:*}; y=${x#*:}; c=${y#*:}
  g issue create -R owner/code --title "$l" --body-file "$T/${y%:*}" --label "vid:$l"; cm "$j" 'vid: started'; cm "$j" "vid: reported $c-1"; is "wait $j" "a $l with nothing due"
  tell "$j" "$k" go; is "work $j" "a message on a $l"; took "$j" "$k" go; is "wait $j" "taken on a $l"
  g issue edit "$j" -R owner/code --add-label vid:blocked; is "blocked $j" "a blocked $l"; k=$((k + 1)); tell "$j" "$k" note; is "work $j" "a message on a blocked $l"; took "$j" "$k" note; is "blocked $j" "taken on a blocked $l"
  g issue edit "$j" -R owner/code --remove-label vid:blocked; k=$((k + 1)); cm "$j" 'vid: quiet'; is "quiet $j" "a quiet $l"; tell "$j" "$k" note; is "work $j" "a message on a quiet $l"; took "$j" "$k" note; is "wait $j" "taken on a quiet $l"
  g issue close "$j" -R owner/code; done
# the 101st comment, past the list's cut
g issue create -R owner/code --title long --body-file "$T/ob" --label vid:deploy; j=6; d=$T/gh/issues/6/comments; mkdir -p "$d"; printf 'vid: started\n' > "$d/1"; printf 'vid: reported d1-1\n' > "$d/2"
n=3; while [ "$n" -le 100 ]; do printf 'a note %s\n' "$n" > "$d/$n"; n=$((n + 1)); done; is 'wait 6' 'a hundred comments'
printf 'vid: tell 40 — go\nThe words.\n\nby: RM\n' > "$d/101"; is 'work 6' 'the 101st comment a message'; printf 'DM: taken "vid: tell 40 — go"\nby: DM\n' > "$d/102"; is 'wait 6' 'taken in the 102nd'; g issue close 6 -R owner/code; is none 'nothing open'
# an asked ticket whose answer is its 101st comment, then its pull request's
g issue create -R owner/code --title t7 --body x --label vid:ticket; d=$T/gh/issues/7/comments; mkdir -p "$d"; printf 'vid: claimed\n' > "$d/1"; n=2; while [ "$n" -le 99 ]; do printf 'a note %s\n' "$n" > "$d/$n"; n=$((n + 1)); done; printf 'Question: ROW-001, how many to a page?\nby: DM\n' > "$d/100"
g pr edit 2 -R owner/code --body 'ticket: #7'; cm 2 "vid: decide $H"; is 'wait 7' 'asked, its question the 100th comment'
printf 'RM: Question: ROW-001, how many to a page?\n\nten\n' > "$d/101"; is 'work 7' 'an answer the 101st comment of an asked ticket'; printf 'DM: taken "RM: Question: ROW-001, how many to a page?"\nby: DM\n' > "$d/102"; is 'wait 7' 'the answer taken in the 102nd'
g issue close 7 -R owner/code; is none 'nothing open again'
# a moved ticket, on a stand-in GitHub of its own: the old holder releases it, the new one takes its message
mkdir -p "$T/gh2"; echo owner/code > "$T/gh2/repo"; echo "$T/code.git" > "$T/gh2/remote"; FAKEGH=$T/gh2; export FAKEGH
printf 'vid: registry\nlabels-prefix: vid:\ndevagent-form: 1\n' > "$T/reg"; for l in 'toy-a | token: toy-a | engineer: ann' 'toy-b | token: toy-b | engineer: bo'; do printf 'devagent: %s | time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit: 500\n' "$l" >> "$T/reg"; done
g issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label vid:registry
g issue create -R owner/code --title t2 --body x --label vid:ticket,vid:dev-toy-b; cm 2 "$(printf 'vid: claimed toy-a\nby: DM')"; tell 2 1 go; cm 2 "$(printf 'vid: move toy-b\nby: RM')"
for x in a b; do mkdir -p "$T/w$x"; (cd "$T/w$x" && sh "$DM" here owner/code "toy-$x") > "$T/out" 2>&1 || fail "here owner/code toy-$x failed"; done
W=$T/wa; is 'release 2' 'a moved ticket, its old holder'; W=$T/wb; is 'wait 2' 'a moved ticket not released yet'
cm 2 "$(printf 'vid: released toy-a\nby: DM')"; W=$T/wa; is none 'released'; W=$T/wb; is 'work 2' 'the message the old holder did not take'; took 2 1 go; is 'claim 2' 'taken by the new holder'
exit 0
