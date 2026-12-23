#!/bin/sh
# Purpose: selftest case — step size as guidance (FP-P3 R8, planner.sh's notes). On the planner's toy
# (fixtures/planner-toy.sh) with ROW-101..ROW-115 of REQ-003 added, S05 holding ROW-017 and some of them, the rest in the
# skeleton S01 (rows of stage 0): S05 of 16 rows, not started, is noted "over 15; the aim is near 10"; of 15 rows it is not;
# started (a step-start event) it is not; the skeleton of 17 rows is not. S05 of 4 rows, not started, is noted "under 5;
# fold it into a neighbour unless its needs forbid", and of 1 row; of 5 rows it is not; started it is not; the skeleton of 2
# rows never is. With `cases:` on more than half of a step's rows (the testing strategy, part L) the number is
# 30: S05 of 16 rows with 9 such rows is not noted, with 8 it is; of 30, all but ROW-017 with cases, it is not; of 31 it is noted, and started
# it is not. In GitHub manual a step with a published ticket counts as started, as the ticket writer reads it. Neither
# note is a flag: `planner.sh check` stays clean and prints neither. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME="$T/home"; mkdir -p "$HOME"; export HOME
fail() { echo "planner-size: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/planner-toy.sh"
g() { git -c user.email=vid@selftest -c user.name=vid "$@"; }
MX=115; WC=0
# fresh <n>: the toy with ROW-101..ROW-$MX (REQ-003), the first $WC with cases:, in the inventory; S05 holds ROW-017 and the first <n> - 1 of them, the
# skeleton S01 the others, each a row of stage 0 by a row: line of STAGES.md
fresh() { cd "$T"; rm -rf toy; pt_toy "$T/toy"; printf '## Stack\n\n- one web framework\n' > BASELINE.md; printf '\n```vid-hosting\nplatform: one\n```\n' >> ARCHITECTURE.md
  i=101; while [ $i -le $MX ]; do echo "ROW-$i | behavior | REQ-003 | anonymous | n/a | A search for occupation $i finds its jobs. Fails if a search for occupation $i misses a listed job. | REQ-003 | owed: spec-only — first stage | origin: REQ-003$([ $((i - 100)) -gt $WC ] || echo ' | cases: [1] one word; [2] two words')"; i=$((i + 1)); done > "$T/r"
  sed "/^ROW-020 /r $T/r" INVENTORY.md > I.x && cat I.x > INVENTORY.md && rm I.x
  a=''; i=101; while [ $i -le $((99 + $1)) ]; do a="$a ROW-$i"; i=$((i + 1)); done
  b=''; : > "$T/s0"; while [ $i -le $MX ]; do b="$b ROW-$i"; printf 'row: ROW-%s -> STAGE-0\n' $i >> "$T/s0"; i=$((i + 1)); done
  pt_rs "s/^\(step S05 .*rows: ROW-017\) /\1$a /; s/^needs ROW-017 | -\$/needs ROW-017$a | -/"
  pt_rs "s/^\(step S01 .*rows: ROW-003 ROW-004\) /\1$b /; s/^needs ROW-003 ROW-004 | -\$/needs ROW-003 ROW-004$b | -/"
  sed "/^row: ROW-004 -> STAGE-0\$/r $T/s0" STAGES.md > S.x && cat S.x > STAGES.md && rm S.x
  pt_record; }
notes() { sh "$CHECKS/planner.sh" page > "$T/out" 2>&1 || fail 'page failed'; sed -n '/^## Notes$/,/^## /p' .vid/plan/PLAN-PAGE.md | grep '^- ' > "$T/notes" || :; }
has() { notes; grep -qxF -- "- $1" "$T/notes" || { cat "$T/notes" > "$T/out"; fail "not noted: $1"; }; }
hasnt() { notes; ! grep -q -- "$1" "$T/notes" || { cat "$T/notes" > "$T/out"; fail "noted: $1"; }; }
clean() { pt_check; [ "$PT_RC" -eq 0 ] && grep -q '^planner: clean' "$T/out" || fail "a size note flags the plan ($1)"
  ! grep -qE 'over 15|over 30|under 5|near 10|near 20|fold it' "$T/out" || fail "check prints a size note ($1)"; }
start() { printf 'step-start step=%s plan=0 at=2026-11-30T09:00:00Z\n' "$1" >> .vid/metrics-events; }
O16='S05: 16 rows, over 15; the aim is near 10'; U4='S05: 4 rows, under 5; fold it into a neighbour unless its needs forbid'
# over 15: 16 rows noted, 15 not, started not; the skeleton of 17 rows not
fresh 16; has "$O16"; hasnt 'S01:'; hasnt 'under 5'; clean '16 rows'
start S05; hasnt 'over 15'
fresh 15; hasnt 'over 15'; hasnt 'under 5'; clean '15 rows'
fresh 1; has 'S05: 1 rows, under 5; fold it into a neighbour unless its needs forbid'; hasnt 'S01:'; hasnt 'over 15'; clean 'the skeleton of 17 rows'
# under 5: 4 rows noted, 5 not, started not; the skeleton of 2 rows not
fresh 4; has "$U4"; [ "$(grep -c 'under 5' "$T/notes")" = 1 ] || fail "a step other than S05 is noted under 5: $(cat "$T/notes")"; clean '4 rows'
start S05; hasnt 'under 5'
fresh 5; hasnt 'under 5'; hasnt 'over 15'; clean '5 rows'
# with cases: 16 rows, 9 of them with cases, not noted, 8 of them noted; 30 not; 31 noted; started not
WC=9; fresh 16; hasnt 'S05:'; WC=8; fresh 16; has "$O16"
MX=140; WC=40; fresh 30; hasnt 'S05:'; clean '30 rows, with cases'; fresh 31; has 'S05: 31 rows, over 30; the aim, with cases, is near 20'; hasnt 'S01:'; clean '31 rows, with cases'; start S05; hasnt 'S05:'; MX=115; WC=0
# GitHub manual: S05 of 16 rows noted until a ticket of its is published
fresh 16; git init -q; printf '.vid/\n' > .gitignore; g add -A; g commit -qm 'the spec'; mkdir -p .vid/tw; git rev-parse HEAD > .vid/tw/applied
printf 'setup-answered key=github-mode value="manual" words="that one" at=2026-11-19T09:00:00Z\nsetup-answered key=state-repo value="owner/vid-state" words="that one" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
has "$O16"
printf 'published 7 kind=step step=S05 rows=ROW-017 at=2026-11-30T09:00:00Z\n' >> .vid/tw/log; hasnt 'over 15'
exit 0
