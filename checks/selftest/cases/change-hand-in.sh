#!/bin/sh
# Purpose: selftest case — a change handed in (SPEC-ON-GITHUB part 2, R10): one commit of the draft's files and its papers on its base, on a branch of its own, and a pull request
# whose lines name that commit, the base, the why and the count. Without GitHub, and stopped after the branch is pushed, nothing is lost: the planner reads no
# change, and the same call makes one, once. The same draft again is refused; --again puts another draft over the same pull request, and is refused on one of
# somebody else's or a closed one. The yes: from the login in charge alone, on what this folder handed in as it is now. A folder that is no spec folder hands nothing in. Env: CHECKS.
# selftest-reads: the files checks/lib.sh — the number of the contract between the spec side and the planner
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "change-hand-in: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
for f in planner-toy tickets manual records home change; do . "$CHECKS/selftest/fixtures/$f.sh"; done
ch_project auto; ch_p; CH hand-in 1; [ "$RC" = 1 ] && grep -q 'no spec folder' "$T/err" || fail 'the delivery hands in'
ch_open "$T/w" ben; B=$(git rev-parse HEAD); ch_row 'with no sign-in' 'at once, with no sign-in'; ch_draft '/vid fix: seen: the old words ; right: at once ; stays: the rest'; D1=$DN; hm_zero
mv "$HOMR" "$HOMR.away"; VID_NET_WAIT=0; export VID_NET_WAIT; CH hand-in $D1; [ "$RC" = 1 ] && grep -q 'not handed in, nothing is lost: run it again' "$T/err" || fail "without GitHub (exit $RC)"; mv "$HOMR.away" "$HOMR"; unset VID_NET_WAIT
# stopped between the branch and the pull request
mv "$T/bin/gh" "$T/bin/gh0"; printf '#!/bin/sh\ncase "$1 $2" in "pr create"|"pr edit") echo "HTTP 502" >&2; exit 1 ;; esac\nexec "%s" "$@"\n' "$T/bin/gh0" > "$T/bin/gh"; chmod +x "$T/bin/gh"
CH hand-in $D1; [ "$RC" = 1 ] && grep -q 'nothing is lost' "$T/err" && [ "$(hm_ls | grep -c ' vid-change/')" = 1 ] && [ ! -d "$(ch_pr 1)" ] || fail "stopped after the branch (exit $RC)"; mv "$T/bin/gh0" "$T/bin/gh"; ch_p; CH read; [ ! -s "$T/out" ] || fail 'a branch alone is read as a change'
cd "$T/w"; FAKE_GH_LOGIN=ben; export FAKE_GH_LOGIN; CH hand-in $D1; [ "$RC" = 0 ] && [ -d "$(ch_pr 1)" ] && [ ! -d "$(ch_pr 2)" ] && [ "$(hm_ls | grep -c ' vid-change/')" = 1 ] || fail "the same call does not go on with one change (exit $RC)"
C=$(ch_head 1); [ "$(git --git-dir="$HOMR" rev-list --parents -n 1 "$C")" = "$C $B" ] && [ "$(git --git-dir="$HOMR" diff --name-only "$B" "$C" | paste -sd ' ' -)" = 'INVENTORY.md vid-change/review' ] && [ "$(cat "$(ch_pr 1)/base")" = main ] || fail 'the branch is not one commit of the draft'"'"'s files on its base'
git --git-dir="$HOMR" show "$C:INVENTORY.md" | cmp -s - ".vid/decide/drafts/$D1/files/INVENTORY.md" || fail 'its text is not the draft'"'"'s'; printf '%s' "$(cat "$(ch_pr 1)/head")" | grep -qE '^vid-change/[0-9TZ]+-ben$' || fail 'the branch'"'"'s name is other'
W='/vid fix: seen: the old words ; right: at once ; stays: the rest'; printf 'vid: change — %s\nspec-contract: %s\ncommit: %s\nbase: %s\nwhy: %s\ncount: 1 changed, 0 added, 0 reached\ntool: claude-code\n\n' "$W" "$(sed -n 's/^SPECCONTRACT=//p' "$CHECKS/lib.sh")" "$C" "$B" "$W" > "$T/w1"; head -n 8 "$(ch_pr 1)/body" | cmp -s - "$T/w1" && [ "$(cat "$(ch_pr 1)/title")" = "vid: change — $W" ] || fail 'the pull request'"'"'s text is other'
CH hand-in $D1; [ "$RC" = 1 ] && grep -q 'handed in already, as change #1' "$T/err" || fail 'the same draft goes out twice'
# again, over the same one; the yes
CH yes 1 'yes'; [ "$RC" = 1 ] && grep -q 'toy is in charge' "$T/err" || fail 'ben says the yes'; ch_row 'with no sign-in' 'at once and for good, with no sign-in'; ch_draft "$W"; D2=$DN; CH hand-in $D2 --again 1; [ "$RC" = 0 ] && [ ! -d "$(ch_pr 2)" ] && [ "$(ch_head 1)" != "$C" ] && grep -q "^commit: $(ch_head 1)$" "$(ch_pr 1)/body" || fail "--again (exit $RC)"
ch_open "$T/v" toy; ch_row 'with no sign-in' 'soon, with no sign-in'; ch_draft "$W"; CH hand-in $DN --again 1; [ "$RC" = 1 ] && [ "$(cat "$(ch_pr 1)/state")" = OPEN ] || fail 'over somebody else'"'"'s change'; CH yes 1 'yes'; [ "$RC" = 1 ] && grep -q 'was not handed in from this folder' "$T/err" || fail 'a yes where it was not shown'
rm -f ".vid/decide/drafts/$DN/handed"; CH hand-in $DN; [ "$RC" = 0 ] || fail 'the second change'; n=$(sed -n 's/^change #\([0-9]*\) .*/\1/p' "$T/out"); CH yes $n 'yes, take
it "in"'; [ "$RC" = 0 ] && [ "$(ch_last $n)" = "vid: yes $(ch_head $n) — yes, take it 'in'" ] || fail "the yes (exit $RC): $(ch_last $n)"
echo CLOSED > "$(ch_pr $n)/state"; ch_row 'with no sign-in' 'late, with no sign-in'; ch_draft "$W"; CH hand-in $DN --again $n; [ "$RC" = 1 ] || fail 'over a closed change'
ch_posts
