#!/bin/sh
# Purpose: selftest case — PARALLEL-DEVAGENTS §3, the start from a repository and a name (dm.sh check|up|here <owner/repo> <name>), on the
# fake gh, a claude stub and a docker stub, on short times. A job-note loop reads its time limit at every tick, as before. A name whose
# token holds no letter or digit is refused. With no registry issue next reads `wait registry`, and so does next --wait at its end; with one
# that does not hold the name, too, and the issue, found once by a complete list, is read by its number after; with the name, the kept note
# dm-note.txt is written from the manifest and the declaration posted once; a limit changed in the body reaches the kept note at the next
# next; a model changed while a builder runs leaves that builder running; a loop's time-limit lowered below its elapsed time leaves it
# running, and a name the registry drops ends it with its words; a retiring name lists only its own marked issues, claims nothing, does not
# sign off while one is open (its claim an open ticket's 101st comment too), a helper runs or 1000 open issues or more stand, more than its
# list reads, then posts `vid: retired <token>` once and ends, a loop too; a job-note start claims as before with no registry issue, and
# ends with its words once one exists, a loop too; a registry issue behind 201 newer open issues is found, and a retiring name's own ticket
# behind them listed; a declaration that is the registry issue's 101st comment is read; devagent-form 3, above its own, refuses the start; a non-ASCII name
# gives dm.sh lib.sh's token under LC_ALL=C and a UTF-8 locale alike (77 with none); a name holding a backslash finds its manifest. Skips where devagent/ is absent. Env: CHECKS.
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); HOME=$T/home; mkdir -p "$HOME"; export HOME
# the loops and agents this case started, stopped by their recorded pids alone
trap 'for p in $(cat "$T"/w*/dm-loop.pid "$T"/w*/agents/*/pid 2>/dev/null | grep -E "^[0-9]+$"); do kill -TERM "$p" 2>/dev/null || true; done; rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-named-start: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; g() { gh "$@" > /dev/null; }
cat > "$T/bin/claude" <<'C'
#!/bin/sh
case "$1 ${2:-}" in 'auth --help') printf 'Commands:\n  status [options]  Show authentication status\n'; exit 0 ;; 'auth status') echo '{"loggedIn": true}'; exit 0 ;; esac
printf '{"type":"system","subtype":"init","model":"%s"}\n' "${FC_MODEL:-claude-toy-1}"
[ "${FC_MODE:-}" = hang ] && exec sleep 300
printf '{"type":"result","subtype":"success","is_error":false,"duration_ms":1000,"num_turns":1,"result":"done"}\n'
C
printf '#!/bin/sh\necho stub\n' > "$T/bin/docker"; chmod +x "$T/bin/claude" "$T/bin/docker"
DM_TICK=1; DM_IDLE=600; DM_FIRST=5; DM_WAIT=2; DM_SELFTEST_NEXT=2; export DM_TICK DM_IDLE DM_FIRST DM_WAIT DM_SELFTEST_NEXT
cm() { printf '%s\n' "$2" > "$T/c"; g issue comment "$1" -R owner/code --body-file "$T/c"; }
heads() { for k in $(ls "$T/gh/issues/$1/comments" 2>/dev/null | sort -n); do head -n 1 "$T/gh/issues/$1/comments/$k"; done; }
cnt() { heads "$1" | grep -cxF "$2" || true; }
nx() { RC=0; (cd "$T/w$1" && DM_WORK=$T/w$1 sh "$DM" next ${2:-}) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next in $1's folder failed ($RC)"; }
kv() { sed -n "s/^$2: *//p" "$T/w$1/dm-note.txt" 2>/dev/null | head -n 1; }
lim='time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit'
# reg <form> <line>…: the registry issue's body, as ViD's round writes it
reg() { f=$1; shift; printf 'vid: registry\nlabels-prefix: vid:\ndevagent-form: %s\n' "$f" > "$T/reg"; for l in "$@"; do printf 'devagent: %s\n' "$l" >> "$T/reg"; done; }
LS="Toy S | token: toy-s | engineer: cy | stage | $lim: 500"
gone() { n=0; while kill -0 "$1" 2>/dev/null && [ "$n" -lt 15 ]; do sleep 1; n=$((n + 1)); done; ! kill -0 "$1" 2>/dev/null; }
# a job-note loop reads its time limit at every tick, as before: lowered in its kept note below its elapsed time, it stops
mkdir -p "$T/wl"; printf 'repo: owner/code\nlabels-prefix: vid:\nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: command\n' "$T/wl" > "$T/nl"
RC=0; (cd "$T/wl" && sh "$DM" up "$T/nl") > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "up with a job note failed ($RC)"; LP=$(sed -n 1p "$T/wl/dm-loop.pid")
sleep 3; sed 's/^time-limit: 600$/time-limit: 1/' "$T/wl/dm-note.txt" > "$T/nl2"; cat "$T/nl2" > "$T/wl/dm-note.txt"
gone "$LP" && grep -q 'the loop stopped: the time limit: 1s' "$T/wl/dm-report.txt" || fail "a job-note loop whose kept note's time-limit was lowered runs on: $(cat "$T/wl/dm-report.txt" 2>/dev/null)"
# a job-note start, nameless, with no registry issue: as before
g issue create -R owner/code --title t1 --body x --label vid:ticket
mkdir -p "$T/wj" "$T/wk"; printf 'repo: owner/code\nlabels-prefix: vid:\nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$T/wj" > "$T/nj"
(cd "$T/wj" && sh "$DM" here "$T/nj") > "$T/out" 2>&1 || fail 'here with a job note failed'
nx j; [ "$(cat "$T/out")" = 'claim 1' ] || fail 'a job-note start with no registry issue does not claim as before'
# a named start with no registry issue: it waits, next --wait too
mkdir -p "$T/wa"; RC=0; (cd "$T/wa" && sh "$DM" here owner/code toy-a) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here owner/code toy-a failed ($RC): no named start"
nx a; [ "$(cat "$T/out")" = 'wait registry' ] || fail 'a named start with no registry issue does not read wait registry'
# a name whose token holds no letter or digit is refused: `-` is no one's
mkdir -p "$T/wx"; RC=0; (cd "$T/wx" && sh "$DM" here owner/code -) > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] && grep -q 'gives no token' "$T/out" && [ ! -f "$T/wx/dm-note.txt" ] || fail "the name - was not refused ($RC)"
s=$(date +%s); nx a --wait; [ "$(cat "$T/out")" = 'wait registry' ] && [ $(($(date +%s) - s)) -ge 2 ] || fail 'next --wait did not wait for the registry issue'
# the registry issue, #2, without toy-a: it still waits; found once, it is read by its number after
reg 1 "$LS"; g issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label vid:registry
ls0() { grep -c '^gh api repos/owner/code/issues?state=open&per_page=100 ' "$T/gh/log" || true; }
l0=$(ls0); nx a; [ "$(cat "$T/out")" = 'wait registry' ] || fail 'a registry issue without the name does not read wait registry'
nx a; [ "$(ls0)" = $((l0 + 1)) ] || fail "the registry issue was listed $(( $(ls0) - l0 )) times in two nexts, not found once"
grep -q '^gh issue view 2 ' "$T/gh/log" || fail 'the registry issue is not read by its number'
# a job-note start where a registry issue exists ends, with its words, a loop too
W='this project has a DevAgent registry: start with owner/code <name>'
nx j; [ "$(cat "$T/out")" = "end $W" ] || fail 'a job-note start beside a registry issue does not end with its words'
sed -e "s|$T/wj|$T/wk|" -e 's/^agents: .*/agents: command/' "$T/nj" > "$T/nk"; RC=0; (cd "$T/wk" && sh "$DM" loop "$T/nk") > "$T/out" 2>&1 || RC=$?
grep -qF "the loop stopped: $W" "$T/wk/dm-report.txt" 2>/dev/null || fail "a job-note loop beside a registry issue did not end with its words ($RC)"
# with the name: the kept note from the manifest, the declaration once
reg 1 "toy-a | token: toy-a | engineer: ann | $lim: 500" "$LS" "toy-c | token: toy-c | engineer: cal | retiring | $lim: 500" "toy-d | token: toy-d | engineer: dee | time-limit: 600 | agent-time-limit: 10800 | agent-turn-limit: 500" \
  "toy-m | token: toy-m | engineer: mo | $lim: 500 | model: claude-toy-1"; g issue edit 2 -R owner/code --body-file "$T/reg"
nx a; [ "$(cat "$T/out")" = "$(printf 'none\nunlabelled 1')" ] || fail "toy-a's first next with its manifest: $(cat "$T/out")"   # FP-P4 §9: #1, an open ticket with no DevAgent's label and no mark
[ "$(kv a name)" = toy-a ] && [ "$(kv a token)" = toy-a ] && [ "$(kv a repo)" = owner/code ] && [ "$(kv a work)" = "$T/wa" ] && [ "$(kv a engineer)" = ann ] && [ "$(kv a agent-turn-limit)" = 500 ] && [ "$(kv a labels-prefix)" = vid: ] && [ "$(kv a agents)" = conversation ] || fail "the kept note is not the manifest's: $(cat "$T/wa/dm-note.txt")"
nx a; [ "$(cnt 2 'vid: devagent toy-a | engineer: ann')" = 1 ] || fail "toy-a's declaration is posted $(cnt 2 'vid: devagent toy-a | engineer: ann') times"
reg 1 "toy-a | token: toy-a | engineer: ann | $lim: 300" "$LS" "toy-c | token: toy-c | engineer: cal | retiring | $lim: 500" "toy-d | token: toy-d | engineer: dee | time-limit: 600 | agent-time-limit: 10800 | agent-turn-limit: 500" \
  "toy-m | token: toy-m | engineer: mo | $lim: 500 | model: claude-toy-1"; g issue edit 2 -R owner/code --body-file "$T/reg"
nx a; [ "$(kv a agent-turn-limit)" = 300 ] || fail 'a limit changed in the body did not reach the kept note at the next next'
# a model changed in the body while a builder runs leaves that builder running
mkdir -p "$T/wm/clones/builder-5-1"; echo 'agents: command' > "$T/wm/dm-note.txt"; (cd "$T/wm" && sh "$DM" check owner/code toy-m) > "$T/out" 2>&1 || fail "check owner/code toy-m: $(cat "$T/out")"; nx m
printf 'ticket: 5\nrows: none\nthe job\n' > "$T/wm/job"; RC=0; (cd "$T/wm" && DM_WORK=$T/wm DM_AGENT_CLAUDE=$T/bin/claude FC_MODEL=claude-toy-1 FC_MODE=hang sh "$DM" start builder "$T/wm/job" "$T/wm/clones/builder-5-1") > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] || fail "the builder did not start ($RC)"; B=$(grep "^builder-" "$T/out")
sed 's/model: claude-toy-1/model: claude-toy-2/' "$T/reg" > "$T/reg2"; g issue edit 2 -R owner/code --body-file "$T/reg2"; nx m; [ "$(kv m model)" = claude-toy-2 ] || fail 'the model changed in the body did not reach the kept note'
RC=0; (cd "$T/wm" && DM_WORK=$T/wm sh "$DM" wait "$B") > "$T/out" 2>&1 || RC=$?; [ "$RC" = 75 ] && [ "$(cat "$T/out")" = running ] || fail "a model changed in the body stopped the builder that runs ($RC)"
(cd "$T/wm" && DM_WORK=$T/wm sh "$DM" stop "$B") > /dev/null 2>&1 || true; g issue edit 2 -R owner/code --body-file "$T/reg"
# a loop: its time-limit lowered below its elapsed time leaves it running; the name dropped ends it with its words
mkdir -p "$T/wd"; RC=0; (cd "$T/wd" && sh "$DM" up owner/code toy-d) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "up owner/code toy-d failed ($RC)"
LP=$(sed -n 1p "$T/wd/dm-loop.pid"); n=0; while [ "$(kv d engineer)" != dee ] && [ "$n" -lt 15 ]; do sleep 1; n=$((n + 1)); done; [ "$(kv d engineer)" = dee ] && [ "$(kv d agents)" = command ] || fail "the loop's kept note: $(cat "$T/wd/dm-note.txt")"
sleep 2; sed 's/toy-d | token: toy-d | engineer: dee | time-limit: 600/toy-d | token: toy-d | engineer: dee | time-limit: 1/' "$T/reg" > "$T/reg2"; g issue edit 2 -R owner/code --body-file "$T/reg2"; sleep 4
kill -0 "$LP" 2>/dev/null && ! grep -q 'time limit' "$T/wd/dm-report.txt" 2>/dev/null || fail 'a time-limit lowered in the body stopped the loop that runs'
grep -v '^devagent: toy-d ' "$T/reg2" > "$T/reg3"; g issue edit 2 -R owner/code --body-file "$T/reg3"; gone "$LP" || fail 'the loop runs on after the registry dropped its name'
grep -q 'the loop stopped: the registry no longer holds toy-d$' "$T/wd/dm-report.txt" || fail "the loop's stop does not say the registry no longer holds it: $(cat "$T/wd/dm-report.txt")"
# retiring: only its own marked issues, no claim, no sign-off while one is open or a helper runs; then `vid: retired <token>` once, and it ends
g issue create -R owner/code --title t3 --body x --label vid:ticket,vid:dev-toy-a; g issue create -R owner/code --title t4 --body x --label vid:ticket,vid:dev-toy-b; cm 4 'vid: claimed toy-a'
sed 's/^devagent: toy-a | token: toy-a | engineer: ann |/devagent: toy-a | token: toy-a | engineer: ann | retiring |/' "$T/reg3" > "$T/reg4"; g issue edit 2 -R owner/code --body-file "$T/reg4"
nx a; [ "$(cat "$T/out")" = 'work 4' ] || fail "a retiring DevAgent's next: $(cat "$T/out")"
RC=0; (cd "$T/wa" && DM_WORK=$T/wa sh "$DM" mark 3 claimed) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q retiring "$T/out" && [ -z "$(heads 3)" ] || fail "a retiring DevAgent's claim was not refused ($RC)"
[ "$(cnt 2 'vid: retired toy-a')" = 0 ] || fail 'a retiring DevAgent holding a claimed ticket signed off'
g issue close 4 -R owner/code; mkdir -p "$T/wa/clones/test-author-9-1"; printf 'ticket: 9\nrows: none\nthe job\n' > "$T/wa/job"
(cd "$T/wa" && DM_WORK=$T/wa sh "$DM" start test-author "$T/wa/job" "$T/wa/clones/test-author-9-1") > "$T/out" 2>&1 || fail 'a helper did not start'; H=$(head -n 1 "$T/out")
nx a; [ "$(cnt 2 'vid: retired toy-a')" = 0 ] || fail 'a retiring DevAgent signed off while a helper of its pass runs'
(cd "$T/wa" && DM_WORK=$T/wa sh "$DM" done "$H" 3) > /dev/null 2>&1 || fail 'done failed'
nx a; grep -q '^end toy-a is retired' "$T/out" && [ "$(cnt 2 'vid: retired toy-a')" = 1 ] || fail "the sign-off: $(cat "$T/out"), $(cnt 2 'vid: retired toy-a') retired comments"
nx a; grep -q '^end ' "$T/out" && [ "$(cnt 2 'vid: retired toy-a')" = 1 ] || fail 'the sign-off was posted twice'
mkdir -p "$T/wc"; RC=0; (cd "$T/wc" && sh "$DM" up owner/code toy-c) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "up owner/code toy-c failed ($RC)"
LP=$(sed -n 1p "$T/wc/dm-loop.pid"); gone "$LP" || fail 'a retiring loop with nothing of its own runs on'
grep -q 'the loop stopped: toy-c is retired' "$T/wc/dm-report.txt" && [ "$(cnt 2 'vid: retired toy-c')" = 1 ] || fail "the retiring loop's sign-off: $(cat "$T/wc/dm-report.txt" 2>/dev/null)"
# a retiring DevAgent whose claim is an open ticket's 101st comment does not sign off: before it signs off, it reads each ticket's comments whole
g issue create -R owner/code --title t-r --body x --label vid:ticket; QR=$(cat "$T/gh/next")
c=0; while [ "$c" -lt 100 ]; do c=$((c + 1)); printf 'a note\n' > "$T/gh/issues/$QR/comments/$c"; done; printf 'vid: claimed toy-r\nby: DM\n' > "$T/gh/issues/$QR/comments/101"
{ cat "$T/reg4"; echo "devagent: toy-r | token: toy-r | engineer: rae | retiring | $lim: 500"; } > "$T/regr"; g issue edit 2 -R owner/code --body-file "$T/regr"
mkdir -p "$T/wr"; (cd "$T/wr" && sh "$DM" here owner/code toy-r) > /dev/null 2>&1 || fail 'here owner/code toy-r failed'; nx r
[ "$(cnt 2 'vid: retired toy-r')" = 0 ] && ! grep -q '^end ' "$T/out" || fail "a retiring DevAgent whose claim is a ticket's 101st comment signed off: $(cat "$T/out")"
g issue close "$QR" -R owner/code
# toy-h's claimed ticket, then 201 newer open issues
g issue create -R owner/code --title t-h --body x --label vid:ticket; QH=$(cat "$T/gh/next"); cm "$QH" 'vid: claimed toy-h'
# a registry issue behind 201 newer open issues is found, by the named start and by the job-note start's look
k=$(cat "$T/gh/next"); i=0; while [ "$i" -lt 201 ]; do k=$((k + 1)); i=$((i + 1)); mkdir -p "$T/gh/issues/$k/comments"; printf x > "$T/gh/issues/$k/body"; printf 'n%s' "$k" > "$T/gh/issues/$k/title"; echo OPEN > "$T/gh/issues/$k/state"; done; echo "$k" > "$T/gh/next"
{ cat "$T/reg4"; echo "devagent: toy-f | token: toy-f | engineer: fay | $lim: 500"; echo "devagent: toy-g | token: toy-g | engineer: gus | $lim: 500"; echo "devagent: toy-h | token: toy-h | engineer: hal | retiring | $lim: 500"; } > "$T/reg5"; g issue edit 2 -R owner/code --body-file "$T/reg5"
mkdir -p "$T/wf"; (cd "$T/wf" && sh "$DM" here owner/code toy-f) > /dev/null 2>&1 || fail 'here owner/code toy-f failed'; nx f
[ "$(cnt 2 'vid: devagent toy-f | engineer: fay')" = 1 ] || fail 'a registry issue behind 201 newer open issues was not found'
# next reads the 1000 newest open issues: a retiring DevAgent's own ticket behind 201 newer ones is listed
mkdir -p "$T/wh"; (cd "$T/wh" && sh "$DM" here owner/code toy-h) > /dev/null 2>&1 || fail 'here owner/code toy-h failed'; nx h
[ "$(cat "$T/out")" = "work $QH" ] && [ "$(cnt 2 'vid: retired toy-h')" = 0 ] || fail "a retiring DevAgent's own ticket behind 201 newer open issues is not listed: $(cat "$T/out")"
# a retiring name does not sign off while next's list is full, 1000 open issues or more: an issue past them may hold its mark
g issue close "$QH" -R owner/code; k0=$k; i=0; while [ "$i" -lt 800 ]; do k=$((k + 1)); i=$((i + 1)); mkdir -p "$T/gh/issues/$k/comments"; printf x > "$T/gh/issues/$k/body"; printf 'n%s' "$k" > "$T/gh/issues/$k/title"; echo OPEN > "$T/gh/issues/$k/state"; done; echo "$k" > "$T/gh/next"
nx h; [ "$(cat "$T/out")" = none ] && [ "$(cnt 2 'vid: retired toy-h')" = 0 ] || fail 'a retiring DevAgent signed off with 1000 open issues or more, more than its list reads'
nx j; [ "$(cat "$T/out")" = "end $W" ] || fail 'a job-note start misses a registry issue behind 1000 newer open issues'
# under 1000 open issues, none its own, it signs off
i=$k0; while [ "$i" -lt "$k" ]; do i=$((i + 1)); echo CLOSED > "$T/gh/issues/$i/state"; done
nx h; grep -q '^end toy-h is retired' "$T/out" && [ "$(cnt 2 'vid: retired toy-h')" = 1 ] || fail "a retiring DevAgent with nothing of its own under 1000 open issues did not sign off: $(cat "$T/out")"
# a declaration that is the registry issue's 101st comment is read
c=$(ls "$T/gh/issues/2/comments" | wc -l | tr -d ' '); while [ "$c" -lt 100 ]; do c=$((c + 1)); printf 'a note\n' > "$T/gh/issues/2/comments/$c"; done
mkdir -p "$T/wg"; (cd "$T/wg" && sh "$DM" here owner/code toy-g) > /dev/null 2>&1 || fail 'here owner/code toy-g failed'; nx g
[ "$(head -n 1 "$T/gh/issues/2/comments/101")" = 'vid: devagent toy-g | engineer: gus' ] || fail 'the declaration is not the 101st comment'
nx g; [ "$(cnt 2 'vid: devagent toy-g | engineer: gus')" = 1 ] || fail 'a declaration that is the 101st comment was not read: it was posted again'
# PD §0: a name holding a backslash, ops\night, finds its manifest: its kept note holds the name as written, and it declares once
BN='ops\night'; { cat "$T/reg5"; printf 'devagent: %s | token: ops-night | engineer: oz | %s: 500\n' "$BN" "$lim"; } > "$T/reg8"; g issue edit 2 -R owner/code --body-file "$T/reg8"
mkdir -p "$T/wb"; (cd "$T/wb" && sh "$DM" here owner/code "$BN") > "$T/out" 2>&1 || fail "here owner/code with the name holding a backslash failed"; nx b
case $(head -n 1 "$T/out") in stop*|end*|wait*) fail "dm.sh's next for the name holding a backslash does not find its manifest: $(cat "$T/out")" ;; esac
[ "$(kv b name)" = "$BN" ] && [ "$(kv b token)" = ops-night ] && [ "$(kv b engineer)" = oz ] || fail "the kept note of the name holding a backslash is not its manifest's"
nx b; [ "$(cnt 2 'vid: devagent ops-night | engineer: oz')" = 1 ] || fail "the declaration of the name holding a backslash is posted $(cnt 2 'vid: devagent ops-night | engineer: oz') times"
# devagent-form 3: the start refused, naming the form
sed 's/^devagent-form: 1$/devagent-form: 3/' "$T/reg5" > "$T/reg6"; g issue edit 2 -R owner/code --body-file "$T/reg6"
RC=0; (cd "$T/wg" && sh "$DM" check owner/code toy-g) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q '^missing: .*devagent-form 3' "$T/out" || fail "check did not refuse devagent-form 3 ($RC)"
nx g; grep -q '^stop .*devagent-form 3' "$T/out" || fail "next did not stop at devagent-form 3: $(cat "$T/out")"
# PD §0, the master's ruling: a non-ASCII name's token, dm.sh's and lib.sh's alike, the same under LC_ALL=C and a UTF-8 locale
U=$(locale -a 2>/dev/null | grep -ixE '(en_US|C)\.utf-?8' | head -n 1 || true)
[ -n "$U" ] || { echo 'devagent-named-start: no UTF-8 locale (en_US.UTF-8 or C.UTF-8) on this machine to start a name under'; exit 77; }
lt() { (HERE=$CHECKS; . "$CHECKS/lib.sh"; LC_ALL=$1; export LC_ALL; dtoken "$2"); }
ZN='Zoë Ünit'; ZT=$(lt C "$ZN"); [ "$ZT" = "$(lt "$U" "$ZN")" ] || fail "lib.sh's token of $ZN is $ZT under LC_ALL=C but $(lt "$U" "$ZN") under $U"
{ cat "$T/reg5"; echo "devagent: $ZN | token: $ZT | engineer: zed | $lim: 500"; } > "$T/reg7"; g issue edit 2 -R owner/code --body-file "$T/reg7"
i=0; for L in C "$U"; do i=$((i + 1)); mkdir -p "$T/wz$i"; set --; [ "$i" = 1 ] || set -- 'the first folder is gone'
  (cd "$T/wz$i" && LC_ALL=$L sh "$DM" here owner/code "$ZN" "$@") > "$T/out" 2>&1 || fail "here owner/code '$ZN' under $L failed"
  RC=0; (cd "$T/wz$i" && LC_ALL=$L DM_WORK=$T/wz$i sh "$DM" next) > "$T/out" 2>&1 || RC=$?
  case $RC:$(head -n 1 "$T/out") in 0:stop*|0:end*|0:wait*|[!0]*) fail "under $L, dm.sh's next for '$ZN' ($RC): $(cat "$T/out")" ;; esac
  [ "$(kv z$i token)" = "$ZT" ] || fail "under $L dm.sh gives '$ZN' the token $(kv z$i token), lib.sh $ZT"; done
[ "$(cnt 2 "vid: devagent $ZT | engineer: zed")" = 1 ] || fail "the declaration of '$ZN' is posted $(cnt 2 "vid: devagent $ZT | engineer: zed") times under its two starts"
exit 0
