#!/bin/sh
# Purpose: selftest case — the readiness hold in GitHub auto's round (FP-P3 R7.5), checks/round.sh on the ticket writer's toy and the
# fake gh. With no read recorded, next publishes nothing and refuses each step once, in one line naming them (`refused start, not ready:
# <k> steps — S01 …`, CALL-COST part 8), and a next
# again refuses nothing anew; step prints `ready-due` for S01, which may start, and the first 3 others, at each step while their reads are owed, and no `nothing-left` while a read is owed, with no
# ticket open. Each step read, its one gap asked of the owner (a question settlement): step prints `nothing-left`. The owner answers
# S01's question: the next step prints `ready-due S01` again. RM settles it: the next `next` publishes S01. S02's question answered
# while S02 waits on rule B (S01 not closed): step prints `ready-due S02`. S01 not ready again, its owed fix ticket is published all
# the same, its ticket closed (a started step's follow-up is not held). S02 ready, then `unread spec` after a requirement change: `ready-due
# S02`; read to ready, then `unread spec` again, the same print: `ready-due S02` again (the key dropped once ready). Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "round-ready-hold: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; }; ok() { grep -q "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q "$1" "$T/out" || fail "a line: $1"; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
Q=.vid/decide/queue; mkdir -p "$Q"
rdy() { sh "$CHECKS/plan.sh" ready "$@" > "$T/rdy" 2>&1 || { cat "$T/rdy" >&2; fail "plan.sh ready $* failed"; }; }
# 1. no read: nothing published, each step refused once
rd next; [ "$RC" = 0 ] || fail "next failed ($RC)"; no '^published'; ok '^refused start, not ready: [0-9]* steps — S01 '
rd next; [ "$RC" = 0 ] || fail "next again failed ($RC)"; no '^published'; no '^refused start'
# 2. ready-due for S01, which may start, and the first 3 others, at each step while their reads are owed; no nothing-left with no ticket open while a read is owed
rd step; [ "$RC" = 0 ] || fail "step failed ($RC)"; ok '^ready-due S01$'; ok '^ready-due S02$'; ok '^ready-due S03$'; ok '^ready-due S04$'; no '^ready-due S05'; no '^nothing-left'; no '^idle'
rd step; ok '^ready-due S01$'; ok '^ready-due S02$'; ok '^ready-due S03$'; ok '^ready-due S04$'; no '^nothing-left'
# 3. each step read, its one gap a question asked of the owner: only the owner is waited on
i=0; for s in S01 S02 S03 S04 S05; do i=$((i + 1))
  r=$(sh "$CHECKS/plan.sh" parse 2>/dev/null | awk -F'\t' -v s="$s" '$1 == "row" && $3 == s { print $2; exit }')
  m=$(sh "$CHECKS/plan.sh" parse 2>/dev/null | awk -F'\t' -v s="$s" '$1 == "step" && $2 == s { print $4 }')
  printf 'number %s | product | a value the spec does not give\nmodules | %s\n' "$r" "$m" > "$T/read"
  rdy "$s" read "$T/read"; printf '%s\t2026-12-01T00:00:00Z\t%s\tWhich value for %s?\n' "$i" "$r" "$r" >> "$Q/own"
  rdy "$s" settle 1 question "own:$i" 'asked of the owner'
  k=$(awk -v s="$s" '$1 == "finding" && $2 == s && $3 > 1 { print $3 }' .vid/plan/ready); for x in $k; do rdy "$s" settle "$x" none 'the toy needs no probe'; done; done
rd step; [ "$RC" = 0 ] || fail "step failed ($RC)"; ok '^nothing-left'
# 4. the owner answers S01's question: ready-due S01 again; settled, the next next publishes S01
printf '2026-12-01T01:00:00Z\town:1\tten\towner\t-\n' >> "$Q/answers"
rd step; ok '^ready-due S01$'; no '^nothing-left'
rdy S01 settle 1 none 'the answer needs no spec change'
rd next; [ "$RC" = 0 ] || fail "next failed ($RC)"; ok '^published 1$'
# 5. ready-due while the step waits on rule B
printf '2026-12-01T02:00:00Z\town:2\tfive\towner\t-\n' >> "$Q/answers"
rd step; ok '^ready-due S02$'
rd next; no '^published'
# 6. a started step's follow-up is not held
printf 'number ROW-004 | technical | a value the spec does not give\nmodules | web digest\n' > "$T/read"; rdy S01 read "$T/read"
sh "$CHECKS/plan.sh" ready S01 > "$T/rdy" 2>&1 && fail 'S01 is still ready'
tw_close 1; tw_hand 'engines chromium firefox'; tw_hand 'fix ROW-003 | ROW-003: ROW-003 in chromium | close #1 of S01: req-1-p1c1-1'
rd next; [ "$RC" = 0 ] || fail "next failed ($RC)"; F=$(sed -n 's/^published \([0-9]*\)$/\1/p' "$T/out" | head -n 1)
[ -n "$F" ] && grep -q "^published $F kind=fix " .vid/tw/log || fail 'the fix ticket of a started step was held'
no '^refused start, not ready: .* S01[ ;]'
# 7. S02 settled is ready and leaves the list; a requirement changed alone makes it `unread spec`: ready-due S02. Read again, ready;
# a second requirement change alone makes it `unread spec` again, the same print: ready-due S02 is said again
reword() { awk -v a="$1" -v b="$2" '{ if ($0 ~ /^REQ-005 \|/) sub(a, b); print }' PRD.md > "$T/p" && cat "$T/p" > PRD.md && g add -A && g commit -qm "$3"; }
rdy S02 settle 1 none 'the answer needs no spec change'; rdy S02
rd step; [ "$RC" = 0 ] || fail "step failed ($RC)"; no '^ready-due S02'
reword 'survives feed outages' 'survives every feed outage' 'REQ-005 reworded'
sh "$CHECKS/plan.sh" ready S02 > "$T/rdy" 2>&1 && fail 'S02 is ready after a requirement change'; grep -qx 'unread spec' "$T/rdy" || fail 'S02 is not unread spec'
rd step; ok '^ready-due S02$'
printf 'modules | ingest digest\n' > "$T/read"; rdy S02 read "$T/read"; rdy S02
rd step; no '^ready-due S02'
reword 'every feed outage' 'each feed outage' 'REQ-005 reworded again'
sh "$CHECKS/plan.sh" ready S02 > "$T/rdy" 2>&1 && fail 'S02 is ready after a second requirement change'; [ "$(cat "$T/rdy")" = 'unread spec' ] || fail 'S02 prints more than unread spec'
rd step; grep -q '^ready-due S02$' "$T/out" || fail 'S02 unread spec again, the same print as before its read: step did not say ready-due S02 again'
exit 0
