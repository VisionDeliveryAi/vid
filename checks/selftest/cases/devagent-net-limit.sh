#!/bin/sh
# Purpose: selftest case — every network call of DevAgent's scripts has a time limit and one more try, and the notes save never holds a
# step, on the fake gh and the fixture project, with a stand-in git and gh first on PATH that stall on a named call when told (once or
# always, a partial line first when told) or fail, and log each call. A conversation's take with the notes head's read stalled ends at
# once with its hand-back, its stderr naming the stop, the retry, the final stop and the save's cause, dm-report.txt the stop, two tries,
# and the pass's open ticket told the notes were not saved; the next step saves; a read stalled once, after a partial line, saves with
# the second try's output alone; with every call stalled start ends within the save's and the posts' budgets, its id on stdout; a stalled
# gh read fails next, saying so; a stalled comment is tried once; run.sh run's results-branch read, stalled, ends saying it; a local git
# call is not limited; an answered call returns at once under a long limit; check says gh and git missing off PATH; a failed main read
# is said; a named start's claim with its push stalled stops after one pair of tries and refuses; run.sh start does not wait on the
# notes save; a call that ignores TERM, under a newline IFS, is killed. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh, devagent/test-manager/run.sh, devagent/deployer/deploy.sh, devagent/net.sh — the scripts it runs or reads by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); DM=$RT/devagent/dev-manager/dm.sh; RUN=$RT/devagent/test-manager/run.sh
T=$(cd "$(mktemp -d)" && pwd -P); PS=''
# what the case started is stopped by its recorded pid alone, the stand-ins' stalls too
trap 'for p in $PS $(cat "$T/stalls" 2>/dev/null); do kill -9 "$p" 2>/dev/null || true; done; rm -rf "$T"' EXIT
HOME=$T/home; mkdir -p "$HOME"; export HOME
unset GIT_HTTP_LOW_SPEED_LIMIT GIT_HTTP_LOW_SPEED_TIME GIT_SSH_COMMAND GIT_SSH DM_NET DM_NET_MOVE DM_NET_LONG DM_SAVE DM_POST 2>/dev/null || true
. "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "devagent-net-limit: $*" >&2; for f in out err; do echo "--- $f" >&2; cat "$T/$f" >&2 2>/dev/null || true; done; exit 1; }
RG=$(command -v git)
git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base
git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main
gh_fake; sp_project; g() { gh "$@" > /dev/null; }
W=$T/work; S=$W/dev-setup.txt; H=$(printf %s "$SP_C" | cut -c1-12); CG=$T/code.git
# the stand-ins: stall.<git-sub|gh-kind> holds once, always or fail; match.git-<sub>, when there, the words a call must hold to stall
# (a detached save of an earlier scene's never takes the stall); partial: a line first; each call logged in glog
mkdir -p "$T/sb"
cat > "$T/sb/git" <<EOF
#!/bin/sh
s=''; x=''; for a in "\$@"; do if [ -n "\$x" ]; then x=''; continue; fi; case \$a in -C|-c) x=1 ;; -*) ;; *) s=\$a; break ;; esac; done
case \$s in ls-remote|fetch|clone|hash-object) echo "git \$s" >> "$T/glog" ;; push) echo "git push \$*" >> "$T/glog" ;; esac
F="$T/stall.git-\$s"; M="$T/match.git-\$s"
if [ -f "\$F" ] && { [ ! -f "\$M" ] || case "\$*" in *"\$(cat "\$M")"*) true ;; *) false ;; esac; }; then k=\$(cat "\$F"); [ "\$k" != once ] || rm -f "\$F"; [ "\$k" != fail ] || { echo 'fatal: unable to access the remote' >&2; exit 128; }
  [ ! -f "$T/partial" ] || echo partial; echo \$\$ >> "$T/stalls"; exec sleep "\${SB_SLEEP:-60}"; fi
exec "$RG" "\$@"
EOF
cat > "$T/sb/gh" <<EOF
#!/bin/sh
case \${1:-} in api) k=api ;; *) k="\${1:-}-\${2:-}" ;; esac; echo "gh \$k" >> "$T/glog"
F="$T/stall.gh-\$k"; if [ -f "\$F" ]; then [ "\$(cat "\$F")" != once ] || rm -f "\$F"; echo \$\$ >> "$T/stalls"; exec sleep 60; fi
exec "$T/bin/gh" "\$@"
EOF
chmod +x "$T/sb/git" "$T/sb/gh"; PATH=$T/sb:$PATH; export PATH
DM_NET=6; DM_NET_MOVE=6; export DM_NET DM_NET_MOVE
# tm <seconds> <command…>: the command in the background, out and err kept, stopped by its pid past the seconds (a failure); EL its seconds
tm() { L=$1; shift; s0=$(date +%s); "$@" > "$T/out" 2> "$T/err" & P=$!; PS="$PS $P"; n=0
  while kill -0 "$P" 2>/dev/null; do n=$((n + 1)); [ "$n" -lt $((L * 5)) ] || { kill -9 "$P" 2>/dev/null || true; fail "still waiting after $L s: $*"; }; sleep 0.2; done
  RC=0; wait "$P" || RC=$?; EL=$(($(date +%s) - s0)); }
cnt() { grep -c "^$1\$" "$T/glog" 2>/dev/null || true; }
ok() { grep -qF -- "$1" "$T/err" || fail "stderr lacks: $1"; }
step() { RC=0; sh "$DM" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "dm.sh $* ($RC)"; }
nbh() { git -C "$CG" rev-parse -q --verify refs/heads/vid-dev/notes 2>/dev/null || echo none; }
ncm() { n=0; for k in $(ls "$FAKEGH/issues/1/comments" 2>/dev/null); do head -n 1 "$FAKEGH/issues/1/comments/$k" | grep -q "^$1" && n=$((n + 1)); done; echo "$n"; }
agent() { mkdir -p "$W/clones/c$1"; printf 'ticket: 1\nrows: none\nthe job\n' > "$W/job"; step start test-author "$W/job" "$W/clones/c$1"; AID=$(sed -n 1p "$T/out"); echo "the hand-back $1" > "$W/agents/$AID/handback"; step done "$AID" 5; }
# a conversation, its open ticket #1, the notes saved once
printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 3600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$W" > "$T/note"
RC=0; sh "$DM" here "$T/note" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here ($RC)"; DM_WORK=$W; export DM_WORK
g issue create -R owner/code --title t1 --body x --label ticket
step next; grep -qx 'claim 1' "$T/out" || fail "next did not claim #1: $(cat "$T/out")"; [ "$(nbh)" != none ] || fail 'the first save made no notes'
# (a) take, the notes head's read stalled always
agent 1; : > "$T/glog"; echo always > "$T/stall.git-ls-remote"; tm 80 sh "$DM" take "$AID"
[ "$RC" = 0 ] && [ "$EL" -le 40 ] || fail "(a) take ($RC) in $EL s"
grep -qx 'the hand-back 1' "$T/out" || fail '(a) take did not print the hand-back'
ok 'git ls-remote gave no answer in 6 s; trying once more'; ok 'git ls-remote gave no answer in 6 s, twice: given up'; ok 'the notes were not saved: the notes head could not be read'
grep -q 'git ls-remote gave no answer in 6 s, twice: given up' "$W/dm-report.txt" || fail '(a) dm-report.txt lacks the stop'
[ "$(cnt 'git ls-remote')" = 2 ] || fail "(a) $(cnt 'git ls-remote') tries of the stalled read, not 2"
[ "$(ncm 'vid: notes not saved')" = 1 ] || fail "(a) the open ticket was told $(ncm 'vid: notes not saved') times, not once"
! grep -qF '.net.' "$T/out" || fail '(a) a stop line reached stdout'
# (b) the stall gone, the next step saves
rm -f "$T/stall.git-ls-remote"; echo 'a known limit' >> "$W/known-limits.txt"; B0=$(nbh); step next; [ "$(nbh)" != "$B0" ] || fail '(b) the next step did not save'
# (c) stalled once, a partial line first: the second try's output alone; the save is made
agent 2; echo 'another' >> "$W/known-limits.txt"; B0=$(nbh); : > "$T/glog"; echo once > "$T/stall.git-ls-remote"; : > "$T/partial"
tm 80 sh "$DM" take "$AID"; rm -f "$T/partial"
[ "$RC" = 0 ] || fail "(c) take ($RC)"; ok 'git ls-remote gave no answer in 6 s; trying once more'; ! grep -q 'twice' "$T/err" || fail '(c) a read that answered the second time was given up'
! grep -q 'not saved' "$T/err" || fail '(c) the save failed after a partial first try'; [ "$(nbh)" != "$B0" ] || fail '(c) the save was not made'
[ "$(cnt 'git ls-remote')" = 2 ] || fail "(c) $(cnt 'git ls-remote') tries, not 2"
# (d) every call stalled: start ends within the save's and the posts' budgets
for k in git-ls-remote git-fetch git-push gh-issue-view gh-issue-comment; do echo always > "$T/stall.$k"; done; echo more >> "$W/known-limits.txt"
mkdir -p "$W/clones/c4"; printf 'ticket: 1\nrows: none\nthe job\n' > "$W/job"
tm 80 env DM_NET=10 DM_SAVE=3 DM_POST=2 sh "$DM" start test-author "$W/job" "$W/clones/c4"
[ "$RC" = 0 ] && [ "$EL" -le 25 ] || fail "(d) start ($RC) in $EL s"; sed -n 1p "$T/out" | grep -q '^test-author-' || fail "(d) start's id is not on stdout: $(sed -n 1p "$T/out")"
ok 'ran out'; AID=$(sed -n 1p "$T/out"); rm -f "$T"/stall.*; echo 'the hand-back 4' > "$W/agents/$AID/handback"; step done "$AID" 1
# (e) a stalled gh read fails next, saying so
echo always > "$T/stall.gh-pr-list"; tm 80 sh "$DM" next; rm -f "$T/stall.gh-pr-list"
[ "$RC" != 0 ] && [ "$EL" -le 40 ] || fail "(e) next ($RC) in $EL s"; ok 'gh pr list gave no answer in 6 s, twice: given up'
# (f) a stalled comment is tried once
: > "$T/glog"; echo always > "$T/stall.gh-issue-comment"; tm 80 sh "$DM" mark 1 claimed; rm -f "$T/stall.gh-issue-comment"
[ "$RC" != 0 ] || fail '(f) the mark passed with its comment stalled'; [ "$(cnt 'gh issue-comment')" = 1 ] || fail "(f) $(cnt 'gh issue-comment') tries of the comment, not 1"
ok 'gh issue comment gave no answer in 6 s: not tried again, as it may have been posted'
# (g) run.sh's run, its results-branch read stalled: the run's result says the read gave no answer
rw() { PS="$PS $(cat "$1/pid" 2>/dev/null)"; n=0; until [ -s "$1/result" ]; do n=$((n + 1)); [ "$n" -lt 400 ] || fail "the run in $1 has no result after 80 s"; sleep 0.2; done; }
echo always > "$T/stall.git-ls-remote"; tm 80 sh "$RUN" start --setup "$S" --ask "pr-1-$H" --commit "$SP_C" --select ROW-001 --engines alpha
[ "$RC" = 0 ] || fail "(g) run.sh start ($RC)"; D=$(sed -n 1p "$T/out"); rw "$D"; rm -f "$T/stall.git-ls-remote"
grep -q 'could not be read' "$D/result" && grep -q 'gave no answer in 6 s, twice: given up' "$D/result" || fail "(g) the run's result does not say the read gave no answer: $(head -n 1 "$D/result")"
# (g') a push stalled once: the run is pushed, and its stderr says the stop
echo vid-results/pr-2 > "$T/match.git-push"; echo once > "$T/stall.git-push"; tm 80 sh "$RUN" run --setup "$S" --ask "pr-2-$H" --commit "$SP_C" --select ROW-001 --engines alpha; rm -f "$T/stall.git-push" "$T/match.git-push"
[ "$RC" = 0 ] || fail "(g') run.sh run with its push stalled once ($RC)"; ok 'git push gave no answer in 6 s; trying once more'
# (r) a push stalled always: two tries, then the run's result says it, no third
: > "$T/glog"; echo vid-results/pr-4 > "$T/match.git-push"; echo always > "$T/stall.git-push"; tm 80 sh "$RUN" run --setup "$S" --ask "pr-4-$H" --commit "$SP_C" --select ROW-001 --engines alpha; rm -f "$T/stall.git-push" "$T/match.git-push"
[ "$RC" != 0 ] && grep -q '^not pushed: .*gave no answer in 6 s, twice: given up' "$T/out" || fail "(r) run.sh run with its push stalled ($RC): $(head -n 1 "$T/out")"
[ "$(grep -c '^git push .*vid-results/pr-4' "$T/glog")" = 2 ] || fail "(r) $(grep -c '^git push .*vid-results/pr-4' "$T/glog") pushes of the report, not 2"
# (h) by reading: each script loads net.sh, which limits the four; no call goes round it; a local call is not limited
for f in dev-manager/dm.sh test-manager/run.sh deployer/deploy.sh; do grep -q '^\(TAB=[^;]*; \)*NETN=[a-z.]*; \. "\$[A-Z]*/\.\./net\.sh"$' "$RT/devagent/$f" || fail "(h) $f does not load net.sh"; done
B=$(grep -n '/dev/null *& *\($\|[^&]\)' "$RT/devagent/net.sh" "$RT/devagent/dev-manager/dm.sh" "$RT/devagent/test-manager/run.sh" "$RT/devagent/deployer/deploy.sh" || true)
[ -z "$B" ] || fail "(h) a process left running holds the caller's stderr (no 9>&-): $B"
for w in ls-remote fetch push clone; do grep -q "$w" "$RT/devagent/net.sh" || fail "(h) net.sh does not name $w"; done
B=$(grep -n 'command g\(it\|h\) ' "$RT/devagent/dev-manager/dm.sh" "$RT/devagent/test-manager/run.sh" "$RT/devagent/deployer/deploy.sh" || true); [ -z "$B" ] || fail "(h) a call round the limit: $B"
: > "$T/glog"; echo always > "$T/stall.git-hash-object"; s0=$(date +%s)
( NETN=t; . "$RT/devagent/net.sh"; DM_NET=1; SB_SLEEP=3; export SB_SLEEP; git hash-object --stdin < /dev/null > /dev/null ) 2> "$T/err" || true; rm -f "$T/stall.git-hash-object"
[ $(($(date +%s) - s0)) -ge 3 ] && [ "$(cnt 'git hash-object')" = 1 ] && ! grep -q 'gave no answer' "$T/err" || fail '(h) a local git call was limited'
# (k) 0.26.12.12.0 (PH-1): a call that ignores TERM is killed whatever IFS the loading script set (a newline alone, as ViD's github.sh sets it); NET_L, when set, is every call's limit
cat > "$T/deaf" <<EOF
#!/bin/sh
echo \$\$ >> "$T/stalls"; trap '' TERM; n=0; while [ "\$n" -lt 40 ]; do sleep 1; n=\$((n + 1)); done
EOF
s0=$(date +%s); RC=0; ( IFS='
'; NETN=t; . "$RT/devagent/net.sh"; DM_NET=60; NET_L=2; NET_R1=1; net_call 'the deaf call' short sh "$T/deaf" ) > "$T/out" 2> "$T/err" || RC=$?
[ "$RC" = 124 ] && [ $(($(date +%s) - s0)) -le 15 ] || fail "(k) a call that ignores TERM under a newline IFS: exit $RC after $(($(date +%s) - s0)) s"; ok 'the deaf call gave no answer in 2 s: given up'
! kill -0 "$(tail -n 1 "$T/stalls")" 2>/dev/null || fail '(k) the call that ignores TERM was left running'
# (i) a long limit, calls that answer: no wait added
agent 5; echo again >> "$W/known-limits.txt"; tm 80 env DM_NET=60 DM_NET_MOVE=60 sh "$DM" take "$AID"; [ "$RC" = 0 ] && [ "$EL" -lt 40 ] || fail "(i) take ($RC) in $EL s under a 60 s limit"
tm 80 env DM_NET=60 DM_NET_MOVE=60 sh "$DM" next; [ "$RC" = 0 ] && [ "$EL" -lt 40 ] || fail "(i) next ($RC) in $EL s under a 60 s limit"
# (j) check off PATH: gh and git both missing
mkdir -p "$T/np"; for d in /usr/bin /bin; do for f in "$d"/*; do b=${f##*/}; case $b in git|gh) continue ;; esac; [ -e "$T/np/$b" ] || ln -s "$f" "$T/np/$b"; done; done
RC=0; PATH=$T/np sh "$DM" check "$T/note" > "$T/out" 2>&1 || RC=$?; grep -qx 'missing: gh on the PATH' "$T/out" && grep -qx 'missing: git on the PATH' "$T/out" || fail "(j) check off PATH: $(cat "$T/out")"
# (l) the main read failing before the main mark: said
agent 6; rm -f "$W/clones/dm/.git/dm-main"; echo fail > "$T/stall.git-ls-remote"; tm 80 sh "$DM" take "$AID"; rm -f "$T/stall.git-ls-remote"
[ "$RC" = 0 ] || fail "(l) take ($RC)"; ok 'the code repository could not be read'
# (n) run.sh start does not wait on the notes save; the run is posted once the stall is gone
echo always > "$T/stall.git-ls-remote"; tm 80 sh "$RUN" start --setup "$S" --ask "pr-3-$H" --commit "$SP_C" --select ROW-001 --engines alpha
[ "$RC" = 0 ] && [ "$EL" -le 10 ] || fail "(n) run.sh start ($RC) in $EL s"; D=$(sed -n 1p "$T/out"); [ -d "$D" ] || fail "(n) start printed no run folder: $D"
PS="$PS $(cat "$D/pid")"; RC=0; sh "$RUN" wait "$D" > /dev/null 2>&1 || RC=$?; n=0; while [ "$RC" = 75 ] && [ "$n" -lt 5 ]; do RC=0; sh "$RUN" wait "$D" > /dev/null 2>&1 || RC=$?; n=$((n + 1)); done
rm -f "$T/stall.git-ls-remote"; sleep 1; step next; git -C "$CG" show "refs/heads/vid-dev/notes:runs.txt" 2>/dev/null | grep -q "^${D##*/}	" || fail "(n) the run is not in the notes after the stall"
# (s) another save holds the lock: the step ends within the save's budget, saying so, the lock kept
agent 7; sleep 300 & HP=$!; PS="$PS $HP"; mkdir "$W/.notes.lock"; echo "$HP" > "$W/.notes.lock/pid"; sh "$RUN" stamp "$HP" > "$W/.notes.lock/at"
echo held >> "$W/known-limits.txt"; tm 80 env DM_SAVE=3 sh "$DM" take "$AID"
[ "$RC" = 0 ] && [ "$EL" -le 20 ] || fail "(s) take ($RC) in $EL s with the lock held"; ok "the notes save was skipped: another save in this folder held the lock (pid $HP)"
[ "$(cat "$W/.notes.lock/pid" 2>/dev/null)" = "$HP" ] || fail '(s) the holder'"'"'s lock was not kept'; rm -rf "$W/.notes.lock"; kill "$HP" 2>/dev/null || true; wait "$HP" 2>/dev/null || true
# (t) the notes push stalled, git's words misleading: the cause said is the stop
agent 8; echo pushed >> "$W/known-limits.txt"; echo refs/heads/vid-dev/notes > "$T/match.git-push"; echo always > "$T/stall.git-push"
tm 80 sh "$DM" take "$AID"; rm -f "$T/stall.git-push" "$T/match.git-push"
[ "$RC" = 0 ] || fail "(t) take ($RC)"; ok 'the notes were not saved: git push gave no answer in 6 s, twice: given up'; [ -z "$(ls "$W"/clones/*/push.err "$W"/.notes.git/push.err 2>/dev/null)" ] || fail '(t) push.err was left'
# (p) check, gh auth status stalled: the stops on its stderr; (o) stopped, a read stalled once: the stop is said
echo always > "$T/stall.gh-auth-status"; tm 80 sh "$DM" check "$T/note"; rm -f "$T/stall.gh-auth-status"; ok 'gh auth status gave no answer in 6 s, twice: given up'
[ -z "$(ls "$W"/.net.* 2>/dev/null)" ] || fail '(p) a stop file was left in the work folder'
echo once > "$T/stall.gh-issue-list"; tm 80 sh "$DM" stopped "the user's stop"; rm -f "$T/stall.gh-issue-list"
[ "$RC" = 0 ] && grep -q 'the stop is said' "$T/out" || fail "(o) stopped with a read answered on its second try ($RC)"
# (u) stopped, the main read failing: the stopped report not pushed, said, and stopped fails
rm -f "$W/clones/dm/.git/dm-main"; echo fail > "$T/stall.git-ls-remote"; tm 80 sh "$DM" stopped 'the time limit: 3600s'; rm -f "$T/stall.git-ls-remote"
[ "$RC" != 0 ] || fail '(u) stopped passed with the main read failing'; ok 'the stopped report was not pushed: the code repository could not be read'
grep -q 'the stopped report was not pushed: the code repository could not be read' "$W/dm-report.txt" || fail '(u) dm-report.txt lacks it'
# (m) a named start's claim, its push stalled: one pair of tries, then refused
printf '#!/bin/sh\necho stub\n' > "$T/bin/docker"; chmod +x "$T/bin/docker"
printf '#!/bin/sh\ncase "$1 ${2:-}" in '"'"'auth --help'"'"') printf "Commands:\\n  status [options]  Show authentication status\\n"; exit 0 ;; '"'"'auth status'"'"') echo "{\\"loggedIn\\": true}"; exit 0 ;; esac\nexit 1\n' > "$T/bin/claude"; chmod +x "$T/bin/claude"
printf 'vid: registry\nlabels-prefix: \ndevagent-form: 1\ndevagent: toy-a | token: toy-a | engineer: ann | time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit: 500\n' > "$T/reg"
g issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label registry
mkdir -p "$T/wn"; : > "$T/glog"; echo vid-dev/notes-toy-a > "$T/match.git-push"; echo always > "$T/stall.git-push"
( cd "$T/wn" && unset DM_WORK && exec sh "$DM" here owner/code toy-a ) > "$T/out" 2> "$T/err" & P=$!; PS="$PS $P"; n=0
while kill -0 "$P" 2>/dev/null; do n=$((n + 1)); [ "$n" -lt 400 ] || { kill -9 "$P" 2>/dev/null || true; fail '(m) a named here with its push stalled was still waiting after 80 s'; }; sleep 0.2; done
RC=0; wait "$P" || RC=$?; rm -f "$T/stall.git-push" "$T/match.git-push"
[ "$RC" != 0 ] || fail '(m) here passed with its claim push stalled'; ok 'git push gave no answer in 6 s, twice: given up'
[ "$(grep -c '^git push .*vid-dev/notes-toy-a' "$T/glog")" = 2 ] || fail "(m) $(grep -c '^git push .*vid-dev/notes-toy-a' "$T/glog") pushes of the claim, not 2"
echo 'devagent-net-limit: ok'
