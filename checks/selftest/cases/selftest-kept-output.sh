#!/bin/sh
# Purpose: selftest case — a failed case's whole output is kept past the run, where the summary names it. A copy of checks/selftest/run.sh runs a planted
# suite with a temporary folder of its own: a case that fails after 60 lines, one that times out, and a listed flaky one failing both its
# runs in different words each have a file, named under the summary's failure line with the time the case ended, holding every line the case
# printed and, on its first line, its name and how it ended; the good case has none, and nothing else of the run is left. A run a retry
# rescued names the first failure's file; a run with no failure leaves nothing. Env: CHECKS.
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "selftest-kept-output: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
mkdir -p "$T/s/checks/selftest/cases"; Y=$T/s/checks/selftest; cp "$CHECKS/selftest/run.sh" "$Y/run.sh"
printf '#!/bin/sh\necho "all well"\n' > "$Y/cases/good.sh"
printf '#!/bin/sh\ni=1; while [ $i -le 60 ]; do echo "line $i"; i=$((i + 1)); done; echo "to stderr" >&2\nexit 3\n' > "$Y/cases/fails.sh"
printf '#!/bin/sh\necho "about to hang"\nsleep 60\n' > "$Y/cases/hangs.sh"
printf '#!/bin/sh\nif [ -f "%s/again" ]; then echo "second words"; exit "$(cat "%s/again")"; fi\necho 1 > "%s/again"; echo "first words"; exit 1\n' "$T" "$T" "$T" > "$Y/cases/shaky.sh"
echo 'cases/shaky.sh 2026-01-01 flaky, its cause not yet found' > "$Y/flaky"
run() { rm -rf "$T/tmp"; mkdir "$T/tmp"; RC=0; ( cd "$T/s" && TMPDIR=$T/tmp VID_SELFTEST_WORKERS=2 VID_SELFTEST_CASE_SECONDS=3 sh checks/selftest/run.sh ) > "$T/out" 2>&1 || RC=$?; }
# kept <words of the line's start>: the file the summary's line names for it, F; the line is after the summary, its time a time of this run
kept() { l=$(awk '/^ViD selftest: rejected/ || /rescued by a retry \(/ { on = 1 } on' "$T/out" | grep "^  $1: ended [0-9-]*T[0-9:]*Z, its whole output: " || true)
  [ "$(printf '%s\n' "$l" | grep -c .)" = 1 ] || fail "the summary does not name one kept output for $1"; F=${l#*its whole output: }; [ -f "$F" ] || fail "$1: no file at $F"
  t=${l#*: ended }; t=${t%%,*}; [ "$(printf '%s\n%s\n%s\n' "$A" "$t" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" | sort | sed -n 2p)" = "$t" ] || fail "$1 ended at $t, outside its run"
  case $(sed -n 1p "$F") in *"$2, ended $t") ;; *) fail "$1's file does not say how it ended: $(sed -n 1p "$F")" ;; esac; }
A=$(date -u +%Y-%m-%dT%H:%M:%SZ); run; [ "$RC" = 1 ] || fail "a suite with failures ended $RC"
kept fails 'exit status 3'; [ "$(grep -c '^line [0-9]*$' "$F")" = 60 ] && grep -qx 'to stderr' "$F" && [ "$(sed -n 1p "$F" | cut -d: -f1)" = cases/fails.sh ] || fail 'the failed case kept less than its whole output'
kept hangs 'timed out after 3 s'; grep -qx 'about to hang' "$F" || fail "the timed-out case's output is not kept"
kept shaky 'exit status 1'; grep -qx 'first words' "$F" || fail "the flaky case's first failure is lost to its retry"
kept 'shaky, its retry' 'exit status 1'; grep -qx 'second words' "$F" || fail "the retry's output is not kept"
[ "$(ls "$T/tmp" | wc -l | tr -d ' ')" = 1 ] && [ "$(ls "$(dirname "$F")" | wc -l | tr -d ' ')" = 4 ] || fail "more is left than the four failures: $(ls -R "$T/tmp")"
rm "$Y/cases/fails.sh" "$Y/cases/hangs.sh" "$T/again"; sed 's/echo 1 >/echo 0 >/' "$Y/cases/shaky.sh" > "$T/x"; cp "$T/x" "$Y/cases/shaky.sh"
A=$(date -u +%Y-%m-%dT%H:%M:%SZ); run; [ "$RC" = 0 ] && grep -q 'rescued by a retry' "$T/out" || fail "a rescued run ended $RC"
kept shaky 'exit status 1'; grep -qx 'first words' "$F" || fail "a rescued run does not keep the failure"
rm "$Y/cases/shaky.sh"; run; [ "$RC" = 0 ] && [ -z "$(ls -A "$T/tmp")" ] && ! grep -q 'whole output' "$T/out" || fail 'a run with no failure left something'
echo 'selftest-kept-output: ok'
