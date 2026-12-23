#!/bin/sh
# Purpose: selftest case — every numbered failure and case of a ticket's rows has its end (the testing strategy's part A).
# devagent/test-manager/cases.sh on a planted ticket: all ended, accepted; a failure or a case with no line, with two, a line of no legal
# form, a `same:` to a case not tried, a `later:` the ticket's *Not shown here* does not hold, a case, a failure or a row the ticket has
# not, each refused by name; a row with no `cases:` accepted with the author's own, [1] on, and a case added to a row that has them as
# [+1]; a hostility and a rule row's cases read; a journey's transitions and a row's plain numbers no failures; a ticket of today, with no
# number, accepted with no cases.txt. run.sh puts the file in the red run's and the head run's reports as cases.txt, keeps it at the next
# attempt, and takes it for no other run; with none, the report is that of before. brief.sh return on a test author's brief runs the same
# check on the brief's rows, from the project and the plugin, a `later:` to a row INVENTORY.md holds accepted; the texts name the check, the
# one return of the author, and the wait for a question about an expected result. Skips where devagent/ is absent (a project's layout).
# Env: CHECKS.
# selftest-reads: the files devagent/test-manager/SKILL.md, devagent/agents/dev-manager.md, devagent/agents/test-author.md, skills/vid-develop/SKILL.md, skills/vid-test-inventory/passes/test-author.md — the texts it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
R=$(cd "$CHECKS/.." && pwd -P); [ -d "$R/devagent" ] || { echo 'needs devagent/'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; export HOME="$T"; C=$R/devagent/test-manager/cases.sh
fail() { echo "case-ends: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
cat > "$T/ticket.md" <<'E'
# Step ticket S02: the limit

## Header

- number: 7
- kind: step

## Read this first

*Not shown here*

- ROW-001 [3]: a list of ten thousand, read whole. It needs the test site's data. Shown at S05.
- ROW-001 (2), the digest is sent late: it needs a real day. Shown by ROW-090.

*Also shown here*

- ROW-008 [2]: the case an earlier step could not show.
> ROW-008 | behavior | REQ-008 | anyone | n/a | an earlier promise. Fails if (1) it is lost; (2) it is doubled | REQ-008 | cases: [1] one; [2] two

## Rows

> ROW-001 | behavior | REQ-001 | anyone | n/a | one digest a day. Fails if (1) two are sent; (2) it is sent late; (3) it is empty | REQ-001 | origin: prd | cases: [1] none saved; [2] one saved; [3] ten thousand saved | added: a missed limit
- ROW-001 marks: none
> ROW-002 | behavior | REQ-002 | anyone | n/a | a link works once. Fails if it works twice | REQ-002 | origin: prd
- ROW-002 marks: none
> ROW-003 | journey | REQ-003 | anyone | n/a | saves a search. Fails if (1) no step; (2) it stops | REQ-003 | origin: prd | transitions: (1) one; (2) two
> hostility | HOS-001 | a stranger's link | protects: REQ-001 | disable: none | cases: [1] a used link; [2] a made-up link
> rule | RULE-001 | every footer names support (3) ways | census | 0 | REQ-001 | cases: [1] a mail; [2] a page

## Regression rows

- ROW-008 (an earlier promise)
E
cat > "$T/good" <<'E'
ROW-001 (1) | fails: test_ROW_001_two
ROW-001 (2) | later: ROW-090
ROW-001 (3) | fails: test_ROW_001_empty
ROW-001 [1] | tried: test_ROW_001_none
ROW-001 [2] | same: [1] — the product reads both by one query
ROW-001 [3] | later: S05
ROW-001 [+1] | tried: test_ROW_001_after_a_restart
HOS-001 [1] | tried: test_HOS_001_used

HOS-001 [2] | question: Question: HOS-001, what does a made-up link say?
RULE-001 [1] | tried: test_RULE_001_mail
RULE-001 [2] | tried: test_RULE_001_page
ROW-002 [1] | tried: test_ROW_002_once
ROW-002 [2] | tried: test_ROW_002_twice
E
ck() { RC=0; sh "$C" "$@" > "$T/out" 2>&1 || RC=$?; }
[ -f "$C" ] || fail 'there is no cases.sh'
ck "$T/ticket.md" "$T/good"; [ "$RC" = 0 ] || fail "every end given, exited $RC"; grep -qx 'cases: 3 failures and 7 cases of the rows, each with its end' "$T/out" || fail 'the count is not said'
# no <what> <sed script> <the words it must say>: the good file changed, refused, saying so, and nothing else
no() { sed "$2" "$T/good" > "$T/bad"; ck "$T/ticket.md" "$T/bad"; [ "$RC" = 1 ] || fail "$1: exited $RC"; grep -qF -- "$3" "$T/out" || fail "$1: not named: $3"; [ "$(grep -c . "$T/out")" = 1 ] || fail "$1: more than that is named"; }
no 'a failure with no line' '/^ROW-001 (3)/d' 'ROW-001 (3): no line'
no 'a case with no line' '/^HOS-001 \[2\]/d' 'HOS-001 [2]: no line'
no 'a case with two lines' 's/^ROW-001 \[1\].*/&\
&/' 'ROW-001 [1]: 2 lines, and one is due'
no 'a failure with two lines' 's/^ROW-001 (1).*/&\
ROW-001 (1) | fails: another/' 'ROW-001 (1): 2 lines, and one is due'
no 'a same: to an untried case' 's/same: \[1\]/same: [3]/' 'ROW-001 [2]: the same as [3], which is not tried'
no 'a same: with no why' 's/same: \[1\].*/same: [1]/' 'ROW-001 [2] | same: [1]'
no 'a later: the ticket does not hold' 's/later: S05/later: S06/' 'ROW-001 [3]: later S06, which the ticket does not list under Not shown here'
no 'a later: of another case' 's/^ROW-001 \[1\].*/ROW-001 [1] | later: S05/; s/same: \[1\].*/tried: x/' 'ROW-001 [1]: later S05, which the ticket does not list under Not shown here'
no 'a word that is no end' 's/^\(ROW-001 \[1\] | \)tried/\1done/; s/same: \[1\].*/tried: x/' 'ROW-001 [1] | done: test_ROW_001_none'
no 'a failure said tried' 's/^\(ROW-001 (1) | \)fails/\1tried/' 'ROW-001 (1) | tried: test_ROW_001_two'
no 'a case the row has not' 's/\[+1\]/[4]/' 'ROW-001 [4]: the row has no such case; one you add is [+1], [+2]'
no 'a failure the row has not' '$s/.*/&\
ROW-002 (1) | fails: x/' 'ROW-002 (1): the row has no such failure'
no 'a row the ticket has not' '$s/.*/&\
ROW-009 [1] | tried: x/' 'ROW-009 [1]: the ticket quotes no such row'
no 'an end with no words' 's/^\(ROW-002 \[1\] | tried:\).*/\1/' 'ROW-002 [1] | tried:'
{ cat "$T/good"; echo 'ROW-008 [2] | tried: test_ROW_008_case_2'; } > "$T/also"; ck "$T/ticket.md" "$T/also"; [ "$RC" = 0 ] || fail 'a case the ticket asks under Also shown here was refused'
ck "$T/ticket.md" "$T/none"; [ "$RC" = 1 ] && grep -qF 'there is no' "$T/out" && [ "$(grep -c ': no line$' "$T/out")" = 10 ] || fail 'a missing cases.txt does not name the 10 lines due'
# a ticket of today: no number anywhere, no file asked
printf '## Rows\n\n> ROW-002 | behavior | REQ-002 | anyone | n/a | a link works once. Fails if it works twice, or (as in 3) never; (2) is no failure | REQ-002 | origin: prd\n' > "$T/today.md"
ck "$T/today.md" "$T/none"; [ "$RC" = 0 ] || fail 'a ticket of today is asked a cases.txt'; ck "$T/no-ticket" "$T/good"; [ "$RC" = 2 ] || fail "a ticket that is not there exited $RC"
# run.sh: the file in the red run's and the head run's reports
. "$CHECKS/selftest/fixtures/devagent-project.sh"; sp_project; H=$(printf %s "$SP_C" | cut -c1-12); S=$T/work/dev-setup.txt; O="git -C $T/origin.git"; cp "$T/good" "$T/work/cases-7.txt"
rn() { RC=0; sh "$R/devagent/test-manager/run.sh" run --setup "$S" --commit "$SP_C" "$@" > "$T/out" 2>&1 || RC=$?; }
tree() { $O ls-tree -r --name-only "vid-results/$1" | tr '\n' ' '; }
rn --ask red-7 --select ROW-001 --line 'rows: ROW-001' --cases "$T/work/cases-7.txt"; [ "$RC" = 0 ] || fail "the red run with its cases exited $RC"
$O show vid-results/red-7-1:red-7-1/cases.txt | cmp -s - "$T/good" || fail "the red run's report does not carry cases.txt"
rn --ask "pr-2-$H" --select 'ROW-00[56]' --engines alpha --cases "$T/work/cases-7.txt"; [ "$RC" = 0 ] || fail "the head run with its cases exited $RC"
[ "$(tree "pr-2-$H-1")" = "pr-2-$H-1/cases-alpha.xml pr-2-$H-1/cases.txt pr-2-$H-1/results.txt " ] || fail "the head run's report: $(tree "pr-2-$H-1")"
printf 'diff --git a/product.txt b/product.txt\n--- a/product.txt\n+++ b/product.txt\n@@ -1 +1 @@\n-good\n+bad\n' > "$T/work/f.patch"; printf 'ROW-005\tf.patch\tROW-006\tROW-00[56]\n' > "$T/work/faults.txt"
rn --ask "pr-2-$H" --faults "$T/work/faults.txt"; [ "$RC" = 0 ] || fail "the fault run exited $RC"; $O show "vid-results/pr-2-$H-2:pr-2-$H-2/cases.txt" | cmp -s - "$T/good" || fail 'the fault run lost the head report'"'"'s cases.txt'
rn --ask "pr-3-$H" --select ROW-006 --engines alpha; [ "$(tree "pr-3-$H-1")" = "pr-3-$H-1/cases-alpha.xml pr-3-$H-1/results.txt " ] || fail 'a head run given no file has another report than before'
rn --ask req-9-p1c1 --select ROW-006 --cases "$T/work/cases-7.txt"; [ "$RC" = 1 ] && grep -q 'the red run and the head run alone' "$T/out" || fail 'a close chunk took --cases'
rn --ask "pr-4-$H" --select ROW-006 --cases "$T/none"; [ "$RC" = 1 ] && grep -q 'no cases file' "$T/out" || fail 'a cases file that is not there was not refused'
# local develop: brief.sh return on a test author's brief
. "$CHECKS/selftest/fixtures/brief-write.sh"; bw_repo "$T/repo"; CLAUDE_PLUGIN_ROOT=$R; export CLAUDE_PLUGIN_ROOT
awk '/^ROW-102 / { print $0 " | cases: [1] a first; [2] a second; [3] on the live site"; next } { print }' INVENTORY.md > i && mv i INVENTORY.md; g commit -qam 'ROW-102 with its cases'
bt() { RC=0; sh checks/brief.sh return "$BF" > "$T/out" 2>&1 || RC=$?; }
bf() { sh checks/brief.sh write --role test-author --slice 1 --rows "$1" > "$T/out" 2>&1 || fail "the brief of $1 was refused"; BF=$(sed -n 's/^ViD brief write: //p' "$T/out" | head -n 1); CF=${BF%.md}.cases.txt; }
bf ROW-102; grep -qxF "its cases.txt: $CF" "$BF" || fail 'the brief does not say where its cases.txt goes'
bt; [ "$RC" = 1 ] && grep -qF 'ROW-102 [1]: no line' "$T/out" || fail "a test author's return with no cases.txt exited $RC"
printf 'ROW-102 [1] | tried: test_a\nROW-102 [2] | same: [1] — one path\nROW-102 [3] | later: ROW-101\n' > "$CF"; bt; [ "$RC" = 0 ] || fail 'every end given, a later: to a row of the inventory, refused'
sed 's/ROW-101/ROW-999/' "$CF" > c && mv c "$CF"; bt; [ "$RC" = 1 ] && grep -qF 'ROW-102 [3]: later ROW-999' "$T/out" || fail 'a later: to no row of the inventory was accepted'
bf ROW-101; bt; [ "$RC" = 0 ] || fail 'a brief whose rows have no number is asked a cases.txt'
# the texts
j() { tr '\n' ' ' < "$R/$1" | tr -s ' ' > "$T/j"; }; has() { grep -qF -- "$1" "$T/j" || { : > "$T/out"; fail "$2 lacks: $1"; }; }
j devagent/test-manager/SKILL.md; for w in 'sh cases.sh <the plain ticket> <work folder>/cases-<ticket>.txt' 'Exit 1 names what has no end: the author goes back once' '`--cases <work folder>/cases-<ticket>.txt`' 'read every `same:` against the row'; do has "$w" "the test manager"; done
j devagent/agents/test-author.md; has 'cases-<ticket>.txt' 'the test author'
j devagent/agents/dev-manager.md; for w in "**A question about a test's expected result,**" 'the other rows go to the builder at once' "after 30 minutes with the author's default, named as a default"; do has "$w" 'the dev manager'; done
j skills/vid-develop/SKILL.md; has 'sh checks/brief.sh return <its brief>' 'develop'; j skills/vid-test-inventory/passes/test-author.md; has 'cases.txt' "the test author's pass"
echo 'case-ends: ok'
exit 0
