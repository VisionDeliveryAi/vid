#!/bin/sh
# Purpose: selftest case — the one gate for a call to the spec's own repositories (SPEC-ON-GITHUB part 2, R1). ghc, lc, spcall and spq, read out of
# github.sh and run against a gh that only logs: with SPC=<owner/name> set, the calls spcall lists pass for that repository alone; the same call for
# another repository, by -R, by an address in place of a number, by a head of another owner, by a query's second field, a field that leads out of the
# repository, a variable, a mutation or a second query, is refused before gh runs, and so is every call of today's list that spcall does not name.
# With SPC empty the list is today's (github-allow-list, share-allow). SPC never comes from the environment. Env: CHECKS.
# selftest-reads: the files checks/github.sh — the script it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "spc-allow-list: $*" >&2; exit 1; }
GS=$CHECKS/github.sh
{ echo 'gref() { echo "refused: $*" >&2; exit 1; }'; sed -n '/^lc() {/p' "$GS" | head -n 1; sed -n '/^spcall() {/,/^}\{0,1\}.*; }$/p' "$GS" | sed '/^# spq/,$d'; sed -n '/^spq() {/,/"\$1"; }$/p' "$GS"; sed -n '/^ghc() {/,/^}/p' "$GS"; } > "$T/ghc.sh"
for f in lc spcall spq ghc; do grep -q "^$f() {" "$T/ghc.sh" || fail "$f could not be read from github.sh"; done
sh -n "$T/ghc.sh" || fail 'the functions read do not parse'
mkdir "$T/bin"; printf '#!/bin/sh\necho "gh $*" >> "%s/log"\n' "$T" > "$T/bin/gh"; chmod +x "$T/bin/gh"; PATH="$T/bin:$PATH"
call() { ( . "$T/ghc.sh"; HM=${HM:-}; REPO=owner/code; HUB=''; hubcall() { return 1; }; SPUB=yes; TPLAN=yes; SHARE=''; RECREAD=''; SPC=${S-ann/look}; ghc "$@" ) > "$T/said" 2>&1; }
no() { : > "$T/log"; if call "$@"; then fail "allowed: gh $*"; fi; [ ! -s "$T/log" ] || fail "a refused call reached gh: gh $*"; grep -q '^refused: ' "$T/said" || fail "not refused in words: gh $*: $(cat "$T/said")"; }
ok() { : > "$T/log"; call "$@" || fail "refused: gh $*: $(cat "$T/said")"; [ -s "$T/log" ] || fail "an allowed call did not reach gh: gh $*"; }
echo x > "$T/b"
ok repo view ann/look --json isPrivate,url --jq .url; ok repo view Ann/Look; ok auth status
ok pr create -R ann/look --head review/1 --base main --title t --body-file "$T/b"; ok pr edit 3 -R ann/look --title t --body-file "$T/b"
ok pr view 3 --repo ann/look --json state --jq .state; ok pr comment 3 -R ann/look --body-file "$T/b"; ok pr close 3 -R ann/look
ok issue comment 4 -R ann/look --body-file "$T/b"; ok issue close 4 -R ann/look
ok api -X POST repos/ann/look/pulls/3/comments/77/replies --input "$T/b"; ok api -X POST repos/ann/look/pulls/3/comments/77/replies --input "$T/b" --jq .html_url
# the change probe's GET, under its switch alone, by its one path
PROBEQ='state=all&per_page=1'; no api "repos/ann/look/issues?$PROBEQ" --jq .; PROBEREAD=yes; ok api "repos/ann/look/issues?$PROBEQ" --jq .; no api "repos/owner/code/issues?$PROBEQ" --jq .; no api "repos/ann/look/issues?$PROBEQ" -X POST; no api "repos/ann/look/issues?state=all" --jq .; unset PROBEREAD PROBEQ
# another repository, in every way a call can name one
no repo view owner/code; no repo view; no repo view ann/look owner/code; no repo view ann/look -R owner/code; no repo view https://github.com/owner/code
no pr create -R owner/code --head a --base main --title t --body-file "$T/b"; no pr create --head a --base main --title t --body-file "$T/b"; no pr create -R ann/look --head bob:a --base main --title t --body-file "$T/b"
for c in 'pr view' 'pr edit' 'pr comment' 'pr close' 'issue comment' 'issue close'; do IFS=' '; set -- $c; unset IFS
  no "$@" 3 -R owner/code; no "$@" 3; no "$@" https://github.com/owner/code/pull/3 -R ann/look; no "$@" 3 -R ann/look -R owner/code; no "$@" 3 -R ann/look --repo=owner/code; no "$@" 3 -Rowner/code; no "$@" 3 4 -R ann/look; no "$@" 3 -R; done
no api -X POST repos/owner/code/pulls/3/comments/77/replies --input "$T/b"; no api -X POST repos/ann/look/pulls/3/comments/../../../owner/code/77/replies --input "$T/b"
no api -X POST repos/ann/look/pulls/3/comments/77/x/comments/8/replies --input "$T/b"; no api -X POST repos/ann/look/pulls/3/comments/77/replies -f body=x
# a call today's list lets through elsewhere, and one it never did
no issue create -R ann/look --title t; no issue edit 3 -R ann/look; no issue list -R ann/look; no pr list -R ann/look; no label create x -R ann/look; no repo create ann/look --private
no pr merge 3 -R ann/look; no repo delete ann/look; no api user; no api repos/ann/look/contents/README.md; no api -X DELETE repos/ann/look/pulls/comments/7; no api -X PATCH repos/ann/look/pulls/3 --input "$T/b"
no pr close 3 -R ann/look --delete-branch; no pr comment 3 -R ann/look --edit-last; no auth token; no auth status -t
# a request, an issue of the spec's home (THREE-LAYERS-3, R3): made, written again and opened again on the home alone, so not on a copy given to a review
no issue create -R ann/look --title t --body-file "$T/b"; no issue edit 3 -R ann/look --title t --body-file "$T/b"; no issue reopen 3 -R ann/look; HM=ann/home; no issue create -R ann/look --title t --body-file "$T/b"; no issue create -R ann/home --title t --body-file "$T/b"
HM=Ann/Look; ok issue create -R ann/look --title t --body-file "$T/b"; ok issue edit 3 -R ann/look --title t --body-file "$T/b"; ok issue reopen 3 -R ann/look
no issue create --title t --body-file "$T/b"; no issue create -R owner/code --title t; no issue create 3 -R ann/look --title t; no issue create -R ann/look --title t --label x; no issue create -R ann/look -R owner/code --title t; no issue edit 3 -R ann/look --add-assignee x
for c in 'issue edit' 'issue reopen'; do IFS=' '; set -- $c; unset IFS; no "$@" 3 -R owner/code; no "$@" 3; no "$@" https://github.com/owner/code/issues/3 -R ann/look; no "$@" 3 4 -R ann/look; done; no issue delete 3 -R ann/look; no issue list -R ann/look; unset HM
grep -q "^REPO=''; .* HM=''" "$GS" || fail 'HM is not set empty before any call'
# a query: the one repository's own fields, and nothing past them
q() { printf '%s\n' "$2" > "$T/q"; "$1" api graphql -F "query=@$T/q" --jq .; }
R='repository(owner: "ann", name: "look")'
q ok "query { $R { pullRequest(number: 3) { comments(first: 100, after: \"Y3==\") { nodes { url author { login } body } } } issues(first: 100, orderBy: {field: CREATED_AT, direction: ASC}) { nodes { title } } } }"
q ok "{ a: $R { url } rateLimit { cost } }"; q ok 'query { repository(name: "Look", owner: "Ann") { object(expression: "main:in-charge") { ... on Blob { text } } } }'
q no 'query { repository(owner: "owner", name: "code") { url } }'; q no "query { $R { url } b: repository(owner: \"owner\", name: \"code\") { url } }"; q no "query { $R { url } b: repository,(owner: \"owner\", name: \"code\") { url } }"
q no "query { $R { url } viewer { login } }"; q no "query { $R { url } search(query: \"x\", type: ISSUE, first: 1) { issueCount } }"; q no "query { $R { url } } query B { viewer { login } }"
q no "query { $R { owner { login } } }"; q no "query { $R { parent { url } } }"; q no "query { $R { pullRequest(number: 3) { headRepository { url } } } }"; q no "query { $R { pullRequest(number: 3) { author { ... on User { repositories(first: 9) { nodes { url } } } } } } }"
q no 'query($o: String!) { repository(owner: $o, name: "look") { url } }'; q no "mutation { closeIssue(input: {issueId: \"x\"}) { issue { url } } }"; q no "query { $R { url } } mutation M { x }"
q no "query { $R { url } # $R
 node(id: \"x\") { id } }"; q no 'query { repository(owner: "ann", name: "lo\u006fk") { url } }'; q no 'query { rateLimit { cost } }'; q no ''
no api graphql -f query="{ $R { url } }"; printf '{ %s { url } }\n' "$R" > "$T/q"; no api graphql -F "query=@$T/q" -F x=y; no api graphql -F "query=@$T/none"; no api graphql --input "$T/q"
S='ann/look/x' no repo view ann/look/x
# with no repository set the list is today's, and SPC is never taken from the environment
S='' ok pr close 3 -R owner/code; S='' ok issue create -R owner/code --title t; S='' no api -X POST repos/ann/look/pulls/3/comments/77/replies --input "$T/b"
grep -q "^SPC=''" "$GS" || fail 'SPC is not set empty before any call'
grep -v '^[[:space:]]*#' "$GS" | grep -n 'SPC=' | grep -v "^[0-9]*:SPC=''" > "$T/set" || :
[ ! -s "$T/set" ] || awk -v S="$T/set" 'BEGIN { while ((getline l < S) > 0) { split(l, b, ":"); L[b[1]] = 1 } } /^[[:space:]]*#/ { next } { n++ } /^  [a-z][a-z|*-]*\)/ { a = $1 }
  # a function that sets it (chome) counts as set in every arm that calls it, and nowhere before the arms
  (n in L) && a == "" && match($0, /^[a-z][a-z0-9_]*\(\) /) { H[substr($0, 1, RLENGTH - 3)] = 1; next } (n in L) && a !~ /^((review|change)-|ask-(put|say)\)|probe\))/ { print (a == "" ? "line " n : a); f = 1 }
  { for (h in H) if (a !~ /^((review|change)-|ask-(put|say)\)|probe\))/ && $0 ~ ("(^|[^A-Za-z0-9_$-])" h "([^A-Za-z0-9_=-]|$)")) { print h " in " (a == "" ? "line " n : a); f = 1 } } END { exit f }' "$GS" > "$T/out" || fail "SPC is set outside the arms review-*, change-*, ask-put, ask-say and probe: $(cat "$T/out")"
echo 'spc-allow-list: ok'
