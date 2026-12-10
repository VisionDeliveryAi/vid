#!/bin/sh
# Purpose: selftest case — a ruling whose only ticket was withdrawn goes out again (writer.sh unruled and pendreach). On TW's toy,
# four rulings handed in (`reached` lines), each carried by one reached-rows ticket of the log: ROW-001's by #7, withdrawn in the
# owner's words (decision=none); ROW-002's by #10, withdrawn by a plan change; ROW-005's by #8, closed and never withdrawn;
# ROW-008's by #9, withdrawn as a known limit, the handed record holding the row a known limit. `writer.sh pending` lists ROW-001
# under its step S02 and ROW-002 under S04, and nothing else: not ROW-005, whose ruling a ticket not withdrawn carried, and not
# ROW-008, a known limit. Env: CHECKS.
# selftest-reads: its fixture alone — TW's toy, built in a scratch folder
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "writer-ruling-after-withdrawal: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; W=$CHECKS/writer.sh
tw_hand 'reached ROW-001 REQ-001 1a2b3c4'; tw_hand 'reached ROW-002 REQ-002 1a2b3c4'; tw_hand 'reached ROW-005 REQ-001 1a2b3c4'
tw_hand 'reached ROW-008 REQ-001 5d6e7f8'; tw_hand 'row ROW-008 known-limit'
pub() { printf 'published %s kind=reached step=%s rows=%s reached=%s rulings=%s:%s at=2026-12-01T10:00:00Z\n' "$1" "$2" "$3" "$3" "$3" "$4" >> .vid/tw/log; }
pub 7 S02 ROW-001 REQ-001:1a2b3c4; printf 'withdrawn 7 decision=none words="take it back" at=2026-12-01T11:00:00Z\n' >> .vid/tw/log
pub 8 S02 ROW-005 REQ-001:1a2b3c4; printf 'sync main=abc1234 open=- at=2026-12-01T12:00:00Z\n' >> .vid/tw/log
pub 9 S02 ROW-008 REQ-001:5d6e7f8; printf 'withdrawn 9 decision=known-limit at=2026-12-01T13:00:00Z\n' >> .vid/tw/log
pub 10 S04 ROW-002 REQ-002:1a2b3c4; printf 'withdrawn 10 decision=2 what=rows at=2026-12-01T14:00:00Z\n' >> .vid/tw/log
sh "$W" pending > "$T/out" 2>&1 || fail 'writer.sh pending failed'
grep -qx 'ROW-001 S02' "$T/out" || fail "a ruling whose ticket was withdrawn in the owner's words is not pending again: $(paste -sd ';' "$T/out")"
grep -qx 'ROW-002 S04' "$T/out" || fail "a ruling whose ticket a plan change withdrew is not pending again: $(paste -sd ';' "$T/out")"
! grep -q '^ROW-005 ' "$T/out" || fail 'a ruling a ticket not withdrawn carried is pending again'
! grep -q '^ROW-008 ' "$T/out" || fail "a known limit's row is pending again"
[ "$(grep -c . "$T/out")" = 2 ] || fail "pending lists more than the two rows: $(paste -sd ';' "$T/out")"
exit 0
