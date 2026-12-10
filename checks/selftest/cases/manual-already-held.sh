#!/bin/sh
# Purpose: selftest case — in GitHub manual, the shortcut for a ticket whose every row is accepted already takes only a ticket owed no
# review of ViD's own (a follow-up, or a reached ticket) under which no unit is merged; every other ticket is decided as every ticket is,
# so ViD's own review and its requests hold it. On GitHub manual's toy and the fake gh (fixtures/accept.sh): step S02's first ticket
# accepted outside ViD by the owner's words leaves ROW-001 accepted by ruling and DIF-002 owed; then four tickets each hold only those
# rows: an ordinary step ticket of S02 (no `- follows:` line), a follow-up of the first ticket with a unit's merge mapped to it, a plain
# follow-up of the first ticket, and a reached ticket. `decide.sh outside --ticket <n> --already --test` exits 1 for the first two and
# 0 for the last two, writing nothing; `round.sh step` lists `decide #<n> <main's newest, 12>` for the plain follow-up and the reached
# ticket and for neither of the others; `round.sh accept <n> <c12>` accepts neither of the others `every row accepted already` (no
# accepted-at line for either) but decides each as every ticket is, here `refused #<n> no results at <c12>` (the team's results at
# that commit are what it needs), and accepts the plain follow-up so, as before. Env: CHECKS.
# selftest-reads: its fixture alone — the toy, the fake gh and the records it writes
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/accept.sh"
fail() { echo "manual-already-held: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
ac_project "$T/p" || fail 'the toy could not be made'; ac_plan || fail 'the plan could not be recorded'; c12=$(printf %s "$AC_C" | cut -c1-12); D=.vid/decide
wsum() { find .vid/decide .vid/tw .vid/metrics-events -type f ! -path '*/tmp.*' -exec cksum {} + | sort | cksum; }
# issue <n> <step> <kind> <follows or -> <row>…: a published ticket's writing (its `- follows:` line after its header's rows) and its log line
issue() { _n=$1; _s=$2; _k=$3; _f=$4; shift 4; { mn_ticket "$_n" "$_s" "$_k" "$@" | awk -v f="$_f" '{ print } f != "-" && /^- rows: / { print "- follows: #" f }'; printf '\n## Engines\n\n- primary: alpha\n'; } > ".vid/tw/out/issue-$_n.md"
  printf 'published %s kind=%s step=%s rows=%s at=2026-11-18T10:00:00Z\n' "$_n" "$_k" "$_s" "$(echo "$@" | tr ' ' ,)" >> .vid/tw/log; }
# the first ticket of S02 holds ROW-001, ROW-012 and DIF-002 (staging-owed), accepted outside ViD by the owner's words
{ mn_ticket "$AC_N" S02 step ROW-001 ROW-012 DIF-002; printf '\n## Engines\n\n- primary: alpha\n'; } > ".vid/tw/out/issue-$AC_N.md"
sed "s/^published $AC_N kind=step step=S02 rows=ROW-001,ROW-012 /published $AC_N kind=step step=S02 rows=ROW-001,ROW-012,DIF-002 /" .vid/tw/log > "$T/lg" && cat "$T/lg" > .vid/tw/log
printf 'engines alpha | stand-in: owner at 2026-11-18T09:00:00Z, words "alpha"\n' >> .vid/tw/handed
ac_round accept "$AC_N" "$AC_C" --outside 'accepted before this, by our own team'; grep -qx "accepted #$AC_N $c12, outside ViD, by the owner's words" "$T/out" || fail 'the first ticket was not accepted outside ViD'
grep -q '^row ROW-001 accepted-by-ruling ' .vid/tw/handed && grep -q '^row DIF-002 owed ' .vid/tw/handed || fail 'the toy rows are not accepted by ruling and owed'
# O, an ordinary step ticket; U, a follow-up with a unit merged under it; P, a plain follow-up; R, a reached ticket
O=$(gh_issue 'Step S02 again'); issue "$O" S02 step - ROW-001 DIF-002
U=$(gh_issue 'Follow-up S02 with a unit'); issue "$U" S02 step "$AC_N" ROW-001 DIF-002; printf '901\t%s\t%s\t%s\n' "$U" "$AC_RED" "$AC_C" >> $D/unit-merges
P=$(gh_issue 'Follow-up S02'); issue "$P" S02 step "$AC_N" ROW-001 DIF-002
R=$(gh_issue 'Reached rows'); issue "$R" S03 reached - ROW-001
# the one predicate, read only
w0=$(wsum); for x in "$O" "$U"; do r=0; sh "$CHECKS/decide.sh" outside --ticket "$x" --already --test > "$T/out" 2>&1 || r=$?; [ "$r" = 1 ] || fail "--test on #$x, a ticket owed a review or with a unit merged: exit $r"; done
for x in "$P" "$R"; do sh "$CHECKS/decide.sh" outside --ticket "$x" --already --test > "$T/out" 2>&1 || fail "--test refuses #$x, a ticket owed no review with no unit merged"; done
[ "$(wsum)" = "$w0" ] || fail '--test wrote something'
for x in "$O" "$U"; do r=0; sh "$CHECKS/decide.sh" outside --ticket "$x" --at "$AC_C" --already > "$T/out" 2>&1 || r=$?; [ "$r" = 1 ] && grep -q '^ViD decide: refused — ' "$T/out" || fail "--already on #$x: exit $r"; done
[ "$(wsum)" = "$w0" ] || fail 'a refused --already wrote something'
# the listing: the plain follow-up and the reached ticket, never the others
ac_round step; [ "$RC" = 0 ] || fail "step: exit $RC"; grep -qx "decide #$P $c12" "$T/out" && grep -qx "decide #$R $c12" "$T/out" || fail 'the plain follow-up or the reached ticket is not listed for a decision'
for x in "$O" "$U"; do ! grep -q "^decide #$x " "$T/out" || fail "#$x is listed for a decision by the shortcut"; done
# the acceptance: neither of the others by the shortcut; the plain follow-up as before
for x in "$O" "$U"; do ac_round accept "$x" "$c12"; ! grep -q 'every row accepted already' "$T/out" || fail "#$x was accepted every row accepted already"
  grep -q "^refused #$x no results at $c12" "$T/out" || fail "#$x is not decided as every ticket is"
  ! awk -v n="$x" '$2 == n { f = 1 } END { exit !f }' $D/accepted-at || fail "#$x has an accepted-at line"; done
ac_round accept "$P" "$c12"; [ "$RC" = 0 ] && grep -qx "accepted #$P $c12, every row accepted already" "$T/out" || fail "the plain follow-up's acceptance: exit $RC"
grep -q "^step-$P $P $c12 at=" $D/accepted-at || fail "the plain follow-up's accepted-at line is not there"
exit 0
