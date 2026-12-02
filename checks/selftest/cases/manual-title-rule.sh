#!/bin/sh
# Purpose: selftest case — a ticket's title and the team's title rule (FP-P1 F-38; its case manual-title-rule). On the form
# fixture's toy (fixtures/form.sh): `planner.sh setup title-rule` refuses an expression grep -E cannot compile and a rule while the
# setup names no issue-form:, writing nothing, and records a good one. The form titled `feat({scope}): {name} ({step})`, with a
# {scope} line in its body: S02 (modules: ingest digest) is posted titled `feat(ingest): … (S02)`, its body's {scope} line `ingest`,
# its form record holding it. With a rule its title does not match, S03's post is refused with nothing written on GitHub, the
# refusal naming the title, the rule and --title; with --title matching it, the title posted is the owner's. A fix ticket (its
# meta's kind fix) that does not match is refused naming the issue form's first line, nothing written. An amendment is never
# checked: with a rule S02's title does not match, its amendment goes out and the title stands. With no form and no rule, a
# publish's --title is the title posted. Convicts: no {scope}; a non-matching title posted; a refusal that posts or names neither
# the title nor the rule; an amendment checked or retitled; --title ignored without a form; a bad rule recorded; a rule saved other
# than byte for byte (its backslashes read as escapes). Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "manual-title-rule: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
fm_toy "$T/toy" || fail 'the toy could not be made'
# the setup's key: a bad expression and a rule with no form refused, nothing written; a good one recorded
RC=0; sh "$CHECKS/planner.sh" setup title-rule 'feat(' --words 'the team checks its titles' > "$T/out" 2>&1 || RC=$?
[ "$RC" != 0 ] && ! grep -q '^title-rule:' .vid/tw/settings && ! grep -q 'key=title-rule ' .vid/plan/setup || fail 'an expression grep -E cannot compile was recorded'
cp .vid/tw/settings "$T/st"; grep -v '^issue-form:' "$T/st" > .vid/tw/settings
RC=0; sh "$CHECKS/planner.sh" setup title-rule '^feat' --words 'the team checks its titles' > "$T/out" 2>&1 || RC=$?
[ "$RC" != 0 ] && grep -q 'issue-form' "$T/out" && ! grep -q '^title-rule:' .vid/tw/settings || fail 'a title rule was recorded while the setup names no issue-form:'
cp "$T/st" .vid/tw/settings
RULE='^feat\([a-z]+\): [^\\]+ \(S[0-9]+\)$'   # a doubled backslash among them, saved byte for byte
sh "$CHECKS/planner.sh" setup title-rule "$RULE" --words 'the team checks its titles' > "$T/out" 2>&1 || fail 'a good title rule was refused'
[ "$(sed -n 's/^title-rule: //p' .vid/tw/settings)" = "$RULE" ] && grep -q '^setup-answered key=title-rule ' .vid/plan/setup || fail 'the title rule is not recorded as given'
# the form, titled with {scope}, and a {scope} line in its body
awk 'NR == 1 { print "# feat({scope}): {name} ({step})"; next } { print } $0 == "{lane}" { print "{scope}" }' forms/issue.md > "$T/f" && cat "$T/f" > forms/issue.md
g commit -qam 'the issue form, titled by the team rule'; git rev-parse HEAD > .vid/tw/applied
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted with a title matching the rule'; }; N2=$FM_N
[ "$(cat "$FAKEGH/issues/$N2/title")" = 'feat(ingest): new jobs only, each listed once (S02)' ] || fail "S02's title is not the form's, {scope} its first module: $(cat "$FAKEGH/issues/$N2/title")"
awk '$0 == "devagent" { getline; print; exit }' "$FAKEGH/issues/$N2/body" | grep -qx ingest || { cp "$FAKEGH/issues/$N2/body" "$T/out"; fail "the body's {scope} line is not the step's first module"; }
[ "$(awk -F'\t' '$1 == "{scope}" { print $2 }' ".vid/tw/form/issue-$N2")" = ingest ] || fail 'the form record does not hold {scope}'
# a rule S03's title does not match: refused, nothing written on GitHub
printf 'title-rule: ^fix: \n' > "$T/r"; grep -v '^title-rule:' .vid/tw/settings >> "$T/r"; cat "$T/r" > .vid/tw/settings
fm_prep S03 || { cp "$T/post" "$T/out"; fail "S03's ticket could not be written"; }; F3=$FM_F; NI=$(ls "$FAKEGH/issues" | grep -c .); gh_wclear
RC=0; sh "$CHECKS/github.sh" tw-post --words 'Yes, publish S03' "$F3" > "$T/out" 2>&1 || RC=$?
[ "$RC" != 0 ] || fail 'a title the rule does not match was posted'
[ ! -s "$FAKEGH/writes" ] && [ "$(ls "$FAKEGH/issues" | grep -c .)" = "$NI" ] || { cat "$FAKEGH/writes" >> "$T/out"; fail 'the refusal wrote to GitHub'; }
grep -qF 'feat(web): the footer, unsubscribe and the mail provider (S03)' "$T/out" && grep -qF '^fix:' "$T/out" && grep -qF -- '--title "' "$T/out" || fail 'the refusal does not name the title, the rule and --title'
sh "$CHECKS/github.sh" tw-post --words 'Yes, publish S03' --title 'fix: the footer (S03)' "$F3" > "$T/out" 2>&1 || fail "S03's --title matching the rule was refused"
N3=$(sed -n 's/^ViD github: [a-z]* ticket #\([0-9]*\).*/\1/p' "$T/out"); [ "$(cat "$FAKEGH/issues/$N3/title")" = 'fix: the footer (S03)' ] || fail "S03's title is not the owner's --title"
# a fix ticket that does not match: refused naming the issue form's first line, nothing written
fm_prep S05 || { cp "$T/post" "$T/out"; fail "S05's ticket could not be written"; }; F5=$FM_F
sed '1s/^kind=step /kind=fix /' "${F5%.md}.meta" > "$T/m" && cat "$T/m" > "${F5%.md}.meta"; grep -q '^kind=fix ' "${F5%.md}.meta" || fail 'the meta did not take kind=fix'
gh_wclear; RC=0; sh "$CHECKS/github.sh" tw-post --words 'Yes, publish the fix' "$F5" > "$T/out" 2>&1 || RC=$?
[ "$RC" != 0 ] && [ ! -s "$FAKEGH/writes" ] || fail 'a fix ticket whose title the rule does not match was posted'
grep -q "issue form's first line" "$T/out" && ! grep -qF -- '--title "' "$T/out" || fail "the fix ticket's refusal does not name the issue form's first line alone"
sed '1s/^kind=fix /kind=step /' "${F5%.md}.meta" > "$T/m" && cat "$T/m" > "${F5%.md}.meta"
# an amendment is never checked: S02 amended under a rule its title does not match, the title standing
cp "$FAKEGH/issues/$N2/title" "$T/t2"
am_move ROW-002 S04 S02; am_change "$N2" 'S02 takes ROW-002, the owner says' || { cp "$T/chg" "$T/out"; fail 'the plan change was refused'; }
am_amend "$N2" "Yes, amend #$N2" || { cp "$T/post" "$T/out"; fail 'an amendment was checked against the title rule'; }
cmp -s "$T/t2" "$FAKEGH/issues/$N2/title" || fail "the amendment changed S02's title: $(cat "$FAKEGH/issues/$N2/title")"
# no form and no rule: a publish's --title is the title posted
grep -v '^issue-form:\|^title-rule:' .vid/tw/settings > "$T/r"; cat "$T/r" > .vid/tw/settings
fm_post S05 --title 'S05, the search, as the owner titles it' || { cp "$T/post" "$T/out"; fail 'S05 was not posted without a form'; }
[ "$(cat "$FAKEGH/issues/$FM_N/title")" = 'S05, the search, as the owner titles it' ] || fail "without a form, --title is not the title posted: $(cat "$FAKEGH/issues/$FM_N/title")"
exit 0
