#!/bin/sh
# Purpose: selftest case — an answer that settles or examines a ticket's item reaches the ticket, though no source: field cites it. On
# TW's toy, PRD.md's answers gain A-010 (settles: INV-001, an item S02's rows derive from and S01's do not), A-011 (unchanged: INV-001)
# and A-012 (settles: NG-001, an item of no step): `writer.sh inputs S02` and S02's step ticket hold A-010 and A-011, each once, and
# the answers the items' source: fields cite (A-001, A-006) still, each once; A-012 is in neither; S01's inputs hold none of the
# three; S02's inputs fingerprint (`inputs --hash`) changes and S01's does not. Env: CHECKS.
# selftest-reads: its fixture alone — TW's toy, built in a scratch folder
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "tw-answers-settles: $*" >&2; cat "$T/out" "$T/werr" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; W=$CHECKS/writer.sh; GS=$CHECKS/github.sh
tw_skel || fail 'the skeleton round failed'
H1=$(sh "$W" inputs S01 --hash); H2=$(sh "$W" inputs S02 --hash)
awk '{ print } /^A-009 \| / { print "A-010 | human | 2026-08-29 | Q: may a job listed twice be merged by hand? | A: never by hand — the listing keeps one | settles: INV-001"
    print "A-011 | human | 2026-08-29 | Q: does the open-rate window move? | A: no — it stands as it is | settles: MET-001 | unchanged: INV-001"
    print "A-012 | human | 2026-08-29 | Q: may applications be hosted later? | A: not in this product | settles: NG-001" }' PRD.md > "$T/p" && cat "$T/p" > PRD.md
[ "$(grep -c '^A-01[012] | ' PRD.md)" = 3 ] || fail 'the answers were not planted'
g commit -qam 'three answers'; tw_ratify 'Yes, with the answers' || fail 'the plan was not ratified again'
sh "$GS" spec-export > "$T/out" 2>&1 || fail 'the export failed'
ans() { sh "$W" inputs "$1" | awk '$0 == "## Answers" { on = 1; next } on && /^## / { exit } on && /^A-/ { sub(/ .*/, ""); print }'; }
ans S02 > "$T/a2"; ans S01 > "$T/a1"
for a in A-010 A-011 A-001 A-006; do [ "$(grep -cx "$a" "$T/a2")" = 1 ] || fail "S02's inputs do not hold $a once: $(paste -sd ' ' "$T/a2")"; done
! grep -qx A-012 "$T/a2" || fail "S02's inputs hold A-012, which names none of its items"
! grep -qxE 'A-01[012]' "$T/a1" || fail "S01's inputs hold an answer naming none of its items: $(paste -sd ' ' "$T/a1")"
[ "$(sh "$W" inputs S02 --hash)" != "$H2" ] || fail "S02's fingerprint did not change"
[ "$(sh "$W" inputs S01 --hash)" = "$H1" ] || fail "S01's fingerprint changed"
tw_start S02 || fail 'S02 was refused'
F=$(sh "$W" write step S02 2> "$T/werr") || fail "S02's ticket was refused"
awk '$0 == "## Requirements" { on = 1; next } on && /^## / { exit } on && /^> A-/ { sub(/^> /, ""); sub(/ .*/, ""); print }' "$F" > "$T/t2"
for a in A-010 A-011 A-001 A-006; do [ "$(grep -cx "$a" "$T/t2")" = 1 ] || fail "S02's ticket does not quote $a once: $(paste -sd ' ' "$T/t2")"; done
! grep -qx A-012 "$T/t2" || fail "S02's ticket quotes A-012"
exit 0
