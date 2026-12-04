#!/bin/sh
# Purpose: selftest case — the writer's half of the one top-up rule (BL-B1 R1, F-48): in GitHub manual, an amendment adds to a step's
# ticket only the step's rows no ticket of the step held (the log read as lgof reads it) and the handed record does not hold accepted,
# and only to the step's newest open step or skeleton ticket. On the form fixture's toy (fixtures/form.sh), S02 posted as #A. Then
# three more tickets of S02 on ViD's record: #C (closed on GitHub, read as closed) holding ROW-018, #D holding ROW-002 and withdrawn
# as closed outside ViD, and #B (open, newer than #A) holding ROW-001. A recorded plan change moves ROW-002, ROW-011 and ROW-018 from
# S04 into S02, and the handed record holds ROW-011 accepted. `writer.sh write amend <B>` holds ROW-002 (its ticket withdrawn closed
# outside counts as never published) and neither ROW-018 (the closed #C held it) nor ROW-011 (accepted); `write amend <A>` adds
# nothing, as #A is not the newest open ticket of S02; `writer.sh due` owes `amend <B>` and not `amend <A>`. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "writer-amend-held: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; A=$FM_N
L=$(grep "^published $A " .vid/tw/log) || fail "#$A has no published line"
# tk <n> <rows>: a ticket of S02 on ViD's record, as #A's line is, with other rows; its writing kept as #A's
tk() { printf '%s\n' "$L" | sed -e "s/^published $A /published $1 /" -e "s/ rows=[^ ]* / rows=$2 /" >> .vid/tw/log; cp ".vid/tw/out/issue-$A.md" ".vid/tw/out/issue-$1.md"; }
C=$((A + 101)); D=$((A + 102)); B=$((A + 103))
tk "$C" ROW-018; tk "$D" ROW-002; printf 'withdrawn %s decision=closed-outside at=%s\n' "$D" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/tw/log; tk "$B" ROW-001
printf 'stage name=replan state=start session=call records=29 at=%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/metrics-events
for r in ROW-002 ROW-011 ROW-018; do am_move "$r" S04 S02; done
am_change "$A" 'S02 takes ROW-002, ROW-011 and ROW-018' || { cp "$T/chg" "$T/out"; fail 'the plan change was refused'; }
tw_hand 'row ROW-011 accepted'
VID_WRITER_CLOSED=$C; export VID_WRITER_CLOSED
rows() { sed -n 1p ".vid/tw/out/amend-$1.meta" | tr ' ' '\n' | sed -n 's/^rows=//p' | tr , '\n'; }
sh "$CHECKS/writer.sh" write amend "$B" > "$T/out" 2>&1 || fail "#$B could not be written again"
rows "$B" > "$T/rb"
grep -qx ROW-001 "$T/rb" || { cp "$T/rb" "$T/out"; fail "#$B lost its own ROW-001"; }
grep -qx ROW-002 "$T/rb" || { cp "$T/rb" "$T/out"; fail "#$B does not gain ROW-002, whose only ticket was withdrawn closed outside ViD"; }
! grep -qx ROW-018 "$T/rb" || { cp "$T/rb" "$T/out"; fail "#$B gains ROW-018, which the closed #$C held"; }
! grep -qx ROW-011 "$T/rb" || { cp "$T/rb" "$T/out"; fail "#$B gains ROW-011, which the handed record holds accepted"; }
sh "$CHECKS/writer.sh" write amend "$A" > "$T/out" 2>&1 || fail "#$A could not be written again"
rows "$A" > "$T/ra"; printf '%s\n' "$L" | tr ' ' '\n' | sed -n 's/^rows=//p' | tr , '\n' > "$T/ra0"
[ "$(sort -u "$T/ra")" = "$(sort -u "$T/ra0")" ] || { diff "$T/ra0" "$T/ra" > "$T/out" || :; fail "#$A, not the newest open ticket of S02, gains or loses rows"; }
sh "$CHECKS/writer.sh" due > "$T/due" 2>&1 || { cp "$T/due" "$T/out"; fail 'writer.sh due failed'; }
grep -qx "amend $B" "$T/due" || { cp "$T/due" "$T/out"; fail "due does not owe amend $B"; }
! grep -qx "amend $A" "$T/due" || { cp "$T/due" "$T/out"; fail "due owes amend $A, which gains no row"; }
exit 0
