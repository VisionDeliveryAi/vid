#!/bin/sh
# Purpose: selftest case — a case's time limit is counted in the machine's fair seconds: above its cores, a wall second
# counts as cores / load of the limit, and at 4 times the limit a case is stopped whatever the load. A copy of run.sh runs
# a planted suite at a limit of 2 s, the load set by VID_SELFTEST_LOAD: at 3 times the cores a case that sleeps 5 s
# convicts (the stretch alone, below the cap); at 50 times the cores a case that hangs is reported `TIMED OUT after 2 s`
# no sooner than about 4 × 2 s and soon after, its child gone (the cap, where the stretch alone would give 100 s); at a
# load of 0 the 5 s case times out at 2 s, as before. And a load reading that blocks (a planted sysctl that reports
# 50 times the cores once, then hangs) holds no case past 4 × its limit: the cap counts wall time. Env: CHECKS.
set -eu
T=$(mktemp -d); TMPDIR=$T; export TMPDIR
# the cleanup stops a planted child only while its pid is still that child, a `sleep`: a pid is never killed by number alone
trap 'set +e; for f in "$T"/kid.*; do [ -f "$f" ] || continue; k=$(cat "$f"); [ "$(ps -o comm= -p "$k" 2>/dev/null)" = sleep ] && kill -KILL "$k" 2>/dev/null; done; rm -rf "$T"; true' EXIT
fail() { echo "selftest-load-stretch: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
C=$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 1); case "$C" in ''|*[!0-9]*|0) C=1 ;; esac
# suite <dir> <case>: a checks/selftest/ of a copy of the runner and one planted case
suite() { mkdir -p "$1/checks/selftest/cases"; cp "$CHECKS/selftest/run.sh" "$1/checks/selftest/run.sh"
  case $2 in
    five) printf '#!/bin/sh\nsleep 5\nexit 0\n' ;;
    hangs) printf '#!/bin/sh\nsleep 300 & echo $! > "%s/kid.hangs"\nwait\n' "$T" ;;
  esac > "$1/checks/selftest/cases/$2.sh"; }
# run <dir> <load>: the runner at a limit of 2 s and the given load (none: the machine's reading), its seconds in SEC
run() { s=$(date +%s); RC=0; ( cd "$1" && if [ "$2" = none ]; then unset VID_SELFTEST_LOAD; else VID_SELFTEST_LOAD=$2; export VID_SELFTEST_LOAD; fi
  VID_SELFTEST_WORKERS=1 VID_SELFTEST_CASE_SECONDS=2 sh checks/selftest/run.sh ) > "$T/out" 2>&1 || RC=$?; SEC=$(($(date +%s) - s)); }
# the stretch: at 3 times the cores the 2 s limit is about 6 s of wall time, so a case of 5 s convicts
suite "$T/a" five; run "$T/a" $((3 * C))
[ "$RC" = 0 ] && grep -qx 'selftest: five convicts' "$T/out" || fail "a 5 s case at a limit of 2 s and a load of 3 times the cores did not convict ($RC)"
# the cap: at 50 times the cores the stretch alone would be 100 s; the hung case is stopped at 4 × 2 s and its stop
suite "$T/h" hangs; run "$T/h" $((50 * C))
[ "$RC" = 1 ] && grep -qx 'selftest: hangs TIMED OUT after 2 s' "$T/out" || fail "a hung case under a load of 50 times the cores was not reported TIMED OUT after 2 s ($RC)"
[ "$SEC" -ge 7 ] || fail "the hung case was stopped after $SEC s, before the stretch's cap of 8 s"
[ "$SEC" -le 25 ] || fail "the hung case was stopped after $SEC s, past 4 × its limit and its stop"
k=$(cat "$T/kid.hangs"); sleep 1; ! kill -0 "$k" 2>/dev/null || fail "the hung case's child $k outlived it"
# no load: the limit is the wall seconds, as before
run "$T/a" 0
[ "$RC" = 1 ] && grep -qx 'selftest: five TIMED OUT after 2 s' "$T/out" || fail "a 5 s case at a limit of 2 s and a load of 0 did not time out at 2 s ($RC)"
# a reading that blocks: the planted sysctl reports 50 times the cores, then hangs at every later reading; the hung case
# is still stopped at 4 × 2 s and its stop
mkdir "$T/bin"; printf '#!/bin/sh\nif [ -f "%s/read1" ]; then sleep 300 & echo $! > "%s/kid.sysctl.$$"; wait; fi\n: > "%s/read1"; echo "{ %s %s %s }"\n' "$T" "$T" "$T" $((50 * C)) $((50 * C)) $((50 * C)) > "$T/bin/sysctl"; chmod +x "$T/bin/sysctl"
rm -f "$T/kid.hangs"; PATH="$T/bin:$PATH" run "$T/h" none
[ -f "$T/read1" ] || fail 'the planted reading was never made: nothing is proved'
[ "$RC" = 1 ] && grep -qx 'selftest: hangs TIMED OUT after 2 s' "$T/out" || fail "a hung case beside a blocked load reading was not reported TIMED OUT after 2 s ($RC)"
[ "$SEC" -ge 7 ] && [ "$SEC" -le 25 ] || fail "beside a blocked load reading the hung case was stopped after $SEC s, not at 4 × its limit and its stop"
k=$(cat "$T/kid.hangs"); sleep 1; ! kill -0 "$k" 2>/dev/null || fail "the hung case's child $k outlived it"
echo 'selftest-load-stretch: ok'
