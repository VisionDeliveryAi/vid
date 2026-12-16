#!/bin/sh
# Purpose: selftest case — the owner's yes to a move of the records is never lost on the way (RECORDS-REPO §3.1, §3.2). On fixtures/records.sh's
# project: (1) the save of the move's line refused once at the old place, another folder saves there, the first starts: its restore drops the line, which
# is put back, words and all, and the move ends. (2) a line with no words already on record, in a folder and at the old place: nothing is
# dated ahead, the start says what is missing and goes on there; `state-move <name> --words` supplies them. (3) the same with the old lock dated ahead already: every folder's
# start ends, saying the same, and the words supplied end it. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"
fail() { echo "state-move-words: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
OLD=owner/code-spec; NEW=owner/shop-state; MV='the-records-moved-to-'
rr_project "$T/p"; C start; C end; rr_saved || fail 'the toy could not save'; cd "$T"; cp -Rp p p0; cp -Rp gh gh0
reset() { cd "$T"; rm -rf p q gh; cp -Rp p0 p; cp -Rp gh0 gh; cp -Rp p q; cd p; }
over() { [ "$RC" = 0 ] || fail "$1: exit $RC"; [ -z "$(rr_head $OLD)" ] && [ "$(rr_lock $OLD)" = "$MV$NEW" ] || fail "$1: the move did not end"
  grep -q "^setup-answered key=state-repo value=\"$NEW\" words=\"yes, move them\"" .vid/plan/setup || fail "$1: the answer is not on record with the owner's words"; }
missing() { grep -q "the owner's yes.*not on record.*state-move $NEW --words" "$T/out" || fail "$1: the start does not say whose words are missing, and how to give them"; }
# 1
reset; D=$(rr_at $OLD)/hooks/update; cp "$D" "$T/hook"; printf '#!/bin/sh\n[ "$1" != refs/heads/vid-state/records ] || exit 1\n' > "$D"
G state-move $NEW --words 'yes, move them'; [ "$RC" = 4 ] || fail "1: with the line's save refused the move exited $RC, not 4"; cat "$T/hook" > "$D"
cd "$T/q"; C start; printf 'from q\n' > .vid/tell/q.md; C end; [ "$RC" = 0 ] || fail '1: the other folder did not save'
cd "$T/p"; C start; over 1; [ -f .vid/tell/q.md ] || fail "1: the other folder's save is not in the records"; C end; cd "$T/q"; C start; grep -q "the records moved to $NEW\|connect: ready" "$T/out" || fail '1: the other folder is not told'
# 2
reset; printf 'state-move to=%s from=%s words="" at=2026-12-15T10:00:00Z\n' $NEW $OLD >> .vid/tw/log; rr_saved || fail '2: no save'; H=$(rr_head $OLD)
for d in p q; do cd "$T/$d"; C start; [ "$RC" = 0 ] || fail "2 $d: the start did not go on at the old place (exit $RC)"; C end; done; cd "$T/p"; C start; missing 2; C end
case "$(rr_lock $OLD)" in $MV*) fail '2: the old lock is dated ahead with no words on record' ;; esac; G state-move $NEW --words 'yes, move them'; over 2
# 3
reset; printf 'state-move to=%s from=%s words="" at=2026-12-15T10:00:00Z\n' $NEW $OLD >> .vid/tw/log; rr_saved || fail '3: no save'; gh repo create $NEW --private > /dev/null
git --git-dir="$(rr_at $OLD)" push -q "$(rr_at $NEW)" vid-state/records; L=$(mktemp -d "$T/l.XXXXXX"); ( cd "$L" && git init -q . && printf 'session: %s%s\nmachine: -\nat: 4102444800\nafter: -\n' "$MV" $NEW > lock && git add lock && git -c user.name=a -c user.email=a@b commit -qm l && git push -q -f "$(rr_at $OLD)" HEAD:refs/heads/vid-state/lock )
C start; [ "$RC" = 1 ] || fail "3: between its two places the start exited $RC"; missing 3; [ -n "$(rr_head $OLD)" ] || fail '3: the old records were removed'
# the setting there already: still nothing without words
echo "state-repo: $NEW" >> .vid/tw/settings; G state-move --start; [ "$RC" = 1 ] && [ -n "$(rr_head $OLD)" ] || fail "3: with the setting written the move went on with no words (exit $RC)"; missing 3; grep -v '^state-repo:' .vid/tw/settings > "$T/s"; cat "$T/s" > .vid/tw/settings
G state-move $NEW --words 'yes, move them'; over 3; C start; [ "$RC" = 0 ] || fail "3: the next start exited $RC"; C end
echo 'state-move-words: ok'
