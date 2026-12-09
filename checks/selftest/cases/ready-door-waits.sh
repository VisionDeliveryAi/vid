#!/bin/sh
# Purpose: selftest case — a readiness finding settled `door <n>` while its draft waits on the owner's yes, in GitHub auto, checks/plan.sh
# ready and checks/round.sh step, on the ticket writer's toy and the fake gh. S01's one finding, asked of the owner and answered, is
# settled `door 1` while draft 1 exists and has not landed: `ready S01` prints `waiting 1 door:1`, and of two round steps with nothing
# else new the first may say `ready-due S01`, the second does not. Draft 1 replaced by draft 2: `waiting 1 door:2`. Draft 2 landed:
# the finding is settled. S02's finding settled `door 3` on a waiting draft that is then declined reads `open` again, and may be
# settled again (none). A door settlement is refused, nothing recorded, for a draft that does not exist, one declined, one replaced,
# and on a finding whose door draft waits. S04's, on a draft replaced 60 times over, waits on the last and is settled when it lands; S05's, replaced by a draft that does not exist, or by a loop of drafts, is open, and a door settlement with no
# record of its draft reads settled. After a decline only door or none settles (plan refused), and a second door follows the newest. S03's finding, asked and answered, may be settled `plan <decision>`. Env: CHECKS.
# selftest-reads: its fixture alone — the ticket writer's toy and the fake gh
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "ready-door-waits: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; P=$CHECKS/plan.sh; RF=.vid/plan/ready; DR=.vid/decide/drafts; Q=.vid/decide/queue
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
rs() { RC=0; sh "$CHECKS/round.sh" step > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "$1: step exited $RC"; }
rdy() { RC=0; sh "$P" ready "$@" > "$T/out" 2>&1 || RC=$?; }
has() { grep -qxF "$1" "$T/out" || fail "ready does not print: $1"; }
hasnt() { ! grep -q "^$1" "$T/out" || fail "ready prints: $1"; }
# draft <n>: a draft of land.sh's, made and waiting (its base)
draft() { mkdir -p "$DR/$1"; git rev-parse HEAD > "$DR/$1/base"; }
no() { cp "$RF" "$T/rf0"; rdy "$@"; [ "$RC" = 1 ] && cmp -s "$RF" "$T/rf0" || fail "not refused, or recorded: $* (exit $RC)"; }
# each of S01 to S03 read with one product finding, asked of the owner and answered: open
mkdir -p "$Q"; i=0
for s in S01 S02 S03 S04 S05; do i=$((i + 1)); r=$(sh "$P" parse 2>/dev/null | awk -F'\t' -v s="$s" '$1 == "row" && $3 == s { print $2; exit }')
  printf 'number %s | product | a value the spec does not give\nmodules | %s\n' "$r" "$(sh "$P" parse 2>/dev/null | awk -F'\t' -v s="$s" '$1 == "step" && $2 == s { print $4 }')" > "$T/read"
  sh "$P" ready "$s" read "$T/read" > /dev/null; printf '%s\t2026-12-01T00:00:00Z\t%s\tWhich value?\n' "$i" "$r" >> "$Q/own"; sh "$P" ready "$s" settle 1 question "own:$i" 'asked' > /dev/null
  for x in $(awk -v s="$s" '$1 == "finding" && $2 == s && $3 > 1 { print $3 }' "$RF"); do sh "$P" ready "$s" settle "$x" none 'the toy' > /dev/null; done
  printf '2026-12-01T01:00:00Z\town:%s\ta day\towner\t-\n' "$i" >> "$Q/answers"
  rdy "$s"; grep -q '^open 1 number ' "$T/out" || fail "$s's answered finding is not open"; done
# refused: a draft that does not exist
no S01 settle 1 door 1 'no draft yet'
# S01: draft 1 made, the finding settled on it while it waits: waiting, said once over two round steps
draft 1; rdy S01 settle 1 door 1 'the answer is in draft 1'; [ "$RC" = 0 ] || fail "settle 1 door 1 on a waiting draft exited $RC"
rdy S01; has 'waiting 1 door:1'; hasnt 'open 1 '
no S01 settle 1 door 1 'again'; no S01 settle 1 none 'again'
rs a1; grep -qx 'ready-due S01' "$T/out" || fail 'a1: ready-due S01 not said once its door settlement changed what it prints'; rs a2; ! grep -qx 'ready-due S01' "$T/out" || fail 'a2: ready-due S01 said again while its draft waits on the owner'
# replaced: followed to its replacement; a replaced draft settles nothing
draft 2; echo 2 > "$DR/1/replaced"; rdy S01; has 'waiting 1 door:2'
no S02 settle 1 door 1 'a replaced draft'
# landed: settled
: > "$DR/2/landed"; printf 'land-landed draft=2 at=%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/metrics-events
rdy S01; hasnt 'waiting 1 '; hasnt 'open 1 '
# S02: declined: open again, and settled again
draft 3; rdy S02 settle 1 door 3 'the answer is in draft 3'; [ "$RC" = 0 ] || fail "settle 1 door 3 exited $RC"; rdy S02; has 'waiting 1 door:3'
: > "$DR/3/declined"; rdy S02; grep -q '^open 1 number ' "$T/out" || fail 'a finding on a declined draft is not open'
no S03 settle 1 door 3 'a declined draft'
PD=$(sed -n 's/^plan-change .*decision=\([^ ]*\) .*/\1/p' .vid/metrics-events | tail -n 1); [ -n "$PD" ] || fail 'the toy has no plan change'
no S02 settle 1 plan "$PD" 'after a decline, door or none'
draft 4; rdy S02 settle 1 door 4 'the answer is in draft 4'; [ "$RC" = 0 ] || fail "settle 1 door 4 after the decline exited $RC"; rdy S02; has 'waiting 1 door:4'
: > "$DR/4/declined"; rdy S02; grep -q '^open 1 number ' "$T/out" || fail 'a finding on a second declined draft is not open'
rdy S02 settle 1 none 'the owner declined the change'; [ "$RC" = 0 ] || fail "settle 1 none after the decline exited $RC"; rdy S02; hasnt 'open 1 '; hasnt 'waiting 1 '
# S04: a long line of replacements followed to its end
draft 10; rdy S04 settle 1 door 10 'the answer is in draft 10'; [ "$RC" = 0 ] || fail "settle 1 door 10 exited $RC"
j=10; while [ "$j" -lt 70 ]; do draft $((j + 1)); echo $((j + 1)) > "$DR/$j/replaced"; j=$((j + 1)); done; rdy S04; has 'waiting 1 door:70'
: > "$DR/70/landed"; rdy S04; hasnt 'waiting 1 '; hasnt 'open 1 '
# S05: replaced by a draft that does not exist: open
draft 80; rdy S05 settle 1 door 80 'the answer is in draft 80'; [ "$RC" = 0 ] || fail "settle 1 door 80 exited $RC"; echo 81 > "$DR/80/replaced"
rdy S05; grep -q '^open 1 number ' "$T/out" || fail 'a finding whose draft was replaced by no draft is not open'
# a loop of replacements: open; a door settlement whose draft left no record (no folder, no landing): settled, as before
draft 90; draft 91; rdy S05 settle 1 door 90 'the answer is in draft 90'; [ "$RC" = 0 ] || fail "settle 1 door 90 exited $RC"; echo 91 > "$DR/90/replaced"; echo 90 > "$DR/91/replaced"
rdy S05; grep -q '^open 1 number ' "$T/out" || fail 'a finding whose drafts replace each other is not open'
printf 'settled S05 1 door 99 at=2026-12-01T02:00:00Z | a settlement from before\n' >> "$RF"; rdy S05; hasnt 'open 1 '; hasnt 'waiting 1 '
# S03: an answered question settled by a plan change
rdy S03 settle 1 plan "$PD" 'the plan answers it'; [ "$RC" = 0 ] || fail "settle 1 plan after the answer exited $RC"; rdy S03; hasnt 'open 1 '; hasnt 'waiting 1 '
exit 0
