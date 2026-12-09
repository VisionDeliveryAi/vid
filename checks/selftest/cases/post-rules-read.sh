#!/bin/sh
# Purpose: selftest case — the team's rules read (BL2-3 §4). On GitHub manual's toy with `layout: one`, the team's main holds a
# contributing guide in two places, a pull request template, two issue templates (one over 256 KB), a workflow, the spec folder's
# README, a check script and files that are none of these. `github.sh rules-read scripts/check-pr.sh` copies each candidate and the
# script whole into .vid/tw/rules-src/ at their paths, with the labels and the branch rules, prints each with its blob id and the large
# one left out, makes one tree GET, reads each file at main's commit and writes nothing to GitHub. With a record of those sources it says
# rules-same (a five-field trailer rule added: also rules-trailer, naming it); a source changed, a source gone and a candidate new on main are each named by rules-differ, a file of no rule is not;
# the round read's failed checks are printed. Past 30 files the rest are left out, each named; a path not in the tree, a contents read
# or a labels read that fails refuses and leaves the copy as it was; branch rules GitHub refuses are said unread; another mode is
# refused. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "post-rules-read: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
mn_project "$T/p"
sed 's/^layout: separate$/layout: one/' .vid/tw/settings > "$T/st"; printf 'spec-path: upstream/vid\n' >> "$T/st"; cp "$T/st" .vid/tw/settings
{ printf 'mode: tickets\nplan: required\nrun: waiting\n\n## The plan\n\n```vid-plan\n'; cat "$T/plan.blk"; printf '```\n'; } > .vid/RUN-STATE.md
printf 'setup-answered key=github-mode value="manual" words="the toy, manual" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
mkdir -p .vid/tw/out .vid/decide .vid/next; : > .vid/tw/handed; : > .vid/tw/log
awk 'BEGIN { for (i = 0; i < 5000; i++) print "A line of the long template, sixty bytes or so, to pass the size." }' > "$T/huge"
TD=docs   # the team's docs folder, named once (no shipped path points into ViD's own docs)
tk_dev 'the team files' CONTRIBUTING.md '# Contributing

Every pull request has a Summary section.' $TD/Contributing.md 'Titles start with feat: or fix:.' \
  .github/PULL_REQUEST_TEMPLATE.md '## Summary

## Risk' .github/ISSUE_TEMPLATE/feature.md '## Problem' .github/workflows/ci.yml 'run: sh scripts/check-pr.sh' \
  upstream/vid/README.md 'The spec lives here.' scripts/check-pr.sh 'grep -q "^## Summary" "$1"' app.txt 'the app' \
  src/CONTRIBUTING.md 'not the guide' $TD/guide.md 'not a rule' .github/workflows/sub/x.yml 'not a workflow of the folder' \
  .github/ISSUE_TEMPLATE/huge.md "$(cat "$T/huge")"
mkdir -p "$FAKEGH/labels"; : > "$FAKEGH/labels/bug"; : > "$FAKEGH/labels/enhancement"; printf '[{"type":"pull_request"}]\n' > "$FAKEGH/branch-rules"
gh_wclear; : > "$FAKEGH/log"
M=$(git -C "$T/code.git" rev-parse main); id() { git -C "$T/code.git" rev-parse "main:$1"; }
rr() { RC=0; sh "$CHECKS/github.sh" rules-read "$@" > "$T/out" 2>&1 || RC=$?; }
snap() { if [ -d .vid/tw/rules-src ]; then ( cd .vid/tw/rules-src && find . -type f | LC_ALL=C sort | while read -r f; do cksum "$f"; done ); fi; }
SRC="CONTRIBUTING.md $TD/Contributing.md .github/PULL_REQUEST_TEMPLATE.md .github/ISSUE_TEMPLATE/feature.md .github/workflows/ci.yml upstream/vid/README.md scripts/check-pr.sh"
rr scripts/check-pr.sh; [ "$RC" = 0 ] || fail "the first read exited $RC"
for p in $(printf '%s\n' $SRC); do grep -qx "rules-src${TB}$p${TB}$(id "$p")" "$T/out" || fail "$p is not printed with its blob id"
  git -C "$T/code.git" show "main:$p" > "$T/want"; cmp -s "$T/want" ".vid/tw/rules-src/$p" || fail "$p is not copied whole"
  [ "$(git hash-object ".vid/tw/rules-src/$p")" = "$(id "$p")" ] || fail "$p's copy does not hash to its blob id"; done
for p in app.txt src/CONTRIBUTING.md $TD/guide.md .github/workflows/sub/x.yml; do [ ! -e ".vid/tw/rules-src/$p" ] && ! grep -q "$TB$p$TB" "$T/out" || fail "$p, no candidate, was read"; done
grep -qx "rules-left${TB}.github/ISSUE_TEMPLATE/huge.md${TB}larger than 256 KB" "$T/out" && [ ! -e .vid/tw/rules-src/.github/ISSUE_TEMPLATE/huge.md ] || fail 'the large template is not left out and named'
[ "$(grep -c "^rules-src$TB" "$T/out")" = 7 ] || fail 'not seven files read'
[ "$(cat .vid/tw/rules-src/@labels)" = "$(printf 'bug\nenhancement')" ] || fail 'the labels are not kept'; cmp -s "$FAKEGH/branch-rules" .vid/tw/rules-src/@branch-rules || fail 'the branch rules are not kept'
! grep -q '^rules-same\|^rules-differ' "$T/out" || fail 'with no record, a comparison is printed'
[ ! -s "$FAKEGH/writes" ] || fail "the read wrote to GitHub: $(cat "$FAKEGH/writes")"; ! grep -q ' -X \| -f \| -F \| --input ' "$FAKEGH/log" || fail 'a call of the read is no GET'
[ "$(grep -c 'git/trees/' "$FAKEGH/log")" = 1 ] || fail 'not one tree GET'; ! grep 'contents/' "$FAKEGH/log" | grep -qv "?ref=$M" || fail "a file is read at another commit than main's"
# a record of those sources: the same; then a source changed, one gone and a candidate new, each named, a file of no rule not
awk -F'\t' '$1 == "rules-src" { print "source\t" $2 "\t" $3 }' "$T/out" > .vid/tw/post-rules; printf '# a comment\nrule\tpr\tsection\tSummary\tCONTRIBUTING.md\n' >> .vid/tw/post-rules
rr scripts/check-pr.sh; [ "$RC" = 0 ] && grep -qx 'rules-same' "$T/out" || fail 'with the sources unchanged, rules-same is not printed'
# a trailer rule the publish would refuse (recorded without the team's line) is named, the sources unchanged
cp .vid/tw/post-rules "$T/rec0"; printf 'rule\tpr\ttrailer\tIssue: {issue}\tCONTRIBUTING.md\n' >> .vid/tw/post-rules
rr scripts/check-pr.sh; [ "$RC" = 0 ] && grep -qx 'rules-same' "$T/out" && grep "^rules-trailer${TB}" "$T/out" | grep -qF 'Issue: {issue}' || fail 'a trailer rule the publish refuses is not named by rules-trailer'
cp "$T/rec0" .vid/tw/post-rules; rr scripts/check-pr.sh; ! grep -q '^rules-trailer' "$T/out" || fail 'rules-trailer is printed with no trailer rule'
( cd "$T/dev" && printf 'changed\n' >> CONTRIBUTING.md && git rm -q .github/ISSUE_TEMPLATE/feature.md && mkdir -p .github/PULL_REQUEST_TEMPLATE && printf 'x\n' > .github/PULL_REQUEST_TEMPLATE/second.md && printf 'y\n' >> app.txt && git add -A && g commit -qm 'the team changes its files' && git push -q origin main 2>/dev/null )
rr scripts/check-pr.sh; [ "$RC" = 0 ] || fail "the read after the change exited $RC"
grep -qx "rules-differ${TB}.github/ISSUE_TEMPLATE/feature.md${TB}.github/PULL_REQUEST_TEMPLATE/second.md${TB}CONTRIBUTING.md" "$T/out" || fail 'the change, the gone source and the new candidate are not each named, alone'
printf 'rules-check-failed\t#9\tlint\tsummary check\n' > "$T/rl"; mkdir -p .vid/round; cp "$T/rl" .vid/round/rules
rr scripts/check-pr.sh; tail -n 1 "$T/out" | grep -qx "rules-check-failed${TB}#9${TB}lint${TB}summary check" || fail "the read's failed checks are not printed last"
# refusals, the copy as it was: a path not in the tree, a contents read and a labels read that fail
S0=$(snap); rr scripts/none.sh; [ "$RC" = 1 ] && grep -q 'scripts/none.sh is no file' "$T/out" && [ "$(snap)" = "$S0" ] || fail 'a path not in the tree is not refused, or the copy changed'
mkdir -p "$T/wh"; printf '#!/bin/sh\nfor a; do case $a in */contents/CONTRIBUTING.md*) echo "HTTP 502: the read the case makes fail" >&2; exit 1 ;; esac; done\nexec "%s" "$@"\n' "$T/bin/gh" > "$T/wh/gh"; chmod +x "$T/wh/gh"
OP=$PATH; PATH="$T/wh:$PATH"; rr; PATH=$OP; [ "$RC" = 1 ] && grep -q 'CONTRIBUTING.md could not be read.*HTTP 502' "$T/out" && [ "$(snap)" = "$S0" ] || fail 'a failed contents read is not refused, or the copy changed'
echo 'HTTP 403: no labels for you' > "$FAKEGH/label-list-fail"; rr; rm "$FAKEGH/label-list-fail"; [ "$RC" = 1 ] && grep -q 'labels could not be read.*HTTP 403' "$T/out" && [ "$(snap)" = "$S0" ] || fail 'a failed labels read is not refused, or the copy changed'
echo 'HTTP 403: Resource not accessible by integration' > "$FAKEGH/branch-rules-refuse"; rr; rm "$FAKEGH/branch-rules-refuse"
[ "$RC" = 0 ] && grep -qx "rules-src${TB}@branch-rules${TB}unread" "$T/out" && grep -q '^unread .*HTTP 403' .vid/tw/rules-src/@branch-rules || fail 'branch rules GitHub refuses are not said unread'
# past 30 files: the rest left out, each named; every candidate copied or named
( cd "$T/dev" && i=1 && while [ $i -le 30 ]; do printf 'form %s\n' $i > ".github/ISSUE_TEMPLATE/t$(printf %02d $i).md"; i=$((i + 1)); done && git add -A && g commit -qm 'thirty forms' && git push -q origin main 2>/dev/null )
rr scripts/check-pr.sh; [ "$RC" = 0 ] || fail "the read of many files exited $RC"
git -C "$T/code.git" ls-tree -r --name-only main | awk 'tolower($0) ~ /^(\.github\/|docs\/)?(contributing|pull_request_template)[^\/]*$|^\.github\/(pull_request_template|issue_template|workflows)\/[^\/]+$|^upstream\/vid\/readme/' > "$T/cand"
[ "$(grep -c . "$T/cand")" = 37 ] || fail "the fixture: $(grep -c . "$T/cand") candidates"
[ "$(grep -c "^rules-src$TB" "$T/out")" = 30 ] && [ "$(grep -c "^rules-left$TB.*${TB}past the 30 files a read takes$" "$T/out")" = 7 ] || fail 'past 30 files, the rest are not left out and named'
while read -r p; do grep -q "^rules-[sl][re][cf]t*$TB$p$TB" "$T/out" || fail "$p is neither copied nor named"; done < "$T/cand"
# another mode refused, nothing written
printf 'setup-answered key=github-mode value="auto" words="the toy, auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup; S0=$(snap); : > "$FAKEGH/log"
rr; [ "$RC" = 1 ] && grep -q 'GitHub manual alone' "$T/out" && [ "$(snap)" = "$S0" ] && [ ! -s "$FAKEGH/log" ] || fail 'rules-read in GitHub auto is not refused before any call'
echo 'post-rules-read: ok'
