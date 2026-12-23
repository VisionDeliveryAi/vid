#!/bin/sh
# Purpose: selftest case — a row that holds too much (check 2f of checks/inventory.sh). A ROW line of any kind but journey whose obligation
# numbers more than 6 failures, `Fails if (1) …; (2) …`, and that has no `together:` field prints `NOTE  ROW-n — 7 numbered failures, over 6:
# split it, or end the row ...`, counted as `over-six=<n>` on the `inventory notes:` line, after arm-probes=. 6 numbers print none; 7 with
# `together: <why>` none; a `together:` with no words counts as none, so the NOTE stays; a row with no numbers and nine commas prints none (a
# project of today reads as before); a journey with 8 transitions none, nor one with 7 numbered failures. The default run and --strict exit the
# same with the NOTE and without it, and `rows` in the summary line are as they were. Every mode: the check is the same script in each.
# Env: CHECKS.
# selftest-reads: the files checks/inventory.sh — the script it runs
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir "$T/p"; cd "$T/p"; HOME=$T; export HOME
GIT_CEILING_DIRECTORIES=$T; export GIT_CEILING_DIRECTORIES
fail() { echo "row-over-six: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
printf '```vid-placement\napp/\ntests/\n```\n' > CLAUDE.md
mkdir tests; for t in a b c; do printf 'ROW\n' > "tests/test_$t.py"; done
printf '# PRD\n' > PRD.md
F6='(1) a mail is lost; (2) a mail is sent twice; (3) it reaches another user; (4) its link is dead; (5) its date is wrong; (6) it names no sender'
inv() { # <row 1's obligation> <row 1's fields after proved-red> [<row 2's kind> <row 2's obligation>]
  { printf '# Inventory\n\n```vid-inventory\n'
    printf 'ROW-001 | behavior | send | user | n/a | %s | REQ-001 | tests/test_a.py | proved-red: abc1234%s\n' "$1" "$2"
    printf 'ROW-002 | %s | export | user | n/a | %s | REQ-002 | tests/test_b.py | proved-red: abc1234\n' "${3:-behavior}" "${4:-The export holds the user's rows. Fails if it holds another's.}"
    echo '```'; } > INVENTORY.md; }
run() { RC=0; sh "$CHECKS/inventory.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
none() { ! grep -q 'numbered failures, over 6' "$T/out" || fail "$1: a NOTE was printed"; ! grep -q 'over-six' "$T/out" || fail "$1: over-six= was counted"; }
# 6 numbers: none, and the exits to compare with
inv "The mail goes out once a day. Fails if $F6." ''; run; D=$RC; none '6 numbered failures'; run --strict; S=$RC; none '6 numbered failures, --strict'
N='NOTE  ROW-001 — 7 numbered failures, over 6: split it, or end the row `| together: <why one repair mends them all>`'
for w in 'Fails if' 'fails if' 'FAILS IF'; do inv "The mail goes out once a day. $w $F6; (7) it is empty." ''; run
  grep -qxF "$N" "$T/out" || fail "7 numbered failures after \"$w\" print no NOTE"; done
[ "$RC" = "$D" ] || fail "the default run exits $RC with the NOTE and $D without it"
grep -qx 'inventory notes: over-six=1' "$T/out" || fail 'the NOTE is not counted as over-six=1 on the notes line'
! grep -Eq '^(OWED|GAP)  ROW-001' "$T/out" || fail 'the NOTE was made OWED or a GAP'
run --strict; grep -qxF "$N" "$T/out" || fail '--strict prints no NOTE'; [ "$RC" = "$S" ] || fail "--strict exits $RC with the NOTE and $S without it"
run --report; grep -qxF "$N" "$T/out" || fail '--report prints no NOTE'
# after arm-probes= and control-siblings=, on one line
inv "The mail goes out once a day. Fails if $F6; (7) it is empty; (8) it is late." ''
sed 's/^ROW-002/hostility | HOS-001 | send to a stranger | protects: ROW-002 | disable: the filter | tests\/test_c.py | proved-red: abc1234\
&/' INVENTORY.md > I.x && mv I.x INVENTORY.md; run
grep -q '^NOTE  ROW-001 — 8 numbered failures, over 6' "$T/out" || fail '8 numbered failures are not counted as 8'
grep -qx 'inventory notes: control-siblings=1 over-six=1' "$T/out" || fail 'the counts are not one notes line, over-six= last'
# together: with words keeps it whole; without words it counts as none
inv "The mail goes out once a day. Fails if $F6; (7) it is empty." ' | together: one template writes every part, so one repair mends them all'; run; none 'a together: with its reason'
for t in ' | together:' ' | together:   '; do inv "The mail goes out once a day. Fails if $F6; (7) it is empty." "$t"; run; grep -qxF "$N" "$T/out" || fail 'a together: with no words silenced the NOTE'; done
# a row of today: commas are no numbers; a number out of turn is not counted
inv 'The list shows a, b, c, d, e, f, g, h, i, j. Fails if one of a, b, c, d, e, f, g, h, i, j is missing.' ''; run; none 'nine commas and no number'
inv "The mail goes out once a day. Fails if $F6; (8) it is empty." ''; run; none 'a number out of turn'
# a journey is exempt, its transitions numbered already
J='The user reads a mail. transitions: 1. a · b · c · d · e ; 2. a · b · c · d · e ; 3. a · b · c · d · e ; 4. a · b · c · d · e ; 5. a · b · c · d · e ; 6. a · b · c · d · e ; 7. a · b · c · d · e ; 8. a · b · c · d · e'
inv 'The mail goes out. Fails if it is lost.' '' journey "$J"; run; none 'a journey with 8 transitions'
inv 'The mail goes out. Fails if it is lost.' '' journey "$J Fails if $F6; (7) it is empty."; run; none 'a journey with 7 numbered failures'
echo 'row-over-six: ok'
