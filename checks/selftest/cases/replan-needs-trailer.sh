#!/bin/sh
# Purpose: selftest case — the re-plan's settings need says a trailer rule the spec publish would refuse, before the owner's yes. On the
# form fixture's toy (fixtures/form.sh) in GitHub manual with one repository (layout: one, spec-path: set) and the team's rules on record
# (fixtures/post-rules.sh) holding a pull request trailer rule with five fields, `Issue: #{issue}` and no team's line, as a record
# installed before the team's line was kept holds it: a reworded row committed and the call's read made, `replan.sh ready` prints
# `needs settings missing apply owner …` naming the rule's value `Issue: #{issue}` and `/vid:vid-mode manual`, and `next.sh triggers`'
# implement-replan move carries it among what its posts lack. The same with a commit trailer rule alone. No such line with a
# separate spec repository, with `spec-publish: hand` (the team publishes), with the record holding no rule or form line, or with the rule given the team's line;
# the line never refuses: ready exits 0 and `replan.sh scope` exits 0 with it. Env: CHECKS.
# selftest-limit: 1200 s
# selftest-reads: its fixtures alone — the form toy, the team's rules and the fake gh
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"; . "$CHECKS/selftest/fixtures/post-rules.sh"
fail() { echo "replan-needs-trailer: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }
{ grep -v '^\(layout\|spec-path\|spec-publish\):' .vid/tw/settings; printf 'layout: one\nspec-path: upstream/spec\n'; } > "$T/s"; cat "$T/s" > .vid/tw/settings; cp .vid/tw/settings "$T/settings"
pr_copy; printf 'End each pull request and commit with the line Issue: #N, N the ticket.\n' >> .vid/tw/rules-src/CONTRIBUTING.md; PR_SRC=$(git hash-object .vid/tw/rules-src/CONTRIBUTING.md)
S="source${TB}CONTRIBUTING.md${TB}$PR_SRC"
sed 's/at the stated size of 10,000 active jobs/at the stated size of 20,000 active jobs/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
! git diff --quiet -- INVENTORY.md || fail 'ROW-012 could not be reworded'; g commit -qam 'ROW-012 reworded'
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'
rdy() { RC=0; sh "$CHECKS/replan.sh" ready > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "ready exited $RC: $1"; grep "^needs${TB}settings$TB" "$T/out" > "$T/l" || : > "$T/l"; }
# says <why> <post>: the settings line is missing and names the rule, its post and the command; the listed move carries it
says() { grep -q "^needs${TB}settings${TB}missing${TB}apply${TB}owner$TB" "$T/l" || fail "ready prints no missing settings line: $1"
  grep -qF 'Issue: #{issue}' "$T/l" && grep -qF "$2 trailer" "$T/l" && grep -qF '/vid:vid-mode manual' "$T/l" || { cp "$T/l" "$T/out"; fail "the settings line does not name the $2 trailer rule Issue: #{issue} and /vid:vid-mode manual: $1"; }
  sh "$CHECKS/next.sh" triggers > "$T/tr" 2> "$T/out" || fail 'next.sh triggers failed'
  grep "^move${TB}implement-replan$TB" "$T/tr" > "$T/mv" || { cp "$T/tr" "$T/out"; fail "implement-replan is not listed: $1"; }
  grep -qF 'missing for its posts' "$T/mv" && grep -qF 'Issue: #{issue}' "$T/mv" && grep -qF '/vid:vid-mode manual' "$T/mv" || { cp "$T/mv" "$T/out"; fail "the implement-replan move does not hold the trailer line: $1"; }; }
quiet() { [ ! -s "$T/l" ] || grep -q "^needs${TB}settings${TB}met$TB" "$T/l" || { cp "$T/l" "$T/out"; fail "the settings line is not met: $1"; }
  ! grep -qF 'Issue: #{issue}' "$T/out" || fail "ready names the trailer rule: $1"; }
# the trailer rule kept with five fields: said, for the pull request
pr_put "$S
rule${TB}pr${TB}trailer${TB}Issue: #{issue}${TB}CONTRIBUTING.md"
rdy 'a five-field pr trailer rule'; says 'a five-field pr trailer rule' pr
RC=0; sh "$CHECKS/replan.sh" scope > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "scope exited $RC with the trailer line: a need refuses nothing"
grep "^needs${TB}settings$TB" "$T/out" | grep -qF 'Issue: #{issue}' || fail 'scope does not say the trailer line'
# for the commit
pr_put "$S
rule${TB}commit${TB}trailer${TB}Issue: #{issue}${TB}CONTRIBUTING.md"
rdy 'a five-field commit trailer rule'; says 'a five-field commit trailer rule' commit
# a separate spec repository (no layout: one): no publish into the code repository, not said
pr_put "$S
rule${TB}pr${TB}trailer${TB}Issue: #{issue}${TB}CONTRIBUTING.md"
grep -v '^\(layout\|spec-path\):' "$T/settings" > .vid/tw/settings; rdy 'layout: separate'; quiet 'layout: separate'; cp "$T/settings" .vid/tw/settings
# spec-publish: hand, the team's publish: not said
cp "$T/settings" .vid/tw/settings; printf 'spec-publish: hand\n' >> .vid/tw/settings; rdy 'spec-publish: hand'; quiet 'spec-publish: hand'; cp "$T/settings" .vid/tw/settings
# a record of no rule and no form line: not active, not said
pr_put "$S
unfollowed${TB}branch${TB}branches are named for the ticket${TB}CONTRIBUTING.md"; rdy 'a record holding no rule'; quiet 'a record holding no rule'
# the rule with the team's line: met
pr_put "$S
rule${TB}pr${TB}trailer${TB}Issue: #{issue}${TB}CONTRIBUTING.md${TB}Issue: #N
rule${TB}commit${TB}trailer${TB}Issue: #{issue}${TB}CONTRIBUTING.md${TB}Issue: #N"; rdy 'the team line kept'; quiet 'the team line kept'
# no record: not said
rm -f .vid/tw/post-rules; rdy 'no record'; quiet 'no record'
echo 'replan-needs-trailer: ok'
