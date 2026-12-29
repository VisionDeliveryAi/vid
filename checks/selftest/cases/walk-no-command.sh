#!/bin/sh
# Purpose: selftest case — the walk without a signed-in `claude` (AUTO-START-SPEC R7a, R7b), walk.sh start on the writer's toy, stage 1's walk due. No `claude` on
# the PATH, also when CLAUDE_CODE_EXECPATH names one; one not signed in; one whose sign-in answer never comes: no walker and never `started`, but `helper <folder>`; with no answer at
# the staging's address, that read, as today. A helper's walk lost twice: `not-done no signed-in claude command on this computer`, the owner's question with `again` and, theirs
# alone, `close without the walk`, which records the limit so that the walk is owed no more; again gives a new brief. Signed in, the walker runs, asked `auth status` once and no
# sign-in ever. A command that dies within two seconds: no `started`, its error's first line, exit 1, and its walk is read as refused, as today; close.sh walk says so. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_WALKER CLAUDE_CODE_EXECPATH 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home XDG_CONFIG_HOME=$T/config CLAUDE_CONFIG_DIR=$T/claude; export HOME XDG_CONFIG_HOME CLAUDE_CONFIG_DIR; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "walk-no-command: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; WS=$CHECKS/walk.sh; QS=$CHECKS/queue.sh; mkdir -p .vid/round .vid/decide design/screens "$T/wk"; VID_WALK_TMP=$T/wk; export VID_WALK_TMP
wk() { RC=0; sh "$WS" "$@" > "$T/out" 2>&1 || RC=$?; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }
qn() { sh "$QS" sync > /dev/null 2>&1; sed -n "s/^- \(Q[0-9]*\) · .*$1.*/\1/p" .vid/RUN-STATE.md | head -n 1; }
echo '<html>the saved search canvas</html>' > 'design/screens/S01 Subscribe.dc.html'
X=$(git --git-dir="$T/code.git" rev-parse main); K=.vid/decide/stage/1/1; mkdir -p "$K/cs" "$K/d1"
printf 'issue\t9\ncommit\t%s\nasked\t2026-11-09T11:00:00Z\n' "$X" > "$K/ask"; echo "$X" > "$K/commit"; : > "$K/named"; : > "$K/passed"; printf 'issue\t50\ncommit\t%s\nasked\t2026-11-09T12:00:00Z\n' "$X" > "$K/cs/ask"; : > "$K/cs/passed"; : > "$K/cs/issue-closed"
printf 'd1\tpassed\t1\nstaging\thttp://127.0.0.1:5001\n' > "$K/d1/read"; printf '#!/bin/sh\nprintf 200\n' > "$T/bin/curl"; chmod +x "$T/bin/curl"
# a PATH with no `claude`; put <AUTH> <WALK>: a stand-in `claude`, what it does at `auth status` and as a walker
mkdir -p "$T/sys" "$T/cl"; for f in /usr/bin/* /bin/* /usr/sbin/* /sbin/*; do case ${f##*/} in claude|curl) ;; *) [ -e "$T/sys/${f##*/}" ] || ln -s "$f" "$T/sys/${f##*/}" ;; esac; done
J=$(command -v jq || :); [ -z "$J" ] || [ -e "$T/sys/jq" ] || ln -s "$J" "$T/sys/jq"; PATH=$T/bin:$T/cl:$T/sys; export PATH; ! command -v claude > /dev/null 2>&1 || fail 'the PATH still has a claude'
put() { printf '#!/bin/sh\necho "$HOME $XDG_CONFIG_HOME $CLAUDE_CONFIG_DIR | $1 $2" >> "%s"\ncase "$1 $2" in "auth status") %s ;; -p*) %s ;; *) exit 9 ;; esac\n' "$T/ran" "$1" "$2" > "$3"; chmod +x "$3"; }
start() { : > "$T/ran"; wk brief --stage 1; [ "$RC" = 0 ] || fail 'no brief'; wk start --stage 1; }
afresh() { rm -rf "$K/w1"; }
WHY='no signed-in claude command on this computer'
# byhelper <what>: no walker, never started, a helper asked for
byhelper() { [ "$RC" = 0 ] || fail "$1: exit $RC"; B=$(cat "$K/w1/${2:-1}/folder"); [ "$(cat "$T/out")" = "helper $B" ] || fail "$1: not a helper alone"; [ "$(cat "$K/w1/${2:-1}/pid")" = helper ] && [ ! -f "$K/w1/${2:-1}/read" ] || fail "$1: its record"; ! grep -q '| -p' "$T/ran" || fail "$1: a walker ran"; }
# lost <start>: the helper's three hours over, no walk.txt
lost() { echo $(($(date +%s) - 10900)) > "$K/w1/$1/lstart"; wk pending; ok '^walk-read 1$'; wk read --stage 1; }
# no command, the app's own copy named or not
start; byhelper 'no claude'; afresh; put 'exit 0' 'sleep 9' "$T/app claude"; CLAUDE_CODE_EXECPATH=$T/app\ claude; export CLAUDE_CODE_EXECPATH; start; byhelper "the app's copy alone"; unset CLAUDE_CODE_EXECPATH; afresh
# not signed in; an answer that never comes
put 'echo "{ \"loggedIn\": false }"; exit 1' 'sleep 9' "$T/cl/claude"; start; byhelper 'not signed in'; afresh
put 'sleep 300' 'sleep 9' "$T/cl/claude"; DM_NET=2; export DM_NET; s=$(date +%s); start; byhelper 'an answer that never comes'; [ $(($(date +%s) - s)) -lt 60 ] || fail 'the answer was waited for past its limit'; unset DM_NET; afresh; rm -f "$T/cl/claude"
# no answer at the address: that read, as on any computer
printf '#!/bin/sh\nprintf 000; exit 7\n' > "$T/bin/curl"; start; [ "$RC" = 1 ] || fail 'no answer at the address'; ok '^w1 not-done http://127.0.0.1:5001 does not answer$'; printf '#!/bin/sh\nprintf 200\n' > "$T/bin/curl"; afresh; rm -f .vid/decide/queue/answers
# lost twice: the owner's question, again, and close without the walk, theirs alone
twice() { start; byhelper 'the first helper' "$1"; lost "$1"; ok '^w1 refused no walk.txt$'; ! grep -q '^walk-item' "$T/out" || fail 'a first lost helper asks the owner'; wk owed; ok '^walk 1$'; start; byhelper 'the second helper' "$2"; lost "$2"; ok "^w1 not-done $WHY; the walk was refused twice: no walk.txt\$"; ok "^walk-item 1 not done — $WHY; "
  wk owed; ! grep -q '^walk 1' "$T/out" || fail 'the walk is due with no answer of the owner'; wk pending; ! grep -q '^walk-read' "$T/out" || fail 'a start with a read is read again'; Q1=$(qn "the walk W1 of stage-1: not done — $WHY; the walk was refused twice: no walk.txt"); [ -n "$Q1" ] || fail "no question: $(grep '^- Q' .vid/RUN-STATE.md)"; }
twice 1 2; grep -q "^- $Q1 · .*answer again: .*; or, yours alone, close without the walk" .vid/RUN-STATE.md || fail "the question does not offer close without the walk: $(grep "^- $Q1" .vid/RUN-STATE.md)"
sh "$QS" answer "$Q1" again 'once more' > "$T/out" 2>&1 || fail 'again was refused'; wk owed; ok '^walk 1$'; twice 3 4
RC=0; sh "$QS" answer "$Q1" --by RM close without the walk > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] && [ ! -f "$K/w1/limit" ] || fail 'close without the walk was taken from RM'
sh "$QS" answer "$Q1" close without the walk > "$T/out" 2>&1 || fail "the owner's close without the walk was refused"
[ "$(sed -n 1p "$K/w1/limit")" = "walk not done: $WHY" ] && sed -n 2p "$K/w1/limit" | grep -qE '^the owner, [0-9-]*T[0-9:]*Z$' || fail "the limit's record: $(cat "$K/w1/limit")"
wk owed; ! grep -q '^walk 1' "$T/out" || fail 'a walk closed without is owed again'; sh "$WS" fin 1 || fail 'the walk has no outcome'; ! sh "$CHECKS/close.sh" conds 1 2>/dev/null | grep -q '^4 ' || fail 'the stage cannot close: its walk is still a condition'; afresh; rm -f .vid/decide/queue/answers
# signed in: it runs, and is asked no sign-in
put 'exit 0' 'sleep 6' "$T/cl/claude"; start; [ "$RC" = 0 ] || fail "signed in: exit $RC"; ok '^started [0-9]*$'; [ "$(sed 's/.* | //' "$T/ran" | sed 's/^-p .*/-p/' | paste -sd ',' -)" = 'auth status,-p' ] || fail "what the command was asked: $(cat "$T/ran")"
[ "$(sed 's/ | .*//' "$T/ran" | sort -u)" = "$HOME $XDG_CONFIG_HOME $CLAUDE_CONFIG_DIR" ] || fail 'the command ran on other folders than the case'"'"'s'
n=0; until sh "$WS" ended 1; do n=$((n + 1)); [ "$n" -lt 20 ] || fail 'the walker never ended'; sleep 1; done; afresh
# a command that dies at once: its error's first line, never started
put 'exit 0' 'echo "Error: the model is gone" >&2; echo "try later" >&2; exit 1' "$T/cl/claude"; start; [ "$RC" = 1 ] || fail "a walker that died: exit $RC"; ! grep -q '^started' "$T/out" || fail 'a dead walker was said to be started'; ok 'Error: the model is gone$'; ! grep -q 'try later' "$T/out" || fail 'more than the first line'
wk pending; ok '^walk-read 1$'; wk read --stage 1; ok '^w1 refused no walk.txt: try later$'; afresh
put 'exit 0' 'exit 1' "$T/cl/claude"; start; [ "$RC" = 1 ] && [ -s "$T/out" ] && ! grep -q '^started' "$T/out" || fail 'a walker that died with no word'; afresh
RC=0; sh "$CHECKS/close.sh" walk 1 > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q '^refused stage 1: the walker did not start: ' "$T/out" || fail 'close.sh walk, a walker that died'; afresh
echo 'walk-no-command: ok'
