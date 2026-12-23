#!/bin/sh
# Purpose: selftest case — a stage's rest chunk, req-<issue>-p1cx, tells the runner itself which rows' tests to leave out, by the record's leave-form:, on the
# fixture project with a runner of this case's own, which lists each test it runs. A left-out row's test never runs, a longer id beside it and the tests of no row
# do; the ids given with two spaces between them, joined by |, by a word and by a repeated option; a name that writes the id another way runs, and leaves the
# report; none leaves nothing out; every row left out gives none left; --select stands as given; with no leave-form:, or none, the whole suite runs, the
# log saying so; another chunk's words never take the form; setup.md has the record's line and step 10, which proves it. Skips where devagent/ is absent (a
# project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/setup.md, devagent/test-manager/run.sh — the document and the script it reads by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
R=$CHECKS/../devagent/test-manager/run.sh; M=$CHECKS/../devagent/test-manager/setup.md
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "devagent-leave-form: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
sp_project; cd "$T"; O="git -C $T/origin.git"
# the runner: --not A|B, -k not (A or B) or --skip A --skip B leaves out each test whose name holds an id with no letter or digit next to it; else a pattern, as the fixture's
cat > dev/tests/runner.sh <<'R'
#!/bin/sh
ids=''; pat=${SELECTION:-.}
case ${SELECTION:-} in
  '--not '*) ids=${SELECTION#--not }; pat=. ;;
  '-k not ('*) ids=$(printf %s "$SELECTION" | sed 's/^-k not (//; s/)$//; s/ or /|/g'); pat=. ;;
  '--skip '*) ids=$(printf %s "$SELECTION" | sed 's/^--skip //; s/ --skip /|/g'); pat=. ;;
esac
: > "$SP_T/ran"
{ echo '<testsuite name="toy">'
  for c in tests/cases/*.sh; do n=$(basename "$c" .sh); printf '%s\n' "$n" | grep -Eq -- "$pat" || continue
    [ -z "$ids" ] || ! printf '%s\n' "$n" | grep -Eq "(^|[^A-Za-z0-9])($ids)([^A-Za-z0-9]|\$)" || continue
    echo "$n" >> "$SP_T/ran"; echo "<testcase name=\"$n\" time=\"1\"/>"; done
  echo '</testsuite>'; } > "$RESULTS"
R
rm dev/tests/cases/*; for n in ROW-001-home ROW-0010-near ROW-002-product ROW-005-value ROW_001-other-way about-prices; do echo 'exit 0' > "dev/tests/cases/$n.sh"; done
put() { ( cd dev && git add -A && sp_git commit -qm "$1" && git push -q origin main ); C=$(git -C dev rev-parse HEAD); }
put 'a runner that leaves out'
ALL='ROW-001-home ROW-0010-near ROW-002-product ROW-005-value ROW_001-other-way about-prices '
sed 's/^start: .*/start: true/; s/^stop: .*/stop: true/' work/dev-setup.txt > work/plain.txt
rec() { cp work/plain.txt work/dev-setup.txt; [ -z "${1:-}" ] || printf 'leave-form: %s\n' "$1" >> work/dev-setup.txt; }
run() { RC=0; ID=$1; shift; rm -f ran; sh "$R" run --setup "$T/work/dev-setup.txt" --commit "$C" --ask "$ID" "$@" > "$T/out" 2>&1 || RC=$?; L=$(ls -td work/runs/*/ | head -n 1)log; [ "$RC" = 0 ] || fail "$ID exited $RC"; }
ran() { tr '\n' ' ' < ran; }
sel() { sed -n 's/^== alpha, pass 1, selection \(.*\), at .*/\1/p' "$L"; }
names() { $O show "vid-results/$ID-1:$ID-1/cases-alpha.xml" | sed -n 's/.*<testcase name="\([^"]*\)".*/\1/p' | tr '\n' ' '; }
whole='the whole suite runs, the rows'
# three joiners: the runner is told every id, and never runs a left-out row's test; a longer id and the tests of no row run; the other way of writing leaves the report alone
i=20
for f in '--not <words:|>=--not ROW-001|ROW-005' '-k not (<words: or >)=-k not (ROW-001 or ROW-005)' '--skip <words: --skip >=--skip ROW-001 --skip ROW-005'; do
  rec "${f%%=*}"; i=$((i + 1)); run "req-$i-p1cx" --leave-out 'ROW-001  ROW-005'
  [ "$(sel)" = "${f#*=}" ] || fail "the form '${f%%=*}' was filled so: $(sel)"
  [ "$(ran)" = 'ROW-0010-near ROW-002-product ROW_001-other-way about-prices ' ] || fail "with '${f%%=*}' the runner ran: $(ran)"
  [ "$(names)" = 'ROW-0010-near ROW-002-product about-prices ' ] || fail "with '${f%%=*}' the report holds: $(names)"
  ! grep -q "$whole" "$L" || fail 'the log says the whole suite runs, with a form filled'; done
# none, and --select, each with a form in the record
run req-30-p1cx --leave-out none; [ "$(sel)" = all ] && [ "$(ran)" = "$ALL" ] && [ "$(names)" = "$ALL" ] && ! grep -q "$whole" "$L" || fail "none left out: $(sel); $(ran)"
run req-31-p1cx --leave-out ROW-001 --select 'ROW-00[25]'; [ "$(sel)" = 'ROW-00[25]' ] && [ "$(ran)" = 'ROW-002-product ROW-005-value ' ] || fail "--select did not stand as given: $(sel); $(ran)"
# another chunk of the close keeps its own words
run req-32-p1c1 --engines alpha --select ROW-005; [ "$(sel)" = ROW-005 ] && [ "$(ran)" = 'ROW-005-value ' ] || fail "a chunk's own words were changed: $(sel)"
# no line, and a runner with no such words: the whole suite runs, the log says it, and the report still leaves the rows out
i=40
for f in '' 'none — the runner has no such words'; do rec "$f"; i=$((i + 1)); run "req-$i-p1cx" --leave-out 'ROW-001 ROW-005'
  [ "$(sel)" = all ] && [ "$(ran)" = "$ALL" ] || fail "with leave-form: '$f' the runner ran: $(ran)"
  [ "$(names)" = 'ROW-0010-near ROW-002-product about-prices ' ] || fail "with leave-form: '$f' the report holds: $(names)"
  [ "$(grep -c "^$whole' cases dropped from the report: the record's leave-form: names no words\$" "$L")" = 1 ] || fail "with leave-form: '$f' the log does not say that the whole suite runs"
  run "req-$i-p1cx" --leave-out none; ! grep -q "$whole" "$L" || fail 'with nothing to leave out the log speaks of leaving out'; done
# every row left out, in a suite of rows alone: nothing runs, and the report says none left
rm dev/tests/cases/about-prices.sh dev/tests/cases/ROW_001-other-way.sh; put 'rows alone'; rec '--not <words:|>'
run req-50-p1cx --leave-out 'ROW-001 ROW-0010 ROW-002 ROW-005'; [ ! -s ran ] && [ -z "$(names)" ] || fail "every row left out, and the runner ran: $(ran)"
$O show vid-results/req-50-p1cx-1:req-50-p1cx-1/results.txt | grep -qx 'none left' || fail 'every row left out, and the report does not say none left'
# the guide: the record's line after select-form:, and step 10, whose proof comes before a form is written
sed -n '/^select-form: /{n;p;}' "$M" | grep -q '^leave-form: <the runner.s words>' || fail "setup.md's record has no leave-form: line after select-form:"
for s in 'JOIN what stands between two of them' '`none — <why>`' 'no letter or digit next to it' 'one of no row in the same file as ROW-10' 'in a group named after ROW-10' \
  'the other three run, and only ROW-10' 'nothing runs, and `run:` still writes its results report' 'one case too many is never written' "step 10's proof" 'the leave-form, or why none'; do
  tr '\n' ' ' < "$M" | tr -s ' ' | grep -qF "$s" || fail "setup.md does not say: $s"; done
[ "$(grep -c '^10\. \*\*Leaving cases out,\*\*' "$M")" = 1 ] || fail 'setup.md has no step 10'
exit 0
