#!/bin/sh
# Purpose: selftest case — one DevAgent name, one live copy, on the fake gh: two named work folders with one token. live.txt carries the
# folder's id, made at random, no machine, path or user in it, kept in a file never on the notes. A second folder's start (here, and up with
# agents: command) is refused while the first's live.txt says waiting under its id, also after the second ran check and so got the notes back,
# naming when that copy last saved and how to go on, its conversation's outcome end, and nothing is pushed; once the first is stopped the
# second starts and claims the name, its claim leaving out the host's command lines an older save left in the notes; the stopped first
# folder's next is refused, pushing nothing; a restart in the same folder starts, but not a second conversation's while the first is open there; the first's start is then refused, with empty words too,
# and goes on with the engineer's own words, which the notes record; the copy started over then saves nothing and ends. Two starts that read the notes at the same moment: a stub git lands a
# rival's claim just before one start's own, which is then refused, never rebuilt on the newer head; with the engineer's words too, which
# start over the copy read first alone, and none when it read stopped. Before the code repository has main, two folders start and nothing is pushed; the first save after
# main claims the name, and the other folder's next ends, its save pushing nothing. Each start makes its claim commit, and a save after a stop claims in
# other words, so that ViD reads a start alone as one. Skips where devagent/ is absent. Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh — the script it runs by name
set -eu
unset CLAUDE_PID CLAUDE_CODE_SESSION_ID
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); HOME=$T/home; mkdir -p "$HOME"; export HOME
# a loop this case started is stopped by its recorded pid alone
trap 'for p in $(cat "$T/zs" 2>/dev/null); do kill "$p" 2>/dev/null || true; done; for p in $(cat "$T"/w*/dm-loop.pid 2>/dev/null | sed -n 1p | grep -E "^[0-9]+$"); do kill -TERM "$p" 2>/dev/null || true; done; rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-one-copy: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TAB=$(printf '\t'); RG=$(command -v git)
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; g() { gh "$@" > /dev/null; }
printf '#!/bin/sh\necho stub\n' > "$T/bin/docker"; chmod +x "$T/bin/docker"
cat > "$T/bin/claude" <<'C'
#!/bin/sh
case "$1 ${2:-}" in 'auth --help') printf 'Commands:\n  status [options]  Show authentication status\n'; exit 0 ;; 'auth status') echo '{"loggedIn": true}'; exit 0 ;; esac
exit 1
C
chmod +x "$T/bin/claude"
printf 'vid: registry\nlabels-prefix: \ndevagent-form: 1\ndevagent: toy-a | token: toy-a | engineer: ann | time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit: 500\n' > "$T/reg"
g issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label registry
NB=refs/heads/vid-dev/notes-toy-a; CG=$T/code.git
head_() { git -C "$CG" rev-parse -q --verify "$NB" 2>/dev/null || echo none; }
nl() { git -C "$CG" show "$NB:live.txt" 2>/dev/null | sed -n 1p; }
start() { mkdir -p "$T/w$1"; RC=0; (cd "$T/w$1" && sh "$DM" "$2" owner/code toy-a ${3+"$3"}) > "$T/out" 2>&1 || RC=$?; }
step() { RC=0; (cd "$T/w$1" && DM_WORK=$T/w$1 sh "$DM" "$2" ${3+"$3"}) > "$T/out" 2>&1 || RC=$?; }
refused() { [ "$RC" != 0 ] && grep -Eq 'last saved at [0-9]{4}-[0-9]{2}-[0-9]{2}T' "$T/out" && grep -q 'your own words' "$T/out" || fail "$1 ($RC)"; }
# the first folder: its start claims the name; its live.txt carries its id, and nothing of the machine, the path or the user
start a here; [ "$RC" = 0 ] || fail "the first folder's here ($RC)"; step a next; [ "$RC" = 0 ] || fail "the first folder's next ($RC)"
IA=$(nl | cut -f5); printf '%s\n' "$IA" | grep -Eqx '[0-9a-f]{16,}' || fail "live.txt carries no folder id: $(nl)"
H0=$(hostname 2>/dev/null || echo none-such); U0=$(id -un 2>/dev/null || echo none-such)
# the random id is taken out first: its hex digits can spell a short user name
! git -C "$CG" show "$NB:live.txt" | sed "s/$IA//g" | grep -qF -e "$T" -e "$H0" -e "$U0" || fail "live.txt holds machine, path or user text: $(git -C "$CG" show "$NB:live.txt")"
grep -rqF "$IA" "$T/wa" --exclude=live.txt || fail 'the id is not kept in a file of the folder'
for f in $(cd "$T/wa" && grep -rlF "$IA" . | sed 's|^\./||'); do [ "$f" = live.txt ] || ! git -C "$CG" cat-file -e "$NB:$f" 2>/dev/null || fail "the id's own file, $f, is on the notes"; done
# the second folder: check brings the notes back, then here is refused; up with agents: command is refused; nothing is pushed
start b check; H1=$(head_); start b here; refused 'a second folder started while the first is waiting'
[ "$(head_)" = "$H1" ] || fail 'the refused start pushed to the notes'
[ "$(cat "$T/wb/dm-outcome.txt" 2>/dev/null)" = end ] || fail "the refused start left the conversation's outcome $(cat "$T/wb/dm-outcome.txt" 2>/dev/null || echo unset), not end"
IB=$(cat "$T/wb/live.txt" 2>/dev/null | sed -n 1p | cut -f5); [ "$IB" = "$IA" ] || fail "the second folder's check did not bring the notes back: $(cat "$T/wb/live.txt" 2>/dev/null)"
sed 's/^agents: .*/agents: command/' "$T/wb/dm-note.txt" > "$T/n" && cat "$T/n" > "$T/wb/dm-note.txt"
start b up; refused 'up in a second folder went on while the first is waiting'; [ ! -s "$T/wb/dm-loop.pid" ] || fail 'the refused up started a loop'
sed 's/^agents: .*/agents: conversation/' "$T/wb/dm-note.txt" > "$T/n" && cat "$T/n" > "$T/wb/dm-note.txt"
# the first stopped: the second starts, and claims the name; a restart in the same folder starts
step a stopped 'the user'"'"'s stop'; [ "$(nl | cut -f2)" = stopped ] || fail "the first folder's stop: $(nl)"
# notes an older save wrote whole: the host's command lines in them
mk() { GIT_INDEX_FILE=$T/ix0 git -C "$CG" read-tree "$1"; b=$(printf '%b' "$3" | git -C "$CG" hash-object -w --stdin); GIT_INDEX_FILE=$T/ix0 git -C "$CG" update-index --add --cacheinfo "100644,$b,$2"
  t0=$(GIT_INDEX_FILE=$T/ix0 git -C "$CG" write-tree); rm -f "$T/ix0"; git -C "$CG" -c user.name=r -c user.email=r@r commit-tree "$t0" -p "$1" -m 'dev notes'; }
c0=$(mk "$(head_)" dev-setup.txt 'host: local\ndeploy: hostco deploy --app toy\n'); git -C "$CG" update-ref "$NB" "$c0"
start b here; [ "$RC" = 0 ] || fail "the second folder was refused once the first was stopped ($RC)"
IB=$(nl | cut -f5); [ "$(nl | cut -f2)" = waiting ] && [ -n "$IB" ] && [ "$IB" != "$IA" ] || fail "the second folder's start did not claim the name: $(nl)"
[ "$(git -C "$CG" show "$NB:dev-setup.txt" 2>/dev/null)" = 'host: local' ] || fail "the claim pushed the host's command lines: $(git -C "$CG" show "$NB:dev-setup.txt" 2>/dev/null)"
# each start makes its claim commit, in a start's words, also where the notes name this folder already; after a stop, a save's claim says so (TRUST-FIXES A1)
sub() { git -C "$CG" log -1 --format=%s "$NB"; }; CL='dev notes — the name claimed'
HB=$(head_); start b here; [ "$RC" = 0 ] && [ "$(head_)" != "$HB" ] && [ "$(sub)" = "$CL" ] || fail "a start in a folder the notes name live made no claim commit ($RC): $(sub)"
step b stopped 'the user'"'"'s stop'; [ ! -e "$T/wb/dm-claimed" ] || fail 'the stop kept the claim'; HB=$(head_)
mkdir -p "$T/wb/agents/late-1/done"; echo grader > "$T/wb/agents/late-1/role"; echo said > "$T/wb/agents/late-1/handback"
step b take late-1; [ "$(git -C "$CG" log --format=%s "$NB" "^$HB" | tail -n 1)" = "$CL by a save" ] || fail "a save after the stop claimed in other words ($RC): $(git -C "$CG" log --format=%s "$NB" "^$HB")"
[ "$(nl | cut -f2)" != stopped ] || fail 'the save after the stop left no live copy'; HB=$(head_); start b here; [ "$RC" = 0 ] && [ "$(head_)" != "$HB" ] && [ "$(sub)" = "$CL" ] || fail "a start after a save's claim made none of its own ($RC): $(sub)"
# the stopped first folder's next: it claims again, and is refused, pushing nothing
HB=$(head_); step a next; grep -q '^end ' "$T/out" && grep -q 'your own words' "$T/out" || fail "the stopped first folder's next went on: $(cat "$T/out")"
[ "$(head_)" = "$HB" ] || fail "the stopped first folder's next pushed to the notes: $(nl)"
start b here; [ "$RC" = 0 ] || fail "a restart in the same folder was refused ($RC)"
# two conversations of this machine in this same folder (AD-5), each a process of its own: while the first is open the second's start is refused,
# changes nothing and leaves its helper alone; the first's own start again goes on, by its process and by its session; the engineer's words go
# on, recorded; and once a conversation is closed, the next one starts
sleep 600 & Z1=$!; sleep 600 & Z2=$!; echo "$Z1 $Z2" > "$T/zs"
cv() { CLAUDE_PID=$1; CLAUDE_CODE_SESSION_ID=$2; export CLAUDE_PID CLAUDE_CODE_SESSION_ID; shift 2; "$@"; unset CLAUDE_PID CLAUDE_CODE_SESSION_ID; }
cv "$Z1" s1 start b here; [ "$RC" = 0 ] || fail "the first conversation's start ($RC)"; mkdir -p "$T/wb/agents/builder-9"; for f in mode start role ticket; do echo 1 > "$T/wb/agents/builder-9/$f"; done
echo next > "$T/wb/dm-outcome.txt"; HZ=$(head_); cv "$Z2" s2 start b here; [ "$RC" != 0 ] && grep -q 'not started: toy-a runs in another conversation on this machine' "$T/out" && grep -q 'your own words' "$T/out" || fail "a second conversation in the same folder started ($RC)"
[ "$(head_)" = "$HZ" ] && [ ! -d "$T/wb/agents/builder-9/done" ] && [ "$(cat "$T/wb/dm-outcome.txt")" = next ] || fail 'the refused second conversation changed something of the first'
cv "$Z2" s1 start b here; [ "$RC" = 0 ] || fail "the first conversation, opened again, was refused ($RC)"; cv "$Z2" s3 start b here; [ "$RC" = 0 ] || fail "a new session of the same process was refused ($RC)"
cv "$Z1" s4 step b next; cv "$Z1" s4 start b here; [ "$RC" != 0 ] || fail 'a next of another conversation took the claim'
cv "$Z1" s4 start b here 'that window is closed'; [ "$RC" = 0 ] && grep -q "started over another conversation in this work folder, on the engineer's words: that window is closed" "$T/wb/dm-report.txt" || fail "the engineer's words did not go on in the same folder ($RC)"
kill "$Z1"; wait "$Z1" 2>/dev/null || true; cv "$Z2" s5 start b here; [ "$RC" = 0 ] || fail "a start after the other conversation was closed was refused ($RC)"
kill "$Z2"; wait "$Z2" 2>/dev/null || true; rm -f "$T/zs"; start b here; [ "$RC" = 0 ] || fail "a start with no conversation named was refused ($RC)"
# the first again: refused, empty words too; the engineer's own words go on, recorded in the notes
start a here; refused 'the first folder started while the second is waiting'
start a here ''; refused 'empty words went on'
start a here 'the other copy is stopped: its laptop is gone'; [ "$RC" = 0 ] || fail "the engineer's words did not go on ($RC)"
[ "$(nl | cut -f5)" = "$IA" ] || fail "the start with words did not claim the name: $(nl)"
git -C "$CG" show "$NB:dm-report.txt" 2>/dev/null | grep -qF 'the other copy is stopped: its laptop is gone' || fail 'the notes do not record the words'
# the copy started over wakes: its save pushes nothing, its next ends, and a refused save's reason is written once while it stands
HW=$(head_); step b next; [ "$(head_)" = "$HW" ] || fail "the copy started over saved over the claim: $(nl)"
step b next; grep -q '^end ' "$T/out" || fail "the copy started over did not end: $(cat "$T/out")"; step b next; [ "$(head_)" = "$HW" ] || fail 'the copy started over pushed to the notes'
[ "$(grep -c 'not saved: .*your own words' "$T/wb/dm-report.txt")" = 1 ] || fail "a refused save's reason is not written once: $(grep 'not saved: ' "$T/wb/dm-report.txt")"
# two starts at the same moment: a rival's claim lands between this start's read and its push
step a stopped 'the time limit: 600s'; HS=$(head_)
GIT_INDEX_FILE=$T/ix git -C "$CG" read-tree "$HS"; b=$(printf 'state\twaiting\t2026-12-08T09:00:00Z\t-\tabcdef0123456789\n' | git -C "$CG" hash-object -w --stdin)
GIT_INDEX_FILE=$T/ix git -C "$CG" update-index --add --cacheinfo "100644,$b,live.txt"; tr=$(GIT_INDEX_FILE=$T/ix git -C "$CG" write-tree)
git -C "$CG" -c user.name=r -c user.email=r@r commit-tree "$tr" -p "$HS" -m 'dev notes' > "$T/rival"; : > "$T/race"
mkdir "$T/stub"; cat > "$T/stub/git" <<EOF
#!/bin/sh
case " \$* " in *" push "*vid-dev/notes-toy-a*) if [ -f "$T/race" ]; then rm -f "$T/race"; "$RG" --git-dir="$CG" update-ref "$NB" "\$(cat "$T/rival")"; fi ;; esac
exec "$RG" "\$@"
EOF
chmod +x "$T/stub/git"
mkdir -p "$T/wc"; RC=0; (cd "$T/wc" && PATH="$T/stub:$PATH" sh "$DM" here owner/code toy-a) > "$T/out" 2>&1 || RC=$?
[ ! -f "$T/race" ] || fail 'the start never pushed a claim'
refused 'a start whose read the rival beat went on'; [ "$(head_)" = "$(cat "$T/rival")" ] || fail 'a start rebuilt its claim on the newer head'
# the same with the engineer's words: they start over the copy read first, never over one that claimed since
HR=$(head_); mk "$HR" live.txt 'state\twaiting\t2026-12-08T09:01:00Z\t-\t0123456789abcdef\n' > "$T/rival"; : > "$T/race"
mkdir -p "$T/wf"; RC=0; (cd "$T/wf" && PATH="$T/stub:$PATH" sh "$DM" here owner/code toy-a 'the copy there is gone') > "$T/out" 2>&1 || RC=$?
[ ! -f "$T/race" ] || fail 'the start with words never pushed a claim'
refused 'a start with words whose read the rival beat went on'; [ "$(head_)" = "$(cat "$T/rival")" ] || fail 'the words started over a copy that claimed after the read'
# and when the first read found the copy stopped: the words start over no copy that claimed since
c1=$(mk "$(head_)" live.txt 'state\tstopped\t2026-12-08T09:02:00Z\tdone\t0123456789abcdef\n'); git -C "$CG" update-ref "$NB" "$c1"
mk "$c1" live.txt 'state\twaiting\t2026-12-08T09:03:00Z\t-\tfedcba9876543210\n' > "$T/rival"; : > "$T/race"
mkdir -p "$T/wg"; RC=0; (cd "$T/wg" && PATH="$T/stub:$PATH" sh "$DM" here owner/code toy-a 'the copy there is stopped') > "$T/out" 2>&1 || RC=$?
[ ! -f "$T/race" ] || fail 'the start with words after a stop never pushed a claim'
refused 'a start with words whose read found the copy stopped went on over a rival'; [ "$(head_)" = "$(cat "$T/rival")" ] || fail 'the words started over a copy that claimed after a read that found it stopped'
# before main: two folders start, nothing is pushed; the first save after main claims, and the other's next ends, pushing nothing
git init -q --bare "$T/code2.git"; git -C "$T/code2.git" symbolic-ref HEAD refs/heads/main; mkdir -p "$T/gh2"; echo owner/code > "$T/gh2/repo"; echo "$T/code2.git" > "$T/gh2/remote"
FAKEGH=$T/gh2; export FAKEGH; CG=$T/code2.git; g issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label registry
start d here; [ "$RC" = 0 ] || fail "a start before main ($RC)"; start e here; [ "$RC" = 0 ] || fail "a second start before main ($RC)"
[ -z "$(git -C "$CG" for-each-ref)" ] || fail "a start before main pushed: $(git -C "$CG" for-each-ref --format='%(refname)')"
git -C "$T/s" push -q "$CG" HEAD:refs/heads/main
step d next; [ "$RC" = 0 ] || fail "the first next after main ($RC)"; ID=$(nl | cut -f5); [ -n "$ID" ] || fail "the first save after main did not claim: $(nl)"; HD=$(head_)
step e next; grep -q '^end ' "$T/out" || fail "the other folder's next after main did not end: $(cat "$T/out")"
[ "$(head_)" = "$HD" ] && [ "$(nl | cut -f5)" = "$ID" ] || fail 'the other folder pushed to the notes after its claim was refused'
echo 'devagent-one-copy: ok'
