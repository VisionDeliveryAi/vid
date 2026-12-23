#!/bin/sh
# Purpose: selftest case — the size note (testing strategy, G). The 0.9.4 good fixture raised to `grammar: 0.26.11.1.2`, every
# fail-if numbered: while the PRD is being created (no `final` line) a requirement of 11 numbered failures prints the note's
# one line, 10 none, 11 with `together: <why>` none, an invariant whose statement holds 11 parts the same; the exit code is the
# one without it, so it is never a GAP. Once the PRD is final, as every project of today, a base item of 11 parts prints
# nothing; an item an append amends to 11 prints it, with no git and over a HEAD without that append, and, once HEAD holds the
# append, no more. Under an older grammar nothing is printed. Read in every mode alike: prd.sh knows none. Env: CHECKS.
# selftest-reads: the files checks/selftest/fixtures/prd-094-good.md — the fixture it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; export HOME="$T/home"; mkdir -p "$HOME" "$T/w"; cd "$T/w"
fail() { echo "prd-size-note: $*" >&2; grep -E '^(GAP|NOTE)' "$T/out" | head -5 >&2 || true; exit 1; }
g() { git -c user.email=vid@selftest -c user.name=vid "$@"; }
awk 'NR <= 3 && /^grammar: 0\.9\.4$/ { print "grammar: 0.26.11.1.2"; next }
  /^(REQ|INV)-[0-9]+( AMENDED)? \|/ { if (match($0, /fail-if: [^|]*[^ |]/)) { f = substr($0, RSTART + 9, RLENGTH - 9); n = 1; o = "(1) "
      while ((i = index(f, ", or ")) > 0) { o = o substr(f, 1, i - 1) "; (" ++n ") "; f = substr(f, i + 5) }
      $0 = substr($0, 1, RSTART + 8) o f substr($0, RSTART + RLENGTH) }
    print $0 " | plain: The owner reads this rule in plain words"; next } { print }' "$CHECKS/selftest/fixtures/prd-094-good.md" > final.md
grep -v ' — final — ' final.md > new.md; ! cmp -s final.md new.md || fail 'the fixture holds no final line'
parts() { awk -v n="$1" 'BEGIN { for (i = 1; i <= n; i++) printf "%s(%d) the digest goes wrong in way %c", (i > 1 ? "; " : ""), i, 96 + i }'; }
# put <base> <parts> [<field>]: REQ-001 with so many failures, and the field at its end → PRD.md
put() { awk -v f="$(parts "$2")" -v x="${3:-}" 'index($0, "REQ-001 | ") == 1 { sub(/fail-if: [^|]*\|/, "fail-if: " f " |"); $0 = $0 x } { print }' "$1" > PRD.md; grep -q "^REQ-001 .*; ($2) the" PRD.md || fail "no $2 parts"; }
run() { RC=0; sh "$CHECKS/prd.sh" PRD.md > "$T/out" 2>&1 || RC=$?; }
L() { printf 'NOTE  %s — %s numbered failures, over 10: split it where the owner could decide the parts differently, or end it `| together: <why it is one decision>`' "$1" "$2"; }
noted() { grep -qxF "$(L "$1" "$2")" "$T/out" || fail "no note: $3"; [ "$RC" = "$R0" ] || fail "the note changed the exit code ($RC, not $R0): $3"; }
quiet() { ! grep -q 'numbered failures, over 10' "$T/out" || fail "a note: $1"; [ "$RC" = "$R0" ] || fail "the exit code is $RC, not $R0: $1"; }
# while it is being created
cp new.md PRD.md; run; R0=$RC; quiet 'the PRD as it is'
put new.md 11; run; noted REQ-001 11 'a requirement of 11'
put new.md 10; run; quiet 'a requirement of 10'
put new.md 11 ' | together: one refusal, whatever went wrong'; run; quiet 'a requirement of 11 kept together'
put new.md 11 ' | together:'; run; grep -qxF "$(L REQ-001 11)" "$T/out" || fail 'a together: with no reason silences the note'
awk -v f="$(parts 12)" 'index($0, "INV-001 | ") == 1 { sub(/A job present in both feeds appears once in the listing store\./, f) } { print }' new.md > PRD.md; grep -q '^INV-001 .*; (12) ' PRD.md || fail 'the invariant was not changed'
sed '/^INV-001 | /s/$/ | together: one listing/' PRD.md > p3; cp PRD.md p4; cp p3 PRD.md; run; RI=$RC; ! grep -q 'over 10' "$T/out" || fail 'an invariant kept together prints it'
cp p4 PRD.md; run; grep -qxF "$(L INV-001 12)" "$T/out" && [ "$RC" = "$RI" ] || fail 'no note on an invariant of 12, or another exit code'
# the part numbers of an invariant are no values (join 19); a value inside a part is traced
! grep -q '^GAP  join 19 (INV-001)' "$T/out" || fail 'the part numbers of an invariant are read as values'
sed '/^INV-001 | /s/in way c;/in way c after 77 days;/' p4 > PRD.md; run; [ "$(grep -c '^GAP  join 19 (INV-001)' "$T/out")" = 1 ] && grep -q "^GAP  join 19 (INV-001): value '77' " "$T/out" || fail 'a value inside a part is not traced, or a part number is'
# a final PRD: what it held is not spoken of; an append's row is, until it is committed
cp final.md PRD.md; run; R0=$RC; [ "$RC" = 0 ] || fail 'the final PRD is refused'; quiet 'a final PRD'
put final.md 11; run; quiet 'a base item of a final PRD'; cp PRD.md base.md
A=$(grep '^REQ-003 | ' final.md | sed 's/^REQ-003 |/REQ-003 AMENDED |/' | awk -v f="$(parts 11)" '{ sub(/fail-if: [^|]*\|/, "fail-if: " f " |"); print }')
{ cat base.md; printf '\n### 2026-11-09 (owner answer)\n\n```vid-prd\n%s\n```\n' "$A"; } > PRD.md
run; R1=$RC; grep -qxF "$(L REQ-003 11)" "$T/out" || fail 'no note on an item an append amends'; ! grep -q '^NOTE  REQ-001 — 11' "$T/out" || fail 'the note speaks of a base item beside the append'
awk '{ print $0 (/^REQ-003 AMENDED/ ? " | together: one answer page" : "") }' PRD.md > p2; cp PRD.md p1; cp p2 PRD.md; run; [ "$RC" = "$R1" ] && ! grep -q 'over 10' "$T/out" || fail 'the amended item kept together prints it, or another exit code'
git init -q; cp base.md PRD.md; g add PRD.md; g commit -qm base; cp p1 PRD.md; run; grep -qxF "$(L REQ-003 11)" "$T/out" || fail 'no note over a HEAD without the append'
g commit -qam append; run; ! grep -q 'over 10' "$T/out" || fail 'the note is printed again once the append is committed'
# an older grammar
sed 's/^grammar: 0\.26\.11\.1\.2$/grammar: 0.9.8.1/' new.md > old.md; put old.md 11; run; ! grep -q 'over 10' "$T/out" || fail 'a note under an older grammar'
exit 0
