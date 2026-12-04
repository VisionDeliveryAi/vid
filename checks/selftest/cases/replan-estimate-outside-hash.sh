#!/bin/sh
# Purpose: selftest case — the listing's implement-replan line says how long its posts should take, outside the move's hash (BL-B1
# R7.2, the listing half of took-expected). On the form fixture's toy (fixtures/form.sh), S02 posted as #N2; ROW-021 added and
# committed (pending); the analysis of a candidate putting it in a new step S06 (one post: S06's publish). With no .vid/tw/took the
# line says its posts have no earlier one to go by; once .vid/tw/took holds a new `amend` line and a `publish` line of 300 seconds,
# it says about 5 min, and the move's hash is the same both times. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "replan-estimate-outside-hash: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N2=$FM_N
awk '{ print } /^ROW-020 / && !d { print "ROW-021 | behavior | REQ-001 | anonymous | n/a | A saved search shows the day its last digest went out. Fails if a saved search shows no day. | REQ-001 | owed: spec-only — first stage | origin: REQ-001"; d = 1 }' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
g commit -qam 'ROW-021 landed'
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'
C=$T/cand; mkdir -p "$C"; printf 'none\n' > "$C/review"; pt_placed "$C/placement"
awk '/^## The plan/ { s = 1; next } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b' .vid/RUN-STATE.md |
  sed -e '/^step S05 /{p;s/.*/step S06 | name: the day of the last digest | modules: digest | builds-on: S02 | rows: ROW-021 | lane: devagent/;}' -e '/^needs ROW-017 /{p;s/.*/needs ROW-021 | -/;}' > "$C/block"
printf 'S06\tscope-change\tcommit:%s\tROW-021 is built and tested in a step of its own\n' "$(git rev-parse --short HEAD)" > "$C/changes"
printf 'trigger\tnot-taken #%s\tthe team takes it in its own time; no plan change helps it\n' "$N2" > "$C/left"
sh "$CHECKS/replan.sh" analyse --candidate "$C" > "$T/out" 2>&1 || fail 'the analysis was refused'
grep -qx "publish${TB}S06" .vid/next/proposal/posts || { cp .vid/next/proposal/posts "$T/out"; fail 'the proposal does not post S06'; }
mv_() { sh "$CHECKS/next.sh" triggers > "$T/tr" 2> "$T/out" || fail 'next.sh triggers failed'; grep "^move${TB}implement-replan${TB}" "$T/tr" > "$T/mv" || { cp "$T/tr" "$T/out"; fail 'implement-replan is not listed'; }; cut -f4 "$T/mv"; }
rm -f .vid/tw/took; H1=$(mv_); cp "$T/mv" "$T/out"
grep -q 'its 1 post expected: no earlier one to go by' "$T/mv" || fail 'with no .vid/tw/took the line does not say its posts have no earlier one to go by'
printf 'amend\t120\t2026-12-01T09:00:00Z\npublish\t300\t2026-12-01T09:05:00Z\namend\t90\t2026-12-01T09:10:00Z\n' > .vid/tw/took
H2=$(mv_); cp "$T/mv" "$T/out"
grep -q 'its 1 post expected: about 5 min' "$T/mv" || fail 'with a publish of 300 s on record the line does not say about 5 min'
[ -n "$H1" ] && [ "$H1" = "$H2" ] || fail "the move's hash changed with the estimate ($H1, then $H2)"
exit 0
