#!/bin/sh
# Purpose: selftest case — a ticket and the team's rules for ViD's posts (BL2-3 §5, §6). On the form fixture's toy (fixtures/form.sh),
# GitHub manual, the copy made by hand (fixtures/post-rules.sh), the record written as the install writes it. With no record, S02's post makes today's calls, byte for byte (its
# call log, paths and ids cut). With a record whose section rule the issue form lacks, S03's post is refused, nothing written on
# GitHub, the refusal naming the rule, its source and the issue form. With the record met (a title and a section rule of ticket, a
# label rule of issue, a parent and its list): S03 is posted labelled ticket and bug, a sub-issue of the epic, and listed `- [ ] #<n>`
# under the epic's Tasks after its last checkbox line, every other line of the epic's body as it was, `listed <n> parent=<epic>`
# logged. An amendment is never checked: under a title rule S02's title does not match, S02 is amended. With issue-parent: the same
# epic, S04 is linked once (no failed link said). With a parent-list heading the epic lacks, S05 stands, one line saying it is not
# listed, `unlisted` logged. post-rules.sh list leaves a section naming the number already alone (exit 3), and ends a section at an indented heading too, but not at a line
# starting "#" and a number or a letter, at any indent, which it reads for the number. Convicts: no record and
# a changed call; a breach posted or unnamed; a label, the parent or the list missing; another line of the epic changed; an
# amendment checked; a heading not found silent or undoing the ticket. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"; . "$CHECKS/selftest/fixtures/post-rules.sh"
fail() { echo "post-rules-ticket: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TAB=$(printf '\t'); GS=$CHECKS/github.sh
fm_toy "$T/toy" || fail 'the toy could not be made'; pr_copy; pr_epic "$FM_P"
# no record: today's calls
fm_prep S02 || { cp "$T/post" "$T/out"; fail "S02's ticket could not be written"; }; pr_mark
sh "$GS" tw-post --words 'Yes, publish S02' "$FM_F" > "$T/out" 2>&1 || fail 'S02 was not posted with no record'
N2=$(sed -n 's/^ViD github: [a-z]* ticket #\([0-9]*\).*/\1/p' "$T/out"); pr_calls > "$T/calls"
cat > "$T/today" <<'EOF'
gh auth status
gh repo view owner/vid-state --json isPrivate --jq .isPrivate
gh repo view owner/vid-state --json url --jq .url
gh repo view owner/code-spec --json url --jq .url
gh label create ticket -R owner/code --force --description ViD: a ticket
gh label create blocked -R owner/code --force --description ViD: a question stops this
gh issue create -R owner/code --title S02: new jobs only, each listed once --body-file <p>/fb --label ticket
gh issue comment 2 -R owner/code --body-file <p>/part-1.md
gh api repos/owner/code/issues/2 --jq .id
EOF
cmp -s "$T/calls" "$T/today" || { diff "$T/today" "$T/calls" > "$T/out" || :; fail "with no record the post's calls are not today's"; }
# a record whose section rule the form lacks: refused, nothing written
R1="source${TAB}CONTRIBUTING.md${TAB}$PR_SRC
rule${TAB}ticket${TAB}title${TAB}^S[0-9]+: ${TAB}CONTRIBUTING.md
rule${TAB}ticket${TAB}section${TAB}Done when${TAB}CONTRIBUTING.md
rule${TAB}issue${TAB}label${TAB}bug${TAB}labels
rule${TAB}ticket${TAB}parent${TAB}$FM_P${TAB}owner
rule${TAB}ticket${TAB}parent-list${TAB}Tasks${TAB}owner"
pr_put "$R1
rule${TAB}ticket${TAB}section${TAB}Risks${TAB}CONTRIBUTING.md"
fm_prep S03 || { cp "$T/post" "$T/out"; fail "S03's ticket could not be written"; }; F3=$FM_F; NI=$(ls "$FAKEGH/issues" | grep -c .); gh_wclear
RC=0; sh "$GS" tw-post --words 'Yes, publish S03' "$F3" > "$T/out" 2>&1 || RC=$?
[ "$RC" != 0 ] || fail 'a ticket breaking a section rule was posted'
grep -q 'issue create' "$FAKEGH/writes" && fail 'the refusal made the issue'; [ "$(ls "$FAKEGH/issues" | grep -c .)" = "$NI" ] || fail 'the refusal made an issue'
grep -qF "the team's rule (section Risks, from CONTRIBUTING.md) is not met by ticket" "$T/out" && grep -qF 'issue-form: forms/issue.md' "$T/out" || fail 'the refusal does not name the rule, its source and the issue form'
# the record met: labels, the parent, the list
pr_put "$R1"; cp "$FAKEGH/issues/$FM_P/body" "$T/epic0"
sh "$GS" tw-post --words 'Yes, publish S03' "$F3" > "$T/out" 2>&1 || fail 'S03 was not posted with the record met'
N3=$(sed -n 's/^ViD github: [a-z]* ticket #\([0-9]*\).*/\1/p' "$T/out")
grep -qx ticket "$FAKEGH/issues/$N3/labels" && grep -qx bug "$FAKEGH/issues/$N3/labels" || fail "S03's labels are not ticket and bug: $(cat "$FAKEGH/issues/$N3/labels")"
[ "$(cat "$FAKEGH/issues/$N3/parent" 2>/dev/null)" = "$FM_P" ] || fail "S03 is not a sub-issue of the epic #$FM_P"
printf 'The toy release.\n\n## Tasks\n- [ ] #1\n- [ ] #%s\n\n## Notes\nKeep this line.\n' "$N3" > "$T/epic1"
cmp -s "$T/epic1" "$FAKEGH/issues/$FM_P/body" || { diff "$T/epic1" "$FAKEGH/issues/$FM_P/body" > "$T/out" || :; fail "the epic does not list S03 under Tasks alone"; }
grep -q "^listed $N3 parent=$FM_P at=" .vid/tw/log || fail 'no listed line'
# an amendment is never checked: S02 amended under a title rule its title does not match
pr_put "$R1
rule${TAB}ticket${TAB}title${TAB}^fix: ${TAB}owner"
am_move ROW-002 S04 S02; am_change "$N2" 'S02 takes ROW-002, the owner says' || { cp "$T/chg" "$T/out"; fail 'the plan change was refused'; }
am_amend "$N2" "Yes, amend #$N2" || { cp "$T/post" "$T/out"; fail "an amendment was checked against the team's rules"; }
# issue-parent: the same epic: linked once
printf 'issue-parent: %s\n' "$FM_P" >> .vid/tw/settings; pr_put "$R1"
fm_post S04 || { cp "$T/post" "$T/out"; fail 'S04 was not posted'; }; N4=$FM_N; cp "$T/post" "$T/out"
[ "$(cat "$FAKEGH/issues/$N4/parent" 2>/dev/null)" = "$FM_P" ] && ! grep -q 'is not a sub-issue' "$T/post" || fail 'S04 is not linked once to the epic'
[ "$(grep -c "^- \[ \] #$N4\$" "$FAKEGH/issues/$FM_P/body")" = 1 ] || fail 'S04 is not listed once'
# a heading the epic lacks: the ticket stands, one line, unlisted logged
pr_put "$(printf '%s\n' "$R1" | sed 's/	Tasks	/	Milestones	/')"; cp "$FAKEGH/issues/$FM_P/body" "$T/epic2"
fm_post S05 || { cp "$T/post" "$T/out"; fail 'S05 was not posted when its list heading is missing'; }; N5=$FM_N; cp "$T/post" "$T/out"
[ "$(grep -c "is not listed in #$FM_P's \"Milestones\"" "$T/post")" = 1 ] || fail 'the missing heading is not said once'
grep -q "^unlisted $N5 parent=$FM_P why=" .vid/tw/log && cmp -s "$T/epic2" "$FAKEGH/issues/$FM_P/body" || fail 'no unlisted line, or the epic changed'
[ "$(cat "$FAKEGH/issues/$N5/state")" = OPEN ] || fail 'the ticket was undone'
# a section naming the number already is left alone
RC=0; sh "$CHECKS/post-rules.sh" list "$FAKEGH/issues/$FM_P/body" Tasks "$N3" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 3 ] && [ ! -s "$T/out" ] || fail "an issue listed already is listed again ($RC)"
# an indented heading ends the section as a heading at column one does
printf '## Tasks\n- [ ] #1\n\n  ## Notes\n- [ ] #9\n' > "$T/ib"; printf '## Tasks\n- [ ] #1\n- [ ] #5\n\n  ## Notes\n- [ ] #9\n' > "$T/eib"
sh "$CHECKS/post-rules.sh" list "$T/ib" Tasks 5 > "$T/out" 2>&1 && cmp -s "$T/eib" "$T/out" || fail 'the line lands past an indented heading, outside its section'
# a line starting "#" and a number or a letter, at any indent, is no heading: the section goes on past it
printf '## Tasks\n- [ ] #1\n  #12 note\n#later is blocked\n- [ ] #5\n\n## Notes\n- [ ] #9\n' > "$T/nb"
RC=0; sh "$CHECKS/post-rules.sh" list "$T/nb" Tasks 5 > "$T/out" 2>&1 || RC=$?; [ "$RC" = 3 ] && [ ! -s "$T/out" ] || fail "#5, named after a \"#12 note\" line, is listed again ($RC)"
printf '## Tasks\n- [ ] #1\n  #12 note\n#later is blocked\n- [ ] #5\n- [ ] #7\n\n## Notes\n- [ ] #9\n' > "$T/enb"
sh "$CHECKS/post-rules.sh" list "$T/nb" Tasks 7 > "$T/out" 2>&1 && cmp -s "$T/enb" "$T/out" || fail 'the line does not land after the last checkbox past a "#12 note" line'
exit 0
