#!/bin/sh
# Purpose: selftest case — DevAgent's quiet wait (FB-8 E4), devagent/dev-manager/dm.sh next --wait on the fake gh, on shortened times. With
# nothing, or with a ticket that waits, is blocked or left, it reads again at each tick and returns at its time, never before, with next's
# own lines; with a line that calls for work it returns at once, and within a tick of one that comes; at a vid-silent line too, once while it stands; a read that fails is tried again, and
# the last one failing is its failure; with no repo: in the note it is refused at once. next without it reads once and prints its lines as before.
# Its time is 540 seconds, which a conversation cannot shorten, and its tick 60, and vid-devagent's conversation waits by it alone. Skips where devagent/ or skills/ is absent. Env: CHECKS.
# PH-7, PH-6: a ticket that waits on this DevAgent's user, `dm.sh asked <n> "<question>"`, is `asked <n> <question>` and calls for nothing, whatever its
# line was, a merge too, so the wait waits its time and another ticket's line still ends it; its `quiet` line and `release` stand; the mark outlives `here`;
# `answered <n>` brings its line back. Both subcommands refuse a wrong call, and a job note whose agents run by the claude command. Both texts hold the rule.
# TEST-RUN-OPT (15): `asked` says the question on the issue, `DM: waits on its user — <question>`, once, not again for the same one, again for another;
# `answered` says `DM: goes on`; a post that failed leaves dm-asked as it was, exit 1, and the same call works after; a refused call posts nothing.
# selftest-reads: the files devagent/dev-manager/dm.sh, devagent/agents/dev-manager.md, skills/vid-devagent/SKILL.md — the two texts and the script it reads by name
set -eu
[ -d "$CHECKS/../devagent" ] && [ -d "$CHECKS/../skills" ] || { echo 'needs devagent/ and skills/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh; SK=$CHECKS/../skills/vid-devagent/SKILL.md
T=$(mktemp -d); K=''; trap '[ -z "$K" ] || wait "$K" 2>/dev/null || true; rm -rf "$T"' EXIT
HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "dm-next-wait: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; W=$T/work; mkdir -p "$W/tickets"; DM_WORK=$W; export DM_WORK
printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 3600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$W" > "$W/dm-note.txt"
g() { gh "$@" > /dev/null; }
# the fake gh, each call's start and end timed in $T/reads (an issue list's as start and end, any other's as busy and idle), and
# an issue list failing while $T/gh-down stands, a comment's post while $T/gh-nopost does
mv "$T/bin/gh" "$T/bin/gh.real" 2>/dev/null || fail 'the fake gh is not where the case looks'
cat > "$T/bin/gh" <<SH
#!/bin/sh
tm() { perl -MTime::HiRes=time -e 'printf "%.3f\\n", time' 2>/dev/null || date +%s; }
b=busy; e=idle; [ "\$1 \$2" != "issue list" ] || { b=start; e=end; }; echo "\$b \$(tm)" >> "$T/reads"
if [ "\$1 \$2" = 'issue comment' ] && [ -f "$T/gh-nopost" ]; then echo "no network" >&2; echo "\$e \$(tm)" >> "$T/reads"; exit 1; fi
if [ "\$b" = start ] && [ -f "$T/gh-down" ]; then echo "no network" >&2; echo "\$e \$(tm)" >> "$T/reads"; exit 1; fi
"$T/bin/gh.real" "\$@"; rc=\$?; echo "\$e \$(tm)" >> "$T/reads"; exit \$rc
SH
chmod +x "$T/bin/gh"
# nw <tick> <time>: next --wait, its seconds in SEC, its reads (issue lists) in RD, and in GAP the longest time with no gh call
# running, after the first call's end: the tick and dm.sh's own work, a slow read's gh calls never counted in it
nw() { : > "$T/reads"; s=$(date +%s); RC=0; DM_TICK=$1 DM_SELFTEST_NEXT=$2 sh "$DM" next --wait > "$T/out" 2> "$T/err" || RC=$?; SEC=$(($(date +%s) - s)); RD=$(grep -c '^start ' "$T/reads" || true)
  GAP=$(awk '$1 == "start" || $1 == "busy" { if (!n && e != "" && $2 - e > m) m = $2 - e; n++ } ($1 == "end" || $1 == "idle") && n > 0 { if (!--n) e = $2 } END { printf "%.3f", m + 0 }' "$T/reads"); }
# a conversation's own shorter time, in any name but the self-test's, shortens nothing
DM_NEXT=1; export DM_NEXT; nw 1 5; unset DM_NEXT; [ "$RC" = 0 ] && [ "$SEC" -ge 5 ] || fail "a conversation shortened its own wait to $SEC s of 5 ($RC)"
# nothing to do: at its time, never before, reading again at each tick: at a tick of 2 over 12 s, 3 reads or more, and no
# stretch with no gh call running as long as two ticks (a tick and dm.sh's own work), so a skipped tick is seen
nw 2 12; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = none ] || fail "with no line ($RC)"; [ "$SEC" -ge 12 ] || fail "it returned after $SEC s of 12 with nothing to do"; [ "$RD" -ge 3 ] || fail "it read $RD times in 12 s at a tick of 2"
awk -v g="$GAP" 'BEGIN { exit !(g < 4) }' || fail "$GAP s passed between two reads at a tick of 2: a tick was skipped"; G1=$GAP
g issue create -R owner/code --title t1 --body x --label ticket; g issue edit 1 -R owner/code --add-label blocked; g issue create -R owner/code --title t2 --body x --label ticket; echo 'left: twice' > "$W/tickets/2.txt"
printf 'close: S01\n\n- chunk p1c1, alpha: ROW-001\n' > "$T/b"; g issue create -R owner/code --title run --body-file "$T/b" --label run; printf 'vid: reported p1c1-1\n' > "$T/b"; g issue comment 3 -R owner/code --body-file "$T/b"
nw 2 5; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = 'wait 3
blocked 1
left 2' ] || fail "with lines that wait ($RC)"; [ "$SEC" -ge 5 ] || fail "it returned after $SEC s of 5 with lines that wait alone"
# next without it: one read, its lines, at once (within 15 s, a margin a loaded machine's read does not reach)
: > "$T/reads"; s=$(date +%s); DM_TICK=5 DM_SELFTEST_NEXT=20 sh "$DM" next > "$T/o2" 2>&1 || fail 'next'; [ $(($(date +%s) - s)) -le 15 ] && [ "$(grep -c '^start ' "$T/reads")" = 1 ] && cmp -s "$T/o2" "$T/out" || fail 'next without --wait changed'
# a `vid-silent` line not said yet: the wait returns at it, once while it stands; answered, and silent again at a later ask, once more; another ticket's, once too
ago() { _e=$(($(date +%s) - $1 * 60 - 5)); date -u -r "$_e" '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null || date -u -d "@$_e" '+%Y-%m-%dT%H:%M:%SZ'; }
ask() { printf '%s\n' "$2" > "$T/b.$1"; mkdir -p "$T/gh/prs/$1/cat"; ago "$3" > "$T/gh/prs/$1/cat/$(($(ls "$T/gh/prs/$1/comments" 2>/dev/null | wc -l) + 1))"; g pr comment "$1" -R owner/code --body-file "$T/b.$1"; }
tk() { n=$(gh issue create -R owner/code --title s --body x --label ticket); n=${n##*/}; printf 'vid: claimed\nby: DM\n' > "$T/b"; g issue comment "$n" -R owner/code --body-file "$T/b"; git -C "$T/s" checkout -q -B "t-$n"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m "t$n"; git -C "$T/s" push -q "$T/code.git" "t-$n"; H=$(git -C "$T/s" rev-parse HEAD); p=$(gh pr create -R owner/code --head "t-$n" --base main --title x --body "ticket: #$n"); p=${p##*/}; }
tk; A=$n; PA=$p; HA=$H; ask "$PA" "vid: decide $HA" 5; ( sleep 3; ago 41 > "$T/gh/prs/$PA/cat/1" ) & K=$!; nw 1 60; wait "$K" || true; K=''
[ "$RC" = 0 ] && grep -qx "vid-silent $A 41" "$T/out" && grep -qx "wait $A" "$T/out" && [ "$SEC" -le 30 ] || fail "with a silence that came ($RC, $SEC s)"
nw 2 5; [ "$RC" = 0 ] && grep -q "^vid-silent $A " "$T/out" && [ "$SEC" -ge 5 ] || fail "it returned again for a silence said, after $SEC s of 5"
ask "$PA" "vid: decision $HA
ticket: not yet
ROW-001 held, a limit" 10; nw 1 3; [ "$RC" = 0 ] && ! grep -q '^vid-silent' "$T/out" && [ "$SEC" -ge 3 ] || fail "answered ($RC, $SEC s)"
ask "$PA" "vid: decide $HA" 35; nw 1 60; [ "$RC" = 0 ] && grep -q "^vid-silent $A " "$T/out" && [ "$SEC" -le 30 ] || fail "silent again at a later ask ($RC, $SEC s)"
tk; ask "$p" "vid: decide $H" 50; nw 1 60; [ "$RC" = 0 ] && grep -q "^vid-silent $n " "$T/out" && [ "$SEC" -le 30 ] || fail "another ticket's silence ($RC, $SEC s)"
nw 1 3; [ "$SEC" -ge 3 ] || fail "it returned again for two silences said, after $SEC s of 3"; [ ! -e "$W/dm-report.txt" ] || fail "the wait wrote dm-report.txt: $(cat "$W/dm-report.txt")"
# the last read failing is a failure; one that fails and comes back is not
touch "$T/gh-down"; nw 1 3; [ "$RC" = 1 ] && [ ! -s "$T/out" ] && [ "$SEC" -ge 3 ] || fail "with no read that worked ($RC, $SEC s)"; rm -f "$T/gh-down"
# a line that comes, after a read that failed: within a tick of it
touch "$T/gh-down"; ( sleep 2; rm -f "$T/gh-down"; sleep 1; gh issue create -R owner/code --title t4 --body x --label ticket > /dev/null 2>&1 ) & K=$!
nw 2 60; wait "$K" || true; K=''
[ "$RC" = 0 ] && grep -q '^claim ' "$T/out" && grep -qx 'wait 3' "$T/out" || fail "with a line that came ($RC)"; [ "$SEC" -le 30 ] || fail "it returned $SEC s after it began, with work after 3 s"
# a line already there: at once (every bound that proves an early return is half the wait's time, at most 30 s)
nw 60 540; [ "$RC" = 0 ] && grep -q '^claim ' "$T/out" && [ "$SEC" -le 30 ] && [ "$RD" = 1 ] || fail "with work already there ($RC, $SEC s, $RD reads)"
# no repo: refused at once
cp "$W/dm-note.txt" "$T/n"; grep -v '^repo:' "$T/n" > "$W/dm-note.txt"; nw 2 60; [ "$RC" = 1 ] && [ "$SEC" -le 30 ] && grep -q 'no repo:' "$T/err" || fail "with no repo: in the note ($RC, $SEC s)"; cp "$T/n" "$W/dm-note.txt"
# PH-6: a ticket that waits on the user. Two tickets of its own in a project with nothing else open: one needs the user, one is blocked on ViD
for i in $(gh issue list -R owner/code --state open --limit 100 --json number --jq '.[].number'); do g issue close "$i" -R owner/code; done; rm -f "$W"/tickets/*
tk; U=$n; UP=$p; UH=$H; tk; V=$n; g issue edit "$V" -R owner/code --add-label blocked; printf 'Question: which list first\nby: DM\n' > "$T/b"; g issue comment "$V" -R owner/code --body-file "$T/b"
# cn <n>: how many comments the issue holds; said <n> <count> <first line>: it holds that many, the last those words and `by: DM`
cn() { ls "$T/gh/issues/$1/comments" 2>/dev/null | wc -l | tr -d ' '; }
said() { [ "$(cn "$1")" = "$2" ] && [ "$(cat "$T/gh/issues/$1/comments/$2")" = "$3
by: DM" ] || fail "#$1 holds $(cn "$1") comments, not $2, or the last is not: $3; it is: $(cat "$T/gh/issues/$1/comments/$(cn "$1")")"; }
dm() { RC=0; sh "$DM" "$@" > "$T/out" 2> "$T/err" || RC=$?; }
nw 1 60; [ "$RC" = 0 ] && grep -qx "work $U" "$T/out" && grep -qx "blocked $V" "$T/out" && [ "$SEC" -le 30 ] || fail "two tickets, one that needs the user ($RC, $SEC s)"
Q='sign in to the package host for C:\code here, then say so'; c0=$(cn "$U"); dm asked "$U" "$Q"; [ "$RC" = 0 ] || fail "asked ($RC): $(cat "$T/err")"
said "$U" $((c0 + 1)) "DM: waits on its user — $Q"; dm asked "$U" "$Q"; [ "$RC" = 0 ] && [ "$(cn "$U")" = $((c0 + 1)) ] || fail "the same question asked again was posted again ($RC)"
# a post that fails: neither a new question nor an answer is kept
cp "$W/dm-asked" "$T/asked0"; touch "$T/gh-nopost"; dm asked "$U" 'another'; [ "$RC" = 1 ] && cmp -s "$W/dm-asked" "$T/asked0" || fail "a question whose post failed was kept ($RC)"
dm answered "$U"; [ "$RC" = 1 ] && cmp -s "$W/dm-asked" "$T/asked0" && [ "$(cn "$U")" = $((c0 + 1)) ] || fail "an answer whose post failed took the question out ($RC)"; rm -f "$T/gh-nopost"
nw 1 5; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = "asked $U $Q
blocked $V" ] && [ "$SEC" -ge 5 ] || fail "with the one ticket that calls asked, the wait did not wait ($RC, $SEC s of 5)"
( sleep 3; printf 'RM: Question: which list first\nthe short one\n' > "$T/b.v"; gh issue comment "$V" -R owner/code --body-file "$T/b.v" > /dev/null; gh issue edit "$V" -R owner/code --remove-label blocked > /dev/null ) & K=$!; nw 1 60; wait "$K" || true; K=''
[ "$RC" = 0 ] && grep -qx "work $V" "$T/out" && grep -qxF "asked $U $Q" "$T/out" && [ "$SEC" -le 30 ] || fail "ViD's answer on the other ticket did not end the wait ($RC, $SEC s)"
g issue edit "$V" -R owner/code --add-label blocked
# the mark outlives a conversation opened again
dm here "$T/n"; [ "$RC" = 0 ] || fail "here ($RC): $(cat "$T/err")"; nw 1 3; grep -qxF "asked $U $Q" "$T/out" && ! grep -qx "work $U" "$T/out" || fail 'the mark did not outlive here'
# a question asked again on the same ticket stands in place of the first, on one line
dm asked "$U" "$(printf 'the merge was refused\there:\nrun it yourself')"; [ "$RC" = 0 ] || fail "asked again ($RC)"; said "$U" $((c0 + 2)) 'DM: waits on its user — the merge was refused here: run it yourself'; nw 1 3; [ "$(grep -c "^asked $U " "$T/out")" = 1 ] && grep -qx "asked $U the merge was refused here: run it yourself" "$T/out" || fail 'a second question on one ticket'
# accepted meanwhile: its merge is set aside too; its quiet line returns at once; a message of ViD's waits with it, and hides no quiet line
ask "$UP" "vid: decide $UH" 5; ask "$UP" "vid: decision $UH
ticket: accepted" 4; nw 1 3; [ "$SEC" -ge 3 ] && grep -q "^asked $U " "$T/out" && ! grep -q '^merge ' "$T/out" || fail "a merge of an asked ticket was not set aside ($SEC s)"
echo 'vid: quiet' > "$T/b"; g issue comment "$U" -R owner/code --body-file "$T/b"; nw 1 60; [ "$RC" = 0 ] && grep -qx "quiet $U" "$T/out" && [ "$SEC" -le 30 ] || fail "an asked ticket's quiet line did not return at once ($RC, $SEC s)"
printf 'vid: tell 1 — do\nsay the version\nby: RM\n' > "$T/b"; g issue comment "$U" -R owner/code --body-file "$T/b"; nw 1 60; grep -qx "quiet $U" "$T/out" && [ "$SEC" -le 30 ] || fail "a message of ViD's hid an asked ticket's quiet line ($SEC s)"
printf 'DM: awake — the user\nby: DM\n' > "$T/b"; g issue comment "$U" -R owner/code --body-file "$T/b"; nw 1 3; grep -q "^asked $U " "$T/out" && [ "$SEC" -ge 3 ] || fail "after its quiet line was answered, the asked ticket called again ($SEC s)"
printf 'DM: taken "vid: tell 1 — do"\nby: DM\n' > "$T/b"; g issue comment "$U" -R owner/code --body-file "$T/b"; printf 'DM: done "vid: tell 1 — do"\nsaid\nby: DM\n' > "$T/b"; g issue comment "$U" -R owner/code --body-file "$T/b"
c0=$(cn "$U"); dm answered "$U"; [ "$RC" = 0 ] || fail "answered ($RC): $(cat "$T/err")"; said "$U" $((c0 + 1)) 'DM: goes on'; nw 1 60; grep -qx "merge $U" "$T/out" && ! grep -q '^asked ' "$T/out" && [ "$SEC" -le 30 ] || fail "after answered, the merge is not back ($SEC s)"
# wrong calls, and the claude command's way, which has no user to ask: refused, nothing kept or posted
c0=$(cn "$U")
for a in "answered|$U" 'asked|x|why' "asked|$U" "asked|$U| " 'answered|x'; do ( IFS='|'; set -f; set -- $a; sh "$DM" "$@" > "$T/out" 2> "$T/err" ) && fail "dm.sh $a was not refused"; [ ! -s "$W/dm-asked" ] || fail "dm.sh $a kept something"; done
sed 's/^agents: .*/agents: command/' "$T/n" > "$W/dm-note.txt"; dm asked "$U" "$Q"; [ "$RC" = 1 ] && grep -q 'agents: conversation' "$T/err" && [ ! -s "$W/dm-asked" ] || fail "asked with agents: command ($RC): $(cat "$T/err")"
printf '%s\t%s\n' "$U" "$Q" > "$W/dm-asked"; dm answered "$U"; [ "$RC" = 1 ] && [ -s "$W/dm-asked" ] || fail "answered with agents: command ($RC)"; rm -f "$W/dm-asked"
[ "$(cn "$U")" = "$c0" ] || fail "a refused call posted: $(cat "$T/gh/issues/$U/comments/$(cn "$U")")"; cp "$T/n" "$W/dm-note.txt"
# PH-7: the rule, in both texts
DMD=$CHECKS/../devagent/agents/dev-manager.md; J=$(awk '/^## Questions/ { on = 1; next } /^## / { on = 0 } on' "$DMD" | tr '\n' ' ')
for w in '**What your rules tell you to do needs no yes.**' 'Never ask your user for permission for one.' 'A product question goes to ViD as a `Question:`, not to your user.' 'dm.sh asked' 'dm.sh answered'; do printf '%s' "$J" | grep -qF -- "$w" || fail "dev-manager.md's Questions lack: $w"; done
printf '%s' "$J" | grep -qF "A close run that waits so, a setup pass inside it too, is asked about by the close run's own number. \`asked\` and \`answered\` say it on the issue, where ViD reads it." || fail "dev-manager.md's Questions do not say a waiting close run's number"
for w in 'What its rules tell it to do needs no yes' 'dm.sh" asked <n>' 'dm.sh" answered <n>' '**`asked <n> <question>`:**'; do grep -qF -- "$w" "$SK" || fail "vid-devagent lacks: $w"; done
# its own times, and the skill's wait
grep -qF '${DM_SELFTEST_NEXT:-$1}' "$DM" && grep -qF 'n_s=540; [ "${2:-}" != --long ] || { n_s=1800; waited 1800 next; }' "$DM" && grep -qF 'dm.sh next --wait' "$DM" || fail "dm.sh's wait is not 540 s, and 1800 with --long, or its head does not say next --wait"
grep -F 'devagent/dev-manager/dm.sh" next --wait' "$SK" | grep -qF '`vid-silent` line not said yet' && grep -qF 'devagent/dev-manager/dm.sh" next --wait' "$SK" && ! grep -qi 'wait 5 minutes' "$SK" || fail "vid-devagent's conversation does not wait by next --wait alone"
grep -F 'dm.sh" next --wait' "$SK" | grep -qF 'each return costs a turn, so run it always as it stands here' || fail "vid-devagent does not say to run the wait as it stands"
grep -F 'dm.sh" next --wait' "$SK" | grep -qF "next --wait --long\` by the Bash tool's \`run_in_background\` and end the turn" || fail "vid-devagent does not run next --wait in the background, its turn ended"
echo "dm-next-wait: ok (the longest time between two reads at a tick of 2: $G1 s)"
