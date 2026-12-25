#!/bin/sh
# Purpose: selftest case — a process group is signalled in the one form every sh takes, `kill -s <signal> -- -<group>`. Where sh is dash, as on many
# Linux computers, `kill -TERM -- -<group>` is refused ("Illegal number: -"), so nothing is signalled and nothing is seen. No shipped script holds the refused
# form. Then the test manager's own there(), in each shell that is here: a group that lives, one that is gone, and one that may not be signalled, which
# is there. Then a whole run with dash as sh: a process its test left running is stopped and named. The last two need devagent/, the last dash. Env: CHECKS.
# selftest-reads: the whole tree — every script, for the refused form
set -eu
RT=$(cd "$CHECKS/.." && pwd -P); T=$(cd "$(mktemp -d)" && pwd -P); G=''
trap '[ -z "$G" ] || kill "$G" 2>/dev/null || true; for q in $(cat "$T/stray" "$T/product.pid" 2>/dev/null); do kill "$q" 2>/dev/null || true; done; rm -rf "$T"' EXIT; : > "$T/out"
fail() { echo "kill-group-form: $*" >&2; tail -n 20 "$T/out" >&2; exit 1; }
F='kill +-(0|[0-9]+|[A-Z]+) +--( |$)'; for x in 'TERM' 'KILL' '0' '9'; do printf 'kill -%s -- "-$g"\n' "$x"; done | grep -cE "$F" | grep -qx 4 || fail 'the scan does not find the refused form'
! echo 'kill -s TERM -- "-$g"' | grep -qE "$F" || fail 'the scan finds the right form'
for d in checks hooks devagent contract viewer skills agents templates seed; do [ ! -d "$RT/$d" ] || grep -rnE "$F" "$RT/$d" 2>/dev/null || :; done | grep -v '/kill-group-form\.sh:' > "$T/out" || :
[ ! -s "$T/out" ] || fail 'a script signals a group in a form dash refuses'
R=$RT/devagent/test-manager/run.sh; [ -f "$R" ] || { echo 'kill-group-form: ok (a project layout: no devagent)'; exit 0; }
sed -n '/^there() /p' "$R" > "$T/there"; [ -s "$T/there" ] || fail 'run.sh has no there()'
perl -e 'use POSIX (); POSIX::setsid(); exec "sleep", "300"' > /dev/null 2>&1 & G=$!; n=0; while [ "$(ps -o pgid= -p "$G" | tr -d ' ')" != "$G" ] && [ $n -lt 10 ]; do sleep 1; n=$((n + 1)); done
N=''; [ "$(id -u)" = 0 ] || N=$(ps -A -o uid= -o pgid= | awk '$1 == 0 && $2 > 1 { print $2; exit }')
for s in sh dash bash; do command -v "$s" > /dev/null 2>&1 || continue
  "$s" -c '. "$1"; there "$2"' x "$T/there" "$G" 2> "$T/out" || fail "$s: a group that lives is not seen"
  ! "$s" -c '. "$1"; there "$2"' x "$T/there" 999983 2> "$T/out" || fail "$s: a group that is gone is said to be there"
  [ -z "$N" ] || "$s" -c '. "$1"; there "$2"' x "$T/there" "$N" 2> "$T/out" || fail "$s: a group that may not be signalled is said to be gone"; done
kill "$G"; wait "$G" 2>/dev/null || :; G=''
command -v dash > /dev/null 2>&1 || { echo 'kill-group-form: ok (no dash here)'; exit 0; }
HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/devagent-project.sh"
sp_project; cd "$T"; mkdir -p dbin; ln -s "$(command -v dash)" dbin/sh; RC=0
PATH="$T/dbin:$PATH" "$T/dbin/sh" "$R" run --setup "$T/work/dev-setup.txt" --commit "$SP_C" --ask "pr-6-$(printf %s "$SP_C" | cut -c1-12)" --select stray --engines alpha > "$T/out" 2>&1 < /dev/null || RC=$?
[ -s "$T/stray" ] || fail "the run left nothing behind: the scene proves nothing (exit $RC)"
! kill -0 "$(cat "$T/stray")" 2>/dev/null || fail 'where sh is dash, what a run left running is not stopped'
grep -q '^leftovers: stopped group' "$T/out" || fail 'where sh is dash, what a run left running is not named'
echo 'kill-group-form: ok'
