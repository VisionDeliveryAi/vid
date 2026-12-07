#!/bin/sh
# Purpose: selftest case — the spec publish's commit, titles and republish (FP-P1 F-42). On the form fixture's toy (fixtures/form.sh)
# with `layout: one` and `spec-path: upstream/vid`, after the export, `github.sh spec-publish`: the pull request's title and the
# branch head's first line are `docs(spec): the spec at export <E12>, into upstream/vid`, the publish ticket's title
# `docs(spec): merge the spec at export <E12> into upstream/vid`; the head's message ends with `Issue: #<the ticket>` (the trailer,
# made in the same call), its tree the publish's and its parent main; one branch, one pull request, one ticket. The same export into
# a changed folder (spec/vid) reuses them: the pull request's title and body and the ticket's title and body name spec/vid and no
# longer upstream/vid, and the new head carries the trailer. A pull request edit failing once: exit 5, no newer spec-published line;
# the call again makes both edits, then logs. With the trailer step's branch move failing (a newer export): exit 0, the publish
# logged as made, one line saying the commit does not name its ticket, no spec-failed line, nothing owed; the call again posts
# nothing. GitHub auto (TW's toy): the same titles and trailer. Convicts the old `ViD …` titles, a head without the trailer, and a
# republish that keeps the old folder in a title or body. The vid-spec-publish skill gives the two `docs(spec):` title forms and
# the `Issue: #` trailer, as they are built (read beside skills/; skipped, not failed, with checks/ alone). Env: CHECKS.
# selftest-reads: the files skills/vid-spec-publish/SKILL.md — the skill text it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0/man; mkdir -p "$T"
. "$CHECKS/selftest/fixtures/form.sh"
fail() { echo "spec-publish-titles: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
GS=$CHECKS/github.sh
# the skill's words (FP-P1 F-42): the two title forms and the trailer; in a project's layout (no skills/ beside checks/) skipped
if [ -d "$CHECKS/../skills" ]; then SK=$CHECKS/../skills/vid-spec-publish/SKILL.md
  for f in '`docs(spec): the spec at export <12 hex>, into <folder>`' '`docs(spec): merge the spec at export <12 hex> into <folder>`' '`Issue: #<the publish ticket>`'; do
    grep -qF -- "$f" "$SK" || fail "the vid-spec-publish skill does not give $f"; done; fi
sp() { RC=0; sh "$GS" spec-publish > "$T/out" 2>&1 || RC=$?; }
lastp() { sed -n 's/^spec-published pr=\([0-9]*\) .*/\1/p' .vid/tw/log | tail -n 1; }
tick() { sed -n "s/^spec-ticket pr=$1 issue=\([0-9]*\) .*/\1/p" .vid/tw/log | tail -n 1; }
prs() { ls "$FAKEGH/prs" 2>/dev/null | grep -c . || true; }
spi() { grep -l '^vid: pull request #' "$FAKEGH"/issues/*/body 2>/dev/null | grep -c . || true; }
# chk <E12> <folder> <pr> <ticket>: the titles, the head's message and its trailer
chk() { _h=$(git --git-dir="$C" rev-parse "refs/heads/vid-spec/$1") || fail "no branch vid-spec/$1"
  [ "$(cat "$FAKEGH/prs/$3/title")" = "docs(spec): the spec at export $1, into $2" ] || fail "the pull request's title is not the form: $(cat "$FAKEGH/prs/$3/title")"
  [ "$(cat "$FAKEGH/issues/$4/title")" = "docs(spec): merge the spec at export $1 into $2" ] || fail "the publish ticket's title is not the form: $(cat "$FAKEGH/issues/$4/title")"
  [ "$(git --git-dir="$C" log -1 --format=%s "$_h")" = "docs(spec): the spec at export $1, into $2" ] || fail "the head's first line is not the form: $(git --git-dir="$C" log -1 --format=%s "$_h")"
  [ "$(git --git-dir="$C" log -1 --format=%B "$_h" | grep . | tail -n 1)" = "Issue: #$4" ] || fail "the head's message does not end with Issue: #$4: $(git --git-dir="$C" log -1 --format=%B "$_h")"
  git --git-dir="$C" log -1 --format=%B "$_h" | sed -n 3p | grep -q "^vid: this pull request brings the spec ViD exported, export $1, into the folder $2" || fail "the head's message does not carry the pull request body's first sentence"
  [ "$(git --git-dir="$C" rev-parse "$_h^")" = "$(git --git-dir="$C" rev-parse main)" ] || fail "the head's parent is not main"
  git --git-dir="$C" cat-file -e "$_h:$2/PRD.md" || fail "the head does not hold the folder $2"; }
fm_toy "$T/toy" || fail 'the manual toy could not be made'
grep -v '^layout:' .vid/tw/settings > "$T/s"; printf 'layout: one\nspec-path: upstream/vid\n' >> "$T/s"; cat "$T/s" > .vid/tw/settings
C=$T/code.git
# the fake gh, a call failing once while $T/fail-<its two words> exists, and the move of a vid-spec branch while $T/fail-move exists
mv "$T/bin/gh" "$T/bin/gh-fake"; printf '#!/bin/sh\nf="%s/fail-$1-$2"; if [ -f "$f" ]; then rm -f "$f"; echo "a 502" >&2; exit 1; fi\nif [ -f "%s/fail-move" ]; then for a; do case $a in */git/refs/heads/vid-spec/*) rm -f "%s/fail-move"; echo "a 502" >&2; exit 1 ;; esac; done; fi\nexec "%s" "$@"\n' "$T" "$T" "$T" "$T/bin/gh-fake" > "$T/bin/gh"; chmod +x "$T/bin/gh"
sh "$GS" spec-export > "$T/out" 2>&1 || fail 'the export failed'; E12=$(awk '$1 == "export" { v = $2 } END { print substr(v, 1, 12) }' .vid/tw/log)
# the first publish: titles and the same-call trailer
sp; [ "$RC" = 0 ] || fail "the publish exited $RC"; P=$(lastp); I=$(tick "$P"); [ -n "$P" ] && [ -n "$I" ] || fail 'no pull request or ticket'
chk "$E12" upstream/vid "$P" "$I"; [ "$(prs)" = 1 ] && [ "$(spi)" = 1 ] || fail "the publish made $(prs) pull requests and $(spi) tickets, not one each"
# the same export into a changed folder: reused, titles and bodies rewritten, the trailer on the new head
grep -v '^spec-path:' .vid/tw/settings > "$T/s"; echo 'spec-path: spec/vid' >> "$T/s"; cat "$T/s" > .vid/tw/settings
gh_wclear; sp; [ "$RC" = 0 ] || fail "the republish exited $RC"; [ "$(lastp)" = "$P" ] && [ "$(tick "$P")" = "$I" ] || fail 'the republish did not reuse its pull request and ticket'
grep -q "^owner/code pr edit $P\$" "$FAKEGH/writes" && grep -q "^owner/code issue edit $I\$" "$FAKEGH/writes" || { cp "$FAKEGH/writes" "$T/out"; fail 'the republish did not edit the pull request and the ticket'; }
chk "$E12" spec/vid "$P" "$I"; [ "$(prs)" = 1 ] && [ "$(spi)" = 1 ] || fail 'the republish made a second pull request or ticket'
! grep -q 'upstream/vid' "$FAKEGH/prs/$P/title" "$FAKEGH/prs/$P/body" "$FAKEGH/issues/$I/title" "$FAKEGH/issues/$I/body" || fail 'the old folder is left in a title or body'
grep -q 'spec/vid' "$FAKEGH/prs/$P/body" && grep -q 'spec/vid' "$FAKEGH/issues/$I/body" || fail 'a body does not name the new folder'
# an edit failing once: unfinished, not logged; the call again edits both, then logs
grep -v '^spec-path:' .vid/tw/settings > "$T/s"; echo 'spec-path: upstream/vid' >> "$T/s"; cat "$T/s" > .vid/tw/settings
touch "$T/fail-pr-edit"; sp; [ "$RC" = 5 ] || fail "a failed pull request edit exited $RC, not 5"
grep '^spec-published ' .vid/tw/log | tail -n 1 | grep -q ' path=spec/vid ' || fail 'a publish whose edit failed was logged'
gh_wclear; sp; [ "$RC" = 0 ] || fail "the call again after the failed edit exited $RC"
grep -q "^owner/code pr edit $P\$" "$FAKEGH/writes" && grep -q "^owner/code issue edit $I\$" "$FAKEGH/writes" || { cp "$FAKEGH/writes" "$T/out"; fail 'the call again did not make both edits'; }
grep '^spec-published ' .vid/tw/log | tail -n 1 | grep -q " pr=$P export=$E12 path=upstream/vid " || fail 'the call again did not log the publish'
chk "$E12" upstream/vid "$P" "$I"
# a newer export, the trailer's branch move failing: the publish stands, one line, nothing owed or retried
echo 'A new line for the spec.' >> PRD.md; g commit -qam 'the spec changed'; git rev-parse HEAD > .vid/tw/applied
sh "$GS" spec-export > "$T/out" 2>&1 || fail 'the second export failed'; F12=$(awk '$1 == "export" { v = $2 } END { print substr(v, 1, 12) }' .vid/tw/log)
touch "$T/fail-move"; sp; [ "$RC" = 0 ] || fail "a failed trailer step exited $RC, not 0"; [ ! -f "$T/fail-move" ] || fail 'the trailer step made no branch move: the scene is wrong'
P2=$(lastp); I2=$(tick "$P2"); [ "$P2" != "$P" ] && [ -n "$I2" ] || fail 'the newer export made no pull request and ticket of its own'
grep -q "the pull request's commit does not name its ticket #$I2: a check that wants it fails until the next publish" "$T/out" || fail 'the failed trailer step is not said'
[ "$(grep -c 'does not name its ticket' "$T/out")" = 1 ] || fail 'the failed trailer step is said more than once'
[ ! -f .vid/tw/spec-owed ] && ! grep -q "^spec-failed export=$F12 " .vid/tw/log || fail 'a failed trailer step made the call owed'
! git --git-dir="$C" log -1 --format=%B "refs/heads/vid-spec/$F12" | grep -q '^Issue: ' || fail 'the scene is wrong: the head carries the trailer'
gh_wclear; sp; [ "$RC" = 0 ] && [ ! -s "$FAKEGH/writes" ] || { cp "$FAKEGH/writes" "$T/out" 2>/dev/null; fail "the call again exited $RC or posted: the trailer step is retried"; }

# GitHub auto: the same titles and trailer
T=$T0/auto; mkdir -p "$T"; tw_toy "$T/toy"; printf 'layout: one\nspec-path: upstream/vid\n' >> .vid/tw/settings; C=$T/code.git
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'GitHub auto: spec-setup failed'
sp; [ "$RC" = 0 ] || fail "GitHub auto: the publish exited $RC"; P=$(lastp); I=$(tick "$P"); [ -n "$P" ] && [ -n "$I" ] || fail 'GitHub auto: no pull request or ticket'
E12=$(sed -n 's/^spec-published .* export=\([0-9a-f]*\) .*/\1/p' .vid/tw/log | tail -n 1); chk "$E12" upstream/vid "$P" "$I"
exit 0
