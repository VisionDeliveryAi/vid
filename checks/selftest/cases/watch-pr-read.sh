#!/bin/sh
# Purpose: selftest case — the console's read of the pull requests never asks GitHub for more than one pull request's commits at
# once. On watch-cards' fixture (fixtures/watch-project.sh), behind fixtures/watch-pr-read-gh, which refuses a `pr list` naming
# commits in GitHub's words for a read past its node limit: `refresh` succeeds, no `pr list` names commits, and its cards are those
# a refresh made before through the plain fake (the commit and Role: lines among them); `views` succeeds, and after one pull
# request moves (a new head, its update time newer) the next views reads the commits of that pull request alone, keeps the other
# pull requests' commits it read before, and holds the new commit; a second refresh, likewise, reads that pull request's commits
# alone. Needs jq (skips without it). Env: CHECKS.
# selftest-reads: its fixture alone — watch-cards' fixture and its own gh, in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
command -v jq > /dev/null 2>&1 || { echo 'watch-pr-read: needs jq'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "watch-pr-read: $*" >&2; [ ! -f "$T/out" ] || sed -n 1,30p "$T/out" >&2; exit 1; }
WS=$CHECKS/watch.sh; [ -f "$WS" ] || fail 'there is no checks/watch.sh'
. "$CHECKS/selftest/fixtures/watch-project.sh"; HOME=$T/home; mkdir -p "$HOME"; export HOME
wp_build
ws() { RC=0; ( cd "$1" && FAKE_GH_LOGIN=$(sed -n 's/^login: //p' watch-note.txt) sh "$WS" refresh ) > "$T/out" 2>&1 < /dev/null || RC=$?; }
# today's cards, through the plain fake, which has no node limit
ws "$T/w"; [ "$RC" = 0 ] || fail "the refresh through the plain fake exited $RC"
grep -q 'Role: BU, commit ' "$T/w/.vid-watch/cards" || fail 'the plain refresh holds no Role: lines'
# GitHub's node limit in front of the fake
mv "$T/bin/gh" "$T/bin/gh.fake"; cp "$CHECKS/selftest/fixtures/watch-pr-read-gh" "$T/bin/gh"; chmod +x "$T/bin/gh"
wp_note ana-eng s "$T/w2"; : > "$T/gh/log"; ws "$T/w2"; [ "$RC" = 0 ] || fail "refresh exited $RC behind GitHub's node limit"
! grep '^gh pr list .*commits' "$T/gh/log" >&2 || fail 'a pr list named commits'
cmp -s "$T/w/.vid-watch/cards" "$T/w2/.vid-watch/cards" || { diff "$T/w/.vid-watch/cards" "$T/w2/.vid-watch/cards" | head -n 20 >&2; fail 'the cards differ from those of the read with the commits in the list'; }
# views: ViD's folder, its note repo: alone
V=$T/p/.vid/face/devagents; mkdir -p "$V"; printf 'repo: owner/code\n' > "$V/watch-note.txt"
vw() { RC=0; ( cd "$V" && sh "$WS" views ) > "$T/out" 2>&1 < /dev/null || RC=$?; }
vw; [ "$RC" = 0 ] && grep -q '^views 2 as of ' "$T/out" || fail "views did not read behind GitHub's node limit: $(cat "$T/out")"
grep -q '^commit	11	' "$V/.vid-watch/read/prs" && grep -q '^commit	13	' "$V/.vid-watch/read/prs" || fail 'the views read holds no commits of #11 and #13'
grep '^commit	11	' "$V/.vid-watch/read/prs" > "$T/c11"
# one pull request moves: its commits alone read again
NEW=$(wp_head 13 2026-11-20T12:00:00Z 'the shared list keeps its order
Role: BU'); echo 2026-11-20T12:00:00Z > "$T/gh/prs/13/updated"
L0=$(wc -l < "$T/gh/log"); vw; [ "$RC" = 0 ] && grep -q '^views 2 as of ' "$T/out" || fail "views after #13 moved did not read: $(cat "$T/out")"
sed -n "$((L0 + 1)),\$p" "$T/gh/log" | grep -E '^gh (pr view [0-9]+ .*commits|api .*pulls/[0-9]+/commits)' > "$T/cr" || :
[ "$(grep -c . "$T/cr")" = 1 ] && grep -qE '^gh (pr view 13 |api .*pulls/13/commits)' "$T/cr" || fail "views with #13 moved read commits other than #13's alone: $(cat "$T/cr")"
grep -q "^commit	13	$NEW	" "$V/.vid-watch/read/prs" || fail "the new commit of #13 is not in the read"
grep '^commit	11	' "$V/.vid-watch/read/prs" | cmp -s - "$T/c11" || fail "#11's commits, read before, were not kept"
# a refresh, too, reads again only the commits of the pull request that moved since its last read
L0=$(wc -l < "$T/gh/log"); ws "$T/w2"; [ "$RC" = 0 ] || fail "the second refresh exited $RC"
sed -n "$((L0 + 1)),\$p" "$T/gh/log" | grep -E '^gh (pr view [0-9]+ .*commits|api .*pulls/[0-9]+/commits)' > "$T/cr" || :
[ "$(grep -c . "$T/cr")" = 1 ] && grep -qE '^gh (pr view 13 |api .*pulls/13/commits)' "$T/cr" || fail "a refresh with #13 moved read commits other than #13's alone: $(cat "$T/cr")"
grep -q "^commit	13	$NEW	" "$T/w2/.vid-watch/read/prs" || fail "the refresh's read lacks the new commit of #13"
exit 0
