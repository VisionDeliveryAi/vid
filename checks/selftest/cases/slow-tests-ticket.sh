#!/bin/sh
# Purpose: selftest case — a ticket for the slowest tests at a stage's close (the testing strategy, part N), checks/results.sh slow and checks/close.sh close-stage, on stage
# 1's toy and the fake gh, in GitHub auto. The full run's newest reports: each test's time summed by its name over chunks and engines; the ten slowest at half of
# the whole or more, and 300 seconds at least, one task ticket into the next stage, them and their seconds in its why, before the stage's close is recorded, once. Less than half, under 300 seconds,
# fewer than eleven timed tests, or reports with no times, none. In the last stage none, and none in GitHub manual. A ticket the writer refuses is said and the stage closes; one that could not
# be posted leaves the stage open for the next call. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}" "${T:?}.k"' EXIT
fail() { echo "slow-tests-ticket: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/sign-off.sh"
ok_cl; ok_okay 1; proved "$O"; mkdir -p "$K/d1" "$K/cs" "$K/w1"; : > "$K/d1/passed"; : > "$K/cs/passed"; : > "$K/cs/done"; echo 'no screens' > "$K/w1/none"; so_paid 1
# xml <n> <seconds> <prefix> [<n> <seconds> <prefix>]…: a whole cases file, its tests <prefix>1 to <prefix>n, each that long ('' no time)
xml() { echo '<?xml version="1.0"?><testsuite name="toy">'; while [ $# -gt 0 ]; do awk -v n="$1" -v s="$2" -v p="$3" 'BEGIN { for (i = 1; i <= n; i++) printf "<testcase name=\"%s%d\"%s/>\n", p, i, (s == "" ? "" : " time=\"" s "\"") }'; shift 3; done; echo '</testsuite>'; }
# put2 <k> <xml's>: attempt k of the rest chunk, in place of the one before
put2() { Q=req-$C3N-p1cx-$1; shift; rm -rf "$T/r/$Q"; rr_put "$Q" results.txt "$(printf 'by: TM\ncommit: %s' "$X")"; rr_put "$Q" cases-alpha.xml "$(xml "$@")"; send "$Q"; fetch; }
sl() { RC=0; sh "$RS" slow --stage 1 > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "slow exited $RC"; }
sl; [ ! -s "$T/out" ] || fail 'the toy, of a few seconds, has slow tests'
# nine of 40 s and one in both engines (4 s in each), beside 40 of 5 s; the toy's own rows are 1 s each in each engine
put2 2 9 40 'heavy ' 1 4 'both &amp; ' 40 5 'light '; Q=req-$C3N-p2c1-2; rr_put "$Q" results.txt "$(printf 'by: TM\ncommit: %s' "$X")"; rr_put "$Q" cases-beta.xml "$(xml 1 4 'both &amp; ')"; send "$Q"; fetch
sl; [ "$(sed -n 1p "$T/out" | cut -d' ' -f1)" = slow ] && [ "$(sed 1d "$T/out" | grep -c .)" = 10 ] && [ "$(sed -n 2p "$T/out")" = "40.000${TAB}heavy 1" ] && [ "$(sed -n 11p "$T/out")" = "8.000${TAB}both & 1" ] || fail 'the ten slowest'
S=$(sed -n '1s/^slow \([0-9]*\) of.*/\1/p' "$T/out"); [ "$S" -ge 50 ] && [ "$S" -lt 75 ] || fail "their share: $S"
put2 3 10 40 'heavy ' 60 10 'light '; sl; [ ! -s "$T/out" ] || fail 'less than half, and said'
# the floor in time: 299 seconds, 300; fifteen tests of a minute; ten timed tests (5 of them the toy's), eleven
put2 3 10 29.9 'heavy ' 40 1 'light '; sl; [ ! -s "$T/out" ] || fail 'under 300 seconds, and said'; put2 3 10 30 'heavy ' 40 1 'light '; sl; grep -q '^slow ' "$T/out" || fail '300 seconds, and not said'
put2 3 15 60 'heavy '; sl; grep -q '^slow ' "$T/out" || fail 'fifteen tests of a minute, and not said'
put2 3 5 100 'heavy '; sl; [ ! -s "$T/out" ] || fail 'ten timed tests, and said'; put2 3 6 100 'heavy '; sl; grep -q '^slow .*, 11 tests$' "$T/out" || fail 'eleven timed tests, and not said'
put2 4 30 '' 'light '; sl; [ ! -s "$T/out" ] || fail 'times a report does not give'
# the close: the summary written, as the owner's reads
cs summary --stage 1; [ "$RC" = 0 ] || fail 'no facts'; W1N=$(awk -F'\t' '$1 == "working" { print $3; exit }' "$K/facts.txt"); DI=$(awk -F'\t' '$1 == "decided" { print $2 }' "$K/facts.txt" | paste -sd ',' -); WK=$(sed -n 's/^walk	//p' "$K/facts.txt" | head -n 1)
printf '**Working now:** %s · **Went back:** nothing · **Decided for you:** %s · %s\n' "$W1N" "${DI:-nothing}" "$WK" > "$K/summary.md"; LM=$(awk -F'\t' '$1 == "limit" { print $2 }' "$K/facts.txt"); [ -z "$LM" ] || fail "the toy has a known limit: $LM"
G=$T/gh; ni() { ls "$G/issues" | grep -c .; }; keep; n0=$(ni)
close_() { cs close-stage --stage 1; [ "$RC" = 0 ] || fail "the close exited $RC ($1)"; ok '^stage-closed 1 at [0-9a-f]*$'; }
none_() { close_ "$1"; no '^slow-tests'; [ "$(ni)" = "$n0" ] || fail "a ticket ($1)"; ! grep -q '^slow-tests ' .vid/metrics-events || fail "an event ($1)"; back_; }
none_ 'no times'
put2 5 10 40 'heavy ' 60 10 'light '; close_ 'less than half'; [ "$(cat "$K/slow")" = none ] && [ "$(ni)" = "$n0" ] || fail 'less than half, and a ticket'; back_
put2 5 10 29.9 'heavy ' 40 1 'light '; close_ 'under the floor'; [ "$(cat "$K/slow")" = none ] && [ "$(ni)" = "$n0" ] || fail 'under the floor, and a ticket'; back_
put2 5 10 40 'heavy ' 40 5 'light '; keep
close_ 'half'; ok '^slow-tests 1 [0-9]* #[0-9]*$'; m=$(sed -n 's/^slow-tests 1 [0-9]* #\([0-9]*\)$/\1/p' "$T/out"); ok "^published $m\$"; B=$G/issues/$m/body; [ "$(ni)" = $((n0 + 1)) ] || fail 'not one ticket'
cp "$B" "$T/out"; for l in '- kind: task' '- serves: stage 2'; do grep -qxF -- "$l" "$B" || fail "the ticket has no line: $l"; done; for i in 1 10; do grep -qx "> heavy $i: 40.000 s" "$B" || fail "the ticket does not name heavy $i"; done; ! grep -q 'light ' "$B" || fail 'it names a quick test'
grep -q '^> TASK-[0-9]*-1 | Each test named above runs in less time than it did, with its criterion.s whole promise as it was, and it fails again under a break of that criterion' "$B" || fail 'its line'; ! grep -qx -- '- tooling: yes' "$B" || fail 'a tooling task'
grep -qx "t[0-9]* #$m" "$K/slow" && grep -q "^slow-tests stage=1 share=[0-9]* task=t[0-9]*:#$m " .vid/metrics-events || fail 'not on record'
cs close-stage --stage 1; ok '^stage 1 closed already'; [ "$(ni)" = $((n0 + 1)) ] || fail 'a second ticket'
# a later candidate of the same stage makes no second one
grep -v '^stage-closed 1 ' .vid/tw/handed > "$T/h"; cat "$T/h" > .vid/tw/handed; mkdir -p "$K/../0"; mv "$K/slow" "$K/../0/slow"; close_ 'a later candidate'; no '^slow-tests'; [ "$(ni)" = $((n0 + 1)) ] || fail 'a later candidate: a second ticket'; back_
# one that could not be posted: the stage stays open, the next call posts it and closes; one the writer refuses holds nothing
mkdir -p "$T/b1"; printf '#!/bin/sh\n[ "$1 $2" != "issue create" ] || { echo "gh: no answer" >&2; exit 1; }\nexec %s "$@"\n' "'$(command -v gh)'" > "$T/b1/gh"; chmod +x "$T/b1/gh"; P0=$PATH; PATH=$T/b1:$PATH; cs close-stage --stage 1; PATH=$P0
[ "$RC" = 1 ] && grep -q 'the task for the slowest tests could not be issued' "$T/out" && ! grep -q '^stage-closed 1 ' .vid/tw/handed && [ ! -e "$K/slow" ] || fail "a ticket not posted ($RC)"; close_ 'the next call'; ok '^slow-tests 1 '; [ "$(ni)" = $((n0 + 1)) ] || fail 'the next call: not one ticket'; back_
{ grep -v '^engines ' .vid/tw/handed || :; } > "$T/h"; cat "$T/h" > .vid/tw/handed; close_ 'a ticket the writer refuses'; ok '^slow-tests 1 refused: '; [ "$(cat "$K/slow")" = refused ] && [ "$(ni)" = "$n0" ] || fail 'a refused ticket'; grep -q '^slow-tests stage=1 .*task=refused ' .vid/metrics-events || fail 'a refusal is not on record'; back_
# GitHub manual, and the last stage
mkdir -p .vid/plan; printf 'setup-answered key=github-mode value="manual" words="the toy" at=2026-11-24T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied; none_ 'GitHub manual'
awk '/^STAGE-0*1[ |]/ { l = $0; next } { print } /^STAGE-0*2[ |]/ { print l }' STAGES.md > "$T/st"; cat "$T/st" > STAGES.md   # stage 1's line last, so the last stage is it
none_ 'the last stage'
echo 'slow-tests-ticket: ok'
