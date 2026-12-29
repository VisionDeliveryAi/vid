#!/bin/sh
# Purpose: selftest case — a helper of ViD's own conversation walks a stage where no signed-in `claude` is (AUTO-START-SPEC R7b), walk.sh on the writer's toy, stage 1's walk due.
# start writes walker.md beside brief.md, records `helper` for a pid and prints `helper <folder>`, never `started`; close.sh walk says `walk-helper 1 <folder>`. The walk is over
# once walk.txt passes read's own check and its last line is `end`: done, and W1's record, the status and the summary's facts say that a helper walked. Without `end`, all items there, with `end` but
# an item missing, or no file: waited for, never read; after three hours read as it stands: whole, it is done; short of an item, or no file, refused, and the walk is due once more.
# A walk the helper could not make reads as any. A withdrawn candidate's helper, still out, is named to be stopped, never looked for as a process. Env: CHECKS.
# selftest-reads: the files checks/walker.md — the instructions a helper gets, compared with the shipped ones
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_WALKER CLAUDE_CODE_EXECPATH 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home XDG_CONFIG_HOME=$T/config CLAUDE_CONFIG_DIR=$T/claude; export HOME XDG_CONFIG_HOME CLAUDE_CONFIG_DIR; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "walk-helper: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; WS=$CHECKS/walk.sh; QS=$CHECKS/queue.sh; mkdir -p .vid/round .vid/decide design/screens "$T/wk"; VID_WALK_TMP=$T/wk; export VID_WALK_TMP
wk() { RC=0; sh "$WS" "$@" > "$T/out" 2>&1 || RC=$?; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }
qn() { sh "$QS" sync > /dev/null 2>&1; sed -n "s/^- \(Q[0-9]*\) · .*$1.*/\1/p" .vid/RUN-STATE.md | head -n 1; }
echo '<html>the saved search canvas</html>' > 'design/screens/S01 Subscribe.dc.html'
X=$(git --git-dir="$T/code.git" rev-parse main); K=.vid/decide/stage/1/1; mkdir -p "$K/cs" "$K/d1"
printf 'issue\t9\ncommit\t%s\nasked\t2026-11-09T11:00:00Z\n' "$X" > "$K/ask"; echo "$X" > "$K/commit"; : > "$K/named"; : > "$K/passed"; printf 'issue\t50\ncommit\t%s\nasked\t2026-11-09T12:00:00Z\n' "$X" > "$K/cs/ask"; : > "$K/cs/passed"; : > "$K/cs/issue-closed"
printf 'd1\tpassed\t1\nstaging\thttp://127.0.0.1:5001\n' > "$K/d1/read"; printf '#!/bin/sh\nprintf 200\n' > "$T/bin/curl"; chmod +x "$T/bin/curl"
# a PATH with no `claude`
mkdir -p "$T/sys"; for f in /usr/bin/* /bin/* /usr/sbin/* /sbin/*; do case ${f##*/} in claude|curl) ;; *) [ -e "$T/sys/${f##*/}" ] || ln -s "$f" "$T/sys/${f##*/}" ;; esac; done
J=$(command -v jq || :); [ -z "$J" ] || [ -e "$T/sys/jq" ] || ln -s "$J" "$T/sys/jq"; PATH=$T/bin:$T/sys; export PATH; ! command -v claude > /dev/null 2>&1 || fail 'the PATH still has a claude'
start() { wk brief --stage 1; [ "$RC" = 0 ] || fail 'no brief'; wk start --stage 1; [ "$RC" = 0 ] || fail "the start exited $RC"; B=$(sed -n 's/^helper //p' "$T/out"); [ -d "$B" ] || fail 'no helper line'; S=$(ls "$K/w1" | grep -E '^[0-9]+$' | sort -n | tail -n 1); }
afresh() { rm -rf "$K/w1"; }
full() { printf 'by: WA\ncandidate: %s\nbrowser: chrome\n' "$X"; echo 'golden path: done'; sed -n '/^## The rows/,/^## The screens/s/^- \([A-Z]*-[0-9]*\):.*/\1: done/p; s/^- \(screen [^:]*\):.*/\1: matches/p' "$B/brief.md"; echo 'wander: done'; }
old() { echo $(($(date +%s) - 10900)) > "$K/w1/$S/lstart"; }
waits() { wk pending; ! grep -q '^walk-read' "$T/out" || fail "$1: read before it ended"; RC=0; sh "$WS" ended 1 || RC=$?; [ "$RC" = 3 ] || fail "$1: ended says $RC"; wk read --stage 1; [ "$RC" != 0 ] && [ ! -f "$K/w1/$S/read" ] || fail "$1: it was read"; wk owed; ! grep -q '^walk 1' "$T/out" || fail "$1: a second walk is due"; }
over() { wk pending; ok '^walk-read 1$'; sh "$WS" ended 1 || fail "$1: not ended"; wk read --stage 1; }
BY="a helper of ViD's own conversation walked"
# the start's record; waited for while there is no file, half a file, or a whole one without its last line
start; ! grep -q '^started' "$T/out" || fail 'started'; [ "$(cat "$K/w1/1/pid")" = helper ] || fail 'the record holds no helper'; cmp -s "$B/walker.md" "$CHECKS/walker.md" && [ -f "$B/brief.md" ] || fail "the walker's instructions are not beside the brief"
sh "$QS" status > "$T/out" 2>&1; ok ' · W1 out · '; waits 'no file'; full | sed 5,99d > "$B/walk.txt"; waits 'half a file'; { full | sed '/^wander/d'; echo end; } > "$B/walk.txt"; waits 'an item missing, end there'; full > "$B/walk.txt"; waits 'all items, no end'
{ full; echo 'finding: bug low — a typo'; echo end; echo; } > "$B/walk.txt"; over 'whole'; ok "^w1 done: $BY\$"; [ "$(cat "$K/w1/done")" = "$BY" ] || fail "W1's record: $(cat "$K/w1/done")"; grep -q 'finding: bug low — a typo' "$K/w1/findings" || fail 'its finding is lost'
sh "$QS" status > "$T/out" 2>&1; ok " · W1 done — $BY · "; sh "$CHECKS/close.sh" summary 1 > /dev/null 2>&1 || true; sh "$CHECKS/close.sh" summary --stage 1 > /dev/null 2>&1 || true; grep -qxF "walk	$BY" "$K/facts.txt" || fail "the facts do not say that a helper walked"; afresh
# some items stopped by the product: both said
start; { full | sed 's/^golden path: done/golden path: stopped — a blank page/'; echo end; } > "$B/walk.txt"; over 'an item stopped'; ok "^w1 done: $BY; walk [0-9]* of [0-9]* items used, 1 stopped by the product: golden path\$"; afresh
# after three hours: read as it stands
start; full > "$B/walk.txt"; old; over 'whole with no end, three hours'; ok "^w1 done: $BY\$"; afresh
start; full | sed '/^wander/d' > "$B/walk.txt"; old; over 'short of an item, three hours'; ok '^w1 refused no line for wander$'; wk owed; ok '^walk 1$'
start; [ "$S" = 2 ] || fail 'no second start'; old; over 'no file, three hours'; ok '^w1 not-done no signed-in claude command on this computer; .*no walk.txt$'; wk owed; ! grep -q '^walk 1' "$T/out" || fail 'a third walk is due unasked'; afresh; rm -f .vid/decide/queue/answers
# a walk it could not make reads as any walk
start; { full | sed 's/^browser: chrome/browser: none/; s/: done$/: not done — no browser/; s/: matches$/: not done — no browser/'; echo end; } > "$B/walk.txt"; over 'no browser'; ok '^w1 not-done browser: none$'; afresh
# close.sh walk; withdrawn while it is out
RC=0; sh "$CHECKS/close.sh" walk 1 > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "close.sh walk exited $RC"; ok "^walk-helper 1 $(cat "$K/w1/1/folder")\$"; ! grep -q '^walk-started' "$T/out" || fail 'close.sh says started'
wk withdraw --stage 1 --below 2; ok '^walk-withdrawn 1 1$'; ok "^walk-helper-stop 1 $(cat "$K/w1/1/folder")\$"; wk pending; ! grep -q '^walk-read' "$T/out" || fail 'a withdrawn walk is read'; ! grep -qi 'kill\|illegal' "$T/out" || fail 'a process was looked for'
echo 'walk-helper: ok'
