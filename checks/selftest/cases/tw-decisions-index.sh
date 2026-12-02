#!/bin/sh
# Purpose: selftest case — a ticket's Decisions section, in full or one index line (FP-P3 R1). On TW's toy with six more
# decisions: D-005 naming ROW-013, a row of S02, and replaced by D-010 (labelled for a row no ticket holds); D-006 scope:
# project; D-007 labelled for a row no ticket holds, named for S02 (writer.sh name); D-008 labelled for the module ingest,
# one of S02's modules, longer than 120 characters; D-009 naming REQ-001 alone, an item S02's rows derive from; D-011 naming REQ-001 alone and holding the owner's words past the 120th character. S02's step
# ticket quotes in full exactly D-001 (unlabelled, naming no id), D-005, D-010 after it, D-006 and D-007; then one unquoted
# lead line, then D-008, D-009 and D-011 as index lines in DECISIONS.md's order, D-008's cut at a word end within 120 characters
# and marked "…"; D-011's index line is its words as the writer rewrites a quoted line, then cut, so no owner's words reach it. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "tw-decisions-index: $*" >&2; cat "$T/d" "$T/werr" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; W=$CHECKS/writer.sh
sec() { awk -v s="## $2" '$0 == s { on = 1; next } on && /^## / { exit } on' "$1"; }
{ printf -- '- **D-005** ROW-013 reads each feed twice in its test run | replaced-by: D-010 | why: repeat-idempotence | enforced: convention\n'
  printf -- '- **D-006** every page is served in one language | why: one market | enforced: convention | scope: project\n'
  printf -- '- **D-007** the digest lists at most fifty jobs a page | why: one screen | enforced: convention | applies-to: ROW-999\n'
  printf -- '- **D-008** the ingest module reads every partner feed on its own schedule and keeps the raw page of each source for seven days before parsing | why: replays | enforced: convention | applies-to: ingest\n'
  printf -- '- **D-009** REQ-001 counts a day in the subscriber time zone | why: mornings | enforced: convention\n'
  printf -- '- **D-010** each feed is read twice in the test run, the second read a no-op | why: idempotence | enforced: convention | applies-to: ROW-999\n'
  printf -- '- **D-011** REQ-001 the morning digest goes out early for every saved search in every zone it serves, as the owner: "six sharp, and no later than a quarter past six" | why: mornings | enforced: convention\n'; } >> DECISIONS.md
g commit -qam 'six decisions'
tw_skel || fail 'the skeleton round failed'
sh "$W" name S02 D-007 > "$T/out" 2>&1 || fail 'S02 and D-007 were refused'
tw_start S02 || fail 'S02 was refused'
F=$(sh "$W" write step S02 2> "$T/werr") || fail "S02's ticket was refused"
sec "$F" Decisions > "$T/d"
grep '^> - \*\*D-' "$T/d" | sed 's/^> - \*\*\(D-[0-9]*\)\*\*.*/\1/' | paste -sd ' ' - > "$T/full"
[ "$(cat "$T/full")" = 'D-001 D-005 D-010 D-006 D-007' ] || fail "in full: $(cat "$T/full"), not D-001 D-005 D-010 D-006 D-007"
grep '^> - D-[0-9]*: ' "$T/d" | sed 's/^> - \(D-[0-9]*\): .*/\1/' | paste -sd ' ' - > "$T/idx"
[ "$(cat "$T/idx")" = 'D-008 D-009 D-011' ] || fail "index lines: $(cat "$T/idx"), not D-008 D-009 D-011"
LEAD='Decisions on the items and modules this step touches, one line each by its first words; each is in full in the spec repository at the export above.'
grep -qxF "$LEAD" "$T/d" || fail 'no lead line before the index lines'
[ "$(grep -n -xF "$LEAD" "$T/d" | cut -d: -f1)" -gt "$(grep -n '^> - \*\*D-007' "$T/d" | cut -d: -f1)" ] || fail 'the lead line is not after the decisions in full'
grep -qxF '> - D-008: the ingest module reads every partner feed on its own schedule and keeps the raw page of each source for seven days…' "$T/d" || fail "D-008's index line is not its first words cut at a word end within 120 characters, marked cut"
grep -qxF '> - D-009: REQ-001 counts a day in the subscriber time zone | why: mornings | enforced: convention' "$T/d" || fail "D-009's index line is not its text after the id, uncut"
# an index line is cut after the writer's rewriting of quoted lines, so no owner's words are cut open and left
grep -qxF '> - D-011: REQ-001 the morning digest goes out early for every saved search in every zone it serves, as the confirmed by the owner…' "$T/d" || fail "D-011's index line is not its rewritten words, cut"
! grep -q 'owner: "\|six sharp' "$T/d" || fail "the owner's words reach an index line"
echo 'tw-decisions-index: ok'
