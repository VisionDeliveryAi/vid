#!/bin/sh
# Purpose: selftest case — a row's numbered failures, its `cases:` and its `added:` reach every reader whole, and change nothing else.
# On TW's toy (GitHub auto; the ticket writer and the planner are the same scripts in GitHub manual): ROW-001 with seven numbered failures,
# `together:`, `cases:` and `added:`, and RULE-005 and HOS-001 with `cases:` and `added:`, after the fields they had. planner.sh rows gives
# ROW-001's fail-if whole and carries each field by its name; S02's ticket quotes ROW-001's line whole, every number, and the other two's;
# an `origin: plan` rule with both fields is in its form. A row of today reads as before in every reader: the same project with the three
# lines' new fields taken away gives the same inventory.sh (default, --strict, --report), census.sh, stages.sh and the test list's page, but
# for the lines themselves. In local develop a test author's brief quotes a rule with both fields, its check passing, and a case added or
# changed resets its row (inventory.sh impact, so post-commit's), `added:` alone and an unchanged row not; with --tickets any of them does.
# Env: CHECKS.
# selftest-reads: its fixture alone — TW's toy and the brief writer's, built in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/brief-write.sh"
fail() { echo "row-cases-carried: $*" >&2; cat "$T/out" "$T/werr" >&2 2>/dev/null; exit 1; }
F7='Fails if (1) a job comes twice; (2) a job is lost; (3) two digests go out on one day; (4) none goes out; (5) it goes to another user; (6) its link is dead; (7) it names no sender.'
CS='cases: [1] the feed is read while the digest is built; [2] the day changes between two reads'; AD='added: a user who gets the same job twice stops reading'
L1="ROW-001 | behavior | REQ-001 | anonymous | n/a | Each saved search gets one digest a day, holding only jobs it has not sent before. $F7 | REQ-001 | owed: spec-only — first stage | together: one daily run writes all of it | $CS | $AD"
tw_toy "$T/toy"
ln() { awk -F'|' -v r="$1" 'function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s } tr($1) == r || tr($2) == r { print; exit }' INVENTORY.md; }
O5=$(ln RULE-005); OH=$(ln HOS-001)
with() { pt_set ROW-001 "$L1"; pt_set RULE-005 "$O5 | $CS | $AD"; pt_set HOS-001 "$OH | $CS | $AD"; }
# the readers, without the fields and with them: the same but for the words of the lines
see() { for m in '' --strict --report; do echo "== $m"; sh "$CHECKS/inventory.sh" $m 2>&1 || echo "rc $?"; done > "$T/$1.inv"
  { sh "$CHECKS/census.sh" 2>&1 || echo "rc $?"; sh "$CHECKS/stages.sh" 2>&1 || echo "rc $?"; } > "$T/$1.cen"
  sh "$CHECKS/pages.sh" tests > "$T/out" 2>&1 || fail "no test list page ($1)"; grep -v -e 'Fails if' -e '^It fails' .vid/pages/TESTS.md > "$T/$1.page"; }
see without; with; see with
[ "$(grep -c '^inventory: rows=' "$T/without.inv")" = 3 ] && grep -q '^stages: ' "$T/without.cen" || fail 'a reader did not run'
for x in inv cen; do cmp -s "$T/without.$x" "$T/with.$x" || { diff "$T/without.$x" "$T/with.$x" > "$T/out" || :; fail "the fields change what a reader says ($x)"; }; done
awk '/^\{at: rule-005\}/ { on = 1 } on' "$T/with.page" > "$T/p1"; awk '/^\{at: rule-005\}/ { on = 1 } on' "$T/without.page" > "$T/p2"
! grep -F 'Its test' "$T/p1" | grep -q 'cases:\|added:' || fail "the page reads a rule's cases as its test"
cmp -s "$T/p1" "$T/p2" || { diff "$T/p2" "$T/p1" > "$T/out" || :; fail 'the fields change the test list page'; }
# the plan's rows
sh "$CHECKS/planner.sh" rows > "$T/rows" 2> "$T/out" || fail 'planner.sh rows failed'
col() { awk -F'\t' -v id="$1" -v c="$2" '$1 == id { print $c }' "$T/rows"; }
[ "$(col ROW-001 9)" = "$F7" ] || fail "ROW-001's fail-if is [$(col ROW-001 9)]"
for r in ROW-001 RULE-005 HOS-001; do for f in "$CS" "$AD"; do col $r 11 | grep -qF -- "$f" || fail "$r does not carry: $f"; done; done
col ROW-001 11 | grep -qF 'together: one daily run writes all of it' || fail 'together: is not carried'
# the ticket
g add -A && g commit -qm 'the rows'
pt_check; ! grep -q 'RULE-005\|HOS-001\|ROW-001' "$T/out" || fail 'planner.sh check flags a line with the fields'
tw_ratify 'Yes, again' || fail 'the plan was not ratified again'
tw_skel || { cp "$T/sk" "$T/out"; fail 'the skeleton was not posted'; }; tw_start S02 || { cp "$T/start" "$T/out"; fail 'S02 was refused'; }
tw_post step S02 || fail 'S02 was not posted'
grep -qxF -- "> $L1" "$TW_F" || fail "S02's ticket does not quote ROW-001 whole"
for r in RULE-005 HOS-001; do grep -F "$r |" "$TW_F" | grep '^>' | grep -F -- "| $CS" | grep -qF -- "| $AD" || fail "S02's ticket does not quote $r with its cases and its harm"; done
# a case changed resets the row, in ticket mode's count and in develop's
i() { sh "$CHECKS/inventory.sh" impact "$@" > "$T/out" 2>&1 || fail 'impact failed'; sed -n 's/^reset //p' "$T/out"; }
[ "$(i --tickets)" = - ] || fail 'an unchanged row is reset'
pt_set ROW-001 "${L1% | added:*} | added: another harm"; [ "$(i --tickets)" = ROW-001 ] || fail 'ticket mode: a changed field resets nothing'
# local develop
bw_plugin; bw_repo "$T/repo"; mkdir -p .vid
R1="rule | RULE-001 | a deletion never succeeds without the token | checks/extractors/invariant.token.sh | 0 | owed: census-armed — armed with the first deletion site | origin: REQ-004 | $CS | $AD"
awk -v r="$R1" '/^```$/ && !d { print r; d = 1 } { print }' INVENTORY.md > i && mv i INVENTORY.md; g commit -qam 'a rule row'
bw_write --role test-author --slice 1 --rows ROW-101,RULE-001 || fail 'the writer refused a rule with the fields'
grep -qxF -- "$R1" "$(bw_out)" || fail "the test author's brief does not quote the rule whole"
sh checks/brief.sh "$(bw_out)" > "$T/out" 2>&1 || fail 'the check refused the brief'
I0=$(sed -n 's/^ROW-101 /&/p' INVENTORY.md | head -n 1); [ "$(sed -n '/^```vid-inventory/{n;p;}' INVENTORY.md)" = 'grammar: 0.9.3' ] || { awk '/^```vid-inventory/ { print; print "grammar: 0.9.3"; next } /^grammar:/ { next } { print }' INVENTORY.md > i && mv i INVENTORY.md; g commit -qam grammar; }
row() { awk -v l="$1" 'index(l, substr($0, 1, 10)) == 1 && substr($0, 1, 8) == "ROW-101 " { print l; next } { print }' INVENTORY.md > i && cat i > INVENTORY.md && rm i; }
[ "$(i)" = - ] || fail 'develop: an unchanged row is reset'
row "$I0 | $AD"; [ "$(i)" = - ] || fail 'develop: added: alone resets its row'
row "$I0 | $CS"; [ "$(i)" = ROW-101 ] || fail 'develop: a case added resets nothing'
g commit -qam 'its cases'; row "$I0 | cases: [1] the feed is read while the digest is built; [2] the day changes"; [ "$(i)" = ROW-101 ] || fail 'develop: a case changed resets nothing'
echo 'row-cases-carried: ok'
