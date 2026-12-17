#!/bin/sh
# Purpose: selftest case — the door's refusal names every flag a draft adds, and what the draft lacks (P7-3). On the ticket writer's toy in
# GitHub auto, its ARCHITECTURE.md given a vid-ecosystem block: a draft adding three provided versions with their vid-contract blocks and
# no row testing them is refused once, its one line naming the three `provides` flags and ending with the row the draft carries and its
# step; no draft made, the tree kept. Twelve of them: ten named, then the count of the rest, the ending said. A draft adding one flag of
# another kind is refused as before, with no such ending. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "land-flags-all: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy" > "$T/out" 2>&1 || fail 'the toy could not be made'; printf 'none\n' > "$T/rv"
END='the draft carries that row and its step in the plan block (the vid-plan skill)'
ld() { RC=0; sh "$CHECKS/land.sh" draft --review "$T/rv" "$@" > "$T/out" 2>&1 || RC=$?; L=$(tail -n 1 "$T/out"); [ "$RC" = 1 ] && [ ! -d .vid/decide/drafts/1 ] || fail "the draft was made, or the refusal exited $RC"; }
# arch <n>: ARCHITECTURE.md with n provided versions, I-01 v1 on, each with its contract block
cp ARCHITECTURE.md "$T/a0"
arch() { { cat "$T/a0"; printf '\n```vid-ecosystem\necosystem: acme-eco/hub\nsystem: jobdigest\n'; i=0; while [ $i -lt "$1" ]; do i=$((i + 1)); printf 'provides: I-%02d v1 — REQ-001\n' $i; done; printf '```\n'
    i=0; while [ $i -lt "$1" ]; do i=$((i + 1)); printf '\n```vid-contract\ninterface: I-%02d v1\noperation place-order — places an order\n  in: the items; out: its number\nexample EX-1 | place-order\n  in: SKU-9; out: N-1\n```\n' $i; done; } > ARCHITECTURE.md; }
arch 3; ld --why 'three interfaces are provided'
for i in 01 02 03; do printf '%s\n' "$L" | grep -q "provides I-$i v1 — no row tests its contract's examples" || fail "the refusal does not name I-$i v1's missing row"; done
case $L in *"$END") ;; *) fail 'the refusal does not end with what the draft carries' ;; esac
arch 12; ld --why 'twelve interfaces are provided'
[ "$(printf '%s\n' "$L" | grep -o 'provides I-[0-9]* v1 — no row' | grep -c .)" = 10 ] && printf '%s\n' "$L" | grep -q ' and 2 more' || fail 'twelve flags are not said as ten and the count of the rest'
case $L in *"$END") ;; *) fail 'the refusal of twelve does not end with what the draft carries' ;; esac
# one flag of another kind: as before
cp "$T/a0" ARCHITECTURE.md; awk '/^ROW-020 \|/ { print; print "ROW-021 | behavior | REQ-001 | (process) | n/a | A job read twice in a day is listed once with its first read time. Fails if a second read moves its time. | REQ-001 | owed: spec-only — ticket"; next } { print }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
ld --why 'ROW-021 in no step'
case $L in *"the dry run's planner.sh check flags the plan: class ROW-021 — in no step"*'; nothing landed') ;; *) fail 'one flag of another kind is not refused as before' ;; esac
exit 0
