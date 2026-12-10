#!/bin/sh
# Purpose: selftest case — the spec publish's trailers are a block git reads (checks/github.sh prtrail, spbody, sprmsg). On the form
# fixture's toy, GitHub manual, layout one, no forms, the team's copy holding `Closes #N` and `Issue: #N`: under trailer rules
# `Closes #{issue}` and `Issue: #{issue}` for the pull request and the commit, the line git does not read as a trailer goes first,
# a blank line, then the trailer, so `git interpret-trailers --parse` of the pull request's body and of the commit's message lists
# `Issue: #<ticket>`. A pull request form whose text holds a `---` line before the trailers hides them: the publish is refused,
# naming the line and the `---` line, and nothing is written to GitHub; so is a commit form holding one, and the call that makes a
# ticket left owed while its pull request's body on GitHub holds one. Env: CHECKS.
# selftest-reads: its fixture alone — the form toy, the copy and the fake gh
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/post-rules.sh"
fail() { echo "spec-publish-trailer-block: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TAB=$(printf '\t'); GS=$CHECKS/github.sh
fm_toy "$T/toy" || fail 'the toy could not be made'; pr_copy
printf 'End each commit and pull request with Closes #N and with Issue: #N, N the ticket.\nCloses #N\nIssue: #N\n' >> .vid/tw/rules-src/CONTRIBUTING.md
S="source${TAB}CONTRIBUTING.md${TAB}$(git hash-object .vid/tw/rules-src/CONTRIBUTING.md)"
grep -v '^layout:' .vid/tw/settings > "$T/s"; printf 'layout: one\nspec-path: upstream/vid\n' >> "$T/s"; cat "$T/s" > .vid/tw/settings
sh "$GS" spec-export > "$T/out" 2>&1 || fail 'the export failed'
sp() { gh_wclear; RC=0; sh "$GS" spec-publish > "$T/out" 2>&1 || RC=$?; }
R="rule${TAB}pr${TAB}trailer${TAB}Closes #{issue}${TAB}CONTRIBUTING.md${TAB}Closes #N
rule${TAB}pr${TAB}trailer${TAB}Issue: #{issue}${TAB}CONTRIBUTING.md${TAB}Issue: #N
rule${TAB}commit${TAB}trailer${TAB}Closes #{issue}${TAB}CONTRIBUTING.md${TAB}Closes #N
rule${TAB}commit${TAB}trailer${TAB}Issue: #{issue}${TAB}CONTRIBUTING.md${TAB}Issue: #N"
# a pull request form holding a `---` line: the trailers after it are hidden, so the publish is refused and nothing written
printf '{vid-title}\n\n## Summary\n\n{vid-body}\n\n---\nThe toy team reviews every pull request.\n' > forms/pr.md; git add forms/pr.md; git commit -qm 'the pull request form'
pr_put "$S
form${TAB}pr${TAB}forms/pr.md
$R"; sp
[ "$RC" != 0 ] || fail 'a body whose trailers a --- line hides was posted'
[ ! -s "$FAKEGH/writes" ] || { cp "$FAKEGH/writes" "$T/out"; fail 'the refused publish wrote to GitHub'; }
grep -qF 'Issue: #' "$T/out" && grep -q -- '---' "$T/out" || fail 'the refusal does not name the trailer line and the --- line'
# a commit form holding a `---` line, the pull request in no form: the commit's trailers hidden, refused the same way
printf '{vid-title}\n\n{vid-body}\n\n---\nThe toy team signs every commit.\n' > forms/commit.md; git add forms/commit.md; git commit -qm 'the commit form'
pr_put "$S
form${TAB}commit${TAB}forms/commit.md
$R"; sp
[ "$RC" != 0 ] || fail "a commit message whose trailers a --- line hides was made"
[ ! -s "$FAKEGH/writes" ] || { cp "$FAKEGH/writes" "$T/out"; fail 'the refused publish wrote to GitHub (commit form)'; }
grep -q "commit's message" "$T/out" && grep -qF 'Issue: #' "$T/out" && grep -q -- '---' "$T/out" || fail 'the refusal does not name the commit, its trailer line and the --- line'
# no form: the trailer block git reads, in the body and in the commit
pr_put "$S
$R"; sp; [ "$RC" = 0 ] || fail "the publish exited $RC"
P=$(sed -n 's/^spec-published pr=\([0-9]*\) .*/\1/p' .vid/tw/log | tail -n 1); I=$(sed -n "s/^spec-ticket pr=$P issue=\([0-9]*\) .*/\1/p" .vid/tw/log | tail -n 1); [ -n "$I" ] || fail 'no publish ticket'
git interpret-trailers --parse < "$FAKEGH/prs/$P/body" > "$T/tp"; grep -qx "Issue: #$I" "$T/tp" || { cp "$FAKEGH/prs/$P/body" "$T/out"; fail "git reads no 'Issue: #$I' trailer in the pull request's body"; }
E12=$(awk '$1 == "export" { v = $2 } END { print substr(v, 1, 12) }' .vid/tw/log)
git --git-dir="$T/code.git" log -1 --format=%B "refs/heads/vid-spec/$E12" > "$T/cm"; git interpret-trailers --parse < "$T/cm" > "$T/tc"
grep -qx "Issue: #$I" "$T/tc" || { cp "$T/cm" "$T/out"; fail "git reads no 'Issue: #$I' trailer in the commit's message"; }
grep -q "^Closes #$I\$" "$FAKEGH/prs/$P/body" && grep -q "^Closes #$I\$" "$T/cm" || fail 'the Closes line left the body or the commit'
# a ticket left owed, its pull request's body on GitHub holding a `---` line: the call that would make it is refused, nothing written
mv "$T/bin/gh" "$T/bin/gh-fake"; printf '#!/bin/sh\nf="%s/fail-$1-$2"; if [ -f "$f" ]; then rm -f "$f"; echo "a 502" >&2; exit 1; fi\nexec "%s/bin/gh-fake" "$@"\n' "$T" "$T" > "$T/bin/gh"; chmod +x "$T/bin/gh"
echo 'A new line of the spec.' >> PRD.md; git commit -qam 'a new line'; git rev-parse HEAD > .vid/tw/applied; sh "$GS" spec-export > "$T/out" 2>&1 || fail 'the second export failed'
touch "$T/fail-issue-create"; sp; [ "$RC" != 0 ] || fail 'the scene is wrong: the ticket did not fail'
P2=$(sed -n 's/^spec-published pr=\([0-9]*\) .*/\1/p' .vid/tw/log | tail -n 1); [ "$P2" != "$P" ] && ! grep -q "^spec-ticket pr=$P2 " .vid/tw/log || fail 'the scene is wrong: no pull request left with its ticket owed'
printf 'The spec, as the team keeps it.\n\n---\nThe toy team reviews every pull request.\n' > "$FAKEGH/prs/$P2/body"
gh_wclear; sp; [ "$RC" != 0 ] || fail "the owed ticket's call went out with its trailers under a --- line"
[ ! -s "$FAKEGH/writes" ] && ! grep -q "^spec-ticket pr=$P2 " .vid/tw/log || { cp "$FAKEGH/writes" "$T/out"; fail "the refused owed ticket's call wrote"; }
grep -qF 'Issue: #' "$T/out" && grep -q -- '---' "$T/out" || fail "the owed ticket's refusal does not name the trailer line and the --- line"
exit 0
