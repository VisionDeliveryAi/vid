#!/bin/sh
# Purpose: selftest case — the form of OVERVIEW.md (INIT-PHASES R1, R3; checks/overview.sh check): the whole file passes with not a word; each fault of form is refused, named with
# its entry: a requirement with no choice, a choice twice, one of a requirement not in force, a FEAT- in two features and in none, more than ten features, an id that
# does not exist, a word outside its list, a missing key, an unknown key, five sentences of a version, versions out of number, an append the spec has not, one append in two
# versions, a decision about the order whose why repeats its plan, a box with no row of the architecture, a mark with no technical entry, and a text that repeats a requirement's wording. It writes nothing. Env: CHECKS.
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "overview-check: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/overview-toy.sh"
ov_toy "$T/toy"; cp OVERVIEW.md "$T/good"; git status --porcelain > "$T/s0"
ov check; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail "the good file does not pass (exit $RC)"
# bad <what is said> <sed program>: the good file changed by it is refused with that line
bad() { sed "$2" "$T/good" > OVERVIEW.md; ! cmp -s "$T/good" OVERVIEW.md || fail "the plant changed nothing: $2"; ov check; [ "$RC" = 1 ] && grep -qF -- "$1" "$T/out" || fail "not refused (exit $RC): $1"; cp "$T/good" OVERVIEW.md; }
bad 'REQ-002 has no choice' '/^## choice REQ-002$/,/^$/d'
bad 'it stands twice' 's/^## choice REQ-006$/## choice REQ-002/'
bad 'REQ-005 is no requirement in force' 's/REQ-006/REQ-005/'
bad 'FEAT-03 (sharing) is in no feature' '/^of: FEAT-03 /d'
bad 'FEAT-01 is in feature F1 already' 's/^of: FEAT-03 /of: FEAT-01 /'
bad 'of: A-044 is not in the spec' 's/^of: A-001 /of: A-044 /'
bad "harm: 'awful' is none of" 's/^harm: small/harm: awful/'
bad 'no wrong:' '/^wrong: You sort/d'
bad 'it has no key colour:' 's/^better: Links stay/colour: red/'
bad 'says: stands 5 times' 's/^says: You can delete a note\.$/&\
says: b\
says: c\
says: d/'
bad 'the versions are not numbered 2, 3, 4' 's/^## version 4/## version 5/'
bad 'the spec has no append `2026-03-12 (a fix) #3`' 's/^appends: 2026-03-12 (a fix) #2/appends: 2026-03-12 (a fix) #3/'
bad "is version 2's already" 's/^appends: 2026-03-05.*/appends: 2026-03-02 (the notes) #1/'
bad 'box Rules: no rows: of ARCHITECTURE.md' 's/^box: Rules | Who may read .*/box: Rules | Who may read/'
bad 'there is no technical T7' 's/| T1 |/| T7 |/'
bad 'repeats the wording of REQ-002' 's/^planned: A few\./planned: here a person writes a note, and the older text stays/'
bad 'why: says what planned: says' 's/^why: Nobody shares an empty page\.$/why: they stand  alone/'
bad 'layers; it takes three to five' '/^layer: What is kept$/,/^box: People/d'
bad 'line 5: not a `key: value` line' 's/^line: You keep.*/a stray line/'
{ cat "$T/good"; for i in 3 4 5 6 7 8 9 10 11; do printf '\n## feature F%s\nname: n\nsays: s\nof: FEAT-01\n' $i; done; } > OVERVIEW.md; ov check; [ "$RC" = 1 ] && grep -q '11 features; it takes at most ten' "$T/out" || fail 'eleven features pass'; cp "$T/good" OVERVIEW.md
git status --porcelain | cmp -s - "$T/s0" || fail 'check left something behind'
# with no OVERVIEW.md each call is silent
git rm -q OVERVIEW.md; g commit -qm gone; for c in check owed page; do ov $c; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail "$c speaks with no OVERVIEW.md"; done
exit 0
