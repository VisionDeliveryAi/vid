#!/bin/sh
# Purpose: selftest case — a passing run's report is pushed even where the run folder refuses a repository (a synced mount, say). A stub
# git, first on the PATH, refuses `init` under the work folder's runs/ as such a mount refused to write .git/config. On the fixture
# project with a local bare repository as origin: a passing run ends `pushed vid-results/<id>`, exit 0; its branch holds what a run's
# report holds (the results and the cases file, by: TM first, the commit's author and its Role: line) and the same as a run with no
# stub; nothing is left in the machine's temporary space and no report folder in the run folder; a head's grade under the same stub is
# pushed too. With `init` refused in the temporary space as well, the run ends `not pushed`, exit 1, and its result names git init.
# Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh — the script it runs by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
R=$(cd "$CHECKS/.." && pwd -P)/devagent/test-manager/run.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; mkdir "$T/home" "$T/tmp" "$T/stub"; HOME=$T/home; export HOME
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "devagent-report-offmount: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
sp_project; cd "$T"
S=$T/work/dev-setup.txt; H=$(printf %s "$SP_C" | cut -c1-12); O="git -C $T/origin.git"; RG=$(command -v git)
# the stub: `git -C <dir> init`, or `git init` run in <dir>, refused when <dir> is under one of REFUSE's folders
cat > "$T/stub/git" <<EOF
#!/bin/sh
d=\$PWD; i=\$1; [ "\$1" != -C ] || { d=\$2; i=\$3; }
if [ "\$i" = init ]; then for r in \$REFUSE; do case \$d in "\$r"/*|"\$r") echo "error: could not write config file \$d/.git/config: Operation not permitted" >&2; exit 255 ;; esac; done; fi
exec "$RG" "\$@"
EOF
chmod +x "$T/stub/git"
st() { RC=0; ( PATH="$T/stub:$PATH"; TMPDIR=$T/tmp; REFUSE=$1; export PATH TMPDIR REFUSE; shift; sh "$R" "$@" ) > "$T/out" 2>&1 || RC=$?; }
tree() { $O ls-tree -r --name-only "vid-results/$1" | sed "s|^$1/||"; }
# a passing run, init refused in the run folders
A=pr-1-$H; st "$T/work/runs" run --setup "$S" --ask "$A" --commit "$SP_C" --select ROW-001 --engines alpha
[ "$RC" = 0 ] && grep -qx "pushed vid-results/$A-1" "$T/out" || fail "a passing run with git init refused in its run folder did not end pushed, exit 0 ($RC)"
[ "$(tree "$A-1" | paste -sd ' ' -)" = 'cases-alpha.xml results.txt' ] || fail "the pushed branch holds: $(tree "$A-1" | paste -sd ' ' -)"
$O show "vid-results/$A-1:$A-1/results.txt" | sed -n 1,2p | paste -sd ' ' - | grep -qx "by: TM commit: $SP_C" || fail 'the pushed results do not begin by: TM and the commit'
[ "$($O log -1 --format='%an|%s|%b' "vid-results/$A-1" | paste -sd ' ' - | sed 's/ *$//')" = "DevAgent TM|$A-1|Role: TM" ] || fail "the report's commit: $($O log -1 --format='%an|%s|%b' "vid-results/$A-1")"
[ -z "$(ls -A "$T/tmp")" ] || fail "left in the machine's temporary space: $(ls -A "$T/tmp")"
for d in "$T"/work/runs/*/; do [ ! -e "$d/report" ] || fail "a report folder was built in the run folder $d"; done
# the same run with no stub: the same files, the same results
sh "$R" run --setup "$S" --ask "$A" --commit "$SP_C" --select ROW-001 --engines alpha > "$T/out" 2>&1 || fail 'the run with no stub'
[ "$(tree "$A-1")" = "$(tree "$A-2")" ] || fail 'the branch differs from the one a run with no stub pushes'
# (but for the lines `took:` and `ran:`, which hold measured times)
[ "$($O show "vid-results/$A-1:$A-1/results.txt" | grep -vE '^(ran|took): ')" = "$($O show "vid-results/$A-2:$A-2/results.txt" | grep -vE '^(ran|took): ')" ] || fail 'the results differ from those a run with no stub pushes'
# a head's grade, init refused in the run folders
printf 'by: GR\ncommit: %s\nROW-001 kept\n' "$SP_C" > g.txt; G=grade-pr-1-$H
st "$T/work/runs" grade --setup "$S" --ask "$G" --file g.txt; [ "$RC" = 0 ] && grep -qx "pushed vid-results/$G-1" "$T/out" || fail "a grade with git init refused in the run folders was not pushed ($RC)"
[ "$(tree "$G-1")" = grade.txt ] || fail "the grade's branch holds: $(tree "$G-1" | paste -sd ' ' -)"
[ -z "$(ls -A "$T/tmp")" ] || fail "the grade left in the machine's temporary space: $(ls -A "$T/tmp")"
# init refused in the temporary space too: not pushed, exit 1, git init named, nothing left
st "$T/work/runs $T/tmp" run --setup "$S" --ask "$A" --commit "$SP_C" --select ROW-001 --engines alpha
[ "$RC" = 1 ] && sed -n 1p "$T/out" | grep -q "^not pushed: vid-results/$A-3" || fail "with git init refused everywhere the run did not end not pushed, exit 1 ($RC)"
sed -n 1p "$T/out" | grep -q 'git init' || fail "the result does not name the step that failed: $(sed -n 1p "$T/out")"
! $O rev-parse -q --verify "refs/heads/vid-results/$A-3" > /dev/null || fail 'a branch was pushed with git init refused'
[ -z "$(ls -A "$T/tmp")" ] || fail "the failed build left in the machine's temporary space: $(ls -A "$T/tmp")"
echo 'devagent-report-offmount: ok'
