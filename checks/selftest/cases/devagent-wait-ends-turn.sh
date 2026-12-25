#!/bin/sh
# Purpose: selftest case — a DevAgent conversation can be spoken to while it waits. A message from another session reaches a desktop
# conversation only once its turn has ended, so its wait for work runs in the background and the turn ends beside it. In a
# conversation's work folder (agents: conversation) on the fake gh: while a `dm.sh next --wait --long` of this folder lives, the plugin's Stop
# hook lets the turn end, and a second one says so and ends; so while a run's long wait lives, or a helper is at work within its limit; once that is gone the hook blocks again, its reason naming the wait in the background, so a turn never
# ends with nothing to wake it; and the devagent skill has the wait run in the background. Skips where devagent/ or hooks/ is
# absent (a project's layout). Env: CHECKS.
# selftest-reads: the files hooks/devagent-stop.sh, skills/vid-devagent/SKILL.md, devagent/dev-manager/dm.sh — the files it reads by name
set -eu
unset CLAUDE_PID CLAUDE_CODE_SESSION_ID 2>/dev/null || true
RT=$(cd "$CHECKS/.." && pwd -P); [ -d "$RT/devagent" ] && [ -f "$RT/hooks/devagent-stop.sh" ] || { echo 'needs devagent/ and hooks/'; exit 77; }
DM=$RT/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); P=''; trap '[ -z "$P" ] || kill "$P" 2>/dev/null || true; rm -rf "$T"' EXIT; mkdir -p "$T/home"; HOME=$T/home; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-wait-ends-turn: $*" >&2; cat "$T/out" "$T/hk" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; W=$T/w; mkdir -p "$W"
printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 3600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$W" > "$T/note"
( cd "$W" && sh "$DM" here "$T/note" ) > "$T/out" 2>&1 || fail 'here'
( cd "$W" && DM_WORK=$W sh "$DM" next ) > "$T/out" 2>&1 && grep -qx none "$T/out" || fail 'next with nothing to do'
hook() { printf '{"hook_event_name":"Stop","stop_hook_active":false}\n' | ( cd "$W" && CLAUDE_PLUGIN_ROOT=$RT CLAUDE_PROJECT_DIR=$W sh "$RT/hooks/devagent-stop.sh" ) > "$T/hk" 2>&1 || fail 'the hook failed'; }
hook; grep -q '"decision":"block"' "$T/hk" || fail 'with no wait running the hook let the turn end: nothing would wake the conversation'
# the wait lives: the turn ends
( cd "$W" && DM_WORK=$W DM_SELFTEST_NEXT=300 DM_TICK=1 exec sh "$DM" next --wait --long ) > "$T/w1" 2>&1 < /dev/null & P=$!
n=0; while :; do hook; [ -s "$T/hk" ] || break; kill -0 "$P" 2>/dev/null || { cat "$T/w1" >&2; fail 'the wait ended by itself'; }
  n=$((n + 1)); [ "$n" -lt 20 ] || fail 'while the wait of this folder runs, the hook still blocks the end of the turn: a message from another session is held until it ends'; sleep 1; done
RC=0; ( cd "$W" && DM_WORK=$W sh "$DM" next --wait --long ) > "$T/out" 2>&1 < /dev/null || RC=$?; [ "$RC" = 0 ] && grep -qx "waiting already, pid $P: end the turn" "$T/out" || fail 'a second wait began beside the first'
# a wait of a conversation that is gone wakes nobody: the hook blocks, and the wait ends with it
sleep 300 & S=$!; ( cd "$W" && CLAUDE_PID=$S && export CLAUDE_PID && DM_WORK=$W DM_SELFTEST_NEXT=300 DM_TICK=1 exec sh "$DM" next --wait --long ) > "$T/w2" 2>&1 < /dev/null & P2=$!
n=0; until [ -f "$W/.waits/$P2" ]; do n=$((n + 1)); [ "$n" -lt 100 ] || { kill "$S"; fail "another conversation's wait wrote no record"; }; sleep 0.2; done
kill "$S"; wait "$S" 2>/dev/null || true; n=0; while kill -0 "$P2" 2>/dev/null; do n=$((n + 1)); [ "$n" -lt 60 ] || { kill "$P2"; fail 'a long wait outlives the conversation it wakes'; }; sleep 1; done
# the wait gone: blocked again
kill -KILL "$P"; wait "$P" 2>/dev/null || true; P=''; hook
grep -q '"decision":"block"' "$T/hk" && grep -qi 'background' "$T/hk" || fail 'with the wait gone the hook does not ask for it again, in the background'
# a run's long wait
mkdir -p "$W/runs/r1"; sleep 300 & R=$!; echo "$R" > "$W/runs/r1/pid"; echo log > "$W/runs/r1/log"
( exec sh "$RT/devagent/test-manager/run.sh" wait "$W/runs/r1" --long ) > "$T/w1" 2>&1 < /dev/null & P=$!
n=0; while :; do hook; [ -s "$T/hk" ] || break; kill -0 "$P" 2>/dev/null || { cat "$T/w1" >&2; kill "$R"; fail "the run's long wait ended by itself"; }; n=$((n + 1)); [ "$n" -lt 20 ] || { kill "$R"; fail "beside a run's long wait the hook blocks the end of the turn"; }; sleep 1; done
kill "$P" "$R"; wait "$P" 2>/dev/null || true; P=''; rm -rf "$W/runs/r1"; hook; [ -s "$T/hk" ] || fail "with the run's wait gone the hook let the turn end"
# a helper at work, within its limit; past it; done
mkdir -p "$W/agents/builder-1"; echo conversation > "$W/agents/builder-1/mode"; date +%s > "$W/agents/builder-1/start"; echo 600 > "$W/agents/builder-1/limit"
hook; [ ! -s "$T/hk" ] || fail 'while a helper works the hook blocks the end of the turn'
echo $(($(date +%s) - 700)) > "$W/agents/builder-1/start"; hook; [ -s "$T/hk" ] || fail 'a helper past its limit lets the turn end with nothing to begin the next'
date +%s > "$W/agents/builder-1/start"; mkdir "$W/agents/builder-1/done"; hook; [ -s "$T/hk" ] || fail 'a helper that is done lets the turn end'
grep -q 'next --wait' "$RT/skills/vid-devagent/SKILL.md" && ! grep 'next --wait' "$RT/skills/vid-devagent/SKILL.md" | grep -q 'wait in the foreground' || fail 'the skill has the wait run in the foreground'
echo 'devagent-wait-ends-turn: ok'
