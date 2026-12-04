#!/bin/sh
# Purpose: selftest case — the owner's yes stands on identical content (BL-B1 R5, F-52). On the form fixture's toy (fixtures/form.sh),
# S02 posted as #N2; ROW-021 and ROW-022 added and committed (pending). Candidate A puts both in a new step S06; candidate B tops #N2
# up with ROW-021 and puts ROW-022 in S06. A analysed, the call's listing (next-move.sh call, no move named) raises implement-replan and keeps the proposal's content
# as .vid/next/listed-content, its first line the fingerprint the line carries. B analysed: implement-replan is shown again, not done,
# the refusal naming `amend` among the items that differ. Then, after a commit outside the spec, two analyses after that listing (A,
# then B again): the content equals the listed one, so implement-replan is taken with one line, "the proposal was made again; what it
# does is the same, so your yes stands", and applied; its posts (R4.4) are exactly the proposal's posts file, #N2's top-up and S06's
# publish. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "replan-yes-stands: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N2=$FM_N
awk '{ print } /^ROW-020 / && !d { print "ROW-021 | behavior | REQ-001 | anonymous | n/a | A saved search shows the day its last digest went out. Fails if a saved search shows no day. | REQ-001 | owed: spec-only — first stage | origin: REQ-001"
  print "ROW-022 | behavior | REQ-001 | anonymous | n/a | A saved search shows the hour its last digest went out. Fails if a saved search shows no hour. | REQ-001 | owed: spec-only — first stage | origin: REQ-001"; d = 1 }' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
g commit -qam 'ROW-021 and ROW-022 landed'
SL=$(git rev-parse --short HEAD)   # the commit the change came from, the evidence each candidate's changes name
CLAUDE_CODE_SESSION_ID=replan-yes-case; export CLAUDE_CODE_SESSION_ID
sh "$CHECKS/github.sh" lock-take > "$T/out" 2>&1 || fail 'the lock could not be taken'
HOME=$T/home; export HOME; mkdir -p "$HOME"
blk() { awk '/^## The plan/ { s = 1; next } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b' .vid/RUN-STATE.md; }
# cand <dir> <a|b> (its changes' evidence the landing's commit, SL, whatever HEAD is): candidate A (ROW-021 and ROW-022 in a new step S06) or B (ROW-021 topped up into S02, #N2; ROW-022 in S06)
cand() { mkdir -p "$1"; printf 'none\n' > "$1/review"; S=$SL
  printf 'trigger\tnot-taken #%s\tthe team takes it in its own time; no plan change helps it\n' "$N2" > "$1/left"
  if [ "$2" = a ]; then blk | sed -e '/^step S05 /{p;s/.*/step S06 | name: the day of the last digest | modules: digest | builds-on: S02 | rows: ROW-021 ROW-022 | lane: devagent/;}' -e '/^needs ROW-017 /{p;s/.*/needs ROW-021 ROW-022 | -/;}' > "$1/block"
    printf 'S06\tscope-change\tcommit:%s\tROW-021 and ROW-022 are built and tested in a step of their own\n' "$S" > "$1/changes"
  else blk | sed -e 's/^\(step S02 .*rows:\) /\1 ROW-021 /' -e '/^step S05 /{p;s/.*/step S06 | name: the hour of the last digest | modules: digest | builds-on: S02 | rows: ROW-022 | lane: devagent/;}' -e '/^needs ROW-017 /{p;s/.*/needs ROW-021 ROW-022 | -/;}' > "$1/block"
    printf 'S02\tscope-change\tcommit:%s\tROW-021 joins the digest step\nS06\tscope-change\tcommit:%s\tROW-022 is built and tested in a step of its own\n' "$S" "$S" > "$1/changes"; fi
  rm -rf "$1/placement"; pt_placed "$1/placement"; }
analyse() { sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; cand "$T/c$1" "$1"
  sh "$CHECKS/replan.sh" analyse --candidate "$T/c$1" > "$T/out" 2>&1 || fail "the analysis of candidate $1 was refused"; }
call() { sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; RC=0; sh "$CHECKS/next-move.sh" call "$@" > "$T/out" 2>&1 || RC=$?; }
A0=$(cat .vid/tw/applied)
analyse a; call; [ "$RC" = 0 ] || fail "the listing exited $RC"
grep -q "^move${TB}implement-replan${TB}" .vid/next/lines || { cp .vid/next/lines "$T/out"; fail 'the listing does not raise implement-replan'; }
FP=$(head -n 1 .vid/next/listed-content 2>/dev/null | cut -f1)
[ -n "$FP" ] && grep -q "^move${TB}implement-replan${TB}.*(its fingerprint $FP)" .vid/next/lines || fail "the listing kept no content whose first line is the fingerprint its line carries ($FP)"
sed 1d .vid/next/listed-content > "$T/lc"; sh "$CHECKS/replan.sh" content > "$T/cn" 2> "$T/out" || fail 'replan.sh content failed'
cmp -s "$T/lc" "$T/cn" || { diff "$T/lc" "$T/cn" > "$T/out" || :; fail 'the listed content is not the proposal'"'"'s content'; }
# B analysed: the amend list changed, the yes shown again, naming amend
analyse b; call implement-replan 'Yes, apply the re-plan'
[ "$RC" = 0 ] && grep -q '^again implement-replan -: what it would do changed since the listing: .*amend.*; shown again, not done' "$T/out" || fail 'implement-replan, its amend list changed since the listing, is not shown again naming amend'
[ "$(cat .vid/tw/applied)" = "$A0" ] && ! grep -q '^amended ' .vid/tw/log || fail 'the refused yes applied something'
# a commit outside the spec, then two analyses after the listing: A, then B again; the content is the listed one
printf 'a note of the owner\n' > NOTES.txt; g add NOTES.txt; g commit -qm 'a note outside the spec'
analyse a; analyse b
call implement-replan 'Yes, apply the re-plan'
[ "$RC" = 0 ] || fail "the call exited $RC"
grep -qx 'implement-replan -: the proposal was made again; what it does is the same, so your yes stands' "$T/out" || fail 'the yes on a proposal made again with the same content is not taken in its one line'
grep -q '^done implement-replan -: applied' "$T/out" && [ "$(cat .vid/tw/applied)" = "$(git rev-parse HEAD)" ] || fail 'the yes that stands was not applied'
# BL-B1 R4.4: the apply posts exactly the proposal's posts, a top-up and a new step among them
P=.vid/next/applied-proposal; cp "$T/out" "$T/call"; cp "$P/posts" "$T/out"
grep -qx "amend${TB}#$N2" "$P/posts" && grep -qx "publish${TB}S06" "$P/posts" || fail "the proposal's posts do not hold #$N2's top-up and S06's publish"
awk '{ sub(/^ +/, "") } $1 == "done" && ($2 == "amend" || $2 == "publish") && NF == 3 { print $2 "\t" $3 }' "$T/call" | sort > "$T/posted"; sort "$P/posts" > "$T/listed"
cmp -s "$T/posted" "$T/listed" || { { echo posted:; cat "$T/posted"; echo listed:; cat "$T/listed"; } > "$T/out"; fail "the apply's posts are not the proposal's posts"; }
exit 0
