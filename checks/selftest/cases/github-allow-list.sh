#!/bin/sh
# Purpose: selftest case — github.sh's allow-list and its login rule (v0.26.10.9 spec R19, R24; §5 github-allow-list; GM-4 K13: spec-stamp's read of the stamp file; PD §2.4: registry-sync's read of the registry issue's comments; READ-DELTA: the issues list since a time, under DELTAREAD, and look-read's comments since a time, under LOOKREAD; EC-8.4: gh pr merge, accept's on the hub alone; FP-P1 F-45: team-plan's four requests, under TPLAN alone).
# Read: every gh call in checks/github.sh goes through ghc, each one's subcommand is on the list (0.26.10.28.1, the first
# ticket mode's calls removed with it: gh auth status, repo view, label create, issue create|edit|view|list|comment|
# close, pr view|list|comment, repo create (v0.26.10.12.3 R2), api for milestones and an issue comment's edit
# (v0.26.10.12.3 fix 3: -X PATCH alone, the code repository's alone), and 0.26.10.28.7's share forms (api user, users/<WHO>,
# orgs/<SOWN>/memberships/<LOGIN>, repos/<SREPO>/collaborators/<WHO> and repos/<SREPO>/invitations), GM-2 T3's three (the read
# of an issue's id, repos/$REPO/issues/<n>; and, under FORMPOST, which the file sets empty first (as it does RECREAD and RR, record-read's), -X POST of one -F field to an
# issue's sub_issues, sub_issue_id, and to its dependencies/blocked_by, issue_id; BL2-3 §6: the same read and sub_issues POST for the parent's link, under PARENTPOST), and IR I1's record-read forms (GETs of the
# linked repository's pulls/<N>, pulls/<N>/files and contents/<path>?ref=<sha>); no other line calls gh; the file holds no
# `auth token` and no `--with-token`. Run: comment, label and close log only listed calls; with gh auth status failing,
# each of them stops after that one call; each of the ten removed subcommands is a usage error that calls no gh. Env: CHECKS.
# selftest-reads: the files checks/github.sh — the script it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "github-allow-list: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
GS=$CHECKS/github.sh
OK='auth status|repo view|repo create|label create|issue create|issue edit|issue view|issue list|issue comment|issue close|pr view|pr list|pr comment|api -X|api "repos/\$REPO/milestones"'
# 0.26.10.28.7 (R6): the share's own forms, exactly these (share-allow proves each is tied to its one target)
# GM-1 S6: round-read --bodies's one new call (GM-4 F3), a GET of an issue's sub-issues (next-read checks it is refused with any method but GET or a field)
OK="$OK"'|api "repos/\$REPO/issues/\$p/sub_issues"'
# GM-2 T3: the read of an issue's id, for the links of a first post in the form (its POSTs are api -X, checked below)
OK="$OK"'|api "repos/\$REPO/issues/\$b"|api "repos/\$REPO/issues/\$N"'
# BL2-3 §6: the same read of an issue's id, for the parent's link of an issue ViD made (its POST is api -X, under PARENTPOST, checked below)
OK="$OK"'|api "repos/\$REPO/issues/\$2"'
# IR I1: record-read's three GETs of the linked repository (github-record-read checks each is a read, with no method or field)
OK="$OK"'|api "repos/\$RR/pulls/\$N"|api "repos/\$RR/pulls/\$N/files"|api "repos/\$RR/contents/\$q\?ref=\$H"'
OK="$OK"'|api user|api "users/\$WHO"|api "orgs/\$SOWN/memberships/\$LOGIN"|api "repos/\$SREPO/collaborators/\$WHO"|api "repos/\$SREPO/invitations"'
# GM-4 K1: issue reopen, tw-reopen's; GM-4 K13: pr create, spec-publish's alone (its git data calls are api -X), under SPUB, which the file sets empty first
OK="$OK"'|issue reopen|pr create'
# FB-1 B1: pr close, spec-publish's alone, for an older folder pull request it replaces, under SPUB as pr create is
OK="$OK"'|pr close'
# FP-P1 F-42: pr edit, spec-publish's alone, a reused folder pull request given this publish's title and body, under SPUB as pr create is
OK="$OK"'|pr edit'
# GM-4 K13: spec-stamp's one read, a GET of the stamp file on the code repository's main, under STAMPREAD, which the file sets empty first
OK="$OK"'|api "repos/\$REPO/contents/\$SPF\?ref=\$SMN"'
# FB-3 B1: the publish's read of the folder's names and ids, a GET of a tree, under SPUB
OK="$OK"'|api "repos/\$REPO/git/trees/\$FT"|api "repos/\$REPO/git/trees/\$FT\?recursive=1"'
# FB-4 B1: and spec-folder's, under FOLDREAD, which the file sets empty first
# BL2-3 §4, §7: and the team's rules read's (rules-read, the round read's comparison), under RULEREAD, which the file sets empty first:
# main's whole tree, a file's contents at main's commit, the labels' names and main's branch rules, each a read
OK="$OK"'|api "repos/\$REPO/git/trees/\$RMN\?recursive=1"|api "repos/\$REPO/git/trees/\$_rm\?recursive=1"|api "repos/\$REPO/contents/\$RPE\?ref=\$RMN"|api "repos/\$REPO/rules/branches/main"|label list'
grep -q "^FOLDREAD=''" "$GS" && grep -q "^RULEREAD=''; RMN=''" "$GS" && grep -q '{ \[ "\${SPUB:-}" = yes \] || \[ "\${FOLDREAD:-}" = yes \] || \[ "\${RULEREAD:-}" = yes \]; } && \[ -z "\$_fl" \] && \[ -z "\$_in" \]' "$GS" || fail "a tree's read is not limited to spec-publish, spec-folder and the rules read, as a read alone"
grep -q "'label list') \[ \"\\\${RULEREAD:-}\" = yes \]" "$GS" && grep -q '"repos/\$REPO/rules/branches/main")' "$GS" && grep -q '\[ "\${RULEREAD:-}" = yes \] && \[ -z "\$_fl" \] && \[ -z "\$_in" \] && { \[ -z "\$_m" \] || \[ "\$_m" = GET \]; } || gref "gh api on main.s branch rules' "$GS" || fail "the labels' and branch rules' reads are not limited to the rules read, under RULEREAD"
# FB-3 A2, A1.4: one graphql query, results-fetch's and closing-prs', under RESREAD, which the file sets empty first
OK="$OK"'|api graphql'
grep -q "^RESREAD=''" "$GS" && grep -q '\[ "\${RESREAD:-}" = yes \] && \[ -z "\$_m\$_fv\$_in" \] && \[ "\$_fn" = 1 \]' "$GS" || fail 'gh api graphql is not limited to one query, under RESREAD'
# FB-3 A1.4: pr-files' read of a pull request's files, under PRREAD, which the file sets empty first
OK="$OK"'|api "repos/\$REPO/pulls/\$1/files\?per_page=100"'
# EW-4.1 (ENGINEERS-WATCH): the watch read's GET of the watch label's open issues and of a log's comments, under WATCHREAD, which the file sets empty first
OK="$OK"'|api "repos/\$REPO/issues\?labels=\$\(wenc\)&state=open&per_page=100"|api "repos/\$REPO/issues/\$n/comments"'
grep -q "^WATCHREAD=''" "$GS" && grep -q '\[ "\${WATCHREAD:-}" = yes \] && \[ "\$_p" = "repos/\$REPO/issues?labels=\$(wenc)&state=open&per_page=100" \]' "$GS" || fail 'the watch issues are not read under WATCHREAD alone, by their one path'
# CALL-COST §5.4 (part 8): the change probe's GET of the newest updated issue or pull request, under PROBEREAD, which the file sets empty first
# and, held by spcall to the home alone (spc-allow-list), the same GET of the spec's home
OK="$OK"'|api "repos/\$REPO/issues\?\$PROBEQ"|api "repos/\$HM/issues\?\$PROBEQ"'
grep -q "^PROBEREAD=''" "$GS" && grep -q '\[ "\${PROBEREAD:-}" = yes \] && \[ "\$_p" = "repos/\$REPO/issues?\$PROBEQ" \]' "$GS" && grep -q "^PROBEQ='state=all&sort=updated&direction=desc&per_page=1'$" "$GS" || fail 'the change probe is not read under PROBEREAD alone, by its one path'
# READ-DELTA: the read of what changed, the round's and the look's (look-read, DEC-2: the same path, with the texts), the GET of the items updated since a time, under DELTAREAD alone, which the file sets empty first
OK="$OK"'|api "repos/\$REPO/issues\?state=all&sort=updated&direction=desc&since=\$(_se|1)&per_page=100"'
grep -q "^PROBEREAD=''; DELTAREAD=''" "$GS" && grep -q '\[ "\${DELTAREAD:-}" = yes \] && case \$_p in "repos/\$REPO/issues?state=all&sort=updated&direction=desc&since="' "$GS" && [ "$(grep -v '^[[:space:]]*#' "$GS" | grep -c 'DELTAREAD=yes')" = 2 ] || fail 'the read of what changed is not read under DELTAREAD alone, by its one path'
for a in '$_se' '$1'; do [ "$(grep -v '^[[:space:]]*#' "$GS" | grep -cF 'DELTAREAD=yes; ghc api "repos/$REPO/issues?state=all&sort=updated&direction=desc&since='"$a"'&per_page=100" --paginate --jq ')" = 1 ] || fail "the read of what changed since $a, the round's or the look's, is not that one path, once"; done
[ "$(grep -v '^[[:space:]]*#' "$GS" | grep 'DELTAREAD=yes' | grep -c "DELTAREAD='';")" = 2 ] || fail 'DELTAREAD is left on after a read'
# DEC-2: look-read's GET of the comments updated since a time, under LOOKREAD, which the file sets empty first: one call, a GET with no field
OK="$OK"'|api "repos/\$REPO/issues/comments\?since=\$1&per_page=100"'
grep -q "^LOOKREAD=''" "$GS" && grep -q '\[ "\${LOOKREAD:-}" = yes \] && \[ -z "\$_fl" \] && \[ -z "\$_in" \] && { \[ -z "\$_m" \] || \[ "\$_m" = GET \]; } || gref' "$GS" && [ "$(grep -v '^[[:space:]]*#' "$GS" | grep -c 'LOOKREAD=yes')" = 1 ] &&
  [ "$(grep -v '^[[:space:]]*#' "$GS" | grep -cF 'LOOKREAD=yes; ghc api "repos/$REPO/issues/comments?since=$1&per_page=100" --paginate --jq ')" = 1 ] && grep 'LOOKREAD=yes' "$GS" | grep -q "LOOKREAD='';" || fail "the repository's comments are not read under LOOKREAD alone, by look-read's one GET"
# RECORDS-REPO R1: records-place's GET of the spec repository's collaborators, under COLREAD, which the file sets empty first
OK="$OK"'|api "repos/\$SPEC/collaborators\?per_page=100"'
grep -q "COLREAD=''; OTHR=''" "$GS" && grep -q '\[ "\${COLREAD:-}" = yes \] && \[ -n "\${SPEC:-}" \] && \[ -z "\$_fl" \] && \[ -z "\$_in" \] && { \[ -z "\$_m" \] || \[ "\$_m" = GET \]; } || gref' "$GS" || fail "the spec repository's collaborators are not read under COLREAD alone, by a GET"
grep -q "^PRREAD=''" "$GS" && grep -q '\[ "\${PRREAD:-}" = yes \] && \[ -z "\$_fl" \]' "$GS" || fail "a pull request's files are not limited to pr-files' read"
grep -q "^STAMPREAD=''; SPF=''; SMN=''" "$GS" || fail 'STAMPREAD is not set empty before any call'
# PD §2.4: registry-sync's read of the registry issue's comments, whole (--paginate), a GET with no field, under REGREAD, which the file sets empty first
OK="$OK"'|api "repos/\$REPO/issues/\$RN/comments"'
grep -q "^REGREAD=''" "$GS" && grep -q '\[ "\${REGREAD:-}" = yes \] && \[ -z "\$_fl" \] && \[ -z "\$_in" \] && { \[ -z "\$_m" \] || \[ "\$_m" = GET \]; }' "$GS" || fail "an issue's comments are not limited to registry-sync's read, a GET, under REGREAD set empty first"
# FP-P3 R4: the round read's page read of an item's comments at the list's cap, whole (--paginate), a GET with no field, under PAGEREAD, which the file sets empty first
OK="$OK"'|api "repos/\$REPO/issues/\$AN/comments"'
grep -q "^PAGEREAD=''" "$GS" && grep -q '\[ "\${PAGEREAD:-}" = yes \] && \[ -z "\$_fl" \] && \[ -z "\$_in" \] && { \[ -z "\$_m" \] || \[ "\$_m" = GET \]; }' "$GS" || fail "an issue's comments are not limited to the round read's page read, a GET, under PAGEREAD set empty first"
grep -q '"repos/\$REPO/contents/"\*) _q=' "$GS" && grep -q 'if \[ "\${RULEREAD:-}" = yes \]; then \[ -n "\$RMN" \] && \[ "\$_p" = "repos/\$REPO/contents/\$_q?ref=\$RMN" \]' "$GS" && grep -q 'else \[ "\${STAMPREAD:-}" = yes \]' "$GS" || fail "the code repository's contents are not limited to spec-stamp's read and the rules read's GET at main's commit"
grep -q "^REPO=''; SHARE=''; .*SPUB=''" "$GS" || fail 'SPUB is not set empty before any call'
# EC-6.3 (ECOSYSTEM): the hub's two listing GETs and the read of a hub pull request's comments, each under its switch, which the file
# sets empty first; every call naming the hub goes to the hub's own allow-list (hubok), which refuses all but its subcommands' forms
OK="$OK"'|api "repos/\$HUB/commits/main"|api "repos/\$HUB/pulls\?state=open&per_page=100"|api "repos/\$HUB/issues/\$1/comments"'
grep -q "^HUBLIST=''; HUBFETCH=''; HUBREAD=''; HUBPOST=''; ECOPUB=''; ECOACC=''" "$GS" && grep -q 'if hubcall "\$@"; then hubok "\$@"; else' "$GS" || fail "the hub's calls are not limited to its own allow-list, under switches set empty first"
# EC-8.4: gh pr merge, accept's merge on the hub alone (hub-merge), inside the hub's allow-list under ECOACC
OK="$OK"'|pr merge'
grep -q "'pr merge') \[ \"\${ECOACC:-}\" = yes \]" "$GS" && ! grep -v '^[[:space:]]*#' "$GS" | grep 'ghc pr merge' | grep -qv -- '--repo "\$HUB" --merge --match-head-commit' || fail 'gh pr merge is not limited to the hub, under ECOACC, at a head'
# FP-P1 F-44: the read's pull requests asking the owner's review, one pr list call, allowed on the code repository alone
grep -q "'pr list') case \" \$\* \" in \*' review-requested:@me '\*) \[ -n \"\$REPO\" \] && \[ \"\${3:-}\" = -R \] && \[ \"\${4:-}\" = \"\$REPO\" \] || gref" "$GS" &&
  [ "$(grep -v '^[[:space:]]*#' "$GS" | grep -c 'ghc pr list .*review-requested:@me')" = 1 ] && grep -q "ghc pr list -R \"\$REPO\" --state open --search 'review-requested:@me' " "$GS" || fail "the review read is not one pr list call allowed on the code repository alone"
grep -q "'pr create') \[ \"\${SPUB:-}\" = yes \] || gref" "$GS" || fail 'gh pr create is not limited to spec-publish'
# FP-P1 F-45 (§14 design 4): team-plan's requests, under TPLAN, which the file sets empty first: the GET of heads/vid-plan, POSTs of
# git/trees and git/commits, a POST of git/refs whose body names refs/heads/vid-plan alone and an unforced PATCH of heads/vid-plan; each
# allowed under TPLAN alone, and a PATCH of another ref, a ref POST of another name, a forced PATCH and a blob, refused. ghc run alone
OK="$OK"'|api "repos/\$REPO/git/ref/heads/vid-plan"'
grep -q "^REPO=''; SHARE=''; .*TPLAN=''" "$GS" || fail 'TPLAN is not set empty before any call'
{ sed -n '/^gref() {/p' "$GS"; sed -n '/^ghc() {/,/^}/p' "$GS"; } > "$T/ghc.sh"; mkdir -p "$T/sb"; printf '#!/bin/sh\nexit 0\n' > "$T/sb/gh"; chmod +x "$T/sb/gh"
X40=0123456789abcdef0123456789abcdef01234567
printf '{"ref":"refs/heads/vid-plan","sha":"%s"}\n' "$X40" > "$T/rok"; printf '{"ref":"refs/heads/main","sha":"%s"}\n' "$X40" > "$T/rmain"
printf '{"sha":"%s","force":false}\n' "$X40" > "$T/pok"; printf '{"sha":"%s","force":true}\n' "$X40" > "$T/pforce"; printf '{"tree":[]}\n' > "$T/tj"
# tpg <switches> <gh api arguments, a space apart>: 0 when ghc lets the call through
tpg() { _sw=$1; shift; ( PATH="$T/sb:$PATH"; REPO=owner/code; SHARE=''; RECREAD=''; SPUB=''; TPLAN=''; eval "$_sw"; . "$T/ghc.sh"; IFS=' '; set -- api $*; ghc "$@" ) > /dev/null 2>&1; }
for x in "repos/owner/code/git/ref/heads/vid-plan --jq .object.sha" "-X POST repos/owner/code/git/trees --input $T/tj --jq .sha" "-X POST repos/owner/code/git/commits --input $T/tj --jq .sha" \
  "-X POST repos/owner/code/git/refs --input $T/rok --jq .ref" "-X PATCH repos/owner/code/git/refs/heads/vid-plan --input $T/pok --jq .ref"; do
  tpg TPLAN=yes "$x" || fail "team-plan's request was refused: gh api $x"; done
for x in "repos/owner/code/git/ref/heads/vid-plan --jq .object.sha" "-X PATCH repos/owner/code/git/refs/heads/vid-plan --input $T/pok --jq .ref"; do
  if tpg : "$x"; then fail "team-plan's request was let through outside team-plan: gh api $x"; fi
  if tpg SPUB=yes "$x"; then fail "team-plan's request was let through in spec-publish: gh api $x"; fi; done
for x in "-X PATCH repos/owner/code/git/refs/heads/main --input $T/pok --jq .ref" "-X POST repos/owner/code/git/refs --input $T/rmain --jq .ref" \
  "-X PATCH repos/owner/code/git/refs/heads/vid-plan --input $T/pforce --jq .ref" "-X POST repos/owner/code/git/blobs --input $T/tj --jq .sha" \
  "repos/owner/code/git/ref/heads/main --jq .object.sha" "-X DELETE repos/owner/code/git/refs/heads/vid-plan"; do
  if tpg TPLAN=yes "$x"; then fail "team-plan was let through: gh api $x"; fi; done
grep -q "'pr close') \[ \"\${SPUB:-}\" = yes \] || gref" "$GS" || fail 'gh pr close is not limited to spec-publish'
grep -q "'pr edit') \[ \"\${SPUB:-}\" = yes \] || gref" "$GS" || fail 'gh pr edit is not limited to spec-publish'
grep -v '^[[:space:]]*#' "$GS" | grep -oE 'ghc [a-z"-][^ ]* [^ ]*' | sed 's/^ghc //' | awk '{ print $1 " " $2 }' | sort -u > "$T/calls"
[ -s "$T/calls" ] || fail 'no ghc call found — the case reads nothing'
while IFS= read -r c; do printf '%s\n' "$c" | grep -qxE "$OK" || fail "a gh call off the list: ghc $c"; done < "$T/calls"
grep -v '^[[:space:]]*#' "$GS" | grep -nE '(^|[;&|(]|\$\()[[:space:]]*gh[[:space:]]' > "$T/raw" || true
[ "$(grep -c . "$T/raw")" = 1 ] && grep -q 'gh "\$@"' "$T/raw" || { cat "$T/raw" >&2; fail 'gh is called outside ghc'; }
# the issue comment's edit (fix 3): only repos/$REPO/issues/comments/<digits>, only with -X PATCH, called only so
grep -q '"repos/\$REPO/issues/comments/"\[0-9\]\*) case "\${_p##\*/}" in \*\[!0-9\]\*) gref' "$GS" && grep -q '\[ "\$_m" = PATCH \] || gref' "$GS" || fail 'the issue comment edit is not limited to -X PATCH on the code repository'
[ "$(grep -v '^[[:space:]]*#' "$GS" | grep -c 'issues/comments/\$')" = 1 ] && grep -q 'ghc api -X PATCH "repos/\$REPO/issues/comments/\$c" -F ' "$GS" || fail 'an issue comment is reached other than by its edit'
# GM-2 T3: the form post's two links, each -X POST of its one -F field, only under FORMPOST, which no environment sets
grep -q "^REPO=''; SHARE=''; .*FORMPOST=''" "$GS" || fail 'FORMPOST is not set empty before any call'
# IR I1: nor record-read's mode and repository, RECREAD and RR, set empty on the same line
grep "^REPO=''; SHARE=''; " "$GS" | grep -q " RECREAD='';" && grep "^REPO=''; SHARE=''; " "$GS" | grep -q " RR=''" || fail 'RECREAD or RR is not set empty before any call'
[ "$(grep -v '^[[:space:]]*#' "$GS" | grep -c 'FORMPOST=yes ghc api -X POST "repos/\$REPO/issues/\$[A-Za-z]*/sub_issues" -F "sub_issue_id=\$ID"')" = 1 ] || fail 'the sub-issue link is not one -X POST of -F sub_issue_id under FORMPOST'
[ "$(grep -v '^[[:space:]]*#' "$GS" | grep -c 'FORMPOST=yes ghc api -X POST "repos/\$REPO/issues/\$[A-Za-z]*/dependencies/blocked_by" -F "issue_id=\$[A-Za-z]*"')" = 2 ] || fail 'the blocked-by links are not -X POST of -F issue_id under FORMPOST'
# BL2-3 §6: the parent's link, one -X POST of -F sub_issue_id under PARENTPOST, which the file sets empty first
grep -q "^PKIND=''; PARENTPOST=''" "$GS" || fail 'PARENTPOST is not set empty before any call'
[ "$(grep -v '^[[:space:]]*#' "$GS" | grep -c 'PARENTPOST=yes ghc api -X POST "repos/\$REPO/issues/\$[A-Za-z_]*/sub_issues" -F "sub_issue_id=\$[A-Za-z_]*"')" = 1 ] || fail "the parent's link is not one -X POST of -F sub_issue_id under PARENTPOST"
[ "$(grep -v '^[[:space:]]*#' "$GS" | grep -c 'sub_issues"* -F\|blocked_by"* -F')" = "$(grep -v '^[[:space:]]*#' "$GS" | grep -c '\(FORMPOST\|PARENTPOST\)=yes ghc api -X POST')" ] || fail 'a link is posted outside FORMPOST and PARENTPOST'
grep -q 'auth token' "$GS" && fail 'the file holds "auth token"'
grep -q -- '--with-token' "$GS" && fail 'the file holds "--with-token"'
# a run logs only listed calls
gh_vid "$T/vid"; V=$(pwd -P); printf 'x\n' > "$T/f"
mkdir -p "$T/gh/issues/1/comments"; echo OPEN > "$T/gh/issues/1/state"
sh checks/github.sh comment 1 --body-file "$T/f" > "$T/out" 2>&1 || fail 'comment failed'
# R12-l: the words of a comment given on standard input reach it, though gh is given none under its time limit; no words, nothing posted
nc() { ls "$FAKEGH/issues/1/comments" | grep -c .; }; n0=$(nc)
printf 'words on standard input\n' > "$T/si"; sh checks/github.sh comment 1 --body-file /dev/stdin < "$T/si" > "$T/out" 2>&1 && grep -qx 'words on standard input' "$FAKEGH/issues/1/comments/$(ls "$FAKEGH/issues/1/comments" | sort -n | tail -n 1)" || fail 'a comment from standard input was not posted with its words'
! sh checks/github.sh comment 1 --body-file /dev/stdin < /dev/null > "$T/out" 2>&1 && [ "$(nc)" = $((n0 + 1)) ] && grep -q 'holds no words' "$T/out" || fail 'a comment with no words was not refused'
sh checks/github.sh label 1 --add ready > "$T/out" 2>&1 || fail 'label failed'
sh checks/github.sh close 1 > "$T/out" 2>&1 || fail 'close failed'
LOK='auth status|repo view|label create|issue create|issue edit|issue view|issue list|issue comment|issue close|pr view|pr list|pr comment|api repos/owner/code/milestones|api -X'
awk '{ print $2 " " $3 }' "$T/gh/log" | sort -u | while IFS= read -r c; do printf '%s\n' "$c" | grep -qxE "$LOK" || { echo "$c"; exit 1; }; done > "$T/out" || fail "a logged call off the list: $(cat "$T/out")"
# a failing login stops every subcommand after its one call
touch "$T/gh/auth-fail"
stops() { _d=$1; shift; _n=$(wc -l < "$T/gh/log"); if ( cd "$_d" && sh "$GS" "$@" ) > "$T/out" 2>&1; then fail "$* ran with a failing login"; fi
  [ "$(sed -n "$((_n + 1)),\$p" "$T/gh/log" | paste -sd '|' -)" = 'gh auth status' ] || fail "$* called more than gh auth status: $(sed -n "$((_n + 1)),\$p" "$T/gh/log" | paste -sd '|' -)"; }
stops "$V" comment 1 --body-file "$T/f"; stops "$V" label 1 --add ready; stops "$V" close 1; stops "$V" close --milestone 1 --commit abc
rm -f "$T/gh/auth-fail"
# the first ticket mode's subcommands are gone: a usage error, no gh call
for a in publish pull run-full session clone next-ticket claim push review merge; do
  _n=$(wc -l < "$T/gh/log"); _st=0; ( cd "$V" && sh "$GS" "$a" ) > "$T/out" 2>&1 || _st=$?
  [ "$_st" = 2 ] && grep -q '^ViD github: usage' "$T/out" || fail "the removed subcommand $a is not a usage error (exit $_st)"
  [ "$(wc -l < "$T/gh/log")" = "$_n" ] || fail "the removed subcommand $a called gh"
done
exit 0
