#!/bin/sh
# Purpose: selftest case — a GitHub auto round step reads readiness once (BL-B2 R5, R6, PERF-1), checks/round.sh from a copy of checks/
# whose plan.sh logs its calls, on the ticket writer's toy and the fake gh. One `ready` call per `round.sh step`: (a) no step read;
# (c) a kept .vid/round/ready-due line for S05, past the walk (kept, not said; the steps whose reads are owed said again); (b) every step ready, .vid/round/ready-due
# left holding no line (a ready step's line dropped). (d) S01–S03 waiting on
# the owner alone and S04 unread: one call, S04 in R5's walk (S01, which may start, counts outside the first 3), fewer than the four steps read (the stated limit). In (a) and (d) the
# step's ready-due lines are `ready due`'s; in each, R5's state lines are `plan.sh ready <step>`'s lines and exit, its due lines
# `ready due`'s. Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/ into its scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "round-ready-once: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; P=$CHECKS/plan.sh
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
CK=$T/ck; mkdir "$CK"; for f in "$CHECKS"/*; do [ "${f##*/}" = selftest ] || cp -R "$f" "$CK/"; done; mv "$CK/plan.sh" "$CK/plan-real.sh"
printf '#!/bin/sh\n# Purpose: plan.sh, its calls logged\necho "$*" >> "%s"\nexec sh "$(dirname "$0")/plan-real.sh" "$@"\n' "$T/log" > "$CK/plan.sh"
rs() { : > "$T/log"; RC=0; sh "$CK/round.sh" step > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "$1: step exited $RC"; N=$(awk '$1 == "ready"' "$T/log" | wc -l | tr -d ' ')
  [ "$N" = "$2" ] || fail "$1: $N plan.sh ready calls, not $2: $(awk '$1 == "ready"' "$T/log" | paste -sd ';' -)"; sh "$P" ready due > "$T/due" 2>&1; }
same() { grep '^ready-due ' "$T/out" | cmp -s - "$T/due" || fail "$1: the step's ready-due lines are not ready due's"; [ -s "$T/due" ] || fail "$1: nothing due"; }
chk() { sh "$P" ready due --states S01 S02 S03 S04 S05 > "$T/r5" 2>&1 || fail "$1: R5 refused: $(cat "$T/r5")"
  grep '^ready-due ' "$T/r5" | cmp -s - "$T/due" || fail "$1: R5's due lines are not ready due's"
  [ "$(awk -F'\t' '$1 == "state" { print $2 }' "$T/r5" | sort -u | paste -sd ' ' -)" = 'S01 S02 S03 S04 S05' ] || fail "$1: R5 does not give every step named"
  for s in S01 S02 S03 S04 S05; do e=0; sh "$P" ready "$s" > "$T/one" 2>&1 || e=$?
    awk -F'\t' -v s="$s" -v e="$e" '$1 == "state" && $2 == s { if ($3 != e) x = 1; print substr($0, length($1 $2 $3) + 4) } END { exit x }' "$T/r5" > "$T/two" || fail "$1: R5's exit for $s is not $e"
    cmp -s "$T/one" "$T/two" || fail "$1: R5's lines for $s are not plan.sh ready $s's"; done; }
# (a) no step read
rs a 1; same a; chk a
# (c) a kept line for S05, past the walk
printf 'S05 0\n' >> .vid/round/ready-due; rs c 1; grep -q '^S05 ' .vid/round/ready-due || fail 'c: the kept S05 line was dropped'
! grep -q '^ready-due S05' "$T/out" && grep -qx 'ready-due S01' "$T/out" || fail 'c: the step said the kept S05 line, or did not say again a step whose read is owed'; chk c
# (d) S01–S03 each asked of the owner, S04 unread
Q=.vid/decide/queue; mkdir -p "$Q"; i=0
for s in S01 S02 S03; do i=$((i + 1)); r=$(sh "$P" parse 2>/dev/null | awk -F'\t' -v s="$s" '$1 == "row" && $3 == s { print $2; exit }')
  printf 'number %s | product | a value the spec does not give\nmodules | %s\n' "$r" "$(sh "$P" parse 2>/dev/null | awk -F'\t' -v s="$s" '$1 == "step" && $2 == s { print $4 }')" > "$T/read"
  sh "$P" ready "$s" read "$T/read" > /dev/null; printf '%s\t2026-12-01T00:00:00Z\t%s\tWhich value?\n' "$i" "$r" >> "$Q/own"; sh "$P" ready "$s" settle 1 question "own:$i" 'asked' > /dev/null
  for x in $(awk -v s="$s" '$1 == "finding" && $2 == s && $3 > 1 { print $3 }' .vid/plan/ready); do sh "$P" ready "$s" settle "$x" none 'the toy' > /dev/null; done; done
rs d 1; same d; chk d
# (b) every step ready
for i in 1 2 3; do printf '2026-12-01T01:00:00Z\town:%s\tten\towner\t-\n' "$i" >> "$Q/answers"; sh "$P" ready "S0$i" settle 1 none 'answered' > /dev/null; done
tw_ready S04 S05 || fail 'b: S04 and S05 could not be made ready'; rs b 1; ! grep -q '^ready-due' "$T/out" || fail 'b: a ready-due line'
! grep -q . .vid/round/ready-due 2> /dev/null || fail "b: .vid/round/ready-due still holds a line: $(paste -sd ';' - < .vid/round/ready-due)"; chk b
exit 0
