#!/bin/sh
# Purpose: selftest case — a test lesson of either kind reaches the next ticket of its row (the testing strategy's part A): `queue.sh lesson
# <rows> "<cause>" [--kind weak|wrong]`. With no kind, or `weak`, the handed line, the event and the ticket's words are those of before; a
# `wrong` one, of a test changed because it refused a right product, says so in the handed record and in the ticket's Test lessons, beside
# the weak one's line; the same lesson twice is one line; another kind, or a word more, is refused and nothing written. In GitHub auto and
# in GitHub manual the next ticket of the rows carries both. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; export HOME="$T"
. "$CHECKS/selftest/fixtures/form.sh"
fail() { echo "lesson-kind: $*" >&2; cat "$T/out" "$T/post" >&2 2>/dev/null; exit 1; }
fm_toy "$T/toy" || fail 'the toy could not be made'; HD=.vid/tw/handed
ls_() { RC=0; sh "$CHECKS/queue.sh" lesson "$@" > "$T/out" 2>&1 || RC=$?; }
ls_ ROW-001,ROW-011 'it read a stated value'; [ "$RC" = 0 ] && grep -qxF 'lesson ROW-001,ROW-011 | it read a stated value | stand-in: RM' "$HD" || fail 'a lesson with no kind is not the line of before'
grep '^lesson ' .vid/metrics-events | tail -n 1 | grep -q '^lesson rows=ROW-001,ROW-011 at=' || fail 'the event of a lesson with no kind changed'
ls_ ROW-001 'it passed while the list was empty' --kind weak; [ "$RC" = 0 ] && grep -qxF 'lesson ROW-001 | it passed while the list was empty | stand-in: RM' "$HD" || fail 'a lesson of kind weak is not the line of before'
for k in 1 2; do ls_ ROW-001 'it counted its own page load as the product'"'"'s' --kind wrong; [ "$RC" = 0 ] || fail "a lesson of kind wrong exited $RC"; done
W="refused a right product: it counted its own page load as the product's"
[ "$(grep -cxF "lesson ROW-001 | $W | stand-in: RM" "$HD")" = 1 ] || { cp "$HD" "$T/out"; fail 'the wrong-test lesson is not one line of the handed record, saying it refused a right product'; }
grep -q '^lesson rows=ROW-001 kind=wrong at=' .vid/metrics-events || fail 'the event of a wrong-test lesson has no kind'
n=$(grep -c . "$HD"); for a in strong ''; do ls_ ROW-001 'a cause' --kind "$a"; [ "$RC" != 0 ] || fail "a lesson of kind '$a' was taken"; done
ls_ ROW-001 'a cause' wrong; [ "$RC" != 0 ] || fail 'a word more was taken'; ls_ ROW-001 --kind wrong; [ "$RC" != 0 ] || fail 'a lesson with no cause was taken'; [ "$(grep -c . "$HD")" = "$n" ] || fail 'a refused lesson was written'
# both, in the next ticket of the row: GitHub manual's, then GitHub auto's
les() { awk '$0 == "## Test lessons" { on = 1; next } on && /^## / { exit } on && NF' "$1"; }
both() { les "$1" > "$T/l"; for x in '- it read a stated value (ROW-001,ROW-011)' "- $W (ROW-001)"; do grep -qxF -- "$x" "$T/l" || { cp "$T/l" "$T/out"; fail "in $2 the ticket's test lessons lack: $x"; }; done; }
fm_prep S02 || fail "S02's ticket could not be written in GitHub manual"; both "$FM_F" 'GitHub manual'; sh "$CHECKS/writer.sh" check "$FM_F" > "$T/out" 2>&1 || fail 'the ticket with both lessons is refused'
printf 'setup-answered key=github-mode value="auto" words="auto, for the toy" at=2026-11-19T09:10:00Z\n' >> .vid/plan/setup; tw_ratify 'Yes, publish it' || fail 'the plan could not be ratified in auto'
sh "$CHECKS/github.sh" spec-export > "$T/post" 2>&1 && sh "$CHECKS/github.sh" tw-sync >> "$T/post" 2>&1 || fail 'the export was refused'
F=$(sh "$CHECKS/writer.sh" write step S02 2> "$T/post") || fail "S02's ticket could not be written in GitHub auto"; both "$F" 'GitHub auto'
echo 'lesson-kind: ok'
exit 0
