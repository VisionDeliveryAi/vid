#!/bin/sh
# Purpose: selftest case — a helper's scratch files and its deletions (INIT-FIXES-6, part 1). hooks/record.sh gives two helpers of one run two
# folders of their own under the run's .vid/tmp/, a helper in a worktree one under that worktree, and a conversation .vid/tmp/ itself; outside a
# ViD project it says nothing. hooks/waits.sh, with hooks/deletes.sh, refuses a helper's deletion outside the project, of a general helper, a
# builder, a call in the background and a DevAgent helper alike, its reason naming the helper's own folder, and allows ViD's own work: each line
# below is one such command, in the project, its worktrees, its own folder or a folder ViD made for it, or no deletion at all. The same commands
# from the main conversation, and outside a ViD project, are never touched; an input that cannot be read is allowed. Nothing is deleted
# here: the hook is only asked, and the outside places are in the case's own folder. Plugin repository only. Env: CHECKS.
set -eu
unset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE CLAUDE_PROJECT_DIR VID_WALK_TMP 2>/dev/null || true
HD=$CHECKS/../hooks; [ -f "$HD/waits.sh" ] || { echo 'needs hooks/waits.sh'; exit 77; }
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; F=$T/failed; : > "$F"
fail() { echo "helper-scratch: $*" >&2; echo x >> "$F"; }
export HOME="$T/home" TMPDIR="$T/tmp/" GIT_CONFIG_GLOBAL=/dev/null
P=$T/p; W=$T/dev; mkdir -p "$HOME/x" "$T/tmp/vid-walk.ab12" "$T/tmp/a b" "$P/.vid/tmp/a1" "$P/src" "$W/agents/builder-1" "$W/clones/builder-3-1/src" "$T/cc/s1" "$T/none"
git init -q "$P"; cd "$P"; git -c user.name=a -c user.email=a@b commit -q --allow-empty -m base; git worktree add -q "$T/wt" -b w; mkdir "$T/wt/.vid"; echo "$P" > "$T/wt/.vid/home"
printf 'run: active\nsession: S1\n' > .vid/RUN-STATE.md; ln -s "$P" "$T/link"; ln -s "$T/tmp" "$P/out"; ln -s "$T/tmp" "$T/wt/out"; echo 'agents: conversation' > "$W/dm-note.txt"; git init -q "$W/clones/builder-3-1"
js() { awk 'BEGIN { RS = "\001" } { gsub(/\\/, "\\\\"); gsub(/"/, "\\\""); gsub(/\t/, "\\t"); gsub(/\n/, "\\n"); printf "%s", $0 }'; }
# 1. the start: where scratch files go
st() { printf '{"session_id":"S1","transcript_path":"/t/S1.jsonl","cwd":"%s","hook_event_name":"%s"%s}' "$1" "$2" "${3:+,\"agent_id\":\"$3\",\"agent_type\":\"general-purpose\"}" | sh "$HD/record.sh"; }
say() { st "$1" "$2" "$3" > "$T/o"; grep -qF "\"hookEventName\":\"$2\",\"additionalContext\":\"Your scratch files go in $4/ and nowhere else, unless your task gives you a folder of your own. Delete nothing outside the project or worktree you work in, that folder and one your task gave you.\"" "$T/o" || fail "$2 ${3:--} in $1 says: $(cat "$T/o")"; }
say "$P" SubagentStart a1 "$P/.vid/tmp/a1"; say "$P/src" SubagentStart a2 "$P/.vid/tmp/a2"; say "$T/wt" SubagentStart a3 "$T/wt/.vid/tmp/a3"; say "$P" SessionStart '' "$P/.vid/tmp"
[ "$(grep -c '^agent-start ' .vid/metrics-events)" = 3 ] || fail 'the starts are not recorded as before'
[ -z "$(st "$T/none" SubagentStart a4)" ] || fail 'a start outside a ViD project says something'; [ -z "$(st "$P" SubagentStop a1)" ] || fail "a helper's end says something"
# a worktree whose .vid/ holds scratch files alone: its records still go to the project
printf 'run: complete\n' > .vid/RUN-STATE.md; git worktree add -q "$T/wt2" -b w2; N=$(grep -c . .vid/metrics-events); (CLAUDE_PROJECT_DIR=$P; export CLAUDE_PROJECT_DIR; st "$T/wt2" SubagentStart a5 > /dev/null; mkdir -p "$T/wt2/.vid/tmp/a5"; st "$T/wt2" SubagentStop a5)
[ "$(grep -c . .vid/metrics-events)" = $((N + 2)) ] && [ "$(ls "$T/wt2/.vid")" = tmp ] || fail "a helper's end is recorded in its worktree: $(ls "$T/wt2/.vid")"; printf 'run: active\nsession: S1\n' > .vid/RUN-STATE.md
# 2. the guard. ask <agent type, - for the main conversation> <folder> <background> <command>
ask() { a=; [ "$1" = - ] || a="\"agent_id\":\"a1\",\"agent_type\":\"$1\","
  printf '{"session_id":"S1","cwd":"%s","%s_dir":"%s","permission_mode":"default",%s"hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"%s","description":"d","run_in_background":%s}}' "$2" "${SF:-scratch}pad" "$T/cc/s1" "$a" "$(printf '%s' "$4" | js)" "$3" | sh "$HD/waits.sh" > "$T/o" 2> "$T/e"; [ ! -s "$T/e" ] || fail "stderr for $4: $(cat "$T/e")"; }
no() { ask "$@"; grep -q '^{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"ViD: refused — .* lies outside the project' "$T/o" || fail "not refused ($1, $2): $4"; }
ok() { ask "$@"; [ ! -s "$T/o" ] || fail "refused ($1, $2): $4 — $(cat "$T/o")"; }
# a command a line; a line of several has its breaks as %n; @ is the case's folder
each() { while IFS= read -r l; do [ -n "$l" ] || continue; c=$(printf '%s\n' "$l" | sed "s|@|$T|g" | awk '{ gsub(/%n/, "\n"); print }'); eval "$1"; done; }
each 'no general-purpose "$P" false "$c"; no vid:builder "$T/wt" false "$c"; no vid:builder "$P" true "$c"; ok - "$P" false "$c"; ok general-purpose "$T/none" false "$c"' <<'L'
rm -f @/tmp/ab1*
rm -r "@/tmp/a b"
rm -r ~/x
rm -rf "$HOME/x"
rm -rf ${HOME}/x
rm "$TMPDIR"/ab*
cd @/tmp && rm -f ab1*
cd @; cd tmp && rm -f ab1*
rm ../../x
rm -rf .vid/../../x
find @/tmp -name 'ab*' -exec rm {} +
find @/tmp -name 'ab*' -delete
find @/tmp -name 'ab*' -print0 | sort -z | xargs -0 -n 1 rm -f
mkdir -p src && rm -f @/tmp/ab1*
ls src%nrm -f @/tmp/ab1*
rm -f @/tmp/ab1 &
if true; then /bin/rm -f src/a @/tmp/ab1; fi
( cd src && rmdir @/tmp/q )
unlink @/tmp/ab1
sh -c 'rm -f @/tmp/ab1'
sh <<'E'%nrm -f @/tmp/ab1%nE
x=$(rm -f @/tmp/ab1)
echo "`rm -f @/tmp/ab1`"
find -L out -type f -exec rm {} +%nls
nohup rm -f @/tmp/ab1 2> /dev/null
rm -f out/ab1
rm -f -- @/tmp/ab1 > log
cat > f <<'E'%nrm is a word%nE%nrm -f @/tmp/ab1
rm -rf @
rm -rf @/link
HOME=@/p/h npm ci && rm -rf "$HOME/x"
(export HOME=@/p/h; npm ci); rm -rf ~/x
if (( n << 1 )); then ls; fi%nrm -f @/tmp/ab1
cat <<E | sh%nrm -f @/tmp/ab1%nE
function clean { rm -f @/tmp/ab1; }; clean
case $x in%n  a|rm) ls ;;%n  b) rm -f @/tmp/ab1 ;;%nesac
case $x in a) ls ;; esac; rm -f @/tmp/ab1
f() { ls; }%nrm -f @/tmp/ab1
L
each 'ok general-purpose "$P" false "$c"; ok vid:builder "$P" false "$c"; ok vid:grader "$P" true "$c"' <<'L'
rm -rf .vid/tmp/a1
rm -rf .vid/tmp/a1 2> /dev/null
rm -f "$t"
rm -f "/tmp/$t"
rm -rf "$(mktemp -d)"
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
rm -f x; ls /tmp
rm -f x > /tmp/log 2>&1 < /dev/null
docker rm -f /name
docker run --rm -v /a:/a img sh -c 'rm -rf /a/b'
git rm -q /x
# rm /x
ls src # then rm /x
echo "rm -rf /x"
echo 'rm -rf /x; rm /y'
printf '%s' "a; rm -f @/tmp/ab1"
cat > f <<'E'%nrm -f /tmp/ab1%nE
cat > f <<E%n	E%nrm -f /tmp/ab1%nE%nls
sh x.sh <<'E'%nrm -f /tmp/ab1%nE
git commit -m "drop rm -rf /x"
grep -rn 'rm -rf /' src | head
rm "~/x"
rm -rf "@/p/src/old"
rm -rf @/link/src/old
rm -f out
rm -rf @/wt/build
git worktree remove --force @/wt
git worktree remove --force .vid/proofs/ROW-1
rm -rf @/tmp/vid-walk.ab12/shots/1.png
rm -rf "$TMPDIR/vid-ask.Zz9"
rm -rf @/cc/s1/ab*
( cd @/tmp && ls ); rm -f x
cd "$d" && rm -f x
(cd /tmp; ls) && rm -f src/a
x=$(cd /tmp && ls); rm -f x
HOME=$PWD/.vid/tmp/h; rm -rf "$HOME/x"
export HOME=@/p/h TMPDIR=@/p/t; rm -rf ~/x "$TMPDIR/x"
D=.vid/round/decide/7; R=$D/record; rm -rf "$D"; mkdir -p "$R"
grep -v '^#' checks/selftest/shipped | sed 's|^|checks/selftest/cases/|' | xargs rm -f --
find . -name '*.orig' -delete
find src -type f -exec rm {} +
find /tmp -name x | xargs ls; rm -f x
find /tmp -name x -print
find /tmp -name "-delete" -print; echo rm
command -v rm
npm rm x; echo $((1 << 2)); rm -f x
case $x in rm) ls /tmp ;; esac
for f in src/*; do rm -f "$f"; done
HOME=@/fake npm test; HOME=@/p/h; rm -rf "$HOME/x"
f() {%n  cd @/tmp%n  ls%n}%nrm -f x
f() { cd /tmp; ls; }; rm -f x
cd @/tmp & rm -f x
x=$(case $1 in a) cd /tmp;; esac; echo); rm -f y
for f in a b; do case $f in (a) cd /tmp;; rm|/x) ls;; esac; done | cat; echo rm
arr=(rm rmdir /tmp/x); rm -f y
{ rm -f x; } && rm -f y
L
# a builder in its own worktree: what is there, and at the run's home
each 'ok vid:builder "$T/wt" false "$c"; ok general-purpose "$T/wt" false "$c"' <<'L'
rm -f src/old.js
rm -f @/wt/src/old.js
rm -rf @/p/.vid/briefs/1/x.tmp
rm -rf .vid/tmp/a1
L
# DevAgent: a helper in its clone; the work folder and what is below it
each 'no vid:devagent-backup-1 "$W/clones/builder-3-1" false "$c"; no general-purpose "$W" false "$c"' <<'L'
rm -f @/tmp/ab1*
cd src; rm -rf @/p/src
L
each 'ok vid:devagent-backup-1 "$W/clones/builder-3-1/src" false "$c"; ok general-purpose "$W" true "$c"' <<'L'
rm -rf @/dev/clones/grader-3-1 @/dev/blind
rm -rf @/dev/agents/builder-1/tmp
rm -f old.js
L
# the walker's folder where VID_WALK_TMP puts it; and with no scratch folder in the input, Claude Code's own form of one alone
mkdir -p "$T/walker"; VID_WALK_TMP=$T/walker; export VID_WALK_TMP; ok general-purpose "$P" false "rm -f $T/walker/vid-walk.q1/1.png"; unset VID_WALK_TMP
SF=none; no general-purpose "$P" false 'rm -f /tmp/claude-9/other/ab1'; ok general-purpose "$P" false "rm -f /tmp/claude-9/p/s/$(printf 'scratch%s' pad)/ab1"; SF=scratch
# the reason names the helper's own folder
own() { grep -qF "$1/, " "$T/o" || fail "the reason does not name $1: $(cat "$T/o")"; }
no general-purpose "$P" false "rm -f $T/tmp/ab1*"; own "$P/.vid/tmp/a1"; no vid:builder "$T/wt" false "rm -f $T/tmp/ab1*"; own "$T/wt/.vid/tmp/a1"; no general-purpose "$W" false "rm -f $T/tmp/ab1*"; own "$W/agents/<your id>/tmp"
# the wait's own refusal still stands beside a deletion that may be
ask vid:builder "$P" false 'rm -f x; sleep 300'; grep -q 'a sleep of 300' "$T/o" || fail "a builder's sleep after a deletion is not refused: $(cat "$T/o")"
# what cannot be read is allowed
for i in 'rm -f /x "agent_id"' '{"agent_id":"a1","cwd":"/nowhere","tool_name":"Bash","hook_event_name":"PreToolUse","tool_input":{"command":"rm /x"' "{\"agent_id\":\"a1\",\"hook_event_name\":\"PreToolUse\",\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"rm /x\"}}"; do
  [ -z "$(printf '%s' "$i" | sh "$HD/waits.sh" 2>&1)" ] || fail "an input that cannot be read is refused: $i"; done
[ ! -s "$F" ] || { echo "helper-scratch: $(grep -c . "$F") lines wrong" >&2; exit 1; }
echo 'helper-scratch: ok'
