#!/bin/sh
# Purpose: selftest case — a test run does not end with the session that started it. When a session or the desktop app ends, what its
# background commands left in their own process group is stopped, so `run.sh start` gives the run a session of its own: the run leads its process
# group, which is not the caller's, and a TERM to the caller's whole group leaves it alive, to push its report. Skips where devagent/ is
# absent (a project's layout) or perl is (it plays the ending session). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh — the script it runs by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }; command -v perl > /dev/null 2>&1 || { echo 'needs perl'; exit 77; }
R=$(cd "$CHECKS/.." && pwd -P)/devagent/test-manager/run.sh
T=$(cd "$(mktemp -d)" && pwd -P); D=''; trap '[ -z "$D" ] || sh "$R" stop "$D" > /dev/null 2>&1 || true; for q in $(cat "$T/product.pid" 2>/dev/null); do kill "$q" 2>/dev/null || true; done; rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "devagent-run-own-session: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
sp_project; cd "$T"; S=$T/work/dev-setup.txt; H=$(printf %s "$SP_C" | cut -c1-12)
sed 's/^run: .*/run: sleep 5; sh tests\/runner.sh/' "$S" > "$T/work/slow.txt"
# the session: a group of its own, in which the run is started; then the whole group is stopped, as an ending session stops it
cat > "$T/session.sh" <<'E2'
sh "$1" start --setup "$2" --commit "$3" --ask "$4" --select ROW-001 --engines alpha > "$5" 2>&1; echo $? > "$5.rc"; exec sleep 120
E2
perl -e 'use POSIX (); POSIX::setsid(); exec @ARGV or exit 127' sh "$T/session.sh" "$R" "$T/work/slow.txt" "$SP_C" "pr-1-$H" "$T/out" < /dev/null & G=$!
n=0; while [ ! -s "$T/out.rc" ]; do n=$((n + 1)); [ "$n" -lt 60 ] || { kill -s KILL -- "-$G" 2>/dev/null || true; fail 'start did not return'; }; sleep 1; done
D=$(tail -n 1 "$T/out"); [ -d "$D" ] || { kill -s KILL -- "-$G" 2>/dev/null || true; fail 'start named no run folder'; }; p=$(cat "$D/pid"); g=$(ps -o pgid= -p "$p" 2>/dev/null | tr -d ' ')
kill -s TERM -- "-$G"; wait "$G" 2>/dev/null || true
[ "$g" != "$G" ] || fail "the run stands in the process group of the session that started it, and ends with it"
n=0; while [ ! -f "$D/exit" ]; do kill -0 "$p" 2>/dev/null || [ -f "$D/exit" ] || fail 'the run died with the session that started it'; n=$((n + 1)); [ "$n" -lt 90 ] || fail 'the run did not end'; sleep 1; done
[ "$(cat "$D/exit")" = 0 ] && git -C "$T/origin.git" rev-parse -q --verify "refs/heads/vid-results/pr-1-$H-1" > /dev/null || fail "the run that outlived its session pushed no report: $(cat "$D/result")"
echo 'devagent-run-own-session: ok'
