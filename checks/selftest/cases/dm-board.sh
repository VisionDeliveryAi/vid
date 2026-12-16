#!/bin/sh
# Purpose: selftest case — a DevAgent's board, the standing issue labelled <prefix>board that holds ViD's messages about no open issue
# (docs/specs/DEVAGENT-COMMS-DESIGN.md §3.7, §6.1 item 4), DevAgent's side, on the fake gh. next lists a board for its holder alone, by the
# holder label: `work` for a message, a `do` not done or an answer not taken, else `wait`, never `claim`; with the board alone listed, the
# `unlabelled <k>` line still comes, with no `none`; a retiring DevAgent reads its board, and signs off once nothing there is to take; a stop
# says nothing on it. With no registry, one board. A board's `wait` alone is idle to the loop: past DM_IDLE it reads next each DM_IDLE_TICK seconds,
# no more each DM_TICK. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "dm-board: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; g() { gh "$@" > /dev/null; }
cm() { printf '%s\n' "$2" > "$T/c"; g issue comment "$1" -R owner/code --body-file "$T/c"; }
tell() { cm "$1" "$(printf 'vid: tell %s — %s\nThe words.\n\nby: RM' "$2" "$3")"; }
dm() { cm "$1" "$(printf 'DM: %s "%s"\nby: DM' "$2" "$3")"; }
heads() { for k in $(ls "$FAKEGH/issues/$1/comments" 2>/dev/null | sort -n); do head -n 1 "$FAKEGH/issues/$1/comments/$k"; done; }
is() { RC=0; (cd "$T/$1" && DM_WORK=$T/$1 sh "$DM" next) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next in $1 failed ($RC)"; [ "$(cat "$T/out")" = "$2" ] || { printf 'wanted:\n%s\n' "$2" >&2; fail "$1's next printed the wrong lines ($3)"; }; }
reg() { printf 'vid: registry\nlabels-prefix: vid:\ndevagent-form: 1\n' > "$T/reg"; for l in "$@"; do printf 'devagent: %s | time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit: 500\n' "$l" >> "$T/reg"; done; }
reg 'toy-a | token: toy-a | engineer: ann' 'toy-b | token: toy-b | engineer: bo'
g issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label vid:registry
printf 'What ViD has to say to this DevAgent about no open issue.\n' > "$T/bb"
for x in a b; do g issue create -R owner/code --title "ViD's messages to toy-$x" --body-file "$T/bb" --label "vid:board,vid:dev-toy-$x"; done
for x in a b; do mkdir -p "$T/$x"; (cd "$T/$x" && sh "$DM" here owner/code "toy-$x") > "$T/out" 2>&1 || fail "here owner/code toy-$x failed"; done
is a 'wait 2' 'its board alone'; is b 'wait 3' 'its board alone'
tell 2 1 note; is a 'work 2' 'a message on its board'; is b 'wait 3' "a message on another's board"; dm 2 taken 'vid: tell 1 — note'; is a 'wait 2' 'taken'
tell 2 2 do; dm 2 taken 'vid: tell 2 — do'; is a 'work 2' 'a do not done'; cm 2 'Question: vid: tell 2 — which machine?'; is a 'wait 2' 'asked about'; cm 2 'RM: Question: vid: tell 2 — which machine?'; is a 'work 2' 'answered'
dm 2 'done' 'vid: tell 2 — do'; is a 'work 2' 'done, the answer not taken'; dm 2 taken 'RM: Question: vid: tell 2 — which machine?'; is a 'wait 2' 'both'
# a ticket with no DevAgent's label: the unlabelled line still comes, after the board's wait
g issue create -R owner/code --title t4 --body x --label vid:ticket; is a 'wait 2
unlabelled 1' 'a ticket of no DevAgent'"'"'s'; g issue close 4 -R owner/code
# a stop says nothing on the board, and nothing was marked there
(cd "$T/b" && DM_WORK=$T/b sh "$DM" stopped 'the user said stop') > "$T/out" 2>&1 || fail 'the stop was not said'; [ -z "$(heads 3)" ] || fail "a stop said something on the board: $(heads 3)"
! heads 2 | grep -qE '^vid: (claimed|started|stopped)' || fail 'the board was marked'
# retiring: its board is read, and the sign-off waits until nothing there is to take
reg 'toy-a | token: toy-a | engineer: ann | retiring' 'toy-b | token: toy-b | engineer: bo'; g issue edit 1 -R owner/code --body-file "$T/reg"
tell 2 3 note; is a 'work 2' 'a message to a retiring DevAgent'; ! heads 1 | grep -q '^vid: retired toy-a' || fail 'it signed off with a message not taken'
dm 2 taken 'vid: tell 3 — note'; RC=0; (cd "$T/a" && DM_WORK=$T/a sh "$DM" next) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && grep -q '^end toy-a is retired' "$T/out" || fail 'it did not sign off with its board read'
# no registry: one board, with no holder label
mkdir -p "$T/gh2" "$T/j/tickets"; echo owner/code > "$T/gh2/repo"; echo "$T/code.git" > "$T/gh2/remote"; FAKEGH=$T/gh2; export FAKEGH
printf 'repo: owner/code\nlabels-prefix: vid:\nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\n' "$T/j" > "$T/j/dm-note.txt"
g issue create -R owner/code --title "ViD's messages" --body-file "$T/bb" --label vid:board; is j 'wait 1' 'the one board'; tell 1 1 go; is j 'work 1' 'a message on the one board'; dm 1 taken 'vid: tell 1 — go'; is j 'wait 1' 'taken on the one board'
# the loop, for 20 s at a tick of 1 s, idle past 2 s, its idle tick longer than the run: three reads at most before it is idle, then none
x=$(command -v gh); mkdir -p "$T/count"; printf '#!/bin/sh\ncase "$1 $2" in "issue list") echo read >> "%s" ;; esac\nexec "%s" "$@"\n' "$T/reads" "$x" > "$T/count/gh"; chmod +x "$T/count/gh"; : > "$T/reads"
sed 's/^time-limit: .*/time-limit: 20/' "$T/j/dm-note.txt" > "$T/lnote"
(cd "$T/j" && PATH="$T/count:$PATH" DM_WORK=$T/j DM_TICK=1 DM_IDLE=2 DM_IDLE_TICK=600 sh "$DM" loop "$T/lnote") > "$T/out" 2>&1 || true
grep -q 'the loop stopped: the time limit' "$T/j/dm-report.txt" || fail 'the loop did not run to its time limit'; n=$(wc -l < "$T/reads" | tr -d ' ')
[ "$n" -ge 1 ] && [ "$n" -le 4 ] || { cp "$T/reads" "$T/out"; fail "a board alone kept the loop reading each tick: $n reads"; }
exit 0
