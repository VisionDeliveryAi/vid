#!/bin/sh
# Purpose: selftest case — one command says whether the dev side is alive (0.26.10.28.8, R5): dm.sh list. In a work folder whose loop and
# whose dev manager live, each a process this case starts and stamps as up and start do, list names the loop's pid and its minutes, and the
# dev manager, beside what it showed before; with the loop gone it says `loop: not running`, and a dead dev manager is not named alive.
# Nothing is started or written by list. P9-3: with a run.sh that cannot say whether a process is gone (its `is` ends 2), the loop and the
# dev manager read as alive and it is said, dm.sh stop signals nothing and is refused, and deploy.sh stop signals nothing and keeps the
# instance's folder, data, slot and live record, refused; run.sh mended, it stops. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
set -eu
RT=$(cd "$CHECKS/.." && pwd -P); [ -d "$RT/devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$RT/devagent/dev-manager/dm.sh; RUN=$RT/devagent/test-manager/run.sh; DP=$RT/devagent/deployer/deploy.sh
T=$(mktemp -d); P1=''; P2=''; P3=''; trap '[ -z "$P3" ] || kill "$P3" 2>/dev/null || true; [ -z "$P1" ] || kill "$P1" 2>/dev/null || true; [ -z "$P2" ] || kill "$P2" 2>/dev/null || true; rm -rf "$T"' EXIT
fail() { echo "devagent-alive: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
W=$T/work; mkdir -p "$W/agents/dev-manager-1"; DM_WORK=$W; export DM_WORK
DM_WORK=$W sh "$DM" list > "$T/out" 2>&1 || fail 'list failed'; grep -qx 'loop: not running' "$T/out" && grep -qx none "$T/out" || fail 'an empty work folder is not said as no loop, nothing'
# a live loop, recorded as up records it, and a live dev manager, recorded as start records it
sleep 120 & P1=$!; { echo "$P1"; sh "$RUN" stamp "$P1"; } > "$W/dm-loop.pid"; echo $(($(date +%s) - 180)) > "$W/dm-loop.start"
sleep 120 & P2=$!; A=$W/agents/dev-manager-1; echo "$P2" > "$A/pid"; sh "$RUN" stamp "$P2" > "$A/lstart"; echo $(($(date +%s) - 60)) > "$A/start"; : > "$A/log"; echo DM > "$A/role"; echo - > "$A/ticket"
( cd "$W" && find . -type f | LC_ALL=C sort | xargs cksum ) > "$T/before"
sh "$DM" list > "$T/out" 2>&1 || fail 'list failed with a live loop'
grep -qx "loop: alive, pid $P1, for 3 min" "$T/out" || fail "the live loop is not named with its pid and minutes"
grep -qx 'dev manager: dev-manager-1, alive, for 1 min' "$T/out" || fail 'the live dev manager is not named'
( cd "$W" && find . -type f | LC_ALL=C sort | xargs cksum ) > "$T/after"; cmp -s "$T/before" "$T/after" || fail 'list wrote in the work folder'
# P9-3: run.sh cannot say
mkdir "$T/c"; cp -R "$RT/devagent" "$T/c/"; for d in checks skills; do ln -s "$RT/$d" "$T/c/$d"; done; BR=$T/c/devagent/test-manager/run.sh; BDM=$T/c/devagent/dev-manager/dm.sh; BDP=$T/c/devagent/deployer/deploy.sh
{ echo '#!/bin/sh'; echo "case \${1:-} in is) echo 'run.sh: could not run: its own script failed (the error above)' >&2; exit 2 ;; esac; exec sh '$RUN' \"\$@\""; } > "$BR"
sh "$BDM" list > "$T/out" 2>&1 || fail 'list failed with a run.sh that cannot say'; grep -qx "loop: alive, pid $P1, for 3 min" "$T/out" && grep -qx 'dev manager: dev-manager-1, alive, for 1 min' "$T/out" || fail 'a process run.sh cannot judge is read as gone'
[ "$(grep -c 'dm.sh: run.sh is could not run (exit 2), so whether a process is gone is not known' "$T/out")" = 1 ] || fail 'list does not say once that run.sh could not say'
RC=0; sh "$BDM" stop dev-manager-1 > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] && grep -q 'dev-manager-1 is not stopped: run.sh could not say' "$T/out" && [ ! -f "$A/taken" ] && kill -0 "$P2" 2>/dev/null || fail "dm.sh stop, run.sh unable to say, exited $RC, signalled the process or recorded a stop"
DEVAGENT_ENVIRONMENTS=$T/envs; export DEVAGENT_ENVIRONMENTS; printf 'repo: owner/code\n' > "$W/dev-setup.txt"; set -m; sleep 120 & P3=$!; set +m; D=$W/rehearsal/deploy-5-1
mkdir -p "$D/checkout" "$D/data"; echo deploy-5-1 > "$D/id"; echo rehearsal > "$D/target"; echo 1 > "$D/port"; : > "$D/log"; echo "$P3" > "$D/groups"; sh "$RUN" stamp "$P3" > "$D/m.$P3"; echo deploy-5-1 > "$W/rehearsal/live"
RC=0; sh "$BDP" stop --setup "$W/dev-setup.txt" --ask deploy-5 > "$T/out" 2>&1 || RC=$?
[ "$RC" != 0 ] && grep -q "run.sh is could not run, so whether process $P3 of deploy-5-1 is gone is not known: taken as alive, its slot kept" "$T/out" && grep -q 'deploy-5-1 is not taken down: run.sh could not say' "$T/out" || fail "deploy.sh stop, run.sh unable to say, exited $RC, or does not say so"
[ -f "$D/m.$P3" ] && [ -d "$D/checkout" ] && [ -d "$D/data" ] && [ -f "$W/rehearsal/live" ] && kill -0 "$P3" 2>/dev/null || fail 'deploy.sh stop, run.sh unable to say, freed the instance, removed its data or its live record, or signalled the process'
sh "$DP" stop --setup "$W/dev-setup.txt" --ask deploy-5 > "$T/out" 2>&1 || fail 'deploy.sh stop failed with run.sh whole'; [ ! -d "$D/checkout" ] && [ ! -d "$D/data" ] && [ ! -f "$W/rehearsal/live" ] && ! kill -0 "$P3" 2>/dev/null || fail 'deploy.sh stop, run.sh whole, left the instance'; P3=''
# the loop gone, the dev manager gone
kill "$P1"; wait "$P1" 2>/dev/null || true; P1=''; kill "$P2"; wait "$P2" 2>/dev/null || true; P2=''
sh "$DM" list > "$T/out" 2>&1 || fail 'list failed with the loop gone'; grep -qx 'loop: not running' "$T/out" || fail 'a gone loop is not said as not running'
! grep -q '^dev manager: ' "$T/out" || fail 'a dead dev manager is named alive'
echo 'devagent-alive: ok'
