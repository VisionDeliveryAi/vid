#!/bin/sh
# Purpose: selftest case — a team's trailer rule keeps the team's own written line, checked at the install and before every post that
# carries it. On the form fixture's toy (fixtures/form.sh), GitHub manual, the copy made by hand (fixtures/post-rules.sh) with the
# team's guide holding the lines `Issue: #N` and `Signed-off: the toy team`. The install (`planner.sh setup post-rules`) refuses,
# writing nothing and naming both lines: a trailer rule with no sixth field; one whose sixth field is on no line of its source's copy,
# or, from the owner, not in the owner's words; one whose value is not its sixth field with one part made {issue}, every other
# character kept (`Issue: #{issue}.` for `Issue: #N`), or one holding {issue} twice. It installs `Issue: #{issue}` for `Issue: #N`,
# and `Issue: {issue}` for it too (its slot `#N`), a trailer with no number equal to its team's line, a sixth field in the owner's
# words, and other number placeholders (`Refs <issue>`, `Ticket {id}+`, a word in another alphabet). The spec publish (layout: one)
# under a record whose trailer rule has five fields, or whose value added a character to the team's line, posts nothing and says in
# one line the rule, the filled line, the team's line and that /vid mode manual takes stock again; under a record that keeps the
# team's line it posts it, the number in the slot's place. Env: CHECKS.
# selftest-reads: its fixture alone — the form toy, the copy and the fake gh
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/post-rules.sh"
fail() { echo "post-rules-trailer-form: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TAB=$(printf '\t'); GS=$CHECKS/github.sh
fm_toy "$T/toy" || fail 'the toy could not be made'; pr_copy
printf 'End each commit and pull request with the line Issue: #N, N the ticket.\nSigned-off: the toy team\nRefs <issue> and Ticket {id}+ are kept too.\n' >> .vid/tw/rules-src/CONTRIBUTING.md
PR_SRC=$(git hash-object .vid/tw/rules-src/CONTRIBUTING.md); S="source${TAB}CONTRIBUTING.md${TAB}$PR_SRC"
inst() { printf '%s\n' "$1" > "$T/prd"; cp .vid/plan/setup "$T/s0"; rm -f .vid/tw/post-rules; RC=0
  sh "$CHECKS/planner.sh" setup post-rules "$T/prd" --words "${2:-Yes, those are the team rules}" > "$T/out" 2>&1 || RC=$?; }
bad() { inst "$1" "${3:-}"; [ "$RC" != 0 ] || fail "installed: $2"; [ ! -f .vid/tw/post-rules ] && cmp -s "$T/s0" .vid/plan/setup || fail "a refused draft wrote something: $2"; }
good() { inst "$1" "${3:-}"; [ "$RC" = 0 ] || fail "refused: $2"; cmp -s "$T/prd" .vid/tw/post-rules || fail "not written whole: $2"; }
names() { grep -qF -- "$1" "$T/out" && grep -qF -- "$2" "$T/out" || fail "the refusal does not name both lines ($1, $2)"; }
# the install
bad "$S
rule${TAB}pr${TAB}trailer${TAB}Issue: #{issue}${TAB}CONTRIBUTING.md" 'a trailer rule with five fields'
bad "$S
rule${TAB}pr${TAB}trailer${TAB}Issue: #{issue}.${TAB}CONTRIBUTING.md${TAB}Issue: #N" 'a value that added a character to the team line'; names 'Issue: #{issue}.' 'Issue: #N'
good "$S
rule${TAB}pr${TAB}trailer${TAB}Issue: {issue}${TAB}CONTRIBUTING.md${TAB}Issue: #N" 'a slot that holds the team line'"'"'s # too'
bad "$S
rule${TAB}commit${TAB}trailer${TAB}Closes #{issue}${TAB}CONTRIBUTING.md${TAB}Closes #N" 'a team line on no line of its copy'; names 'Closes #{issue}' 'Closes #N'
bad "$S
rule${TAB}pr${TAB}trailer${TAB}Fixes: #{issue}${TAB}owner${TAB}Fixes: #N" "an owner's team line not in the owner's words"; names 'Fixes: #{issue}' 'Fixes: #N'
bad "$S
rule${TAB}pr${TAB}trailer${TAB}Signed-off: the team${TAB}CONTRIBUTING.md${TAB}Signed-off: the toy team" 'a line with no number that differs'
bad "$S
rule${TAB}pr${TAB}trailer${TAB}Refs {issue} / {issue}${TAB}owner${TAB}Refs {issue} / N" 'a value with two slots' 'Yes. Each pull request ends Refs {issue} / N.'
good "$S
rule${TAB}pr${TAB}trailer${TAB}Issue: #{issue}${TAB}CONTRIBUTING.md${TAB}Issue: #N
rule${TAB}commit${TAB}trailer${TAB}Issue: #{issue}${TAB}CONTRIBUTING.md${TAB}Issue: #N
rule${TAB}commit${TAB}trailer${TAB}Signed-off: the toy team${TAB}CONTRIBUTING.md${TAB}Signed-off: the toy team
rule${TAB}pr${TAB}trailer${TAB}Refs {issue}${TAB}CONTRIBUTING.md${TAB}Refs <issue>
rule${TAB}pr${TAB}trailer${TAB}Ticket {issue}${TAB}CONTRIBUTING.md${TAB}Ticket {id}+" 'the team lines kept'
good "$S
rule${TAB}pr${TAB}trailer${TAB}Part of ~{issue}${TAB}owner${TAB}Part of ~N" "an owner's team line in the owner's words" 'Yes. And each pull request ends Part of ~N, N the ticket.'
good "$S
rule${TAB}pr${TAB}trailer${TAB}Задача: #{issue}${TAB}owner${TAB}Задача: #НОМЕР" 'a number marker in another alphabet' 'Yes. Each pull request ends Задача: #НОМЕР.'
# the spec publish: layout one, the forms none, the trailers alone
grep -v '^layout:' .vid/tw/settings > "$T/s"; printf 'layout: one\nspec-path: upstream/vid\n' >> "$T/s"; cat "$T/s" > .vid/tw/settings
sh "$GS" spec-export > "$T/out" 2>&1 || fail 'the export failed'
sp() { gh_wclear; RC=0; sh "$GS" spec-publish > "$T/out" 2>&1 || RC=$?; }
refused() { [ "$RC" != 0 ] || fail "the publish went out: $1"; [ ! -s "$FAKEGH/writes" ] || { cp "$FAKEGH/writes" "$T/out"; fail "the refused publish wrote to GitHub: $1"; }
  [ "$(grep -c 'mode manual' "$T/out")" = 1 ] || fail "no one line naming /vid mode manual: $1"; }
pr_put "$S
rule${TAB}pr${TAB}trailer${TAB}Issue: {issue}${TAB}CONTRIBUTING.md"; sp; refused 'a five-field trailer rule'; grep -qF 'Issue: {issue}' "$T/out" || fail 'the five-field refusal does not name the rule'
pr_put "$S
rule${TAB}pr${TAB}trailer${TAB}Issue: #{issue}.${TAB}CONTRIBUTING.md${TAB}Issue: #N"; sp; refused 'a value that added a character'
grep 'mode manual' "$T/out" | grep -qF 'Issue: #N' || fail 'the refusal does not name the team line'
pr_put "$S
rule${TAB}pr${TAB}trailer${TAB}Issue: #{issue}${TAB}CONTRIBUTING.md${TAB}Issue: #N
rule${TAB}commit${TAB}trailer${TAB}Issue: #{issue}${TAB}CONTRIBUTING.md${TAB}Issue: #N"; sp; [ "$RC" = 0 ] || fail "the publish with the team line kept exited $RC"
P=$(sed -n 's/^spec-published pr=\([0-9]*\) .*/\1/p' .vid/tw/log | tail -n 1); I=$(sed -n "s/^spec-ticket pr=$P issue=\([0-9]*\) .*/\1/p" .vid/tw/log | tail -n 1)
[ -n "$I" ] && [ "$(grep . "$FAKEGH/prs/$P/body" | tail -n 1)" = "Issue: #$I" ] || { cp "$FAKEGH/prs/$P/body" "$T/out" 2>/dev/null; fail "the pull request's body does not end with the team's line"; }
E12=$(awk '$1 == "export" { v = $2 } END { print substr(v, 1, 12) }' .vid/tw/log)
[ "$(git --git-dir="$T/code.git" log -1 --format=%B "refs/heads/vid-spec/$E12" | grep . | tail -n 1)" = "Issue: #$I" ] || fail "the commit does not end with the team's line"
exit 0
