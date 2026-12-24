#!/bin/sh
# Purpose: selftest case — DevAgent's runs live in a process group of their own where there is no terminal, too (devagent/group.sh). A dash with no
# terminal, Debian's and Ubuntu's sh under a tool that gives its commands none, refuses `set -m`. In a session with no terminal, with the sh here
# and with dash where it is another: a process started through `own` and `grp` is its group's own first, and the group is not its caller's; a
# real run of the fixture project started by run.sh start is too, and goes on once its caller's whole group is killed; run.sh stop then ends it
# and what its test step started. Skips where devagent/ is absent, or where neither setsid nor perl is there to make the session. Env: CHECKS.
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); RUN=$RT/devagent/test-manager/run.sh; GR=$RT/devagent/group.sh
if command -v setsid > /dev/null 2>&1; then NT='setsid'; elif command -v perl > /dev/null 2>&1; then NT=perl; else echo 'needs setsid or perl'; exit 77; fi
T=$(cd "$(mktemp -d)" && pwd -P); PS=''
trap 'for p in $PS; do kill "$p" 2>/dev/null || true; done; for g in $(cat "$T"/work/runs/*/groups 2>/dev/null || true); do kill -s TERM -- "-$g" 2>/dev/null || true; done; rm -rf "$T"' EXIT
mkdir "$T/home" "$T/env"; HOME=$T/home; DEVAGENT_ENVIRONMENTS=$T/env; export HOME DEVAGENT_ENVIRONMENTS
fail() { echo "devagent-no-terminal: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
# noterm <command…>: in a session of its own, so with no terminal, and waited for
noterm() { if [ "$NT" = setsid ]; then ( exec setsid "$@" ) < /dev/null & else ( exec perl -e 'use POSIX (); POSIX::setsid(); exec @ARGV or exit 127' "$@" ) < /dev/null & fi; NP=$!; wait "$NP"; }
pg() { ps -o pgid= -p "$1" 2>/dev/null | tr -d ' '; }
SHS=sh; D0=$(command -v dash 2>/dev/null || true); [ -z "$D0" ] || SHS="sh $D0"
cat > "$T/g.sh" <<'G'
. "$1"; own; ( cd / && grp sleep 60 ) > /dev/null 2>&1 < /dev/null & echo "$!" > "$2"; ps -o pgid= -p $$ | tr -d ' ' > "$2.me"; sleep 1
G
for s in $SHS; do rm -f "$T/p" "$T/p.me"; noterm "$s" "$T/g.sh" "$GR" "$T/p" > "$T/out" 2>&1 || fail "$s: group.sh"
  P=$(cat "$T/p"); PS="$PS $P"; [ "$(pg "$P")" = "$P" ] && [ "$P" != "$(cat "$T/p.me")" ] || fail "$s, no terminal: the process $P is in the group $(pg "$P"), its caller's is $(cat "$T/p.me")"
  ! grep -q "can't access tty" "$T/out" || fail "$s: the shell's warning is shown"; kill "$P"; done
# a real run, its caller's group killed as soon as start returns
. "$CHECKS/selftest/fixtures/devagent-project.sh"; sp_project; S=$T/work/dev-setup.txt; H=$(printf %s "$SP_C" | cut -c1-12); k=0
cat > "$T/s.sh" <<'G'
o=$1; shift; "$@" > "$o" 2> "$o.err"; echo "$?" > "$o.rc"; ps -o pgid= -p $$ | tr -d ' ' > "$o.me"; sleep 60
G
for s in $SHS; do k=$((k + 1)); O=$T/start$k; ( noterm "$s" "$T/s.sh" "$O" "$s" "$RUN" start --setup "$S" --ask "pr-$k-$H" --commit "$SP_C" --select quiet --engines alpha ) > /dev/null 2>&1 & W0=$!
  n=0; while [ ! -s "$O.me" ]; do n=$((n + 1)); [ "$n" -lt 60 ] || fail "$s: run.sh start did not return"; sleep 1; done
  [ "$(cat "$O.rc")" = 0 ] || { cat "$O.err" >&2; fail "$s: run.sh start"; }; D=$(cat "$O"); P=$(cat "$D/pid"); PS="$PS $P"; C=$(cat "$O.me")
  [ "$(pg "$P")" = "$P" ] && [ "$P" != "$C" ] || fail "$s, no terminal: the run $P is in the group $(pg "$P"), its caller's is $C"
  kill -s KILL -- "-$C"; wait "$W0" 2>/dev/null || true
  n=0; while [ ! -s "$D/groups" ]; do n=$((n + 1)); [ "$n" -lt 60 ] || fail "$s: the run started no step"; kill -0 "$P" 2>/dev/null || fail "$s: the run ended with its caller"; sleep 1; done; sleep 3
  kill -0 "$P" 2>/dev/null && [ ! -f "$D/exit" ] || fail "$s: the run ended with its caller's group"
  G=$(tail -n 1 "$D/groups"); [ "$(pg "$G")" = "$G" ] || fail "$s: the step $G is in the group $(pg "$G")"
  sh "$RUN" stop "$D" > "$T/out" 2>&1 || fail "$s: run.sh stop"; RC=0; sh "$RUN" wait "$D" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 3 ] || fail "$s: the stopped run ($RC)"
  ! kill -s 0 -- "-$G" 2>/dev/null || fail "$s: what the step started outlives the stop"; done
echo 'devagent-no-terminal: ok'
