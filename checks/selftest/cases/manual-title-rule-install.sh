#!/bin/sh
# Purpose: selftest case — a team's title rule is checked against the form's title for every step of the plan when it is installed
# and when the plan is ratified, not first at a post (checks/planner.sh setup title-rule and post-rules, ratify; lib.sh's title fill,
# which github.sh's formfill uses too). On the form fixture's toy (fixtures/form.sh), GitHub manual, the form titled
# `feat({scope}): {name}`, a ratified plan whose S02 has `modules: ingest/api` and `name: New jobs`: `setup title-rule
# '^[a-z]+\([a-z-]+\): [a-z]'` exits 1, writes nothing and names S02 and `feat(ingest/api): New jobs`; so does `setup post-rules` with
# that rule as an issue title rule, and a ratification under that title-rule is refused naming S02. A title holding a placeholder only
# a written ticket gives is not checked there: the setup says "checked at the post". With the title
# `feat({scope:last}): {name:lower}` the rule records and S02 posts as `feat(api): new jobs`; a body line {name:lower} is refused as an
# unknown placeholder. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"
fail() { echo "manual-title-rule-install: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TAB=$(printf '\t'); RULE='^[a-z]+\([a-z-]+\): [a-z]'
fm_toy "$T/toy" || fail 'the toy could not be made'
title() { awk -v t="$1" 'NR == 1 { print "# " t; next } { print }' forms/issue.md > "$T/f" && cat "$T/f" > forms/issue.md; g commit -qam "the issue form, titled $1"; git rev-parse HEAD > .vid/tw/applied; }
# a module ingest/api, and S02 renamed onto it, the plan ratified again
awk '{ print } /^\| web \| the pages /{ print "| ingest/api | the intake service | none | the intake | none |" }' ARCHITECTURE.md > "$T/a" && cat "$T/a" > ARCHITECTURE.md
g commit -qam 'a module ingest/api'; git rev-parse HEAD > .vid/tw/applied
pt_rs 's/^\(step S02 | name:\) [^|]*|/\1 New jobs |/'; pt_rs 's/^\(step S02 .*modules:\) ingest digest/\1 ingest\/api digest/'
sh "$CHECKS/plan.sh" change other 'S02 renamed onto ingest/api' --trigger scope-change --evidence step:S02 --expect 'S02 on its own module' > "$T/out" 2>&1 || fail 'the plan change was refused'
tw_ratify 'Yes, publish it' || fail 'the plan was not ratified again'
title 'feat({scope}): {name}'
# the title rule, which S02's filled title breaks: refused, nothing written, S02 and its title named
cp .vid/tw/settings "$T/st0"; cp .vid/plan/setup "$T/su0"
RC=0; sh "$CHECKS/planner.sh" setup title-rule "$RULE" --words 'the team checks its titles' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] || fail "a title rule S02's title breaks was recorded ($RC)"
cmp -s "$T/st0" .vid/tw/settings && cmp -s "$T/su0" .vid/plan/setup || fail 'the refused title rule wrote something'
grep -q 'S02' "$T/out" && grep -qF 'feat(ingest/api): New jobs' "$T/out" || fail 'the refusal does not name S02 and its title'
# the same rule as the team's issue title rule: refused the same way
printf 'rule%sissue%stitle%s%s%sowner\n' "$TAB" "$TAB" "$TAB" "$RULE" "$TAB" > "$T/prd"
RC=0; sh "$CHECKS/planner.sh" setup post-rules "$T/prd" --words 'Yes, those are the team rules' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] && [ ! -f .vid/tw/post-rules ] && cmp -s "$T/su0" .vid/plan/setup || fail "a post-rules title rule S02's title breaks was recorded ($RC)"
grep -q 'S02' "$T/out" && grep -qF 'feat(ingest/api): New jobs' "$T/out" || fail 'the post-rules refusal does not name S02 and its title'
# a ratification under a title-rule S02's title breaks: refused, naming S02
printf 'title-rule: %s\n' "$RULE" >> .vid/tw/settings; cp .vid/plan/ratified "$T/ra0"
RC=0; sh "$CHECKS/planner.sh" ratify --words 'Yes, publish it' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] && cmp -s "$T/ra0" .vid/plan/ratified || fail "the plan was ratified while S02's title breaks the title rule ($RC)"
grep -q 'S02' "$T/out" && grep -qF 'feat(ingest/api): New jobs' "$T/out" || fail 'the ratification refusal does not name S02 and its title'
cat "$T/st0" > .vid/tw/settings
# a title holding a placeholder only a written ticket gives: not checked at the setup, said so
title 'feat({scope}): {name} {requirements}'
RC=0; sh "$CHECKS/planner.sh" setup title-rule "$RULE" --words 'the team checks its titles' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -qF 'checked at the post: {requirements}' "$T/out" || fail "a title with {requirements} was not left to the post ($RC)"
cat "$T/st0" > .vid/tw/settings
# {stage} filled as the ticket fills it, the stage's number and name: a rule asking for the number records
title 'stage {stage}: {name}'
RC=0; sh "$CHECKS/planner.sh" setup title-rule '^stage [0-9]+, [A-Za-z]' --words 'the team checks its titles' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] || fail "a rule the stage's number and name meet was refused ($RC)"
cat "$T/st0" > .vid/tw/settings
# the two title-only fills: the rule records, S02 posts as feat(api): new jobs
title 'feat({scope:last}): {name:lower}'
sh "$CHECKS/planner.sh" setup title-rule "$RULE" --words 'the team checks its titles' > "$T/out" 2>&1 || fail 'the rule was refused with {scope:last} and {name:lower}'
[ "$(sed -n 's/^title-rule: //p' .vid/tw/settings)" = "$RULE" ] || fail 'the title rule is not recorded'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted under the title-only fills'; }
[ "$(cat "$FAKEGH/issues/$FM_N/title")" = 'feat(api): new jobs' ] || fail "S02's title is not feat(api): new jobs: $(cat "$FAKEGH/issues/$FM_N/title")"
# a title-only fill in the body: an unknown placeholder
awk '{ print } $0 == "{lane}" { print "{name:lower}" }' forms/issue.md > "$T/f" && cat "$T/f" > forms/issue.md; g commit -qam 'the form, {name:lower} in its body'; git rev-parse HEAD > .vid/tw/applied
RC=0; fm_post S03 || RC=1; [ "$RC" = 1 ] && grep -qF 'an unknown placeholder {name:lower}' "$T/post" || { cp "$T/post" "$T/out"; fail 'a title-only fill was taken in the body'; }
exit 0
