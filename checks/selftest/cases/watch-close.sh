#!/bin/sh
# Purpose: selftest case — a stage closed while engineers watch carries the watch's line (ENGINEERS-WATCH EW-4.8), checks/close.sh on the
# writer's toy and the fake gh, as limit-in-summary closes stage 1: with a watcher: line and the watch read's checks and findings, the close's
# facts hold a watch fact and its report.md a `## The watch` section with the line `watch: checked … — P …; findings …`. Env: CHECKS.
set -eu
HOME=$(mktemp -d); export HOME; unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T" "$HOME"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
. "$CHECKS/selftest/fixtures/closes.sh"
fail() { echo "watch-close: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
cl_toy; F=$K
for r in ROW-003 ROW-006 ROW-001 DIF-001; do limit $r; done; printf 'ROW-004-T1\tknown limit\tx\nROW-004-T2\taccepted\tx\nROW-017\tknown limit\tx\n' >> .vid/decide/state
printf '2026-11-10T10:00:00Z\tROW-003\tlimit\tthe lab has no printer\towner\n2026-11-10T11:00:00Z\tROW-006\tlimit\t\towner\n2026-11-10T12:00:05Z\tROW-001\tlimit\t\tdelegate\n' >> .vid/decide/rulings
mkdir -p .vid/decide/queue; printf '2026-11-10T11:00:01Z\theld:ROW-006\tc\tnot on this phone\towner\truled\n2026-11-10T12:00:09Z\tclose:stage-1/1:red:p2c1\tlimit\tanother row'"'"'s words\tdelegate\truled\n' >> .vid/decide/queue/answers
mkdir -p $K/d1 $K/cs $K/w1; : > $K/passed; : > $K/done; : > $K/d1/passed; : > $K/cs/passed; : > $K/cs/ask; : > $K/w1/done
printf 'chunk\tp1c1\tgreen\t1\nrow\tp1c1\talpha\tROW-003\tpassed\nrow\tp2c1\tbeta\tROW-003\tfailed\tx\nrow\tp1c1\talpha\tROW-006\tcould not run\nrow\tp1c1\talpha\tROW-001\tpassed\n' > $K/read; printf 'chunk\tp1c1\tgreen\t1\nrow\tp1c1\talpha\tROW-003\tpassed\nrow\tp1c1\talpha\tDIF-001\tfailed\tx\n' > $K/cs/read
cs summary --stage 1; grep '^limit' $K/facts.txt | cut -f2 | sort | paste -sd ' ' - > "$T/l"; [ "$(cat "$T/l")" = 'DIF-001 ROW-001 ROW-003 ROW-004-T1 ROW-006' ] || fail "the limits named: $(cat "$T/l")"
l() { grep "^limit${TAB}$1${TAB}" $K/facts.txt; }
sh "$CHECKS/plan.sh" parse 2>/dev/null | awk -F'\t' '$1 == "row" && $3 ~ /^S0[234]$/ { print $2 }' | while read -r r; do state "$r" paid; done; for r in ROW-006 ROW-001 DIF-001; do state $r known-limit; done
for q in $(sed -n 's/^reqs\t//p' $K/s1ask); do printf '%s\tpass\t1\n' "$q"; done > .vid/decide/stage/1/s1; : > $K/s1done; : > $K/findings; fetch; cs conds 1; [ ! -s "$T/out" ] || fail 'the stage has a condition unmet'
nm() { l "$1" | cut -f3; }; sumr() { { printf 'Went back: '; awk -F'\t' '$1 == "went-back" { printf "%s; ", $3 }' $K/facts.txt; printf '\nDecided for you: '; awk -F'\t' '$1 == "decided" { printf "%s; ", $2 }' $K/facts.txt; printf '\n\n## Known limits\n\n'; for x in "$@"; do printf -- '- %s: still short of its promise.\n' "$(nm $x)"; done; printf '\n## Next\n\n%s\n' "$(nm ROW-003)"; } > $K/summary.md; }
# the watch: an engineer on a watcher: line, the watch read's checks of three families and one finding
printf 'watcher: eng | devagent: alpha | modules: jobs\n' >> .vid/tw/settings
printf 'watch\t70\teng\t2026-11-28T06:00:00Z\nwbody\t70\tkind: gap\nwlog\teng\t1\tpr#5.1\tfine\nwlog\teng\t1\tq#3:1\tdoubt\nwlog\teng\t1\tsi ROW-003@#5\traised\n' > .vid/round/watch
sumr ROW-001 ROW-003 DIF-001 ROW-004-T1 ROW-006; cs close-stage --stage 1; ok '^stage-closed 1 at '
DK=decision   # the kind's word apart from its count, as the published set refuses the two together
W="watch: checked 3 (fine 1, doubt 1, raised 1) — P 1, B 1, T 1, A 0, O 0; findings 1 — defect 0, gap 1, rule 0, $DK 0, question 0, evidence 0"
grep -qxF "watch	$W" $K/facts.txt || fail "the close's facts hold no watch line: $(grep '^watch' $K/facts.txt)"
awk '/^## The watch/ { f = 1; next } /^## / { f = 0 } f' $K/report.md | grep -qxF "$W" || fail "report.md has no ## The watch with its line"
exit 0
