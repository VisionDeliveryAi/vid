#!/bin/sh
# Purpose: selftest case — the console's and DevAgent's views are read by an older GitHub command line, one that does not know
# closingIssuesReferences, a field only GitHub manual needs. On watch-cards' fixture behind a gh that refuses that field in a `pr list`, as
# those versions do: in GitHub auto `watch.sh views` and `refresh` succeed, with the same cards; in GitHub manual a pull request whose only
# link to the ticket is GitHub's own is still found. Needs jq (skips without it). Env: CHECKS.
# selftest-reads: its fixture alone — watch-cards' fixture and its own gh, in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
command -v jq > /dev/null 2>&1 || { echo 'watch-old-gh: needs jq'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "watch-old-gh: $*" >&2; [ ! -f "$T/out" ] || sed -n 1,20p "$T/out" >&2; exit 1; }
WS=$CHECKS/watch.sh; . "$CHECKS/selftest/fixtures/watch-project.sh"; HOME=$T/home; mkdir -p "$HOME"; export HOME
wp_build
ws() { RC=0; ( cd "$1" && FAKE_GH_LOGIN=$(sed -n 's/^login: //p' watch-note.txt) sh "$WS" refresh ) > "$T/out" 2>&1 < /dev/null || RC=$?; }
ws "$T/w"; [ "$RC" = 0 ] || fail "the refresh through the plain fake exited $RC"
mv "$T/bin/gh" "$T/bin/gh.fake"; cp "$CHECKS/selftest/fixtures/watch-pr-read-gh" "$T/bin/gh.now"
cat > "$T/bin/gh" <<'G'
#!/bin/sh
_j=''; _p=''; for _a in "$@"; do [ "$_p" != --json ] || _j=$_a; _p=$_a; done
if [ "${1:-}" = pr ]; then case ",$_j," in *,closingIssuesReferences,*) printf 'Unknown JSON field: "closingIssuesReferences"\nAvailable fields:\n  additions\n' >&2; exit 1 ;; esac; fi
exec sh "$(dirname "$0")/gh.now" "$@"
G
chmod +x "$T/bin/gh" "$T/bin/gh.now"
V=$T/p/.vid/face/devagents; mkdir -p "$V"; printf 'repo: owner/code\n' > "$V/watch-note.txt"
RC=0; ( cd "$V" && sh "$WS" views ) > "$T/out" 2>&1 < /dev/null || RC=$?
[ "$RC" = 0 ] && grep -q '^views 2 as of ' "$T/out" || fail "GitHub auto: the views are not read by an older gh, for a field they do not use ($RC)"
wp_note ana-eng s "$T/w2"; ws "$T/w2"; [ "$RC" = 0 ] || fail "GitHub auto: refresh exited $RC"
cmp -s "$T/w/.vid-watch/cards" "$T/w2/.vid-watch/cards" || fail 'GitHub auto: the cards differ from those a newer gh gives'
wp_ticket 30 OPEN x S1.4 '1, lists' share S1.1 ROW-6 '| share | sharing a list | - |'
"$WP_GIT" -C "$T/dev" checkout -q main; "$WP_GIT" -C "$T/dev" checkout -q -b unit-30; wpc 2026-11-19T09:00:00Z -m 'the share page' -m 'Decisions: keep shares in one table | why: one query a share
Role: BU'; "$WP_GIT" -C "$T/dev" checkout -q main; "$WP_GIT" -C "$T/dev" push -q origin unit-30 2>/dev/null
wp_pr 32 unit-30 OPEN "$(wp_body 'Closes #30')" ''; wp_pr 33 unit-30 OPEN "$(wp_body 'the share page, no link')" ''; echo 33 > "$T/gh/next"
sed 's/^mode: auto$/mode: manual/' "$T/gh/issues/2/body" > "$T/b2" && cp "$T/b2" "$T/gh/issues/2/body"
ws "$T/w2"; [ "$RC" = 0 ] || fail "GitHub manual: refresh exited $RC by an older gh"
awk -F'\t' '$1 == "pr" && $2 == 32 && $7 == "30" { f = 1 } $1 == "pr" && $2 == 33 { x = 1 } END { exit !(f && !x) }' "$T/w2/.vid-watch/read/prs" || fail "GitHub manual: pull request #32, tied to ticket #30 by GitHub's own link alone, is not read, or #33 with no link is: $(cut -f1-7 "$T/w2/.vid-watch/read/prs" | paste -sd ';' -)"
echo 'watch-old-gh: ok'
