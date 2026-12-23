#!/bin/sh
# Purpose: selftest case — what the team's own report says has no test reaches ViD's own review (SP-F88), on GitHub manual's toy and the
# fake gh (fixtures/accept.sh, review.sh). A report whose every case passes holds a report.md: its section Known limits and gaps, with a
# deeper heading in it, and one line elsewhere that says a row of the ticket is untested, are in the review's brief, line by line, by the
# report's name; its other sections, a line on another ticket's row and the machine lines of results.txt are not. With no such words in
# any report the brief has no such part. Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
[ -f "$CHECKS/../skills/vid-accept-step/passes/review.md" ] || exit 77
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/accept.sh"; . "$CHECKS/selftest/fixtures/review.sh"
fail() { echo "manual-review-gaps: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
ac_project "$T/p" || fail 'the toy could not be made'
# brief <branch>: its pull request merged, the report ci-<branch> there (with $T/md as its report.md, when there), the review prepared: $T/out its brief
brief() { rv_pr merge "$1" "ticket: #$AC_N" "app/$1.txt" a; h=$(printf %.12s "$RV_M"); ac_report "ci-$1" 'A. Person' "$RV_M" 'u.xml=ROW-001=pass ROW-012=pass'
  [ ! -f "$T/md" ] || { cp "$T/md" "$T/r/ci-$1/report.md"; ac_send "ci-$1"; }
  sh "$CHECKS/github.sh" results-fetch > "$T/out" 2>&1 && sh "$CHECKS/round.sh" read > "$T/out" 2>&1 && sh "$CHECKS/review.sh" prepare "step-$AC_N" "$h" > "$T/out" 2>&1 || fail "$1: no brief"; cp ".vid/round/review/step-$AC_N-$h/brief.md" "$T/out"; }
brief plain; ! grep -q '^## What the reports themselves say' "$T/out" || fail 'a report that says nothing has the part'
printf '# Results\n\nAll green. ROW-012 passes.\nThe second page of ROW_012 is untested here.\nROW-099 is untested too.\n\n## Known limits and gaps\n\n- ROW-001: the refusal of a second digest has no test yet\n\n### Later\n\n- the empty digest\n\n## How it ran\n\n- on one machine\n' > "$T/md"
brief gaps; sed -n '/^## What the reports themselves say has no test$/,/^## The spec$/p' "$T/out" | grep '^- ' > "$T/g" || fail 'the brief does not hold what the report says has no test'
printf -- '- ci-gaps report.md: %s\n' 'The second page of ROW_012 is untested here.' '- ROW-001: the refusal of a second digest has no test yet' '### Later' '- the empty digest' > "$T/w"
cmp -s "$T/g" "$T/w" || { cp "$T/g" "$T/out"; fail 'the part does not hold those lines, and those alone'; }
exit 0
