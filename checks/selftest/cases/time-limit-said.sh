#!/bin/sh
# Purpose: selftest case — a DevAgent stops at its time limit, seven days unless another is set, and never silently (AUTO-START R8; devagent/dev-manager/dm.sh) on the
# fake gh, a start moved back in dm-tlim standing for the days. In a conversation next, waiting or not, says `stops-soon` once in the last hour with the line that starts it
# again, and `stop the time limit: …`, alone, no sooner than an hour after, also when the clock jumped past the limit or GitHub could not be read; the read beside a helper does
# not use the warning up; of next, start and done the first one says the warning, start after its own lines and done before them, and at the stop start does nothing and done its own work whole; a start begins the days again, the open ticket still there; a set number wins, one under two hours warns for its last half; a conversation begun
# before the registry names it warns and stops too, at the limit it first read. By the loop, the warning in dm-report.txt, shown by follow, then the stop. A job note's
# 86400 is kept and told once. Skips where devagent/ or skills/ is absent. Env: CHECKS.
# selftest-reads: the files devagent/manifest.example, skills/vid-devagent/SKILL.md, skills/vid-run/SKILL.md — the texts it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID CLAUDE_PID 2>/dev/null || true
[ -d "$CHECKS/../devagent" ] && [ -d "$CHECKS/../skills" ] || { echo 'needs devagent/ and skills/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); DM=$RT/devagent/dev-manager/dm.sh; T=$(cd "$(mktemp -d)" && pwd -P); LP=''
trap 'for p in $LP $(cat "$T"/*/.beside/pid 2>/dev/null) $(sed -n 1p "$T/u/dm-loop.pid" 2>/dev/null); do kill "$p" 2>/dev/null || true; done; [ -z "$LP" ] || wait "$LP" 2>/dev/null || true; rm -rf "$T" 2>/dev/null || { sleep 2; rm -rf "$T"; }' EXIT
HOME=$T/home; XDG_CONFIG_HOME=$T/cfg; mkdir -p "$HOME" "$XDG_CONFIG_HOME"; export HOME XDG_CONFIG_HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "time-limit-said: $*" >&2; for x in "$T/out" "$T/loop" "$W/dm-tlim" "$W/dm-report.txt"; do [ ! -f "$x" ] || { echo "-- $x"; cat "$x"; } >&2; done; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; g() { gh "$@" > /dev/null; }; D7=604800
work() { W=$T/$1; mkdir -p "$W"; DM_WORK=$W; export DM_WORK; }
note() { printf 'repo: owner/code\nlabels-prefix: vid:\nwork: %s\ntime-limit: %s\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: %s\n' "$W" "$1" "${2:-conversation}" > "$T/note $1"; }
here() { sh "$DM" here "$@" > "$T/out" 2>&1 || fail 'here failed'; }
# put <line> <text> in dm-tlim; ago <s>: the start was so long ago; shown <s> [<limit>]: so was the warning
put() { awk -v n="$1" -v t="$2" 'NR == n { $0 = t } { print }' "$W/dm-tlim" > "$T/tl" && cat "$T/tl" > "$W/dm-tlim"; }
ago() { put 1 $(($(date +%s) - $1)); }; shown() { put 4 "${2:-$D7} $(($(date +%s) - $1))"; }
nx() { RC=0; sh "$DM" next "$@" > "$T/out" 2> "$T/err" || RC=$?; }
is() { nx; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = "$1" ] || { printf 'wanted:\n%s\n' "$1" >&2; fail "$2 ($RC)"; }; }
says() { echo "stops-soon $1 — I have run for $2 and stop in $1 minutes, as set. Nothing is lost. To start me again after that, type $3 in this folder."; }
grep -c "time-limit: $D7 " "$RT/devagent/manifest.example" | grep -qx 2 || { W=$T; fail 'manifest.example does not give seven days'; }
g issue create -R owner/code --title t1 --body x --label vid:ticket; g issue comment 1 -R owner/code --body 'vid: claimed'
# a conversation, seven days
work w; note $D7; NT="$T/note $D7"; here "$NT"; L="/vid:vid-devagent '$NT'"; is 'work 1' 'the first read'; ago $((D7 - 3700)); is 'work 1' 'before the last hour'
# start and done (AUTO-START-FIXES 2): nothing of it before the last hour; hp <role> <clone> starts a helper, dn <id> ends one, both into out
hp() { mkdir -p "$W/clones/$2"; DM_TICK=1 DM_BESIDE_TICK=1 sh "$DM" start "$1" "$W/job" "$W/clones/$2" > "$T/out" 2> "$T/err" || fail "start $1 $2: $(cat "$T/err")"; }
dn() { echo "It is built by $1." > "$W/agents/$1/handback"; sh "$DM" 'done' "$1" 5 > "$T/out" 2> "$T/err" || fail "done $1: $(cat "$T/err")"; }
quiet() { ! grep -qE '^(stops-soon|stop) ' "$T/out" || fail "$1"; }
printf 'ticket: 1\nrows: none\nthe job\n' > "$W/job"; hp fixer c1; A=$(sed -n 1p "$T/out"); [ -d "$W/agents/$A" ] || fail 'start does not print the id first'; quiet 'start warns before the last hour'
hp fixer c2; B=$(sed -n 1p "$T/out"); hp fixer c3; C=$(sed -n 1p "$T/out"); dn "$C"; quiet 'done warns before the last hour'; [ "$(sed -n 1p "$T/out")" = "$C done: its hand-back is $W/agents/$C/handback" ] || fail "done's first line"; sh "$DM" take "$C" > /dev/null 2>&1
# a helper at work, the reads beside it going on: the warning is still there for the conversation's own
ago $((D7 - 3500)); [ -f "$W/.beside-next" ] || fail 'nothing reads beside the helper'; x=$(cat "$W/.beside-next"); n=0
while [ "$(cat "$W/.beside-next")" = "$x" ] && [ "$n" -lt 20 ]; do sleep 1; n=$((n + 1)); done; [ "$n" -lt 20 ] || fail 'no read beside the helper'; sleep 2; [ -z "$(sed -n 4p "$W/dm-tlim")" ] || fail 'the read beside a helper used the warning up'
# at the warning: a start or a done that is refused leaves it; start says it last, its id first; done says it first, its own lines whole; of calls one after another one says it
S0=$(says 60 'almost 7 days' "$L"); unsaid() { [ -z "$(sed -n 4p "$W/dm-tlim")" ] || fail "$1"; }
! sh "$DM" start fixer "$W/none" "$W/clones/c4" > "$T/out" 2>&1 && ! sh "$DM" 'done' "$C" 5 > "$T/out" 2>&1 || fail 'a wrong start or done is taken'; unsaid 'a call that is refused used the warning up'
hp fixer c4; D=$(sed -n 1p "$T/out"); [ -d "$W/agents/$D" ] && grep -q '^prompt: ' "$T/out" && [ "$(tail -n 1 "$T/out")" = "$S0" ] || fail 'start does not say the warning after its own lines'
hp fixer c5; E=$(sed -n 1p "$T/out"); quiet 'start says the warning twice'; dn "$E"; quiet 'done says it after start did'; sh "$DM" take "$E" > /dev/null 2>&1; is 'work 1' 'next says it after start did'
put 4 ''; dn "$D"; [ "$(cat "$T/out")" = "$S0
$D done: its hand-back is $W/agents/$D/handback" ] || fail 'done does not say the warning before its own lines'; sh "$DM" take "$D" > /dev/null 2>&1; is 'work 1' 'next says it after done did'
# at the stop, two helpers open: start prints it alone and leaves nothing, a setup pass that has ended not counted either; each done does its work whole
shown 3600; Z="stop the time limit: ${D7}s"; printf 'repo: owner/code\n' > "$W/dev-setup.txt"; cp -R "$W/agents/$D" "$W/agents/setup-90"; mkdir -p "$W/agents/setup-90/led"; printf '%s\n' - 'side by side' > "$W/agents/setup-90/speed"
all() { ls -R "$W/agents" "$W/tickets"; cat "$W/agents.txt" "$W/tickets/1.txt"; ls "$W"/speed* 2>/dev/null || true; }; x=$(all)
for r in fixer setup; do mkdir -p "$W/clones/c6"; sh "$DM" start "$r" "$W/job" "$W/clones/c6" > "$T/out" 2> "$T/err" || fail "start at the stop: $(cat "$T/err")"; [ "$(cat "$T/out")" = "$Z" ] || fail "start $r does not print the stop alone"; [ "$(all)" = "$x" ] || fail "start $r at the stop leaves something behind"; done
rm -rf "$W/agents/setup-90" "$W/dev-setup.txt"
echo 'half a line' > "$W/clones/c1/wip"; for i in "$A" "$B"; do dn "$i"; [ "$(cat "$T/out")" = "$Z
$i done: its hand-back is $W/agents/$i/handback" ] || fail 'done at the stop'; [ -d "$W/agents/$i/done" ] && grep -q "^model: $i " "$W/tickets/1.txt" || fail "the record of $i is lost at the stop"
  sh "$DM" take "$i" 2>/dev/null | grep -qxF "It is built by $i." || fail "the hand-back of $i is lost at the stop"; done
n=0; while [ -d "$W/.beside" ] && [ "$n" -lt 20 ]; do sleep 1; n=$((n + 1)); done; put 4 ''; ago $((D7 - 3500))
is "$(says 60 'almost 7 days' "$L")
work 1" 'the last hour'; is 'work 1' 'the warning said twice'
shown 3500; ago $((D7 + 5000)); is 'work 1' 'a stop sooner than an hour after the warning'; shown 3600; is "stop the time limit: ${D7}s" 'an hour after it'
# the stop, its words, and a start: seven days again, the ticket, its record and its clone as they were
sh "$DM" stopped "the time limit: ${D7}s" > "$T/out" 2>&1 || fail 'stopped'; grep -qxF "DevAgent has stopped: its 7 days are over. Nothing is lost; what was open goes on after a start. Type $L in this folder." "$T/out" || fail 'the words at the stop'
grep -q "^state	stopped" "$W/live.txt" && git -C "$T/code.git" show refs/heads/vid-results/stopped-1:stopped-1/results.txt | grep -qx "stopped: the time limit: ${D7}s" || fail 'the stop was not said to ViD'
here "$NT"; is 'work 1' 'a start does not begin the days again'; [ "$(cat "$W/clones/c1/wip")" = 'half a line' ] && grep -q "^model: $A " "$W/tickets/1.txt" || fail 'what was open is lost'
# a clock that jumped past the limit; a warning while GitHub cannot be read is shown, once
ago $((D7 * 2)); mkdir -p "$T/no"; printf '#!/bin/sh\nexit 1\n' > "$T/no/gh"; chmod +x "$T/no/gh"; P0=$PATH; PATH=$T/no:$PATH; is "$(says 60 'over 7 days' "$L")" 'past the limit, GitHub unread'; nx; PATH=$P0; [ "$RC" = 1 ] || fail 'a failed read is not a failure'; is 'work 1' 'a stop with no hour since the warning'
# the wait ends at both
g issue edit 1 -R owner/code --add-label vid:blocked; here "$NT"; ago $((D7 - 3602)); s=$(date +%s); DM_TICK=1 DM_SELFTEST_NEXT=30 nx --wait; [ "$(cat "$T/out")" = "$(says 60 'almost 7 days' "$L")
blocked 1" ] && [ $(($(date +%s) - s)) -lt 25 ] || fail 'the wait does not end at the warning'
shown 3598; s=$(date +%s); DM_TICK=1 DM_SELFTEST_NEXT=30 nx --wait; [ "$(cat "$T/out")" = "stop the time limit: ${D7}s" ] && [ $(($(date +%s) - s)) -lt 25 ] || fail 'the wait does not end at the stop'
# a set number wins; under two hours its last half
note 1800; here "$T/note 1800"; ago 850; is 'blocked 1' 'half an hour, before its last half'; ago 950; is "$(says 15 'almost 30 minutes' "/vid:vid-devagent '$T/note 1800'")
blocked 1" 'half an hour, its last half'; shown 890 1800; is 'blocked 1' 'half an hour, too soon'; shown 900 1800; is 'stop the time limit: 1800s' 'half an hour, over'
note 0900; here "$T/note 0900"; ago 500; nx; [ "$RC" = 0 ] && grep -q '^stops-soon 8 ' "$T/out" || fail 'a limit written 0900'
# the old default: kept, told once
note 86400; here "$T/note 86400"; O='time-limit: is one day, the old default. Write 604800 for 7 days.'; grep -qxF "$O" "$T/out" && grep -qx 'time-limit: 86400' "$W/dm-note.txt" || fail 'one day is not told, or not kept'; here "$T/note 86400"; ! grep -qF "$O" "$T/out" || fail 'one day is told twice'
ago 83000; is "$(says 60 'almost 1 day' "/vid:vid-devagent '$T/note 86400'")
blocked 1" 'one day'
# begun by name before the registry holds it: the limit it first reads is its own, and a manifest changed since does not move it
work n; here owner/code 'Toy A'; is 'wait registry' 'no registry'; ago $((D7 + 9)); is 'wait registry' 'no limit known yet'
reg() { printf 'vid: registry\nlabels-prefix: vid:\ndevagent-form: 2\ndevagent: Toy A | token: toy-a | engineer: ann | time-limit: %s | agent-time-limit: 600 | agent-turn-limit: 40\n' "$1" > "$T/reg"; }
nx; printf 'time-limit: 0900\n' >> "$W/dm-note.txt"; ago 10; P0=$PATH; PATH=$T/no:$PATH; nx; PATH=$P0; [ -z "$(sed -n 3p "$W/dm-tlim")" ] || fail 'a limit is kept from a read that failed'; ago $((D7 + 9))
reg $D7; g issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label vid:registry; nx; head -n 1 "$T/out" | grep -qxF "$(says 60 'over 7 days' "/vid:vid-devagent owner/code 'Toy A'")" || fail 'a conversation begun before the registry does not warn'
reg 9999999; g issue edit 2 -R owner/code --body-file "$T/reg"; shown 3600; is "stop the time limit: ${D7}s" 'a conversation begun before the registry does not stop'; grep -qx 'time-limit: 9999999' "$W/dm-note.txt" || fail 'the registry was not read again'
here owner/code 'Toy A'; [ "$(sed -n '2,4p' "$W/dm-tlim" | tr -d '\n')" = '' ] || fail 'a start keeps the old limit or warning'
g issue close 2 -R owner/code
# the loop: moved past its limit, the warning, no stop, then the stop an hour later; follow shows both.
# The folder is new, and the notes saved before hold a note of one day: the note given wins
work l; note $D7 command; M=$(sh "$DM" follow | sed -n 's/^mark: //p'); DM_TICK=1; DM_IDLE_TICK=1; export DM_TICK DM_IDLE_TICK; sh "$DM" loop "$NT" > "$T/loop" 2>&1 < /dev/null & LP=$!
till() { i=0; while ! eval "$1"; do i=$((i + 1)); [ "$i" -le 30 ] || fail "$2"; sleep 1; done; }
till '[ -s "$W/dm-tlim" ] && [ -f "$W/live.txt" ]' 'the loop did not start'; ago $((D7 * 2)); till 'grep -q " stops-soon 60 — " "$W/dm-report.txt" 2>/dev/null' 'the loop wrote no warning'; sleep 3; kill -0 "$LP" 2>/dev/null || fail 'the loop stopped with its warning'
[ "$(grep -c ' stops-soon ' "$W/dm-report.txt")" = 1 ] || fail 'the loop warned twice'
printf '%s\n' "$LP" > "$T/pid"; sh "$RT/devagent/test-manager/run.sh" stamp "$LP" >> "$T/pid"; cp "$T/pid" "$W/dm-loop.pid"
DM_FOLLOW=5 DM_FOLLOW_TICK=1 sh "$DM" follow "$M" > "$T/out" 2>&1; x=$(says 60 'over 7 days' "$L"); grep -qE '^stops-soon: [0-9TZ:-]+ I have run' "$T/out" && grep -qF "${x#* — }" "$T/out" || fail 'follow does not show the warning'; M=$(sed -n 's/^mark: //p' "$T/out")
shown 1800; sh "$DM" follow > "$T/o2" 2>&1; sed -n 2p "$T/o2" | grep -qF 'I have run for over 7 days and stop in 30 minutes, as set.' || fail "a view opened after the warning does not show it: $(cat "$T/o2")"
shown 3600; till '! kill -0 "$LP" 2>/dev/null' 'the loop does not stop an hour after its warning'; LP=''; grep -q "the loop stopped: the time limit: ${D7}s\$" "$W/dm-report.txt" || fail "not the time limit's stop"
DM_FOLLOW=5 DM_FOLLOW_TICK=1 sh "$DM" follow "$M" > "$T/out" 2>&1; ! grep -q '^stops-soon' "$T/out" && grep -qxF "  DevAgent has stopped: its 7 days are over. Nothing is lost; what was open goes on after a start. Type $L in this folder." "$T/out" || fail 'follow does not say the stop'
# up tells a job note's one day too
work u; note 86400 command; for x in docker claude; do printf '#!/bin/sh\nexit 0\n' > "$T/bin/$x"; chmod +x "$T/bin/$x"; done
sh "$DM" up "$T/note 86400" > "$T/out" 2>&1 || fail 'up'; DM_DOWN=30 sh "$DM" down "$T/note 86400" > /dev/null 2>&1; grep -qxF "$O" "$T/out" || fail 'up does not tell one day'
# the words of the skills: next watches the clock, no agent does; ViD gives the start line by name
S=$RT/skills/vid-devagent/SKILL.md; grep -qF '**`stops-soon <minutes> — <words>`,**' "$S" && grep -qF '**`stop the time limit: <seconds>s`:**' "$S" && grep -qF '**Each `stops-soon: …` line:**' "$S" && ! grep -qF 'Past the note'"'"'s `time-limit:`' "$S" || fail 'vid-devagent does not say them'
[ "$(grep '^| `flag devagent-stopped' "$RT/skills/vid-run/SKILL.md" | grep -F 'has stopped: ' | grep -cF '/vid:vid-devagent <owner/repo> <name>')" = 2 ] || fail 'vid-run does not say how to start a named DevAgent again'
echo 'time-limit-said: ok'
