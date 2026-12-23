#!/bin/sh
# Purpose: selftest case — an ask and the team's rules for ViD's posts (BL2-3 §5). On the form fixture's toy (fixtures/form.sh),
# GitHub manual, the copy made by hand (fixtures/post-rules.sh), the record written as the install writes it. With no record, a close's ask (github.sh run-ask) makes today's
# calls, byte for byte (its call log, paths and ids cut). With a record holding form ask, a title and a section rule of ask, a label
# rule of issue and a parent of ask: the close's ask and a deploy okay go out titled and bodied by the form, ViD's title and body
# whole inside it, labelled with ViD's label and the team's, sub-issues of the epic, and the call prints the number alone; a grade
# ask's numbering edit is made on the body as posted, so its body is the form's with `grade: ask-<n>`. A title rule the form's title
# breaks refuses the ask, no issue made, naming the rule and the form. Convicts: no record and a changed call; no form; ViD's text
# changed inside it; a numbered grade ask that loses its form; a breach posted. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/post-rules.sh"
fail() { echo "post-rules-ask: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TAB=$(printf '\t'); GS=$CHECKS/github.sh; C=0123456789abcdef0123456789abcdef01234567
fm_toy "$T/toy" || fail 'the toy could not be made'; pr_copy
printf 'The close run of S02, at the commit named.\nrun: S02\n' > "$T/b1"
# no record: today's calls
pr_mark; N0=$(sh "$GS" run-ask --step S02 --commit "$C" --title 'Close run: S02' --body-file "$T/b1" 2> "$T/out") || fail 'the ask failed with no record'
pr_calls > "$T/calls"
cat > "$T/today" <<'EOF'
gh auth status
gh label create run -R owner/code --force --description ViD: a close run (contract 2)
gh issue create -R owner/code --title Close run: S02 --body-file <p>/b1 --label run
EOF
cmp -s "$T/calls" "$T/today" || { diff "$T/today" "$T/calls" > "$T/out" || :; fail "with no record the ask's calls are not today's"; }
[ "$(cat "$FAKEGH/issues/$N0/title")" = 'Close run: S02' ] && cmp -s "$T/b1" "$FAKEGH/issues/$N0/body" || fail 'with no record the ask is not ViD'"'"'s own'
# the form
mkdir -p forms; printf '# chore: {vid-title}\n\n## Context\n\n{vid-body}\n## Checklist\n- [ ] answered\n' > forms/ask.md; g add forms/ask.md; g commit -qm 'the ask form'
R="source${TAB}CONTRIBUTING.md${TAB}$PR_SRC
rule${TAB}ask${TAB}title${TAB}^chore: ${TAB}CONTRIBUTING.md
rule${TAB}ask${TAB}section${TAB}Context${TAB}CONTRIBUTING.md
rule${TAB}issue${TAB}label${TAB}bug${TAB}labels
rule${TAB}ask${TAB}parent${TAB}$FM_P${TAB}owner
form${TAB}ask${TAB}forms/ask.md"
pr_put "$R"
# fbody <ViD's body file>: the form's body around it
fbody() { printf '\n## Context\n\n'; cat "$1"; printf '## Checklist\n- [ ] answered\n'; }
N1=$(sh "$GS" run-ask --step S02 --commit "$C" --title 'Close run: S02' --body-file "$T/b1" 2> "$T/out") || fail 'the close ask failed with the record'
case $N1 in ''|*[!0-9]*) fail "the ask did not print its number alone: $N1" ;; esac
[ "$(cat "$FAKEGH/issues/$N1/title")" = 'chore: Close run: S02' ] || fail "the ask's title is not the form's: $(cat "$FAKEGH/issues/$N1/title")"
fbody "$T/b1" > "$T/e1"; cmp -s "$T/e1" "$FAKEGH/issues/$N1/body" || { diff "$T/e1" "$FAKEGH/issues/$N1/body" > "$T/out" || :; fail "the ask's body is not the form around ViD's"; }
grep -qx run "$FAKEGH/issues/$N1/labels" && grep -qx bug "$FAKEGH/issues/$N1/labels" || fail "the ask's labels are not run and bug"
[ "$(cat "$FAKEGH/issues/$N1/parent" 2>/dev/null)" = "$FM_P" ] || fail 'the ask is not a sub-issue of the epic'
printf 'Deploy the candidate to staging.\n' > "$T/b2"
N2=$(sh "$GS" deploy-ask --stage 1 --commit "$C" --title 'Deploy to staging: stage 1' --body-file "$T/b2" 2> "$T/out") || fail 'the deploy okay failed'
[ "$(cat "$FAKEGH/issues/$N2/title")" = 'chore: Deploy to staging: stage 1' ] && fbody "$T/b2" | cmp -s - "$FAKEGH/issues/$N2/body" || fail 'the deploy okay is not in the form'
# a grade ask numbered on the body as posted
printf 'grade: ask-#\ncommit: %s\nrequirements: REQ-001\n' "$C" > "$T/b3"
N3=$(sh "$GS" grade-ask --stage 1 --commit "$C" --title 'Stage grade: stage 1' --body-file "$T/b3" 2> "$T/out") || fail 'the grade ask failed'
sed "s/^grade: ask-#\$/grade: ask-$N3/" "$T/b3" > "$T/b3n"; fbody "$T/b3n" > "$T/e3"
cmp -s "$T/e3" "$FAKEGH/issues/$N3/body" || { diff "$T/e3" "$FAKEGH/issues/$N3/body" > "$T/out" || :; fail 'the numbered grade ask lost its form'; }
# a title rule the form breaks: refused, no issue
pr_put "$R
rule${TAB}ask${TAB}title${TAB}^fix: ${TAB}owner"
NI=$(ls "$FAKEGH/issues" | grep -c .); RC=0; sh "$GS" run-ask --step S03 --commit "$C" --title 'Close run: S03' --body-file "$T/b1" > "$T/out" 2>&1 || RC=$?
[ "$RC" != 0 ] && [ "$(ls "$FAKEGH/issues" | grep -c .)" = "$NI" ] || fail 'an ask breaking a title rule was made'
grep -qF "the team's rule (title ^fix: , from owner) is not met by ask \"chore: Close run: S03\"" "$T/out" && grep -qF 'form forms/ask.md' "$T/out" || fail 'the refusal does not name the rule and the form'
exit 0
