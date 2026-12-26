#!/bin/sh
# Purpose: selftest case — the contract's number on the dev side (contract/CONTRACT.md, When the numbers differ), on the fake gh. dm.sh's number is the
# contract's. ViD's number is read on the labels of its open work and on the registry, the highest, 2 where neither says one: a claimed ticket under
# each of no number, 2, 3 and 4, read by a DevAgent of 2, 3 and 4 (this dm.sh, its number set), with a name and without: its own line, or `stop` and which side
# to update. An up-to-date DevAgent works while the registry is behind the labels; each work label counts, no other label does; with none of ViD's
# work open nothing is judged. next makes no more calls to GitHub than before the number: 3 without a name, 5 with one. A loop ends on the stop and says it on the
# ticket it holds. Then the contract's samples of ViD's messages to it, each where ViD posts it: the word next gives, before and after. Skips where
# neither contract/ nor devagent/ is beside checks/ (a project's layout); fails where devagent/ is and the contract is not. Env: CHECKS.
# selftest-reads: the whole tree — contract/CONTRACT.md and its samples, and devagent/, copied with another number
set -eu
R=$(cd "$CHECKS/.." && pwd -P); [ -d "$R/contract" ] || [ -d "$R/devagent" ] || { echo 'needs contract/ and devagent/'; exit 77; }
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "contract-dev: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
K=$R/contract; DM=$R/devagent/dev-manager/dm.sh; [ -f "$K/CONTRACT.md" ] && [ -f "$DM" ] || fail 'no contract/CONTRACT.md or no dm.sh'
NB=$(sed -n '1s/^# ViD contract \([0-9][0-9]*\)$/\1/p' "$K/CONTRACT.md"); [ -n "$NB" ] && [ "$(sed -n 's/^DMFORM=\([0-9]*\);.*/\1/p' "$DM")" = "$NB" ] || fail "dm.sh's DMFORM is not the contract's number, ${NB:-none}"
# DevAgents of 2, 3 and 4: this one, its number set
for d in 2 3 4; do mkdir -p "$T/d$d/devagent/dev-manager" "$T/d$d/devagent/test-manager"; cp "$R/devagent/net.sh" "$R/devagent/own-session.sh" "$T/d$d/devagent"; cp -R "$R/devagent/harness" "$T/d$d/devagent"; cp "$R/devagent/test-manager/run.sh" "$T/d$d/devagent/test-manager"
  sed "s/^DMFORM=[0-9]*;/DMFORM=$d;/" "$DM" > "$T/d$d/devagent/dev-manager/dm.sh"; grep -q "^DMFORM=$d;" "$T/d$d/devagent/dev-manager/dm.sh" || fail "a DevAgent of $d could not be made"; done
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main HEAD:refs/heads/t-1 HEAD:refs/heads/t-2; }
gh_fake; g() { gh "$@" > /dev/null; }
cm() { printf '%s\n' "$2" > "$T/c"; g issue comment "$1" -R owner/code --body-file "$T/c"; }
new() { g issue create -R owner/code --title "$1" --body-file "$2" --label "$3"; }
# lab <number, or - for none> <kind>…: ViD's work labels as it writes them
lab() { l_n=$1; shift; for l in "$@"; do l_d="ViD: its $l"; [ "$l_n" = - ] || l_d="$l_d (contract $l_n)"; g label create "vid:$l" -R owner/code --description "$l_d" --force; done; }
# registry <number, or -> <manifest>…
registry() { r_n=$1; shift; { printf 'vid: registry\nlabels-prefix: vid:\n'; [ "$r_n" = - ] || echo "devagent-form: $r_n"; for l in "$@"; do echo "devagent: $l | time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit: 500"; done; } > "$T/reg"; }
nx() { RC=0; (cd "$W" && DM_WORK=$W sh "$T/d$1/devagent/dev-manager/dm.sh" next) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next failed ($RC)"; }
is() { nx "$1"; [ "$(cat "$T/out")" = "$2" ] || { printf 'wanted:\n%s\n' "$2" >&2; fail "a DevAgent of $1 printed the wrong lines ($3)"; }; }
note() { mkdir -p "$1"; printf 'repo: owner/code\nlabels-prefix: vid:\nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: command\n' "$1" > "$1/dm-note.txt"; }
above() { echo "stop ViD writes contract $1 here (its work labels), and this DevAgent knows $2: update ViD's plugin on this machine, then start it again"; }
below() { echo "stop ViD writes contract $1 here (its work labels), and this DevAgent knows $2 and $(($2 - 1)): ViD is to be updated first"; }
calls() { c_0=$(wc -l < "$FAKEGH/log"); nx "$1"; NC=$(($(wc -l < "$FAKEGH/log") - c_0)); }
world() { mkdir -p "$T/$1"; echo owner/code > "$T/$1/repo"; echo "$T/code.git" > "$T/$1/remote"; FAKEGH=$T/$1; export FAKEGH; }

# the query's own reading of the descriptions, where jq is
if command -v jq > /dev/null 2>&1; then eval "$(grep '^DMLQ=' "$DM")"
  [ "$(printf '%s' '[{"labels":[{"description":"ViD: a ticket (contract 9)"},{"description":null},{"description":"another one (contract 40)"},{"description":"ViD: a close run (contract 12)"}]},{"labels":[{"name":"x"}]},{"labels":[]}]' | jq -r ".[] | [$DMLQ] | @tsv" | paste -sd ' ' -)" = '12 0 0' ] || fail "the query misreads the labels' descriptions"; fi

# without a name: one claimed ticket, through each number of either side
W=$T/w; note "$W"; lab 4 ticket; is 2 none 'nothing open'; new t1 "$K/examples/M-1-ticket/message" vid:ticket; cm 1 "$(printf 'vid: claimed\nby: DM')"
# cell <DevAgent> <ViD>: its row of the contract's table, `works` or the stop
for v in - 2 3 4; do lab "$v" ticket; for d in 2 3 4; do n=$v; [ "$v" != - ] || n=2
    if [ "$n" -gt "$d" ]; then x=$(above "$n" "$d"); elif [ "$n" = 2 ] && [ "$d" = 4 ]; then x=$(below 2 4); else x='work 1'; fi; is "$d" "$x" "ViD writes $v"; done; done
calls 4; [ "$NC" = 3 ] && [ "$(cat "$T/out")" = 'work 1' ] || fail "next with no name makes $NC calls, not 3"; calls 2; [ "$NC" = 3 ] || fail "a next that stops makes $NC calls, not 3"
# the loop: it ends on the stop, and says it on the ticket it holds
RC=0; (cd "$W" && DM_WORK=$W DM_TICK=1 sh "$T/d2/devagent/dev-manager/dm.sh" loop "$W/dm-note.txt") > "$T/out" 2>&1 || RC=$?; x=$(above 4 2)
grep -qF "the loop stopped: ${x#stop }" "$W/dm-report.txt" && grep -rqxF "vid: stopped ${x#stop }" "$FAKEGH/issues/1/comments" || fail "a loop did not end on the stop and say it ($RC)"
# each work label is read; a label of another kind, or one of a person's, is not
g issue close 1 -R owner/code; k=1; for l in run grade deploy board; do k=$((k + 1)); lab 4 "$l"; new "$l" "$K/examples/M-25-staging/message" "vid:$l"; is 2 "$(above 4 2)" "the $l label"; g issue close "$k" -R owner/code; done
lab 4 watch spec; new other "$T/c" vid:watch; new other "$T/c" vid:spec; is 2 none 'no work of ViD open'; lab 2 ticket; g label create wish -R owner/code --description 'a wish (contract 9)'; new t8 "$T/c" vid:ticket,wish; is 2 'claim 8' "a person's label"

# with a name, from the registry and the labels
world gh2; A='toy-a | token: toy-a | engineer: ann'; registry 2 "$A"; new 'ViD: the DevAgent registry' "$T/reg" vid:registry
W=$T/a; mkdir -p "$W"; (cd "$W" && sh "$DM" here owner/code toy-a) > "$T/out" 2>&1 || fail 'here owner/code toy-a failed'
lab 4 ticket; is 4 none 'a name, nothing open'; new t2 "$K/examples/M-1-ticket/message" vid:ticket,vid:dev-toy-a; cm 2 "$(printf 'vid: claimed toy-a\nby: DM')"
for v in - 2 3 4; do lab "$v" ticket; registry "$v" "$A"; g issue edit 1 -R owner/code --body-file "$T/reg"; for d in 2 3 4; do n=$v; [ "$v" != - ] || n=2
    if [ "$n" -gt "$d" ]; then x="stop the registry issue #1 is of devagent-form $n, and this DevAgent reads form $d: update ViD's plugin on this machine, then start it again"
    elif [ "$n" = 2 ] && [ "$d" = 4 ]; then x=$(below 2 4); else x='work 2'; fi; is "$d" "$x" "a name, ViD writes $v"; done; done
# the labels are ahead of the registry until ViD's next round, and the registry of labels no call has renewed
registry 2 "$A"; g issue edit 1 -R owner/code --body-file "$T/reg"; is 4 'work 2' 'the registry behind the labels'; is 2 "$(above 4 2)" 'a name, the labels alone say it'
registry 4 "$A"; g issue edit 1 -R owner/code --body-file "$T/reg"; lab 2 ticket; is 4 'work 2' 'the labels behind the registry'; calls 4; [ "$NC" = 5 ] || fail "next with a name makes $NC calls, not 5"

# ViD's messages, as the contract's samples give them: first the issues as each is before the message, then the message on it
world gh3; W=$T/m; note "$W"; lab "$NB" ticket run grade deploy board; H=$(git -C "$T/s" rev-parse HEAD); S=$K/examples; n=0; B=''; E=''; U=''; : > "$T/did"; : > "$T/after"
# m <label> <sample of its body> <its word, unworked> <the dev side's reports, or -> <its word then> <ViD's sample, or -> <its word after>
m() { n=$((n + 1)); new "$2" "$S/$2/message" "vid:$1"; [ "$4" = - ] || echo "$n $4" >> "$T/did"; [ "$6" = - ] || echo "$n $6" >> "$T/after"
  U="$U$3 $n
"; B="$B$5 $n
"; E="$E$7 $n
"; }
m run M-20-step-close work 'p1c1 p2c1' wait M-29-again work; m run M-21-stage-run work 'p1c1 p2c1 p1cx' wait M-48-quiet quiet; m run M-22-staging-run work p1c1 wait M-51-go work
m grade M-23-stage-grade work s1 wait M-51-do work; m grade M-24-grade-ask work s1 wait M-32-withdrawn wait
m deploy M-25-staging work d1 wait M-29-again-deploy work; m deploy M-25-staging work d1 wait M-30-not-read work; m deploy M-25-staging work d1 wait M-31-failed-again work
m deploy M-26-rehearsal work rh wait - wait; m deploy M-27-production work d2 wait M-33-failed work; m deploy M-27-production work d2 wait M-33-silent work; m deploy M-28-down work dn wait - wait
m board M-52-board wait - wait - wait
# tickets, after them: an answer to a question, and the decision at a pull request's head
n=$((n + 1)); Q=$n; new t "$S/M-1-ticket/message" vid:ticket; is "$NB" "${U}claim $n" 'each new'; cm "$n" 'vid: claimed'; g issue comment "$n" -R owner/code --body-file "$S/M-62-question/message"
for x in accepted not-yet; do n=$((n + 1)); new t "$S/M-1-ticket/message" vid:ticket; cm "$n" 'vid: claimed'; done
for x in 1 2; do n=$((n + 1)); g pr create -R owner/code --head "t-$x" --base main --title x --body "ticket: #$((Q + x))"; cm "$n" "vid: decide $H"; done
while read -r i x; do cm "$i" 'vid: started'; for r in $x; do cm "$i" "vid: reported $r-1"; done; done < "$T/did"
is "$NB" "${B}work $Q
wait $((Q + 1))
wait $((Q + 2))" 'before the messages'
while read -r i x; do g issue comment "$i" -R owner/code --body-file "$S/$x/message"; done < "$T/after"; g issue comment "$Q" -R owner/code --body-file "$S/M-54-answer/message"
i=$((Q + 2)); for x in M-17-accepted M-17-not-yet; do i=$((i + 1)); sed "1s/[0-9a-f]\{40\}/$H/" "$S/$x/message" > "$T/c"; g pr comment "$i" -R owner/code --body-file "$T/c"; done
is "$NB" "${E}work $Q
merge $((Q + 1))
not-yet $((Q + 2))" 'after the messages'
# what is taken calls for nothing more
g issue comment 3 -R owner/code --body-file "$S/M-59-taken/message"; g issue comment 4 -R owner/code --body-file "$S/M-59-taken/message"; cm 4 'DM: taken "vid: tell 4 — do"'; g issue comment 4 -R owner/code --body-file "$S/M-60-done/message"
nx "$NB"; grep -qx 'wait 3' "$T/out" && grep -qx 'wait 4' "$T/out" || fail 'a message taken, and a do done, still call for work'
# M-49 on a named DevAgent's ticket (another name: the notes on the code repository are toy-a's)
world gh4; registry "$NB" 'ben-1 | token: ben-1 | engineer: ben' 'toy-b | token: toy-b | engineer: bo'; new 'ViD: the DevAgent registry' "$T/reg" vid:registry; lab "$NB" ticket; W=$T/a2; mkdir -p "$W"; (cd "$W" && sh "$DM" here owner/code toy-b) > "$T/out" 2>&1 || fail 'here owner/code toy-b failed again'
new t2 "$S/M-1-ticket/message" vid:ticket,vid:dev-toy-b; cm 2 "$(printf 'vid: claimed toy-b\nby: DM')"; is "$NB" 'work 2' 'its ticket'; g issue comment 2 -R owner/code --body-file "$S/M-49-move/message"; is "$NB" 'release 2' 'its ticket moved'
exit 0
