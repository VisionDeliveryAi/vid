#!/bin/sh
# Purpose: selftest case — a project with no mark for a technical design reads as before, `plan.sh ready` and `warnings`, on the ticket
# writer's toy: a readiness record of 0.26.12.13.0, with a finding of each kind and each settlement, prints line by line what it printed there
# (`ready <step>`, `settled`, `due`), exits as it did, records a read again and a settlement in the same lines, and never reads the marks.
# Env: CHECKS.
# selftest-reads: the files checks/plan.sh — the marks' own functions cut out of a copy
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "design-older: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; P=$CHECKS/plan.sh; RF=.vid/plan/ready; sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; tw_ready || fail 'the toy is not ready'
R() { RC=0; sh "$P" ready "$@" > "$T/out" 2>&1 || RC=$?; }
is() { printf '%s\n' "$@" | cmp -s - "$T/out" || fail "it does not print as before: $*"; }
K=$(awk '$1 == "finding" && $2 == "S03" && $3 + 0 > k { k = $3 + 0 } END { print k + 0 }' "$RF"); mkdir -p .vid/decide/queue .vid/decide/drafts/1; echo x > .vid/decide/drafts/1/base; printf 't\town:1\ta day\towner\t-\n' > .vid/decide/queue/answers
n() { K=$((K + 1)); printf "finding S03 $K $1\n" >> "$RF"; }; s() { printf "settled S03 $K $1\n" >> "$RF"; }; k0=$K
n 'number ROW-007 | technical | how long'; n 'contradiction D-004 A-005 RULE-001 | technical | two forms'; s 'decision D-004 at=t | the answer wins'; n 'world ROW-010 | a mailbox | S04'; s 'question own:1 at=t | asked'
n 'case ROW-019 [2] | the list | PRD.md'; s 'question own:2 at=t | asked'; n 'seam SEAM-001 | probe: owed'; s 'door 1 at=t | in the draft'; n 'modules | digest'; s 'none - at=t | no'; n 'number ROW-017 | technical | another step'; printf 'applies S03 ROW-019 D-002 | one click\n' >> "$RF"
old() { R S03; [ "$RC" = 3 ] || fail "S03 exited $RC"; is "open $((k0 + 1)) number ROW-007" "open $((k0 + 3)) world ROW-010" "waiting $((k0 + 4)) own:2" "waiting $((k0 + 5)) door:1"; }
old; R S03 settled; sed -n "/^settled $((k0 + 1)) /,\$p" "$T/out" > "$T/o2"; sed -n "/^settled $((k0 + 2)) /,\$p" "$T/out" > "$T/o2"; cp "$T/o2" "$T/out"
is "settled $((k0 + 2)) contradiction D-004 A-005 RULE-001 | technical | two forms | decision D-004: the answer wins" "settled $((k0 + 6)) modules | digest | none: no" 'applies ROW-019 | D-002 | one click'
R S02; [ "$RC" = 0 ] || fail "S02 exited $RC"; is 'ready S02'; R due; is 'ready-due S03'
sh "$P" warnings S03 > "$T/out" 2>&1 || fail 'the warnings failed'; ! grep -q design "$T/out" || fail 'a warning of a design, and no mark'
sh "$P" designs > "$T/out" 2>&1 && sh "$P" designs due >> "$T/out" 2>&1 || fail 'designs failed with no mark'; [ ! -s "$T/out" ] || fail 'a mark is read in an old record'
R S03 settle $((k0 + 1)) decision D-004 'as said'; [ "$RC" = 1 ] || fail 'a decision that names none of the rows settled'; is "ViD plan: refused — D-004 names none of finding $((k0 + 1))'s rows (ROW-007), whole or in its applies-to:"
R S03 settle $((k0 + 1)) none 'no change'; is "ViD plan: finding $((k0 + 1)) of S03 settled — none -"; grep -qE "^settled S03 $((k0 + 1)) none - at=[^ ]+Z \| no change\$" "$RF" || fail 'a settlement is not in its form'
# no new program: the marks' own functions made to say so if one runs
cp -R "$CHECKS" "$T/ch"; awk '/^rd_dsn\(\) \{/ { print "rd_dsn() { echo ran >> \"" T "/ran\"; }"; skip = 1 } /^# rd_dwhat / { skip = 0 } !skip' T="$T" "$CHECKS/plan.sh" > "$T/ch/plan.sh"; grep -q '/ran' "$T/ch/plan.sh" || fail 'rd_dsn was not found'
for a in S02 S03 due 'due --states S03'; do ( IFS=' '; sh "$T/ch/plan.sh" ready $a ) > "$T/out" 2>&1 || :; done; sh "$T/ch/plan.sh" warnings S03 > "$T/out" 2>&1; [ ! -f "$T/ran" ] || fail 'the marks were read, and there is none'
exit 0
