#!/bin/sh
# Purpose: selftest case — the re-plan's top-up never asks again for accepted tests, and adds what the writer's amendment adds (BL-B1
# R1, F-48). On the form fixture's toy (fixtures/form.sh), S02 posted as #A; three more tickets of S02 on ViD's record and on GitHub,
# each with #A's body and writing and its own row: #C holding ROW-018, closed on GitHub and accepted on ViD's records (.vid/decide/merges); #D
# holding ROW-002, withdrawn as closed outside ViD; #B holding ROW-001, open and newer than #A. A recorded plan change moves ROW-002,
# ROW-011 and ROW-018 from S04 into S02, and the handed record holds ROW-011 accepted. The analysis of that plan: the proposal's
# amend tops #B up with ROW-002 alone (two open tickets in the step, the newest the one topped up), and its warnings hold
# `held #B ROW-018 — #C holds it, closed and accepted` and `held #B ROW-011 — accepted`; the rows the proposal adds to each open
# ticket are exactly those `writer.sh write amend` adds to it. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "replan-topup-held: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; A=$FM_N
L=$(grep "^published $A " .vid/tw/log) || fail "#$A has no published line"
# tk <row>: a ticket of S02 on GitHub, #A's body and its own row, and on ViD's record as #A's line is, with that row; its writing #A's
tk() { cp "$FAKEGH/issues/$A/body" "$T/tb"; printf -- '- %s\n' "$1" >> "$T/tb"; _n=$(gh_issue "S02, $1" "$T/tb")
  printf '%s\n' "$L" | sed -e "s/^published $A /published $_n /" -e "s/ rows=[^ ]* / rows=$1 /" >> .vid/tw/log; { cat ".vid/tw/out/issue-$A.md"; printf '> %s\n' "$1"; } > ".vid/tw/out/issue-$_n.md"; echo "$_n"; }
C=$(tk ROW-018); D=$(tk ROW-002); B=$(tk ROW-001)
printf 'withdrawn %s decision=closed-outside at=%s\n' "$D" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/tw/log; echo CLOSED > "$FAKEGH/issues/$D/state"
echo CLOSED > "$FAKEGH/issues/$C/state"; mkdir -p .vid/decide; printf '7\t%s\t%s\t%s\n' "$C" "$(git rev-parse HEAD)" "$(git rev-parse HEAD)" >> .vid/decide/merges
printf 'stage name=replan state=start session=call records=29 at=%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/metrics-events
for r in ROW-002 ROW-011 ROW-018; do am_move "$r" S04 S02; done
am_change "$A" 'S02 takes ROW-002, ROW-011 and ROW-018' || { cp "$T/chg" "$T/out"; fail 'the plan change was refused'; }
tw_hand 'row ROW-011 accepted'
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'
grep -q "^ticket${TB}$C${TB}CLOSED" .vid/round/read || { cp .vid/round/read "$T/out"; fail "the read does not hold #$C closed"; }
# the analysis of the plan as recorded
Cd=$T/cand; mkdir -p "$Cd"; awk '/^## The plan/ { s = 1; next } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b' .vid/RUN-STATE.md > "$Cd/block"
printf 'none\n' > "$Cd/review"; : > "$Cd/changes"; : > "$Cd/left"; pt_placed "$Cd/placement"
sh "$CHECKS/replan.sh" analyse --candidate "$Cd" > "$T/out" 2>&1 || fail 'the analysis was refused'
P=.vid/next/proposal; cp "$P/amend" "$T/out"
grep -qx "$B${TB}added${TB}ROW-002" "$P/amend" || fail "the proposal does not top #$B up with ROW-002, whose only other ticket was withdrawn closed outside ViD"
! grep -q "${TB}added${TB}ROW-01[18]\$" "$P/amend" || fail 'the proposal tops a ticket up with ROW-011 (accepted) or ROW-018 (the closed, accepted #'"$C"' held it)'
! grep -q "^$A${TB}added${TB}" "$P/amend" || fail "the proposal tops #$A up, which is not the newest open ticket of S02"
cp "$P/warnings" "$T/out"
grep -qx "held${TB}#$B${TB}ROW-018 — #$C holds it, closed and accepted" "$P/warnings" || fail "no held warning names ROW-018, held by the closed and accepted #$C"
grep -qx "held${TB}#$B${TB}ROW-011 — accepted" "$P/warnings" || fail 'no held warning names ROW-011, accepted'
# the writer's amendment of each open ticket adds exactly what the proposal adds to it
VID_WRITER_CLOSED=$C; export VID_WRITER_CLOSED
for n in $A $B; do sh "$CHECKS/writer.sh" write amend "$n" > "$T/out" 2>&1 || fail "#$n could not be written again"
  sed -n 1p ".vid/tw/out/amend-$n.meta" | tr ' ' '\n' | sed -n 's/^rows=//p' | tr , '\n' | grep . | sort -u > "$T/w$n"
  grep "^published $n \|^amended $n " .vid/tw/log | tail -n 1 | tr ' ' '\n' | sed -n 's/^rows=//p' | tr , '\n' | grep . | sort -u > "$T/l$n"
  comm -23 "$T/w$n" "$T/l$n" > "$T/wa$n"; awk -F'\t' -v n="$n" '$1 == n && $2 == "added" { print $3 }' "$P/amend" | sort -u > "$T/pa$n"
  cmp -s "$T/wa$n" "$T/pa$n" || { { echo "writer adds:"; cat "$T/wa$n"; echo "the proposal adds:"; cat "$T/pa$n"; } > "$T/out"; fail "the rows the proposal adds to #$n are not the writer's amendment's"; }; done
exit 0
