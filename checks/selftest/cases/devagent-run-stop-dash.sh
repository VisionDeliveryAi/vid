#!/bin/sh
# Purpose: selftest case — a run is stopped where sh is dash and there is no terminal, as on a Linux computer. There the shell refuses its
# own job control, so a command given a process group that way has none, and a stop by that group reaches nothing. With dash as sh and no
# controlling terminal: a silent run past its silent-seconds: ends, with exit 3, its command gone; and so does a deployer's command past
# its seconds, by deploy.sh's own bounded. Skips where devagent/ is absent (a project's layout), or there is no dash or no perl. Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh, devagent/deployer/deploy.sh — the scripts it runs by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }; command -v dash > /dev/null 2>&1 && command -v perl > /dev/null 2>&1 || { echo 'needs dash and perl'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); R=$RT/devagent/test-manager/run.sh
T=$(cd "$(mktemp -d)" && pwd -P); Q=''; trap 'for q in $(cat "$T"/work/runs/*/pid 2>/dev/null) $Q $(cat "$T"/*.pid 2>/dev/null); do kill -KILL "$q" 2>/dev/null || true; done; sleep 3; rm -rf "$T"' EXIT   # the run first, then what it started; its beat ends within 2 s
HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "devagent-run-stop-dash: $*" >&2; tail -n 20 "$T/out" >&2 2>/dev/null; exit 1; }
sp_project; cd "$T"; mkdir -p "$T/dbin"; ln -s "$(command -v dash)" "$T/dbin/sh"
# under <seconds> <command …>: with dash as sh and no terminal; still alive past the seconds is a fail
under() { s=$1; shift; rm -f "$T/rc"; ( RC=0; PATH="$T/dbin:$PATH" perl -e 'use POSIX (); POSIX::setsid(); exec @ARGV or exit 127' "$@" > "$T/out" 2>&1 < /dev/null || RC=$?; echo "$RC" > "$T/rc" ) & Q=$!
  n=0; while [ ! -s "$T/rc" ] && [ "$n" -lt "$s" ]; do sleep 1; n=$((n + 1)); done; [ -s "$T/rc" ]; }
PATH="$T/dbin:$PATH" sh -c '[ -z "${BASH_VERSION:-}" ]' || fail 'sh is not dash: the scene proves nothing'
S=$T/work/w.txt; sed "s|^run: .*|run: echo \$\$ > '$T/tests.pid'; exec sleep 300|" "$T/work/dev-setup.txt" > "$S"; echo 'silent-seconds: 2' >> "$S"
under 90 "$T/dbin/sh" "$R" run --setup "$S" --commit "$SP_C" --ask red-1 --select ROW-001 --line 'rows: ROW-001' || fail 'a silent run is never stopped: its command has no process group to stop it by'
[ "$(cat "$T/rc")" = 3 ] && [ -s "$T/tests.pid" ] || fail "the silent run exited $(cat "$T/rc")"
! kill -0 "$(cat "$T/tests.pid")" 2>/dev/null || fail 'the stopped run left its command running'
# the deployer's
mkdir -p "$T/i/checkout"; { echo ". '$RT/devagent/own-session.sh'"; sed -n '/^bounded() {/,/^  RC=0;/p' "$RT/devagent/deployer/deploy.sh"; echo "bounded 2 '$T/i' 'echo \$\$ > \"$T/dep.pid\"; exec sleep 300'; exit \$RC"; } > "$T/b.sh"
grep -q '^bounded()' "$T/b.sh" || fail 'deploy.sh has no bounded(): the scene proves nothing'
under 45 "$T/dbin/sh" "$T/b.sh" || fail "a deployer's command past its seconds is never stopped"
[ "$(cat "$T/rc")" = 124 ] || fail "a deployer's command past its seconds: exit $(cat "$T/rc"), not 124"
echo 'devagent-run-stop-dash: ok'
