#!/bin/sh
# Purpose: selftest case — the spec publish and the team's rules for ViD's posts (BL2-3 §5, §6). On the form fixture's toy
# (fixtures/form.sh) with `layout: one` and `spec-path: upstream/vid`, GitHub manual, the copy made by hand (fixtures/post-rules.sh), the record written as the install writes it.
# With no record, `github.sh spec-publish` makes today's calls, byte for byte (its call log, paths and ids cut). With a record whose
# pr section rule the form pr lacks, a new export's publish is refused before anything is written (no blob, branch, commit, pull
# request, ticket or label). With the record met (forms pr, spec-ticket and commit; title, section, label and trailer rules; the
# ticket's parent and its list): the pull request's title and body are the form's around ViD's own, labelled documentation, its
# body ending with the pr trailer `Refs: #<ticket>`; the ticket's are the form's, labelled spec and documentation, a sub-issue of the
# epic and listed under its Tasks; the branch head's message is the form commit's around today's first line and sentence, ending
# with the commit trailer `Refs: #<ticket>` and no `Issue:` line. A ticket left owed by a call that failed on it is made by the next
# call, which adds the trailers to the pull request's body and to a new head commit; that call, under a record changed since whose
# commit title rule the commit's draft breaks, is refused, nothing posted. The same export again posts nothing. A third export's
# owed ticket is refused, nothing posted, while the ticket's own draft breaks a spec-ticket rule; under a pr rule only the pull
# request, posted before, breaks, it is made and one line says the pull request was posted before these rules (none when it meets them). With no record the
# bodies and commit messages sent are today's too, as each file held them at the call.
# Convicts: no record and a changed call; a breach that writes; a form, label, trailer, parent or list missing; ViD's text changed
# inside a form; a later ticket with no trailers; the owed ticket's call unchecked; a body or a message changed with no record. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/post-rules.sh"
fail() { echo "post-rules-spec-publish: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TAB=$(printf '\t'); GS=$CHECKS/github.sh
fm_toy "$T/toy" || fail 'the toy could not be made'; pr_copy; pr_epic "$FM_P"
printf 'End each pull request and commit with the line Refs: #N, N its ticket.\n' >> .vid/tw/rules-src/CONTRIBUTING.md; PR_SRC=$(git hash-object .vid/tw/rules-src/CONTRIBUTING.md)
grep -v '^layout:' .vid/tw/settings > "$T/s"; printf 'layout: one\nspec-path: upstream/vid\n' >> "$T/s"; cat "$T/s" > .vid/tw/settings
C=$T/code.git
# the fake gh, a call failing once while $T/fail-<its two words> exists; each body file and each commit's input, as it is at the
# call, kept in $T/sent (`== body` or `== commit`, then the file)
mv "$T/bin/gh" "$T/bin/gh-fake"; cat > "$T/bin/gh" <<EOF
#!/bin/sh
f="$T/fail-\$1-\$2"; if [ -f "\$f" ]; then rm -f "\$f"; echo "a 502" >&2; exit 1; fi
c=''; for a in "\$@"; do case \$a in */git/commits) c=y ;; esac; done
n=''; for a in "\$@"; do if [ -n "\$n" ]; then { printf '== %s\\n' "\$n"; cat "\$a"; } >> "$T/sent"; n=''; fi
  case \$a in --body-file) n=body ;; --input) [ -z "\$c" ] || n=commit ;; esac; done
exec "$T/bin/gh-fake" "\$@"
EOF
chmod +x "$T/bin/gh"
sp() { RC=0; sh "$GS" spec-publish > "$T/out" 2>&1 || RC=$?; }
lastp() { sed -n 's/^spec-published pr=\([0-9]*\) .*/\1/p' .vid/tw/log | tail -n 1; }
tick() { sed -n "s/^spec-ticket pr=$1 issue=\([0-9]*\) .*/\1/p" .vid/tw/log | tail -n 1; }
export_new() { echo "$1" >> PRD.md; g commit -qam "$1"; git rev-parse HEAD > .vid/tw/applied
  sh "$GS" spec-export > "$T/out" 2>&1 || fail 'the export failed'; E12=$(awk '$1 == "export" { v = $2 } END { print substr(v, 1, 12) }' .vid/tw/log); }
sh "$GS" spec-export > "$T/out" 2>&1 || fail 'the export failed'
# no record: today's calls (SPEC-ON-GITHUB R9: the folder on main read first, one call here, where it is not there yet)
pr_mark; : > "$T/sent"; sp; [ "$RC" = 0 ] || fail "the publish with no record exited $RC"; pr_calls > "$T/calls"
cat > "$T/today" <<'EOF'
gh auth status
gh auth status
gh repo view owner/code --json url --jq .url
gh api repos/owner/code/git/trees/<h> --jq .tree[] | select(.path == "upstream" and .type == "tree") | .sha
gh api -X POST repos/owner/code/git/blobs --input <p>/pj --jq .sha
gh api -X POST repos/owner/code/git/blobs --input <p>/pj --jq .sha
gh api -X POST repos/owner/code/git/blobs --input <p>/pj --jq .sha
gh api -X POST repos/owner/code/git/blobs --input <p>/pj --jq .sha
gh api -X POST repos/owner/code/git/blobs --input <p>/pj --jq .sha
gh api -X POST repos/owner/code/git/blobs --input <p>/pj --jq .sha
gh api -X POST repos/owner/code/git/blobs --input <p>/pj --jq .sha
gh api -X POST repos/owner/code/git/blobs --input <p>/pj --jq .sha
gh api -X POST repos/owner/code/git/blobs --input <p>/pj --jq .sha
gh api -X POST repos/owner/code/git/trees --input <p>/pj --jq .sha
gh api repos/owner/code/git/trees/<h> --jq .tree[] | select(.path == "upstream" and .type == "tree") | .sha
gh api repos/owner/code/git/trees/<h> --jq .tree[] | select(.path == "vid" and .type == "tree") | .sha
gh api repos/owner/code/git/trees/<h>?recursive=1 --jq (if .truncated then "truncated" else empty end), (.tree[] | select(.type == "blob") | [.sha, .path] | @tsv)
gh pr list -R owner/code --state open --head vid-spec/<h> --json number,headRefName,state,isDraft,headRefOid,mergeCommit --jq .[] | [.number, .headRefName, .state, .isDraft, .headRefOid, (.mergeCommit.oid <p>/ "-")] | @tsv
gh api -X POST repos/owner/code/git/commits --input <p>/pj --jq .sha
gh repo view owner/code --json url --jq .url
gh api -X POST repos/owner/code/git/refs --input <p>/pj --jq .ref
gh pr create -R owner/code --head vid-spec/<h> --base main --title docs(spec): the spec at export <h>, into upstream/vid --body-file <p>/pb
gh label create spec -R owner/code --force --description ViD: the spec published
gh issue create -R owner/code --title docs(spec): merge the spec at export <h> into upstream/vid --body-file <p>/pt --label spec
gh api -X POST repos/owner/code/git/commits --input <p>/pj --jq .sha
gh api -X PATCH repos/owner/code/git/refs/heads/vid-spec/<h> --input <p>/pj --jq .ref
EOF
cmp -s "$T/calls" "$T/today" || { diff "$T/today" "$T/calls" > "$T/out" || :; fail "with no record the publish's calls are not today's"; }
# and today's bodies and commit messages, as each file held them when it was sent (ids cut)
sed 's/[0-9a-f]\{12,40\}/<h>/g' "$T/sent" > "$T/sentc"; S1='vid: this pull request brings the spec ViD exported, export <h>, into the folder upstream/vid, and changes nothing outside it.'
NP=$(lastp); NI=$(tick "$NP"); M1='{"message":"docs(spec): the spec at export <h>, into upstream/vid\n\n'"$S1"
{ printf '== commit\n%s","tree":"<h>","parents":["<h>"],"author":{"name":"ViD","email":"vid@export.invalid"}}\n' "$M1"
  printf '== body\n%s\n\nMerge it before working on a ticket that quotes this export. ViD merges nothing.\n' "$S1"
  printf '== body\nvid: pull request #%s brings the spec at export <h> into the folder upstream/vid. Merge it before working on a ticket that quotes this export, then close this issue.\n' "$NP"
  printf '== commit\n%s\\n\\nIssue: #%s","tree":"<h>","parents":["<h>"],"author":{"name":"ViD","email":"vid@export.invalid"}}\n' "$M1" "$NI"; } > "$T/todays"
cmp -s "$T/todays" "$T/sentc" || { diff "$T/todays" "$T/sentc" > "$T/out" || :; fail "with no record the publish's bodies or commit messages are not today's"; }
# the forms, and a record whose pr section rule the form lacks: refused before anything is written
mkdir -p forms; printf '# {vid-title}\n\n## Summary\n\n{vid-body}\n## Checklist\n- [x] the spec folder alone\n' > forms/pr.md
printf '# {vid-title}\n\n## Context\n\n{vid-body}\n' > forms/spec-ticket.md; printf '{vid-title}\n\n{vid-body}\n\nA spec-only change.\n' > forms/commit.md
g add forms; g commit -qm 'the forms'
R="source${TAB}CONTRIBUTING.md${TAB}$PR_SRC
rule${TAB}pr${TAB}title${TAB}^docs\\(spec\\): ${TAB}CONTRIBUTING.md
rule${TAB}pr${TAB}section${TAB}Summary${TAB}CONTRIBUTING.md
rule${TAB}pr${TAB}label${TAB}documentation${TAB}labels
rule${TAB}pr${TAB}trailer${TAB}Refs: #{issue}${TAB}CONTRIBUTING.md${TAB}Refs: #N
rule${TAB}commit${TAB}title${TAB}^docs${TAB}CONTRIBUTING.md
rule${TAB}commit${TAB}trailer${TAB}Refs: #{issue}${TAB}CONTRIBUTING.md${TAB}Refs: #N
rule${TAB}spec-ticket${TAB}section${TAB}Context${TAB}CONTRIBUTING.md
rule${TAB}spec-ticket${TAB}label${TAB}documentation${TAB}labels
rule${TAB}spec-ticket${TAB}parent${TAB}$FM_P${TAB}owner
rule${TAB}spec-ticket${TAB}parent-list${TAB}Tasks${TAB}owner
form${TAB}pr${TAB}forms/pr.md
form${TAB}spec-ticket${TAB}forms/spec-ticket.md
form${TAB}commit${TAB}forms/commit.md"
pr_put "$R
rule${TAB}pr${TAB}section${TAB}Risks${TAB}CONTRIBUTING.md"
export_new 'A first new line of the spec.'; gh_wclear; sp
[ "$RC" != 0 ] || fail 'a publish whose pull request breaks a section rule went out'
[ ! -s "$FAKEGH/writes" ] || { cp "$FAKEGH/writes" "$T/out"; fail 'the refused publish wrote to GitHub'; }
grep -qF "the team's rule (section Risks, from CONTRIBUTING.md) is not met by pr" "$T/out" || fail 'the refusal does not name the rule'
# the record met
pr_put "$R"
sp; [ "$RC" = 0 ] || fail "the publish with the record met exited $RC"; P=$(lastp); I=$(tick "$P"); [ -n "$P" ] && [ -n "$I" ] || fail 'no pull request or ticket'
TP="docs(spec): the spec at export $E12, into upstream/vid"
[ "$(cat "$FAKEGH/prs/$P/title")" = "$TP" ] || fail "the pull request's title: $(cat "$FAKEGH/prs/$P/title")"
{ printf '\n## Summary\n\nvid: this pull request brings the spec ViD exported, export %s, into the folder upstream/vid, and changes nothing outside it.\n\nMerge it before working on a ticket that quotes this export. ViD merges nothing.\n' "$E12"
  printf '## Checklist\n- [x] the spec folder alone\n\nRefs: #%s\n' "$I"; } > "$T/epb"
cmp -s "$T/epb" "$FAKEGH/prs/$P/body" || { diff "$T/epb" "$FAKEGH/prs/$P/body" > "$T/out" || :; fail "the pull request's body is not the form around ViD's, with its trailer"; }
grep -qx documentation "$FAKEGH/prs/$P/labels" 2>/dev/null || fail 'the pull request is not labelled documentation'
[ "$(cat "$FAKEGH/issues/$I/title")" = "docs(spec): merge the spec at export $E12 into upstream/vid" ] || fail "the ticket's title: $(cat "$FAKEGH/issues/$I/title")"
printf '\n## Context\n\nvid: pull request #%s brings the spec at export %s into the folder upstream/vid. Merge it before working on a ticket that quotes this export, then close this issue.\n' "$P" "$E12" > "$T/eti"
cmp -s "$T/eti" "$FAKEGH/issues/$I/body" || { diff "$T/eti" "$FAKEGH/issues/$I/body" > "$T/out" || :; fail "the ticket's body is not the form around ViD's"; }
grep -qx spec "$FAKEGH/issues/$I/labels" && grep -qx documentation "$FAKEGH/issues/$I/labels" || fail 'the ticket is not labelled spec and documentation'
[ "$(cat "$FAKEGH/issues/$I/parent" 2>/dev/null)" = "$FM_P" ] && grep -qx -- "- \[ \] #$I" "$FAKEGH/issues/$FM_P/body" || fail 'the ticket is not under the epic, or not listed'
M=$(git --git-dir="$C" log -1 --format=%B "refs/heads/vid-spec/$E12")
[ "$(printf '%s\n' "$M" | sed -n 1p)" = "$TP" ] && printf '%s\n' "$M" | grep -qx 'A spec-only change.' && [ "$(printf '%s\n' "$M" | grep . | tail -n 1)" = "Refs: #$I" ] && ! printf '%s\n' "$M" | grep -q '^Issue: ' ||
  { printf '%s\n' "$M" > "$T/out"; fail "the head's message is not the form commit's with its trailer"; }
printf '%s\n' "$M" | sed -n 3p | grep -q "^vid: this pull request brings the spec ViD exported, export $E12, into the folder upstream/vid" || fail "the head's message lost today's sentence"
# a ticket left owed: the next call makes it and adds the trailers
export_new 'A second new line of the spec.'; touch "$T/fail-issue-create"; sp; [ "$RC" != 0 ] || fail 'the scene is wrong: the ticket did not fail'
P2=$(lastp); [ "$P2" != "$P" ] && [ -z "$(tick "$P2")" ] || fail 'the scene is wrong: no pull request left with its ticket owed'
! grep -q '^Refs: ' "$FAKEGH/prs/$P2/body" || fail 'the scene is wrong: the pull request has a trailer with no ticket'
# a record changed since, whose commit title rule the commit's draft breaks: the owed ticket's call is refused, nothing posted
pr_put "$R
rule${TAB}commit${TAB}title${TAB}^chore${TAB}CONTRIBUTING.md"; gh_wclear; sp
[ "$RC" != 0 ] && [ ! -s "$FAKEGH/writes" ] && [ -z "$(tick "$P2")" ] || { cp "$FAKEGH/writes" "$T/out" 2>/dev/null; fail "the owed ticket's call went out with a commit breaking a title rule ($RC)"; }
grep -qF "the team's rule (title ^chore, from CONTRIBUTING.md) is not met by commit" "$T/out" || fail "the owed ticket's refusal does not name the rule"
pr_put "$R"
gh_wclear; sp; [ "$RC" = 0 ] || fail "the call making the owed ticket exited $RC"; I2=$(tick "$P2"); [ -n "$I2" ] || fail 'the owed ticket was not made'
[ "$(grep . "$FAKEGH/prs/$P2/body" | tail -n 1)" = "Refs: #$I2" ] || { cp "$FAKEGH/prs/$P2/body" "$T/out"; fail "the later ticket's pull request has no trailer"; }
[ "$(git --git-dir="$C" log -1 --format=%B "refs/heads/vid-spec/$E12" | grep . | tail -n 1)" = "Refs: #$I2" ] || fail "the later ticket's head commit has no trailer"
! grep -q 'are not all on pull request' "$T/out" || fail 'the trailer step is said to have failed'
! grep -q 'was posted before these rules' "$T/out" || fail 'a pull request meeting the rules is said to be posted before them'
# the same export again: nothing posted
gh_wclear; sp; [ "$RC" = 0 ] && [ ! -s "$FAKEGH/writes" ] || { cp "$FAKEGH/writes" "$T/out" 2>/dev/null; fail "the same export again exited $RC or posted"; }
# a third export left owed the same way
export_new 'A third new line of the spec.'; touch "$T/fail-issue-create"; sp; [ "$RC" != 0 ] || fail 'the scene is wrong: the third ticket did not fail'
P3=$(lastp); [ "$P3" != "$P2" ] && [ -z "$(tick "$P3")" ] || fail 'the scene is wrong: no third pull request left with its ticket owed'
# a record changed since, whose spec-ticket section rule the ticket's draft breaks: refused, nothing posted, the ticket still owed
pr_put "$R
rule${TAB}spec-ticket${TAB}section${TAB}Scope${TAB}CONTRIBUTING.md"; gh_wclear; sp
[ "$RC" != 0 ] && [ ! -s "$FAKEGH/writes" ] && [ -z "$(tick "$P3")" ] || { cp "$FAKEGH/writes" "$T/out" 2>/dev/null; fail "the owed ticket's call went out with a ticket breaking a section rule ($RC)"; }
grep -qF "the team's rule (section Scope, from CONTRIBUTING.md) is not met by spec-ticket" "$T/out" || fail "the owed ticket's refusal does not name the ticket's rule"
# the record instead with a pr section rule the pull request's draft breaks, the ticket's and the commit's met: the ticket made,
# the pull request's breach said in one line
pr_put "$R
rule${TAB}pr${TAB}section${TAB}Risks${TAB}CONTRIBUTING.md"; gh_wclear; sp
[ "$RC" = 0 ] || fail "the owed ticket's call was refused over the pull request posted before the rules ($RC)"; I3=$(tick "$P3"); [ -n "$I3" ] || fail 'the third owed ticket was not made'
[ "$(grep -cxF "ViD github: pull request #$P3 was posted before these rules: the team's check may fail on it until the next export's publish; mend it by hand if the team needs it now" "$T/out")" = 1 ] ||
  fail "the pull request's breach is not said in one line"
ct_posts manual   # each message left on GitHub has its form in the contract
exit 0
