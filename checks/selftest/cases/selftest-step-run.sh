#!/bin/sh
# Purpose: selftest case — the step run: checks/selftest/run.sh <case> … runs the cases it names and, with them, every case
# marked `# selftest-reads: the whole tree`, each once, and says so in one line before the verdicts. A copy of run.sh runs a
# planted suite: a and b, t marked the whole tree, u marked the whole tree that fails, f marked its fixture alone. `run.sh a`
# runs a, t and u, not b or f, names t and u in its line, reports u's failure and exits 1; `run.sh a t` runs t once; a name
# with no case is refused before anything runs, exit 2; with no names every case runs, as before. A nested case is named
# and matched by its path from cases/: sub/w, marked the whole tree, runs with a; sub/a, unmarked, does not. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "selftest-step-run: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
S=$T/s/checks/selftest; mkdir -p "$S/cases"; cp "$CHECKS/selftest/run.sh" "$S/run.sh"
# plant <name> <mark or empty> <exit>: a case that writes its name to $T/ran, then exits so
plant() { case $1 in */*) mkdir -p "$S/cases/${1%/*}" ;; esac; { printf '#!/bin/sh\n# Purpose: planted. Env: CHECKS.\n'; [ -z "$2" ] || printf '# selftest-reads: %s — planted\n' "$2"; printf 'echo %s >> "%s/ran"\nexit %s\n' "$1" "$T" "$3"; } > "$S/cases/$1.sh"; }
plant a '' 0; plant b '' 0; plant t 'the whole tree' 0; plant u 'the whole tree' 1; plant f 'its fixture alone' 0; plant sub/a '' 0; plant sub/w 'the whole tree' 0
# run <names>…: run.sh in the planted suite, its exit in RC, the cases that ran in RAN, one a line, sorted
run() { : > "$T/ran"; RC=0; ( cd "$T/s" && VID_SELFTEST_WORKERS=2 VID_SELFTEST_CASE_SECONDS=60 sh checks/selftest/run.sh "$@" ) > "$T/out" 2>&1 || RC=$?; RAN=$(sort "$T/ran" | tr '\n' ' '); }
run a
[ "$RAN" = 'a sub/w t u ' ] || fail "run.sh a ran: $RAN (not a, sub/w, t and u)"
[ "$RC" = 1 ] || fail "run.sh a exited $RC with u failing"
grep -q '^selftest: u FAILED TO CONVICT' "$T/out" || fail "u's failure was not reported"
l=$(grep '^selftest: a step run — ' "$T/out" || true); [ "$(printf '%s\n' "$l" | grep -c .)" = 1 ] || fail 'no step-run line, or more than one'
printf '%s\n' "$l" | grep -q '^selftest: a step run — 1 named; the courts that read the whole tree run with them: ' || fail "the step-run line: $l"
for n in t u sub/w; do printf '%s\n' "$l" | sed 's/.*run with them: //' | tr ', ' '\n\n' | grep -qx "$n" || fail "the step-run line does not name $n: $l"; done
[ "$(grep -n '^selftest: a step run' "$T/out" | cut -d: -f1)" -lt "$(grep -n '^selftest: [a-z]* \(convicts\|FAILED\)' "$T/out" | head -n 1 | cut -d: -f1)" ] || fail 'the step-run line does not come before the verdicts'
run a t
[ "$RAN" = 'a sub/w t u ' ] || fail "run.sh a t ran: $RAN (t not once)"
[ "$(grep -c '^selftest: t convicts$' "$T/out")" = 1 ] || fail 't has not one verdict'
run sub/a
[ "$RAN" = 'sub/a sub/w t u ' ] || fail "run.sh sub/a ran: $RAN (not sub/a, sub/w, t and u)"
run a nosuch
[ "$RC" = 2 ] || fail "an unknown name exited $RC, not 2"
grep -qx 'selftest: no case nosuch' "$T/out" || fail 'the unknown name was not named'
[ -z "$RAN" ] || fail "an unknown name ran: $RAN"
run
[ "$RAN" = 'a b f sub/a sub/w t u ' ] || fail "run.sh with no names ran: $RAN (not all seven)"
[ "$RC" = 1 ] || fail "run.sh with no names exited $RC with u failing"
! grep -q 'a step run' "$T/out" || fail 'run.sh with no names printed the step-run line'
echo 'selftest-step-run: ok'
