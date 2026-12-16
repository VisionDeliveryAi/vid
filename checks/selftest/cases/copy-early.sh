#!/bin/sh
# Purpose: selftest case — the early private copy of a project's spec (RECORDS-REPO R3, github.sh copy). In a git repository with no
# .vid/tw/ and no settings: asked prints `unasked`; a no is kept, and push then says and does nothing; set, with the owner's words, makes
# the named repository private, pushes the project's commits to its main and prints its name at asked; push brings it up to date after a commit, never
# forced. Refused, nothing kept: no words, no name, a public repository, one with things of others. A push that fails exits 0 and says so, and the
# next one carries it; a repository made public since gets nothing; once the records are saved (.vid/state-at) nothing is pushed.
# No .vid/tw/ is made, no ref is kept, and a project whose records follow uses the same repository. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"
fail() { echo "copy-early: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
CP=owner/shop-vid-state
proj() { mkdir "$1"; cd "$1"; git init -q; git config user.email vid@selftest; git config user.name vid; printf '.vid/\n' > .gitignore; mkdir .vid; echo note > .vid/RUN-STATE.md; echo one > PRD.md; git add -A; git commit -qm 'the PRD approved'; }
upto() { [ "$(rr_head $CP main)" = "$(git rev-parse HEAD)" ]; }
git init -q "$T/other"; echo theirs > "$T/other/notes"; git -C "$T/other" add -A; g -C "$T/other" commit -qm 'theirs'; proj "$T/p"; git init -q --bare "$T/code.git"; gh_fake
G copy asked; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = unasked ] || fail "a project never asked: copy asked exited $RC"
G copy push; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail 'with no copy a push says or does something'
G copy set $CP; [ "$RC" != 0 ] || fail 'a copy was made without the owner'"'"'s words'; G copy set nope --words 'yes'; [ "$RC" = 1 ] || fail 'a name that is none was taken'
gh repo create owner/public > /dev/null; gh repo create owner/theirs --private > /dev/null; git -C "$T/other" push -q "$(rr_at owner/theirs)" HEAD:refs/heads/main
for n in public theirs; do G copy set owner/$n --words 'yes'; [ "$RC" = 1 ] || fail "owner/$n was taken (exit $RC)"; G copy asked; [ "$(cat "$T/out")" = unasked ] || fail "the refused owner/$n was kept"; done
[ ! -d "$(rr_at $CP)" ] || fail 'a refused act made a repository'
G copy set $CP --words 'yes, there'; [ "$RC" = 0 ] && upto || fail "the copy was not made (exit $RC)"; [ "$(gh repo view $CP --json isPrivate --jq .isPrivate)" = true ] || fail 'the copy is not private'
G copy asked; [ "$(cat "$T/out")" = "yes $CP" ] || fail 'asked does not name the copy'
echo two >> PRD.md; git commit -qam 'the test list approved'; G copy push; [ "$RC" = 0 ] && upto || fail 'the next approval did not reach the copy'
[ ! -e .vid/tw ] && [ -z "$(git for-each-ref refs/remotes)" ] || fail 'the copy left .vid/tw/ or a remote branch here'
[ "$(git --git-dir="$(rr_at $CP)" for-each-ref | grep -c .)" = 1 ] && [ -z "$(git --git-dir="$(rr_at $CP)" ls-tree -r main .vid)" ] || fail 'the copy holds more than the project'"'"'s commits'
# a failure stops nothing
D=$(rr_at $CP); mv "$D" "$D.away"; echo three >> PRD.md; git commit -qam 'the plan approved'; G copy push; [ "$RC" = 0 ] && [ "$(grep -c 'the copy on GitHub was not brought up to date' "$T/out")" = 1 ] && grep -q 'your work here is safe, and the next approval tries again' "$T/out" || fail "a failed push is not one line at exit 0 (exit $RC)"
mv "$D.away" "$D"; G copy push; [ "$RC" = 0 ] && upto || fail 'the next push did not carry what the failed one had not'
X=$(rr_head $CP main); echo false > "${D%/remote.git}/private"; echo four >> PRD.md; git commit -qam 'more'; G copy push; [ "$RC" = 0 ] && grep -q "$CP is public now: nothing was sent" "$T/out" && [ "$(rr_head $CP main)" = "$X" ] || fail 'a copy made public since was pushed to'; echo true > "${D%/remote.git}/private"
git commit -q --amend -m 'rewritten'; G copy push; [ "$RC" = 0 ] && upto || fail 'a push after it did not arrive'; git commit -q --amend -m 'rewritten again'; Y=$(rr_head $CP main); G copy push; [ "$RC" = 0 ] && [ "$(rr_head $CP main)" = "$Y" ] || fail 'the copy was forced'
mkdir -p .vid; echo 0 > .vid/state-at; echo five >> PRD.md; git commit -qam 'after the first save'; gh_wclear; G copy push; [ "$RC" = 0 ] && [ ! -s "$T/out" ] && [ ! -s "$T/gh/writes" ] || fail 'with the records saved the copy was pushed to'
# an address left by another name's act that stopped halfway is never the one pushed to: the named copy is
git commit -q --allow-empty -m 'apart'; rm -f .vid/state-at; gh repo create owner/halfway --private > /dev/null; U=$(git config --get remote.vid-copy.url); git config remote.vid-copy.url "$(rr_at owner/halfway)"; echo false > "$(dirname "$(rr_at owner/halfway)")/private"
G copy push; [ "$RC" = 0 ] && [ -z "$(git --git-dir="$(rr_at owner/halfway)" for-each-ref)" ] || fail 'the project went to a public repository whose address an act that stopped had left'; git config remote.vid-copy.url "$U"
# a no
proj "$T/n"; G copy no; [ "$RC" = 0 ] || fail 'the no was refused'; G copy asked; [ "$(cat "$T/out")" = no ] || fail 'the no is not kept'; gh_wclear; G copy push; [ "$RC" = 0 ] && [ ! -s "$T/out" ] && [ ! -s "$T/gh/writes" ] && [ ! -e .vid/tw ] || fail 'after a no a push says or does something'
# the records follow in the same repository
cd "$T"; rm -rf "$T/gh/repos"; rr_project "$T/r" not; G copy set $CP --words 'yes, there'; [ "$RC" = 0 ] || fail 'the copy of a project was not made'; echo "state-repo: $CP" >> .vid/tw/settings; C start; [ "$RC" = 0 ] || fail 'the copy'"'"'s repository was refused for the records'
C end; [ "$RC" = 0 ] && [ -n "$(rr_head $CP)" ] || fail 'the records did not go to the copy'"'"'s repository'
echo 'copy-early: ok'
