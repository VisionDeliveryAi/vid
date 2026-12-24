#!/bin/sh
# Purpose: selftest case — a DevAgent conversation's turn does not end while DevAgent has work or waits for it. The plugin's own hooks.json
# runs one more Stop hook through ${CLAUDE_PLUGIN_ROOT}. On the fake gh, in a conversation's work folder (agents: conversation): after a next
# that asks for work, and after one that reads none (a wait), the hook blocks, with stop_hook_active too, its reason the next --wait to run
# again; after dm.sh stopped, after a next whose line is `end`, and after a check that prints `missing:` (a conversation closed with live.txt
# left waiting, then reopened) it lets the turn end; a next after that check blocks again. In a folder that is no DevAgent work folder, and in
# a command-line way's folder with the same records, it lets the turn end. It prints nothing but its block, and writes nothing anywhere: the
# work folder, the case's home and its temporary folder are unchanged. Nothing is written in the work folder's .claude/settings.json.
# Skips where devagent/ or hooks/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files hooks/hooks.json — the file it reads by name
set -eu
RT=$(cd "$CHECKS/.." && pwd -P); [ -d "$RT/devagent" ] && [ -f "$RT/hooks/hooks.json" ] || { echo 'needs devagent/ and hooks/'; exit 77; }
DM=$RT/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; mkdir -p "$T/home" "$T/tmp"; HOME=$T/home; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-stop-hook: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
# the Stop hook hooks.json runs, through the plugin's root
HK=$(tr -d ' \n' < "$RT/hooks/hooks.json" | grep -o '"Stop":\[.*\],"Notification"' | grep -o 'hooks/devagent-[a-z-]*\.sh' | head -n 1 || true)
[ -n "$HK" ] || fail "hooks.json runs no DevAgent hook at Stop"
tr -d ' \n' < "$RT/hooks/hooks.json" | grep -qF "\"command\":\"sh\\\"\${CLAUDE_PLUGIN_ROOT}/$HK\\\"\"" || fail "the Stop hook's command does not run $HK through \${CLAUDE_PLUGIN_ROOT}"
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; g() { gh "$@" > /dev/null; }
sum() { ( cd "$1" && find . -type f ! -path './.notes.git/*' ! -path './clones/*' | LC_ALL=C sort | while IFS= read -r f; do cksum "$f"; done ); }
# hook <folder> <stop_hook_active>: the hook run as Claude Code runs it, in that folder; its output in $T/hk; nothing written anywhere
hook() { sum "$1" > "$T/b1"; sum "$HOME" > "$T/b2"; sum "$T/tmp" > "$T/b3"
  printf '{"session_id":"S1","transcript_path":"/t/S1.jsonl","cwd":"%s","permission_mode":"default","hook_event_name":"Stop","stop_hook_active":%s,"last_assistant_message":"done"}\n' "$1" "$2" \
    | ( cd "$1" && CLAUDE_PLUGIN_ROOT=$RT CLAUDE_PROJECT_DIR=$1 TMPDIR=$T/tmp sh "$RT/$HK" ) > "$T/hk" 2> "$T/hke" || fail "the hook failed in $1: $(cat "$T/hke")"
  [ ! -s "$T/hke" ] || fail "the hook wrote to stderr: $(cat "$T/hke")"
  sum "$1" | cmp -s - "$T/b1" && sum "$HOME" | cmp -s - "$T/b2" && sum "$T/tmp" | cmp -s - "$T/b3" || fail "the hook wrote something, in $1"; }
blocks() { for a in false true; do hook "$1" "$a"; tr -d ' \n' < "$T/hk" | grep -q '^{"decision":"block","reason":"' && grep -qF 'next --wait' "$T/hk" && grep -qF 'a shorter one only costs more turns' "$T/hk" || fail "$2 (stop_hook_active $a): $(cat "$T/hk")"; done; }
ends() { for a in false true; do hook "$1" "$a"; [ ! -s "$T/hk" ] || fail "$2 (stop_hook_active $a): $(cat "$T/hk")"; done; }
W=$T/w; mkdir -p "$W"; printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 3600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$W" > "$T/note"
RC=0; (cd "$W" && sh "$DM" here "$T/note") > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here ($RC)"; cp "$W/.claude/settings.json" "$T/settings"
nx() { RC=0; (cd "$W" && DM_WORK=$W sh "$DM" next) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next ($RC)"; }
# a wait, then work
nx; grep -qx none "$T/out" || fail "next with nothing: $(cat "$T/out")"; blocks "$W" 'after a next that reads none, live.txt waiting, the hook did not block'
g issue create -R owner/code --title t1 --body x --label ticket; nx; grep -qx 'claim 1' "$T/out" || fail "next with a ticket: $(cat "$T/out")"
blocks "$W" 'after a next that asks for work, the hook did not block'
# the conversation closed with live.txt waiting, reopened: a check that prints missing: lets the turn end; the next after it blocks again
grep -q "	waiting	" "$W/live.txt" || fail "live.txt is not waiting: $(cat "$W/live.txt")"
sed '/^labels-prefix:/d' "$T/note" > "$T/note2"; RC=0; (cd "$W" && sh "$DM" check "$T/note2") > "$T/out" 2>&1 || RC=$?; grep -q '^missing: ' "$T/out" || fail "check printed no missing: line ($RC)"
ends "$W" 'after a check that printed missing:, the hook blocked'
nx; blocks "$W" 'after a next that came after the check, the hook did not block'
# the command-line way's folder with the same records: nothing
WC=$T/wc; mkdir -p "$WC"; cp "$W/live.txt" "$W/dm-note.txt" "$WC/"; for f in "$W"/dm-*; do [ -f "$f" ] && cp "$f" "$WC/"; done
sed 's/^agents: .*/agents: command/' "$W/dm-note.txt" > "$WC/dm-note.txt"; ends "$WC" "in a command-line way's work folder the hook blocked"
# no DevAgent work folder: nothing
mkdir -p "$T/plain/sub"; ends "$T/plain/sub" 'in a folder that is no DevAgent work folder the hook blocked'
# stopped: the turn ends; the next step after it waits again, and blocks
RC=0; (cd "$W" && DM_WORK=$W sh "$DM" stopped "the user's stop") > "$T/out" 2>&1 || RC=$?
grep -q "	stopped	" "$W/live.txt" || fail "live.txt is not stopped: $(cat "$W/live.txt")"; ends "$W" 'after dm.sh stopped, the hook blocked'
nx; blocks "$W" 'after a next that came after the stop, the hook did not block'
# an end line: the registry exists, so a job note's start ends
g issue create -R owner/code --title registry --body 'vid: registry'; nx; grep -q '^end ' "$T/out" || fail "next did not end: $(cat "$T/out")"
grep -q "	waiting	" "$W/live.txt" || fail "live.txt is not waiting after the end line: $(cat "$W/live.txt")"
ends "$W" "after a next whose line is end, the hook blocked"
cmp -s "$W/.claude/settings.json" "$T/settings" || fail "the work folder's settings changed: $(cat "$W/.claude/settings.json")"
echo 'devagent-stop-hook: ok'
