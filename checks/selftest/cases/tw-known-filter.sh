#!/bin/sh
# Purpose: selftest case — a ticket's known findings filtered (FP-P3 R2). On TW's toy, the known-findings file holds a line
# naming ROW-013 (a row of S02), a line naming no id and no path, a long line on a path in ingest (a module of S02), a line on a
# path in search (another module) and a line naming ROW-017 (another step's row). S02's step ticket quotes the first two in
# full, the third as one index line (its first 120 characters cut at a word end, marked "…"), leaves the last two out and
# ends with the count line "2 more findings …". Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "tw-known-filter: $*" >&2; cat "$T/k" "$T/werr" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; W=$CHECKS/writer.sh
sec() { awk -v s="## $2" '$0 == s { on = 1; next } on && /^## / { exit } on' "$1"; }
tw_skel || fail 'the skeleton round failed'
{ echo 'ROW-013 failed once when the feed was slow, and the owner ruled it known'
  echo 'the pages flicker on a slow phone'
  echo 'ingest/parse.py drops a field the partner sends only on weekends, which the owner ruled known since the partner stops sending it next spring'
  echo 'search/rank.py orders two equal jobs at random'
  echo 'ROW-017 misses a synonym of a rare occupation'; } > .vid/tw/known-findings
tw_start S02 || fail 'S02 was refused'
F=$(sh "$W" write step S02 2> "$T/werr") || fail "S02's ticket was refused"
sec "$F" 'Known, ruled by the owner' > "$T/k"
grep -qxF '> ROW-013 failed once when the feed was slow, and the owner ruled it known' "$T/k" || fail 'the finding naming its row is not in full'
grep -qxF '> the pages flicker on a slow phone' "$T/k" || fail 'the finding naming no id and no path is not in full'
grep -qxF '> ingest/parse.py drops a field the partner sends only on weekends, which the owner ruled known since the partner stops…' "$T/k" || fail 'the finding on a module of the step is not one index line cut at a word end'
! grep -q 'search/rank.py' "$T/k" || fail 'the finding on another module is quoted'
! grep -q 'ROW-017' "$T/k" || fail "the finding naming another step's row is quoted"
grep -qxF '2 more findings the owner ruled known are on other modules; none names these rows.' "$T/k" || fail 'the count line is missing or wrong'
[ "$(grep -c . "$T/k")" = 4 ] || fail "the section holds $(grep -c . "$T/k") lines, not 4"
echo 'tw-known-filter: ok'
