#!/bin/sh
# Purpose: selftest case — PARALLEL-DEVAGENTS §3, notes and stops by name, on the fake gh: a named DevAgent (`dm.sh here <owner/repo> <name>`,
# agents: conversation) saves its notes on vid-dev/notes-<token>, never on vid-dev/notes; a lost folder comes back from that branch, its kept note
# naming the new folder; its stopped report is vid-results/stopped-<token>-<k>, k counted over its own reports alone (a bare stopped-<k> and
# another token's that begins the same are not its); `vid: stopped` goes on each open issue whose earliest mark is its own, and on no other.
# Skips where devagent/ is absent. Env: CHECKS.
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-named-notes: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; g() { gh "$@" > /dev/null; }
cm() { printf '%s\n' "$2" > "$T/c"; g issue comment "$1" -R owner/code --body-file "$T/c"; }
heads() { for k in $(ls "$T/gh/issues/$1/comments" 2>/dev/null | sort -n); do head -n 1 "$T/gh/issues/$1/comments/$k"; done; }
refs() { git -C "$T/code.git" for-each-ref --format='%(refname)' refs/heads/; }
# another's reports already there: a bare one, and one whose token begins as this one's does
for r in vid-results/stopped-1 vid-results/stopped-toy-ab-1 vid-results/stopped-toy-ab-2; do git -C "$T/s" push -q "$T/code.git" "HEAD:refs/heads/$r"; done
printf 'vid: registry\nlabels-prefix: \ndevagent-form: 1\nbare-marks: toy-s before #0\n' > "$T/reg"
for l in 'toy-a | token: toy-a | engineer: ann' 'toy-ab | token: toy-ab | engineer: abe' 'toy-s | token: toy-s | engineer: cy | stage'; do
  printf 'devagent: %s | time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit: 500\n' "$l" >> "$T/reg"; done
g issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label registry
# #2 toy-a's; #3 labelled toy-a's but taken first by toy-ab; #4 labelled toy-a's with a bare mark after routing began, no one's
for k in 2 3 4; do g issue create -R owner/code --title "t$k" --body x --label ticket,dev-toy-a; done
cm 2 'vid: claimed toy-a'; cm 3 'vid: claimed toy-ab'; cm 3 'vid: claimed toy-a'; cm 4 'vid: claimed'
mkdir -p "$T/wa"; RC=0; (cd "$T/wa" && sh "$DM" here owner/code toy-a) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here owner/code toy-a failed ($RC): no named start"
nx() { RC=0; (cd "$T/w$1" && DM_WORK=$T/w$1 sh "$DM" ${2:-next} ${3:+"$3"}) > "$T/out" 2>&1 || RC=$?; }
nx a; [ "$RC" = 0 ] || fail "next failed ($RC)"
refs | grep -qx 'refs/heads/vid-dev/notes-toy-a' || fail "the notes are not on vid-dev/notes-toy-a: $(refs | tr '\n' ' ')"
! refs | grep -qx 'refs/heads/vid-dev/notes' || fail 'a named DevAgent wrote vid-dev/notes'
# a lost folder comes back from its own branch
mkdir -p "$T/wa/tickets"; echo 'claimed: the record' > "$T/wa/tickets/2.txt"; nx a
git -C "$T/code.git" show refs/heads/vid-dev/notes-toy-a:tickets/2.txt 2>/dev/null | grep -qx 'claimed: the record' || fail 'the record did not reach vid-dev/notes-toy-a'
mkdir -p "$T/wb"; RC=0; (cd "$T/wb" && sh "$DM" here owner/code toy-a 'the first folder is lost') > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here in a new folder failed ($RC)"
grep -qx 'claimed: the record' "$T/wb/tickets/2.txt" 2>/dev/null || fail 'a lost folder did not come back from vid-dev/notes-toy-a'
[ "$(sed -n 's/^work: *//p' "$T/wb/dm-note.txt")" = "$T/wb" ] && [ "$(sed -n 's/^token: *//p' "$T/wb/dm-note.txt")" = toy-a ] || fail "the kept note after the folder came back: $(cat "$T/wb/dm-note.txt")"
# the stop: its own reports counted alone, `vid: stopped` on its own marked issues alone
nx b stopped "the user's stop"; [ "$RC" = 0 ] || fail "stopped failed ($RC)"
refs | grep -qx 'refs/heads/vid-results/stopped-toy-a-1' || fail "the stopped report is not stopped-toy-a-1: $(refs | tr '\n' ' ')"
git -C "$T/code.git" show refs/heads/vid-results/stopped-toy-a-1:stopped-toy-a-1/results.txt | grep -qx "stopped: the user's stop" || fail "the stopped report's words"
! refs | grep -qx 'refs/heads/vid-results/stopped-2' || fail 'a named stop wrote a bare stopped report'
nx b stopped 'the time limit: 600s'; refs | grep -qx 'refs/heads/vid-results/stopped-toy-a-2' || fail 'the second stopped report is not stopped-toy-a-2'
[ "$(heads 2 | grep -c '^vid: stopped ' || true)" = 2 ] || fail "its own marked issue got $(heads 2 | grep -c '^vid: stopped ' || true) stop comments, not 2"
! heads 3 | grep -q '^vid: stopped' || fail "a stop was said on an issue another's mark took first"
! heads 4 | grep -q '^vid: stopped' || fail 'a stop was said on an issue with a bare mark that is no one'"'"'s'
exit 0
