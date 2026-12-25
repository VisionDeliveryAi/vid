#!/bin/sh
# Purpose: selftest case — the step run: checks/selftest/run.sh <case> … runs the cases it names and, with them, every case
# marked `# selftest-reads: the whole tree`, each once, and says so in one line before the verdicts. A copy of run.sh runs a
# planted suite: a and b, t marked the whole tree, u marked the whole tree that fails, f marked its fixture alone. `run.sh a`
# runs a, t and u, not b or f, names t and u in its line, reports u's failure and exits 1; `run.sh a t` runs t once; a name
# with no case is refused before anything runs, exit 2; with no names every case runs, as before. A nested case is named
# and matched by its path from cases/: sub/w, marked the whole tree, runs with a; sub/a, unmarked, does not. The planted
# tree is also a git repository with a file checks/x.txt, r marked `the files checks/x.txt` and s marked `the files
# checks/y.txt`: `run.sh --since <commit> a` runs r too, and not s, once x.txt changed after the commit, and says so in one
# line after the step run's (`none` while nothing changed); with no names it runs the whole-tree cases and r; `--list`
# prints the names the same arguments would run, one a line, and runs nothing; a commit git cannot read, or no repository,
# is refused before anything runs, exit 2. Env: CHECKS.
set -eu
T=$(mktemp -d); TMPDIR=$T; export TMPDIR; trap 'rm -rf "$T"' EXIT
fail() { echo "selftest-step-run: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
S=$T/s/checks/selftest; mkdir -p "$S/cases"; cp "$CHECKS/selftest/run.sh" "$S/run.sh"
# plant <name> <mark or empty> <exit>: a case that writes its name to $T/ran, then exits so
plant() { case $1 in */*) mkdir -p "$S/cases/${1%/*}" ;; esac; { printf '#!/bin/sh\n# Purpose: planted. Env: CHECKS.\n'; [ -z "$2" ] || printf '# selftest-reads: %s — planted\n' "$2"; printf 'echo %s >> "%s/ran"\nexit %s\n' "$1" "$T" "$3"; } > "$S/cases/$1.sh"; }
plant a '' 0; plant b '' 0; plant t 'the whole tree' 0; plant u 'the whole tree' 1; plant f 'its fixture alone' 0; plant sub/a '' 0; plant sub/w 'the whole tree' 0
plant r 'the files checks/x.txt' 0; plant s 'the files checks/y.txt' 0; echo one > "$T/s/checks/x.txt"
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
[ "$RAN" = 'a b f r s sub/a sub/w t u ' ] || fail "run.sh with no names ran: $RAN (not all nine)"
[ "$RC" = 1 ] || fail "run.sh with no names exited $RC with u failing"
! grep -q 'a step run' "$T/out" || fail 'run.sh with no names printed the step-run line'
! grep -q 'changed since' "$T/out" || fail 'run.sh with no names printed the changed-files line'
# --since: no repository yet, refused before anything runs
run --since HEAD a
[ "$RC" = 2 ] && [ -z "$RAN" ] || fail "--since with no repository exited $RC and ran: $RAN"
( cd "$T/s" && git init -q && git add -A && git -c user.name=selftest -c user.email=selftest@example.invalid -c commit.gpgsign=false commit -qm planted ) > /dev/null 2>&1 || fail 'the planted tree could not be committed'
B=$(cd "$T/s" && git rev-parse HEAD); B12=$(printf %.12s "$B")
run --since "$B" a
[ "$RAN" = 'a sub/w t u ' ] || fail "--since with nothing changed ran: $RAN (not a, sub/w, t and u)"
grep -qx "selftest: the cases that read a file changed since $B12: none" "$T/out" || fail 'with nothing changed, the changed-files line does not say none'
echo two > "$T/s/checks/x.txt"
run --since "$B" a
[ "$RAN" = 'a r sub/w t u ' ] || fail "--since with x.txt changed ran: $RAN (not a, r, sub/w, t and u)"
[ "$(grep -c 'changed since' "$T/out")" = 1 ] || fail 'not one changed-files line'
grep -qx "selftest: the cases that read a file changed since $B12: r" "$T/out" || fail 'the changed-files line does not name r alone'
[ "$(grep -n 'changed since' "$T/out" | cut -d: -f1)" = $(( $(grep -n '^selftest: a step run' "$T/out" | cut -d: -f1) + 1 )) ] || fail 'the changed-files line does not follow the step-run line'
run --since "$B"
[ "$RAN" = 'r sub/w t u ' ] || fail "--since with no names ran: $RAN (not r, sub/w, t and u)"
run --list --since "$B" a
[ "$RC" = 0 ] && [ -z "$RAN" ] || fail "--list exited $RC and ran: $RAN"
[ "$(tr '\n' ' ' < "$T/out")" = 'a r sub/w t u ' ] || fail "--list printed: $(tr '\n' ' ' < "$T/out") (not a, r, sub/w, t and u, one a line)"
run --since nosuchcommit a
[ "$RC" = 2 ] && [ -z "$RAN" ] || fail "a bad commit exited $RC and ran: $RAN"
grep -q 'nosuchcommit' "$T/out" || fail 'the bad commit is not named'
echo 'selftest-step-run: ok'
