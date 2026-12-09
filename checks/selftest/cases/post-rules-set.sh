#!/bin/sh
# Purpose: selftest case — the record of the team's rules for ViD's posts and its install (BL2-3 §3). On the form fixture's toy
# (fixtures/form.sh), GitHub manual, the copy made by hand (fixtures/post-rules.sh): `planner.sh setup post-rules <draft>` refuses
# a draft with any fault of §3, one line a fault, writing nothing (no record, no setup line): a line of no known form; a post or a
# kind not in the table, a kind its post may not name (a rule for comments among them); an expression grep -E cannot read; a form
# missing at HEAD, one with {vid-body} twice, one with a placeholder it does not know (any {…}, an underscore or a digit in it too); form ticket; a parent-list with no parent; a
# branch name rule ViD's names break; a label not in the copy's; a rule whose source is no source line; a source whose id is not the
# copy's; a parent for ticket other than issue-parent:. A draft with no fault is written whole and logged `setup-answered
# key=post-rules value="<12 hex of the record>"`. With ViD's own spec publish open in the round read the install says, in one line,
# that it was posted before these rules; with the team's own publish (by=hand) it says nothing. fill keeps backslashes in ViD's title and body. Convicts: a fault written, a fault
# unnamed, a good draft not written whole or not logged, the open publish unsaid. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/post-rules.sh"
fail() { echo "post-rules-set: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TAB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'; pr_copy
printf 'End each pull request and commit with the line Refs: #N, N its ticket.\n' >> .vid/tw/rules-src/CONTRIBUTING.md; PR_SRC=$(git hash-object .vid/tw/rules-src/CONTRIBUTING.md)
mkdir -p forms; printf '# docs: {vid-title}\n\n## Summary\n\n{vid-body}\n' > forms/pr.md; printf '# x\n{vid-body}\n{vid-body}\n' > forms/twice.md; printf '# x\n{vid-body}\n{risk}\n' > forms/odd.md
printf '# x\n{vid-body}\n{risk_level}\n' > forms/odd2.md; printf '# x {field1}\n{vid-body}\n' > forms/odd3.md
g add forms; g commit -qm 'the forms'
# each fault refused, nothing written, the fault's line named
bad() { cp .vid/plan/setup "$T/s0"; RC=0; pr_set "$1" || RC=$?; cp "$T/prs" "$T/out"
  [ "$RC" != 0 ] || fail "a draft with a fault was installed: $2"; [ ! -f .vid/tw/post-rules ] && cmp -s "$T/s0" .vid/plan/setup || fail "a refused draft wrote something: $2"
  grep -qF -- "$3" "$T/prs" || fail "the refusal does not name the fault: $2 (wanted: $3)"; }
S="source${TAB}CONTRIBUTING.md${TAB}$PR_SRC"
bad "$S
what${TAB}is this" 'a line of no known form' 'line 2: no known form of line'
bad "$S
rule${TAB}wiki${TAB}title${TAB}x${TAB}owner" 'a post not in the table' 'the post wiki is none'
bad "$S
rule${TAB}pr${TAB}colour${TAB}x${TAB}owner" 'a kind not in the table' 'the kind colour is none'
bad "$S
rule${TAB}commit${TAB}label${TAB}bug${TAB}labels" 'a kind its post may not name' 'the kind label is not one commit may name'
bad "$S
rule${TAB}comment${TAB}section${TAB}Why${TAB}owner" 'a rule for comments' 'recorded unfollowed'
bad "$S
rule${TAB}pr${TAB}title${TAB}docs(${TAB}owner" 'an expression grep -E cannot read' 'docs( is not an extended regular expression'
bad "$S
form${TAB}pr${TAB}forms/none.md" 'a form missing at HEAD' 'the form forms/none.md is not a file committed at HEAD'
bad "$S
form${TAB}pr${TAB}forms/twice.md" 'a form with {vid-body} twice' '{vid-body} 2 times'
bad "$S
form${TAB}ask${TAB}forms/odd.md" 'a placeholder the form does not know' 'holds {risk}'
bad "$S
form${TAB}ask${TAB}forms/odd2.md" 'a placeholder with an underscore' 'holds {risk_level}'
bad "$S
form${TAB}pr${TAB}forms/odd3.md" 'a placeholder with a digit, in the title' 'holds {field1}'
bad "$S
form${TAB}ticket${TAB}forms/pr.md" 'form ticket' 'form ticket:'
bad "$S
rule${TAB}ask${TAB}parent-list${TAB}Tasks${TAB}owner" 'a parent-list with no parent' 'a parent-list for ask with no parent'
bad "$S
rule${TAB}branch${TAB}name${TAB}^feature/${TAB}CONTRIBUTING.md" "a branch name rule ViD's names break" 'record it unfollowed'
bad "$S
rule${TAB}pr${TAB}label${TAB}needs-review${TAB}labels" "a label not in the copy's" 'the label needs-review is not one'
bad "$S
rule${TAB}pr${TAB}title${TAB}^docs${TAB}guides/STYLE.md" 'a rule whose source is no source line' 'the source guides/STYLE.md is neither'
bad "source${TAB}CONTRIBUTING.md${TAB}0123456789012345678901234567890123456789" "a source whose id is not the copy's" "id 0123456789012345678901234567890123456789 is not the copy's"
printf 'issue-parent: 4\n' >> .vid/tw/settings
bad "$S
rule${TAB}ticket${TAB}parent${TAB}9${TAB}owner" "a ticket's parent other than issue-parent:" "differs from the setup's issue-parent: 4"
grep -v '^issue-parent:' .vid/tw/settings > "$T/st"; cat "$T/st" > .vid/tw/settings
# several faults: one line each
RC=0; pr_set "$S
rule${TAB}wiki${TAB}title${TAB}x${TAB}owner
form${TAB}ticket${TAB}forms/pr.md" || RC=$?; [ "$RC" != 0 ] && [ "$(grep -c '^post-rules: refused — line ' "$T/prs")" = 2 ] || { cp "$T/prs" "$T/out"; fail 'two faults are not two lines'; }
# a good draft: written whole, logged with the record's 12 hex
GOOD="# the toy team's rules
$S
rule${TAB}pr${TAB}title${TAB}^docs${TAB}CONTRIBUTING.md
rule${TAB}pr${TAB}section${TAB}Summary${TAB}CONTRIBUTING.md
rule${TAB}pr${TAB}trailer${TAB}Refs: #{issue}${TAB}CONTRIBUTING.md${TAB}Refs: #N
rule${TAB}issue${TAB}label${TAB}bug${TAB}labels
rule${TAB}spec-ticket${TAB}parent${TAB}7${TAB}owner
rule${TAB}spec-ticket${TAB}parent-list${TAB}Tasks${TAB}owner
rule${TAB}branch${TAB}name${TAB}^(vid-|feature/)${TAB}branch-rules
form${TAB}pr${TAB}forms/pr.md
unfollowed${TAB}comment${TAB}comments start with the ticket's number${TAB}CONTRIBUTING.md"
pr_set "$GOOD" || { cp "$T/prs" "$T/out"; fail 'a draft with no fault was refused'; }
cmp -s "$T/prd" .vid/tw/post-rules || fail 'the record is not the draft whole'
H=$(git hash-object .vid/tw/post-rules | cut -c1-12); grep -q "^setup-answered key=post-rules value=\"$H\" words=\"Yes, those are the team rules\" at=" .vid/plan/setup || fail 'no setup line with the record'"'"'s 12 hex'
! grep -q 'posted before these rules' "$T/prs" || fail 'an open publish is said with none'
# fill keeps ViD's title and body byte for byte, backslashes too
printf 'C:\\new \\t and \\\\ two\n' > "$T/ft"; printf 'a\\nb \\x41\n\\\\end\n' > "$T/fb"; mkdir -p "$T/fo"
sh "$CHECKS/post-rules.sh" fill pr "$T/ft" "$T/fb" "$T/fo" > "$T/out" 2>&1 || fail 'fill failed'
{ printf 'docs: '; cat "$T/ft"; } > "$T/eft"; { printf '\n## Summary\n\n'; cat "$T/fb"; } > "$T/efb"
cmp -s "$T/eft" "$T/fo/title" && cmp -s "$T/efb" "$T/fo/body" || { { od -c "$T/fo/title"; od -c "$T/fo/body"; } > "$T/out"; fail "fill changed a backslash of ViD's title or body"; }
# ViD's own publish open in the round read: one line; the team's own (by=hand): none
mkdir -p .vid/round; printf 'spec-published pr=31 export=0123456789ab path=docs/specs stamp=- at=2026-12-01T09:00:00Z\nspec-ticket pr=31 issue=32 at=2026-12-01T09:00:01Z\n' >> .vid/tw/log
printf 'open\t31\t-\t0123\tfalse\t\t\t\t2026-12-01T09:00:00Z\n' > .vid/round/read
pr_set "$GOOD" || { cp "$T/prs" "$T/out"; fail 'the install was refused with an open publish'; }
[ "$(grep -c 'pull request #31 and its ticket #32 were posted before these rules' "$T/prs")" = 1 ] || { cp "$T/prs" "$T/out"; fail 'the open publish is not said in one line'; }
printf 'spec-published pr=31 export=0123456789ab path=docs/specs stamp=- at=2026-12-01T10:00:00Z by=hand\n' >> .vid/tw/log
pr_set "$GOOD" || { cp "$T/prs" "$T/out"; fail 'the install was refused after a team publish'; }
! grep -q 'posted before these rules' "$T/prs" || { cp "$T/prs" "$T/out"; fail "the team's own publish is said"; }
exit 0
