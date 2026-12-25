#!/bin/sh
# Purpose: selftest case — BL2-1 D3.4, the DevAgents' views read from GitHub apart from the wait, on the ticket writer's toy
# (fixtures/tw-toy.sh) and the fake gh, the checks run from a copy, watch.sh views stubbed by its interface (its last line, its view
# files and its why in the folder it runs in). With no DevAgent registered a wait starts nothing. With one, round.sh wait starts
# next-page.sh devagents detached (its pid and start in .vid/face/devagents/run, a process group of its own) and does not wait for
# it: a views read that hangs (its child ignoring TERM) leaves the wait's `new` (a round change, stubbed by the seen signature) and its `timeout` at their usual
# times, the wait's output closed, and a second wait starts none while it runs; past its limit (VID_VIEWS_MAX) its process group is
# stopped, its child too, and the next wait starts another. A read that finished rewrites the console, its view embedded, at the
# wait's next tick while the wait runs; a read that fails at each tick is said once a wait. In GitHub manual the wait refuses and nothing is started.
# Needs jq (skips without it). Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/ into its scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
command -v jq > /dev/null 2>&1 || { echo 'vid-console-devagents: needs jq'; exit 77; }
T=$(mktemp -d); : > "$T/pids"
# stop only the processes this case recorded: the stub's own pid and its child's, the views read's, and the pipe's reader
trap 'for p in $(cat "$T/pids" 2>/dev/null); do kill -KILL "$p" 2>/dev/null || :; done; rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "vid-console-devagents: $*" >&2; [ ! -f "$T/out" ] || sed -n 1,20p "$T/out" >&2; exit 1; }
tw_toy "$T/toy"; C=$T/checks; mkdir "$C"; for f in "$CHECKS"/*; do [ "${f##*/}" = selftest ] || cp -R "$f" "$C/"; done
GS=$C/github.sh; J=.vid/face/console.json; DV=.vid/face/devagents; TB=$(printf '\t')
mode() { printf 'setup-answered key=github-mode value="%s" words="the toy, %s" at=2026-12-01T09:00:00Z\n' "$1" "$1" >> .vid/plan/setup; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$GS" state-restore > "$T/out" 2>&1 || fail 'a first session was refused'
mode auto; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'the run'"'"'s lock could not be taken'
# the stub of watch.sh views: a line in the trace at each start; ok writes t.json and says its read, hang keeps a child that ignores TERM and waits,
# fail writes why and says it
cat > "$C/watch.sh" <<EOF
#!/bin/sh
echo "\$\$" >> "$T/pids"; echo "start \$\$ \$(pwd -P) \$*" >> "$T/vtrace"
case \$(cat "$T/vmode") in
  ok) printf '{"format":1,"written":"2026-12-04T10:00:00Z","notes":{"saved":"2026-12-04T09:00:00Z","behind":false,"why":""}}\n' > t.json; rm -f why
    echo "views 1 as of 2026-12-04T10:00:00Z" ;;
  hang) sh -c 'trap "" TERM; sleep 300' & echo "\$!" >> "$T/pids"; echo "\$!" > "$T/child"; wait ;;
  fail) echo 'views unread — gh: down' > why; echo 'views unread — gh: down'; exit 1 ;;
esac
EOF
: > "$T/vtrace"; echo ok > "$T/vmode"
starts() { grep -c '^start ' "$T/vtrace" || :; }
# wt <max> [<views max>]: a wait of <max> seconds a tick a second, its output through a pipe (a reader the views held would never end),
# its seconds in WS; a wait whose output has not closed in 30 seconds convicts
wt() { wtb "$@"; wtj; }
wtb() { s0=$(date +%s); ( VID_WAIT_MAX=$1 VID_WAIT_TICK=1 VID_VIEWS_MAX=${2:-600} sh "$C/round.sh" wait 2>&1; echo "rc $?" ) | cat > "$T/wo" & w=$!; echo "$w" >> "$T/pids"; }
wtj() { n=0; while kill -0 "$w" 2>/dev/null; do n=$((n + 1)); [ "$n" -lt 300 ] || { cp "$T/wo" "$T/out"; fail "the wait's output did not close in 30 seconds: the views held it"; }; sleep 0.1; done
  WS=$(($(date +%s) - s0)); RC=$(sed -n 's/^rc //p' "$T/wo"); OUT=$(grep -v '^rc ' "$T/wo" | tail -n 1); }
garbage() { mkdir -p .vid/round; echo 'nothing seen yet' > .vid/round/seen; }
calm() { cp .vid/round/now .vid/round/seen; }   # what the last wait read, seen: the next one ends timeout
# runrec: the run record's pid in RP (none: empty)
runrec() { RP=''; [ ! -s "$DV/run" ] || IFS=$TB read -r RP _ps _t0 < "$DV/run"; }

# no DevAgent registered: the wait starts nothing
garbage; wt 2; [ "$RC" = 0 ] && [ "$OUT" = new ] || { cp "$T/wo" "$T/out"; fail "a wait with a round change did not end new ($RC, $OUT)"; }
[ "$(starts)" = 0 ] && [ ! -e "$DV/run" ] || fail 'a wait started the views with no DevAgent registered'
calm; wt 2; [ "$OUT" = timeout ] || { cp "$T/wo" "$T/out"; fail "a wait with nothing new did not end timeout ($OUT)"; }

# one registered: the wait starts the views read; the read finished, the next tick writes the console with its view
printf 'devagent: t | token: t | engineer: ben-eng\n' >> .vid/tw/settings
calm; wtb 120; n=0; until [ "$(jq -r '.devagents[0].file.written' "$J" 2>/dev/null)" = 2026-12-04T10:00:00Z ] || [ "$n" -ge 100 ]; do sleep 0.1; n=$((n + 1)); done
kill -0 "$w" 2>/dev/null || { cp "$T/wo" "$T/out"; fail 'the wait ended before the console was checked'; }
[ "$(jq -r '.devagents[0].file.written' "$J")" = 2026-12-04T10:00:00Z ] || fail "a read that finished did not reach the console at the wait's next tick: $(jq -c .devagents "$J")"
garbage; wtj; [ "$OUT" = new ] || { cp "$T/wo" "$T/out"; fail "the wait with the views read did not end new at the round change ($OUT)"; }
[ "$(starts)" -ge 1 ] || fail 'the wait started no views read'
grep -q "^start [0-9]* $(pwd -P)/$DV views --every 300\$" "$T/vtrace" || fail "the views were not read in $DV with --every 300: $(cat "$T/vtrace")"
[ -s "$DV/run" ] || fail "the views read left no record in $DV/run"
[ "$(jq -r '.devagents[0].file.written' "$J")" = 2026-12-04T10:00:00Z ] && [ "$(jq -r '.devagents[0].posted' "$J")" = 2026-12-04T09:00:00Z ] || fail "a read that finished did not reach the console: $(jq -c .devagents "$J")"

# a read that hangs: the wait ends new, then timeout, at their usual times, its output closed; the read alive after it, in its own group
rm -f "$DV/run"; echo hang > "$T/vmode"; s1=$(starts)
garbage; wt 20; [ "$OUT" = new ] && [ "$WS" -le 10 ] || { cp "$T/wo" "$T/out"; fail "a hanging views read moved the wait's new: $OUT after ${WS}s"; }
n=0; until [ -s "$T/child" ] || [ "$n" -ge 50 ]; do sleep 0.1; n=$((n + 1)); done; [ -s "$T/child" ] || fail 'the hanging views read never started'
runrec; P0=$RP; CH=$(cat "$T/child"); echo "$P0" >> "$T/pids"
[ -n "$P0" ] && kill -0 "$P0" 2>/dev/null && kill -0 "$CH" 2>/dev/null || fail 'the views read did not outlive the wait'
[ "$(ps -o pgid= -p "$P0" | tr -d ' ')" = "$P0" ] && [ "$(ps -o pgid= -p "$CH" | tr -d ' ')" = "$P0" ] || fail "the views read is not in a process group of its own, its child with it: $(ps -o pid=,pgid= -p "$P0" -p "$CH" | tr '\n' ';')"
calm; wt 3; [ "$OUT" = timeout ] && [ "$WS" -le 12 ] || { cp "$T/wo" "$T/out"; fail "a hanging views read moved the wait's timeout: $OUT after ${WS}s"; }
[ "$(starts)" = $((s1 + 1)) ] || fail "a second wait started another read while one ran: $(($(starts) - s1)) started"
# past its limit, its process group is stopped, its child too though it ignores TERM and its leader has ended; the next wait starts another
calm; wt 2 1; n=0; while { kill -0 "$P0" 2>/dev/null || kill -0 "$CH" 2>/dev/null; } && [ "$n" -lt 50 ]; do sleep 0.1; n=$((n + 1)); done
! kill -0 "$P0" 2>/dev/null && ! kill -0 "$CH" 2>/dev/null || fail 'the views read past its limit was not stopped with its child'
[ "$OUT" = timeout ] || { cp "$T/wo" "$T/out"; fail "the stop at the limit moved the wait's outcome ($OUT)"; }
calm; wt 2; [ "$(starts)" -ge $((s1 + 2)) ] || fail "the next wait started no new read after the stop: $(($(starts) - s1)) started"
runrec; echo "$RP" >> "$T/pids"; [ -n "$RP" ] && [ "$RP" != "$P0" ] || fail 'the run record still names the stopped read'
n=0; until [ "$(cat "$T/child")" != "$CH" ] || [ "$n" -ge 50 ]; do sleep 0.1; n=$((n + 1)); done
kill -s KILL -- "-$RP" 2>/dev/null || :; n=0; while kill -0 "$RP" 2>/dev/null && [ "$n" -lt 50 ]; do sleep 0.1; n=$((n + 1)); done; rm -f "$DV/run"

# a read that fails at each tick: said once a wait, and the console's why for a DevAgent with no view (one a failed read finds keeps it)
rm -f "$DV/t.json"; echo fail > "$T/vmode"; s2=$(starts); calm; wt 10
[ "$(starts)" -ge $((s2 + 2)) ] || fail "the failing read did not run again at the ticks: $(($(starts) - s2)) started"
[ "$(grep -c '^views unread — gh: down$' "$T/wo")" = 1 ] || { cp "$T/wo" "$T/out"; fail 'a failing read was not said once in the wait'; }
[ "$OUT" = timeout ] || { cp "$T/wo" "$T/out"; fail "a failing read moved the wait's outcome ($OUT)"; }
[ "$(jq -r '.devagents[0].why' "$J")" = 'views unread — gh: down' ] || fail "the failed read's line is not the console's why: $(jq -c .devagents "$J")"

# GitHub manual: the wait refuses and nothing is started
runrec; n=0; while [ -n "$RP" ] && kill -0 "$RP" 2>/dev/null && [ "$n" -lt 50 ]; do sleep 0.1; n=$((n + 1)); done
mode manual; s3=$(starts); wt 2; [ "$RC" != 0 ] || fail 'a wait in GitHub manual did not refuse'
sleep 1; [ "$(starts)" = "$s3" ] || fail 'a wait in GitHub manual started the views'
echo 'vid-console-devagents: ok'
