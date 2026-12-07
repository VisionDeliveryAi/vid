#!/bin/sh
# Purpose: selftest case — a member seam's line in a step ticket's Asks (CONTRACTS-2 C.1, writer.sh's rowasks), on TW's toy
# (fixtures/tw-toy.sh) with SEAM-010 (`peer: Orders-EU`, its probe the contract value) and SEAM-020 (`peer: outside`, `probe: owed`)
# added to S03, beside the toy's SEAM-001 (no `peer:`): S03's Asks hold the member line for SEAM-010 alone, word for word, naming
# Orders-EU; SEAM-020 and SEAM-001 get none; all three keep the seam's probe line. Fix 1: only a `peer:` field counts, never the
# words `peer: ` inside another field's text: SEAM-030 (no `peer:`, its quirks text holding `peer: Orders-EU`) gets no member line,
# SEAM-040 (`peer: Orders-EU`, its quirks text after it holding `peer: outside`) gets one. Made-up data only. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "stand-in-ticket-line: $*" >&2; cat "$T/asks" "$T/out" "$T/werr" "$T/post" "$T/start" >&2 2>/dev/null; exit 1; }
sec() { awk -v s="## $2" '$0 == s { on = 1; next } on && /^## / { exit } on' "$1"; }
N=Orders-EU
L="- SEAM-010: reaches the member system $N through the contract its pin names, copied in ARCHITECTURE.md (where this system sends $N its own messages, the version it provides). Before staging, every test that reaches it uses a stand-in built from that block alone, never from answers saved on staging: an example's input, its free: parts any value, gets its answer as written, a message example is sent at its trigger or when the test fires it by its id, any other input is refused, and each free part of an answer or a message takes a value other than the example's, a value the examples repeat staying the same; where this system sends $N its own messages, the stand-in only receives them and refuses nothing. On staging its one real action goes to a deployed copy of $N that serves or reads that version, its answer as that example writes it, free parts aside; ask its address and access as a Question:, as any staging question is asked."
tw_toy "$T/toy"
pt_after SEAM-002 "seam | SEAM-010 | the order service | places orders through I-07 v1 | chosen: D-003 | credentials: held | probe: unreachable-risk(contract I-07 v1 at 0a1b2c3d4e5f) | evidence: owed | quirks: none yet | peer: $N"
pt_after SEAM-010 'seam | SEAM-020 | the address checker | checking an email address | chosen: D-003 | credentials: held | probe: owed | evidence: owed | quirks: none yet | peer: outside'
pt_after SEAM-020 'seam | SEAM-030 | the stock feed | reading stock levels | chosen: D-003 | credentials: held | probe: owed | evidence: owed | quirks: slow when peer: Orders-EU is down'
pt_after SEAM-030 "seam | SEAM-040 | the refund service | refunding orders through I-08 v1 | chosen: D-003 | credentials: held | probe: owed | evidence: owed | peer: $N | quirks: it answers peer: outside callers too"
pt_rs 's/\(rows: ROW-006 [^|]*HOS-005\) |/\1 SEAM-010 SEAM-020 SEAM-030 SEAM-040 |/; s/^\(needs ROW-006 [^|]*HOS-005\) | -$/\1 SEAM-010 SEAM-020 SEAM-030 SEAM-040 | -/'
grep -q '^step S03 .*SEAM-010 SEAM-020 SEAM-030 SEAM-040' .vid/RUN-STATE.md || fail 'the scene is wrong: the toy holds no SEAM-010 to SEAM-040 in S03'
grep -q '^step S03 .*SEAM-001' .vid/RUN-STATE.md || fail 'the scene is wrong: the toy holds no SEAM-001 in S03'
printf 'open-tickets: 5\n' > "$T/s"; grep -v '^open-tickets' .vid/tw/settings > "$T/s2"; cat "$T/s2" "$T/s" > .vid/tw/settings
g add -A; g commit -qm 'a member seam and an outside one'; pt_record; tw_ratify 'Yes, publish it' || fail 'the plan was not ratified again'
tw_skel || fail 'the skeleton round failed'; tw_start S03 && tw_post step S03 || fail 'S03 was not posted'
sec "$TW_F" Asks > "$T/asks"
grep -qxF -- "$L" "$T/asks" || fail 'SEAM-010, a member seam, has no member line naming Orders-EU'
L4=$(printf '%s\n' "$L" | sed 's/^- SEAM-010:/- SEAM-040:/')
grep -qxF -- "$L4" "$T/asks" || fail 'SEAM-040, a member seam whose quirks text says peer: outside, has no member line naming Orders-EU'
! grep -q '^- SEAM-030: reaches the member system' "$T/asks" || fail 'SEAM-030, no peer: field, its quirks text holding peer: Orders-EU, has a member line'
[ "$(grep -c 'reaches the member system' "$T/asks")" = 2 ] || fail 'a member line for another seam than SEAM-010 and SEAM-040'
! grep -q '^- SEAM-020: reaches the member system' "$T/asks" || fail 'SEAM-020, an outside seam, has a member line'
! grep -q '^- SEAM-001: reaches the member system' "$T/asks" || fail 'SEAM-001, a seam with no peer:, has a member line'
for s in SEAM-010 SEAM-020 SEAM-001 SEAM-030 SEAM-040; do
  grep -qxF -- "- $s: the seam's probe: its test makes one real action through the service, on staging." "$T/asks" || fail "$s lost the seam's probe line"
done
exit 0
