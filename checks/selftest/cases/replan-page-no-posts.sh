#!/bin/sh
# Purpose: selftest case — a proposal with nothing to post still writes its page (BL-B1 R2, R7). On the form fixture's toy
# (fixtures/form.sh), S02 posted as #N2; ROW-021 added and committed (pending). A candidate leaving ROW-021 in no step, the plan as
# it is, posts nothing: the analysis exits 0, its posts file is empty, and REPLAN-PAGE.md says in short that the apply posts to no
# ticket. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "replan-page-no-posts: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N2=$FM_N
awk '{ print } /^ROW-020 / && !d { print "ROW-021 | behavior | REQ-001 | anonymous | n/a | A saved search shows the day its last digest went out. Fails if a saved search shows no day. | REQ-001 | owed: spec-only — first stage | origin: REQ-001"; d = 1 }' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
g commit -qam 'ROW-021 landed'
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'
blk() { awk '/^## The plan/ { s = 1; next } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b' .vid/RUN-STATE.md; }
C=$T/cand; mkdir -p "$C"; blk > "$C/block"; : > "$C/changes"
printf 'no-step\tROW-021\tthe owner places it once the digest step is in\ntrigger\tnot-taken #%s\tthe team takes it in its own time; no plan change helps it\n' "$N2" > "$C/left"
printf 'none\n' > "$C/review"; pt_placed "$C/placement"
sh "$CHECKS/replan.sh" analyse --candidate "$C" > "$T/out" 2>&1 || fail 'the analysis of a proposal with nothing to post was refused'
P=.vid/next/proposal
[ -f "$P/posts" ] && [ ! -s "$P/posts" ] || { cp "$P/posts" "$T/out" 2>/dev/null || :; fail 'the proposal has no posts file, or one that is not empty'; }
[ -s "$P/REPLAN-PAGE.md" ] || fail 'the proposal with nothing to post has no page'
grep -qF -- '- **Posts:** the apply posts to no ticket.' "$P/REPLAN-PAGE.md" || { cp "$P/REPLAN-PAGE.md" "$T/out"; fail 'the page does not say the apply posts to no ticket'; }
exit 0
