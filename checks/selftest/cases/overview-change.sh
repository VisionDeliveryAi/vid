#!/bin/sh
# Purpose: selftest case — OVERVIEW.md is no part of the spec (INIT-PHASES R2), in GitHub auto and in GitHub manual. A commit of it alone: the next export changes nothing, the
# call's re-plan triggers, its changes and what is not yet with the team are word for word as before, and no file of the spec has a new hash. A change drafted in a spec folder where the file was changed too does not hold
# it; one that holds it all the same is sent back, and the change without it is asked. With the project's commit checks on, a commit of
# it alone passes them, `Decisions: none — texts for people` in its message, and one with a law file beside it is refused. Env: CHECKS.
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "overview-change: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
# selftest-reads: its fixture alone — copies checks/ into its scratch folder and runs it there
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
for f in planner-toy tickets manual records home change; do . "$CHECKS/selftest/fixtures/$f.sh"; done
W='/vid fix: seen: the old words ; right: at once ; stays: the rest'
ch_project auto; printf '# x\n\n## product\nname: X\nline: y\n' > OVERVIEW.md; git add OVERVIEW.md; ch_quick 'texts for people'; git push -q "$HOMR" HEAD:main
G spec-export; [ "$RC" = 0 ] || fail 'the first export'; see() { for c in triggers pending changes; do sh "$CHECKS/next.sh" $c 2>&1 || :; done; }; see > "$T/s0"
sed 's/^line: y/line: z/' OVERVIEW.md > "$T/o"; cp "$T/o" OVERVIEW.md; ch_quick 'texts for people'; G spec-export; [ "$RC" = 0 ] && grep -q 'changes nothing' "$T/out" || fail 'a commit of OVERVIEW.md is exported'
see > "$T/s1"; cmp -s "$T/s0" "$T/s1" || { diff "$T/s0" "$T/s1" >&2 || :; fail 'a commit of OVERVIEW.md calls for something'; }; ! git ls-tree -r vid-export 2>/dev/null | grep -q OVERVIEW || fail 'the team got it'
git push -q "$HOMR" HEAD:main; H=$(dirname "$HOMR"); ch_open "$T/w" ben; [ -f OVERVIEW.md ] || fail 'the spec folder has no OVERVIEW.md: nothing is proved'; echo 'said: more' >> OVERVIEW.md; ch_row 'with no sign-in' 'at once, with no sign-in'; ch_draft "$W"
[ ! -e ".vid/decide/drafts/$DN/files/OVERVIEW.md" ] || fail 'a draft holds it'; CH hand-in $DN; [ "$RC" = 0 ] || fail 'not handed in'; HD=$(ch_head 1); ! git --git-dir="$HOMR" diff --name-only "$HD^" "$HD" | grep -q OVERVIEW || fail 'a change holds it'
git clone -q "$HOMR" "$T/z" 2>/dev/null; ( cd "$T/z"; git checkout -q "$HD"; echo more >> OVERVIEW.md; git commit -qa --amend -m x; git push -qf origin "HEAD:$(cat "$H/prs/1/head")" ); c=$(git -C "$T/z" rev-parse HEAD); cp "$H/prs/1/body" "$T/b0"; sed "s/$HD/$c/" "$T/b0" > "$H/prs/1/body"
ch_p; CH read; CH check 1; [ "$RC" = 0 ] && grep -q '^change-back 1 — .*OVERVIEW.md' "$T/out" || fail "a change that holds it is not sent back (exit $RC)"
( cd "$T/z"; git push -qf origin "$HD:$(cat "$H/prs/1/head")" ); cp "$T/b0" "$H/prs/1/body"; rm -f "$H/prs/1/comments/"*; rm -rf .vid/tw/changes; CH read; CH check 1; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = 'asked 1' ] || fail "the change without it is not asked (exit $RC)"
# the project's commit checks on, as in change-check
mkdir -p checks tests/invariants; for f in "$CHECKS"/*; do case $f in */selftest) ;; *) cp -R "$f" checks/ ;; esac; done; echo x | tee tests/invariants/test_feed_repeat.py > tests/invariants/test_hostility_dupes.py
printf '# BASELINE\n\n```vid-allowed-extensions\npy sh md tsv\n```\n' > BASELINE.md; sed '/^seam | SEAM-001/s/probe: owed[^|]*/probe: unreachable-risk(credentials not-yet) /' INVENTORY.md > "$T/ri"; cat "$T/ri" > INVENTORY.md
git add -A -f checks tests BASELINE.md; ch_quick 'the checks'; git config core.hooksPath checks/hooks
printf 'The texts for people\n\nREQs: none — texts for people\nDecisions: none — texts for people\n' > "$T/msg"; echo 'x: 1' >> OVERVIEW.md; git add OVERVIEW.md; git commit -q -F "$T/msg" > "$T/out" 2>&1 || fail 'the hooks refuse a commit of it alone'
echo 'x: 2' >> OVERVIEW.md; ch_row 'with no sign-in' 'soon, with no sign-in'; git add OVERVIEW.md INVENTORY.md; if git commit -q -F "$T/msg" > "$T/out" 2>&1; then fail 'the hooks take it beside a law file'; fi; grep -q OVERVIEW "$T/out" && grep -q 'must touch nothing else' "$T/out" || fail 'refused for something else'
exit 0
