#!/bin/sh
# Purpose: selftest case — ENGINEERS-WATCH DR-4 and DR-8.4 (DevAgent's side), on the stand-in GitHub: a named DevAgent (`engineer: ann` in its
# manifest) and its ticket's pull request. An `EN: decision <key>` by ann names the ticket `work`, also while a head is asked, and no `merge`
# until a `DM: taken` quotes its first line; two posted in the same second carry distinct keys and each needs its own `DM: taken`; an
# architecture answer (`RM:` to a `Question: architecture —` question) names it `work` until `DM: taken` quotes the RM: line; one by
# another login is answered `DM: not taken` once, by next itself, and holds nothing; a `DM: decision from` needs no taking; a pull request
# whose acceptance is among its first 100 comments and an untaken decision its 101st prints `work`, never `merge`; a decision among the
# first 100 whose `DM: taken` is the 101st prints `merge`; next on a repository it cannot read exits 1, printing nothing. Skips where devagent/ is
# absent. A nameless DevAgent (a job note, no engineer:) takes and answers none. Env: CHECKS.
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-en-decision: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; g() { gh "$@" > /dev/null; }
cm() { printf '%s\n' "$2" > "$T/c"; g issue comment "$1" -R owner/code --body-file "$T/c"; }
heads() { d=$FAKEGH/issues/$1; [ -d "$d" ] || d=$FAKEGH/prs/$1; for k in $(ls "$d/comments" 2>/dev/null | sort -n); do head -n 1 "$d/comments/$k"; done; }
printf 'vid: registry\nlabels-prefix: vid:\ndevagent-form: 1\ndevagent: toy-a | token: toy-a | engineer: ann | time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit: 500\n' > "$T/reg"
g issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label vid:registry
g issue create -R owner/code --title t2 --body x --label vid:ticket,vid:dev-toy-a; cm 2 "$(printf 'vid: claimed toy-a\nby: DM')"
rm -rf "$T/s"; git clone -q "$T/code.git" "$T/s" 2>/dev/null
br() { git -C "$T/s" checkout -q -B "$1" origin/main 2>/dev/null; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m "$1"; git -C "$T/s" push -q -f "$T/code.git" "HEAD:refs/heads/$1"; git -C "$T/s" rev-parse HEAD; }
H=$(br t-2); g pr create -R owner/code --head t-2 --base main --title x --body 'ticket: #2'; cm 3 "vid: decide $H"
mkdir -p "$T/wa"; RC=0; (cd "$T/wa" && sh "$DM" here owner/code toy-a) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here owner/code toy-a failed ($RC)"
nx() { RC=0; (cd "$T/wa" && DM_WORK=$T/wa sh "$DM" next) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next failed ($RC)"; }
is() { nx; grep -qx "$1" "$T/out" || fail "next did not print '$1' ($2)"; ! grep -q "^merge $3\$" "$T/out" || [ "$1" = "merge $3" ] || fail "next printed merge $3 ($2)"; }
is 'wait 2' 'asked, no decision of the engineer' 2
# the engineer's decision on the pull request: work, also while the head is asked
cm 3 "$(printf 'EN: decision ann-2026-11-28T06:12:41Z\nkeep the retries at three | why: the queue drops a job after four\nby: ann')"
is 'work 2' 'an untaken decision while the head is asked' 2
cm 3 "$(printf 'vid: decision %s\nticket: accepted' "$H")"; is 'work 2' 'an untaken decision at an accepted head' 2
cm 3 'DM: taken "EN: decision ann-2026-11-28T06:12:41Z"'; is 'merge 2' 'the decision taken' 2
# two in the same second, distinct keys: each needs its own DM: taken
cm 2 "$(printf 'EN: decision ann-2026-11-28T07:00:00Z\nname the job table jobs | why: one word, as the module is\nby: ann')"
cm 3 "$(printf 'EN: decision ann-2026-11-28T07:00:00Z-2\nkeep the job ids whole numbers | why: the queue sorts them\nby: ann')"
is 'work 2' 'two untaken decisions' 2; cm 3 'DM: taken "EN: decision ann-2026-11-28T07:00:00Z"'; is 'work 2' 'one of two taken' 2
cm 2 'DM: taken "EN: decision ann-2026-11-28T07:00:00Z-2"'; is 'merge 2' 'both taken' 2
# an architecture answer: work until DM: taken quotes the RM: line
cm 2 "$(printf 'Question: architecture — split the jobs module from the queue?\nThe default: one module.')"
cm 2 "$(printf 'RM: Question: architecture — split the jobs module from the queue?\nKeep one module.')"
is 'work 2' 'an architecture answer not taken' 2
cm 2 'DM: taken "RM: Question: architecture — split the jobs module from the queue?"'; is 'merge 2' 'the architecture answer taken' 2
# another login's: answered DM: not taken once, by next itself, and holding nothing
cm 3 "$(printf 'EN: decision bo-2026-11-28T08:00:00Z\ndrop the retries | why: they hide a fault\nby: bo')"
is 'merge 2' 'another login'"'"'s decision' 2
[ "$(heads 3 | grep -cxF 'DM: not taken "EN: decision bo-2026-11-28T08:00:00Z"' || true)" = 1 ] || fail "another login's decision was answered $(heads 3 | grep -cF 'DM: not taken' || true) times, not once"
k=$(ls "$FAKEGH/prs/3/comments" | sort -n | tail -n 1); sed -n 2p "$FAKEGH/prs/3/comments/$k" | grep -qx 'bo is not this DevAgent'"'"'s engineer' || fail 'the DM: not taken reply does not say bo is not its engineer'
is 'merge 2' 'another login'"'"'s decision, again' 2; [ "$(heads 3 | grep -cF 'DM: not taken' || true)" = 1 ] || fail 'another login'"'"'s decision was answered twice'
# a decision given in the conversation: no taking needed
cm 3 "$(printf 'DM: decision from ann, given in the conversation\nlog each retry | why: the engineer reads them\nby: ann')"; is 'merge 2' 'a DM: decision from' 2
# the 101st comment: past the list's cut, read whole before merge
g issue create -R owner/code --title t4 --body x --label vid:ticket,vid:dev-toy-a; cm 4 "$(printf 'vid: claimed toy-a\nby: DM')"
H4=$(br t-4); g pr create -R owner/code --head t-4 --base main --title y --body 'ticket: #4'; cm 5 "vid: decide $H4"; cm 5 "$(printf 'vid: decision %s\nticket: accepted' "$H4")"
d=$FAKEGH/prs/5/comments; k=3; while [ "$k" -le 100 ]; do printf 'a note %s\n' "$k" > "$d/$k"; k=$((k + 1)); done
printf 'EN: decision ann-2026-11-28T09:00:00Z\nkeep the old index | why: the read is slow without it\nby: ann\n' > "$d/101"
is 'work 4' 'an untaken decision as the 101st comment' 4
cm 5 'DM: taken "EN: decision ann-2026-11-28T09:00:00Z"'; is 'merge 4' 'the 101st decision taken' 4
# a decision among the first 100 comments, its DM: taken the 101st: read whole, it is taken, and merge, never work
g issue create -R owner/code --title t6 --body x --label vid:ticket,vid:dev-toy-a; cm 6 "$(printf 'vid: claimed toy-a\nby: DM')"
H6=$(br t-6); g pr create -R owner/code --head t-6 --base main --title w --body 'ticket: #6'; cm 7 "vid: decide $H6"; cm 7 "$(printf 'vid: decision %s\nticket: accepted' "$H6")"
cm 7 "$(printf 'EN: decision ann-2026-11-28T11:00:00Z\nkeep the cache cold | why: the data changes hourly\nby: ann')"
d=$FAKEGH/prs/7/comments; k=4; while [ "$k" -le 100 ]; do printf 'a note %s\n' "$k" > "$d/$k"; k=$((k + 1)); done
printf 'DM: taken "EN: decision ann-2026-11-28T11:00:00Z"\n' > "$d/101"; is 'merge 6' 'a decision whose DM: taken is the 101st comment' 6
# a nameless DevAgent (a job note, no engineer:), on a stand-in GitHub of its own: an EN: decision moves nothing and is answered by nothing
mkdir -p "$T/gh2"; echo owner/code > "$T/gh2/repo"; echo "$T/code.git" > "$T/gh2/remote"; FAKEGH=$T/gh2; export FAKEGH
g issue create -R owner/code --title t1 --body x --label ticket; cm 1 "$(printf 'vid: claimed\nby: DM')"; H1=$(br t-1); g pr create -R owner/code --head t-1 --base main --title z --body 'ticket: #1'; cm 2 "vid: decide $H1"
cm 2 "$(printf 'EN: decision ann-2026-11-28T10:00:00Z\nkeep one queue | why: one worker\nby: ann')"
W0=$T/w0; mkdir -p "$W0"; printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 3600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$W0" > "$W0/dm-note.txt"
RC=0; DM_WORK=$W0 sh "$DM" next > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = 'wait 1' ] || fail "a nameless DevAgent's next with an EN: decision did not print wait 1 alone ($RC)"
! heads 2 | grep -q '^DM: ' || fail 'a nameless DevAgent answered an EN: decision'
# a repository that cannot be read: next fails, as it did before, never an empty line and exit 0
sed 's#^repo: .*#repo: owner/none#' "$W0/dm-note.txt" > "$T/n0" && cp "$T/n0" "$W0/dm-note.txt"
RC=0; DM_WORK=$W0 sh "$DM" next > "$T/out" 2> "$T/err" || RC=$?; [ "$RC" = 1 ] && [ ! -s "$T/out" ] || fail "next on a repository it cannot read exited $RC, printing: $(cat "$T/out")"
RC=0; DM_WORK=$W0 DM_TICK=1 DM_SELFTEST_NEXT=2 sh "$DM" next --wait > "$T/out" 2> "$T/err" || RC=$?; [ "$RC" = 1 ] && [ ! -s "$T/out" ] || fail "next --wait on a repository it cannot read exited $RC, printing: $(cat "$T/out")"
exit 0
