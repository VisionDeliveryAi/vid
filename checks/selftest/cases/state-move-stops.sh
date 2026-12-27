#!/bin/sh
# Purpose: selftest case — a move of the records stopped anywhere goes on by itself and loses nothing (RECORDS-REPO R2, §3.2). On
# fixtures/records.sh's project, its records saved at the spec repository, the act is killed, as by a machine going down (the fixture's git), before and
# after each push it makes, every one in turn. At each stop one of the two places holds the whole line of records from before the
# move, and the old branch is gone only when the new place's records name it. From each state so left, once, the next start (its move alone, at a
# stop before a push) goes on and asks nothing: ready, one line of records at
# the new place with the head from before the move in its history, its files compared one by one with those from before, the old
# branch gone, the old lock dated ahead, the next save at the new place alone. Then, apart: the folder lost after the old lock is dated
# ahead, an empty one goes on from the new place; the new repository deleted there, and after the setting: made and copied again;
# another name refused while a move is under way, in a folder that has not seen its line yet too; a push refused before the old lock is dated
# ahead, the start says so and goes on at the old place, and between that and the proof the start ends. ViD's console posted at the old
# place (LIVE-PANELS §4) is gone at each end, the new place holding one; its removal refused, the move is not ended and the next start
# goes on. The old place not as the move left
# it (its lock unread or removed, its head no ancestor of the new place's) is state-move-states'. Env: CHECKS.
# selftest-limit: 2700 s — 607 to 1372 s in earlier runs, 979 s alone; past 900 s in the suite
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"
fail() { echo "state-move-stops: ${W:-} ${K:-}: $*" >&2; cat "$T/out" >&2 2>/dev/null; [ ! -f "$T/stop.hit" ] || cat "$T/stop.hit" >&2; exit 1; }
OLD=owner/code-spec; NEW=owner/shop-state
rr_project "$T/p"; printf 'lane note\n' > .vid/tw/handed; C start; [ "$RC" = 0 ] && C end; [ "$RC" = 0 ] || fail 'the toy could not save'   # the refresh of checks/ committed, so no start of the case changes the project
 printf 'a second note\n' > .vid/tell/ben.md; rr_saved || fail 'the toy could not save again'
CB=vid-state/console; [ -n "$(rr_head $OLD $CB)" ] || fail 'the saves before the move posted no console'
H0=$(rr_head $OLD); rr_files $OLD "$T/before"; cd "$T"; cp -Rp p p0; cp -Rp gh gh0; rr_stopper
reset() { cd "$T"; rm -rf p gh e; cp -Rp p0 p; cp -Rp gh0 gh; cd p; rr_stop "$@"; }
has_() { _h=$(rr_head "$1"); [ -n "$_h" ] && git --git-dir="$(rr_at "$1")" merge-base --is-ancestor "$H0" "$_h" 2>/dev/null; }
whole() { rr_files "$1" "$T/after"; D=$(rr_same "$T/before" "$T/after"); [ -z "$D" ] || fail "$2: the records at $1 are not as before the move: $D"; }
early() { if has_ $OLD; then whole $OLD 'at the stop'; else has_ $NEW || fail 'at the stop no place holds the whole line of records'; whole $NEW 'at the stop'
    git --git-dir="$(rr_at $NEW)" show "$(rr_head $NEW):tw/settings" | grep -qx "state-repo: $NEW" || fail 'the old branch was removed before the new place named itself'; fi; }
done_() { [ "$RC" = 0 ] && { [ -n "${2:-}" ] || grep -qx 'connect: ready' "$T/out"; } || fail "$1: the start exited $RC"; ! grep -q '^ask \|records-place' "$T/out" || fail "$1: the owner is asked again"
  [ -z "$(rr_head $OLD)" ] || fail "$1: the old records branch is still there"; [ -z "$(rr_head $OLD $CB)" ] && [ -n "$(rr_head $NEW $CB)" ] || fail "$1: the console is still at the old place, or not at the new"; has_ $NEW || fail "$1: the new place has not the whole line of records"; whole $NEW "$1"
  [ "$(rr_lock $OLD)" = "the-records-moved-to-$NEW" ] || fail "$1: the old lock does not say where they went"; [ "$(cat .vid/state-at)" = "$(rr_head $NEW)" ] || fail "$1: the folder is not at the new place's head"
  printf 'later\n' > .vid/tell/later.md; if [ -n "${2:-}" ]; then G lock-take rr-next; G state-save; G lock-free; else C end; fi; [ "$RC" = 0 ] && git --git-dir="$(rr_at $NEW)" cat-file -e "$(rr_head $NEW):tell/later.md" 2>/dev/null && [ -z "$(rr_head $OLD)" ] || fail "$1: the next save did not go to the new place alone"
  git --git-dir="$(rr_at $NEW)" show "$(rr_head $NEW):tw/log" | grep -q "^state-cleared from=$OLD " || fail "$1: the move is not recorded as ended"; }
# every push in turn, before it and after it, each stop kept (s.<before|after><n>) for what follows. A stop whose two places and records are as at
# one gone on from already repeats its proof: it is looked at, not gone on from. A stop with no line kept asks the yes again (§3.2, after 1 and 2): there the act is run again
sig() { for r in $OLD $NEW; do _h=$(rr_head $r); echo "$r $([ -d "$(rr_at $r)" ] && git --git-dir="$(rr_at $r)" for-each-ref --format='%(refname)' | tr '\n' ' ') $([ -z "$_h" ] || git --git-dir="$(rr_at $r)" rev-list --count "$_h") $(rr_lock $r | sed -E 's/^(move|rr)-.*/a session/') $([ "$_h" = "$(cat .vid/state-at)" ] && echo here)"; done; sed 's/ at=.*//; s/ head=[^ ]*//' .vid/tw/log; cat .vid/tw/settings; }
K=1; A=''; N=0; : > "$T/seen"; while :; do for W in before after; do reset "$W" "$K"; G state-move $NEW --words 'yes, move them'
    [ -s "$T/stop.hit" ] || { [ "$RC" = 0 ] || fail "the move with no stop exited $RC"; break 2; }
    early; mkdir "$T/s.$W$K"; cp -Rp "$T/p" "$T/gh" "$T/s.$W$K"; case "$W$A$(rr_lock $OLD)" in afterthe-records-moved-to-*) A=$K ;; esac
    S=$(sig | cksum); ! grep -qxF "$S" "$T/seen" || continue; echo "$S" >> "$T/seen"; N=$((N + 1)); export VID_LOCK_COLD=0   # 15 minutes later, for the lock the dead act held
    L=$(grep -c '^state-move ' .vid/tw/log || true); if [ "$L" = 0 ]; then C start; [ "$RC" = 0 ] && grep -q '^connect records-place: ' "$T/out" || fail 'with no line kept the next start is not as today'; G state-move $NEW --words 'yes, move them'; [ "$RC" = 0 ] || fail "the move asked again exited $RC"; C end; fi
    if [ "$W" = before ]; then G state-move --start; done_ "the next start's move" act; else C start; done_ 'the next start'; fi; unset VID_LOCK_COLD; done; K=$((K + 1)); done
[ "$K" -ge 9 ] && [ "$N" -ge 9 ] || fail "only $((K - 1)) pushes were stopped, $N states gone on from: the move makes more"; [ -n "$A" ] || fail 'no push dates the old lock ahead'
echo "stopped before and after each of $((K - 1)) pushes, gone on from each of the $N states they leave"; W=''; K=''
at() { cd "$T"; rm -rf p gh e; cp -Rp "s.$1/p" p; cp -Rp "s.$1/gh" gh; cd p; rr_stop; }
export VID_LOCK_COLD=0; at "after$A"   # the push that dates the old lock ahead
# the folder lost after it: an empty one goes on from the new place
mkdir "$T/e"; cd "$T/e"; C start --state $NEW; done_ 'an empty folder'
# the new repository deleted after it, and after the setting
for K in "$A" $((A + 1)); do at "after$K"; rm -rf "$T/gh/repos/$(printf %s $NEW | tr / %)"; C start; done_ 'the new repository deleted'; done; K=''
# another name while a move is under way, before and after the lock is dated ahead
for K in "before$((A - 1))" "after$A"; do at "$K"; G state-move owner/another --words 'that one'; [ "$RC" = 1 ] && grep -q "the move to $NEW is under way" "$T/out" && [ ! -d "$(rr_at owner/another)" ] || fail 'another name was taken while a move is under way'; done; K=''
# the same from a folder older than the line: it restores the line and refuses; its next start ends the move the line names
at "before$A"; cp -Rp "$T/p0" "$T/e"; cd "$T/e"; G state-move owner/another --words 'that one'
[ "$RC" = 1 ] && grep -q "the move to $NEW is under way" "$T/out" && [ ! -d "$(rr_at owner/another)" ] && [ -n "$(rr_head $OLD)" ] || fail "a folder older than the move's line took another name (exit $RC)"; C start; done_ 'the older folder'
# a push refused, no stop: the copy's, the start goes on at the old place; the new setting's save, the start ends, and goes on once it can
deny() { _d=$(rr_at "$1")/hooks/update; cp "$_d" "$T/hook"; printf '#!/bin/sh\n[ "$1" != refs/heads/vid-state/records ] || exit 1\n' > "$_d"; }
allow() { cat "$T/hook" > "$(rr_at "$1")/hooks/update"; }
reset; gh repo create $NEW --private > /dev/null; deny $NEW; G state-move $NEW --words 'yes, move them'; [ "$RC" = 4 ] || fail "with the copy refused the move exited $RC, not 4"
C start; [ "$RC" = 0 ] && grep -q '^connect records-move: ' "$T/out" && ! grep -q '^the-records' .vid/lock-session || fail 'with the copy refused the start does not say so and go on'; [ "$(rr_lock $OLD)" = "$(cat .vid/lock-session)" ] || fail 'the start did not go on at the old place'; C end; [ "$RC" = 0 ] && has_ $OLD || fail 'the old place does not save'
allow $NEW; C start; done_ 'the copy allowed again'
at "after$A"; deny $NEW; C start; [ "$RC" = 1 ] && grep -q '^connect records-move: ' "$T/out" || fail "with the new place's save refused the start exited $RC, not 1"; has_ $OLD || fail 'the old records were removed unproved'; whole $OLD 'the save refused'
allow $NEW; C start; done_ 'the save allowed again'
# the old console's removal refused: the records whole at the new place, the move not ended; the start goes on and says so, each time, until it can
at "after$A"; _d=$(rr_at $OLD)/hooks/update; cp "$_d" "$T/hook"; printf '#!/bin/sh\n[ "$1" != refs/heads/%s ] || { echo "not this branch" >&2; exit 1; }\n' $CB > "$_d"
for k in 1 2; do C start; [ "$RC" = 0 ] && grep -q '^connect records-move: ' "$T/out" && grep -q "ViD's old console at $OLD could not be removed" "$T/out" || fail "the old console's removal refused: start $k exited $RC"
  has_ $NEW && whole $NEW 'the console refused' && [ -n "$(rr_head $OLD $CB)" ] && ! grep -q '^state-cleared ' .vid/tw/log || fail 'the old console'"'"'s removal refused, and the move is ended or the new place not whole'; C end; done
allow $OLD; C start; done_ 'the removal allowed again'
echo 'state-move-stops: ok'
