#!/bin/sh
# Purpose: selftest case — the start and the end of a spec folder (SPEC-ON-GITHUB part 2, R18). The start brings a clean folder to the home's main and its closed
# stages, says where it is and who is in charge, and ends ready; it takes no lock, restores and saves no record, refreshes nothing and writes nothing on GitHub.
# Work not handed in (a spec file changed, a design file new), a commit made here, GitHub not read: said, the folder left as it is, ready all the same. A main
# somebody merged into by hand, which the planner puts aside, holds the folder at no commit of theirs. The two sides too far apart: why, exit 1, not ready.
# The start of a run, of a restore or of /vid mode is refused; the lock, a save and a landing refuse by themselves; copy held is silent. The end says and does nothing.
# Without the file the start and the end are the delivery's. Env: CHECKS.
# selftest-reads: the files checks/lib.sh — the number of the contract between the spec side and the planner
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "spec-folder-connect: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
for f in planner-toy tickets manual records home change; do . "$CHECKS/selftest/fixtures/$f.sh"; done
C() { RC=0; sh "$CHECKS/connect.sh" "$@" > "$T/out" 2> "$T/err" || RC=$?; }
S() { cd "$T/w"; FAKE_GH_LOGIN=ben; export FAKE_GH_LOGIN; }
at() { git rev-parse --short=12 "${1:-HEAD}"; }
ready() { [ "$RC" = 0 ] && [ "$(tail -n 1 "$T/out")" = 'connect: ready' ] && grep -qxF "connect spec-folder: $HOM at $(at); in charge: toy" "$T/out" || fail "$1 (exit $RC)"; }
none() { [ "$(hm_ls | cksum; hm_ls "$STR" | cksum)" = "$A" ] && [ ! -s "$T/gh/writes" ] || fail "$1: something on GitHub changed"; [ -z "$(find .vid -name 'in-charge*' -o -name 'lock*' -o -name state-at -o -name home-at -o -name connect-stage -o -name refresh-no)" ] || fail "$1: the folder holds what is the delivery's"; }
move() { ch_p; hm_edit "$1"; G state-save; [ "$RC" = 0 ] || fail 'not saved'; H=$(hm_h); S; }
ch_project auto; ch_open "$T/w" ben; A=$(hm_ls | cksum; hm_ls "$STR" | cksum); hm_zero
# opened, then started
C start; ready 'the first start'; none 'the first start'; [ "$(grep -c '^connect spec-folder: ' "$T/out")" = 1 ] && [ -z "$(git status --porcelain)" ] || fail 'a clean folder says more, or .vid/ stands in it as work'
G copy held; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail 'copy held is not silent'
# main moved, a stage closed since
ch_p; echo 'stage-closed 1 | at=2026-12-01' >> .vid/tw/handed; move 'one more line'; A=$(hm_ls | cksum; hm_ls "$STR" | cksum); hm_zero; C start; ready 'a start after main moved'; none 'a start after main moved'
[ "$(git rev-parse HEAD)" = "$H" ] && grep -q 'one more line' PRD.md && grep -q '^stage-closed 1 ' .vid/tw/handed && [ -z "$(git status --porcelain)" ] || fail 'the folder is not at main, or lacks the closed stage'
# work not handed in: a spec file changed, then a design file new
ch_row 'with no sign-in' 'at once, with no sign-in'; cp INVENTORY.md "$T/mine"; H0=$H; move 'a second line'; C start; ready 'a start over work'; grep -qxF "connect spec-folder: a change not handed in yet is here, so the folder stays at $(at "$H0"); the spec is at $(at "$H")" "$T/out" || fail 'the work is not said'
[ "$(git rev-parse HEAD)" = "$H0" ] && cmp -s INVENTORY.md "$T/mine" && ! grep -q 'a second line' PRD.md || fail 'work not handed in was touched'
git checkout -q -- INVENTORY.md; mkdir -p design; echo x > design/new.css; C start; ready 'a start over a new design file'; [ "$(git rev-parse HEAD)" = "$H0" ] && [ -f design/new.css ] || fail 'a new design file does not hold the folder'
# GitHub not read
rm -r design/new.css; mv "$HOMR" "$HOMR.away"; VID_NET_WAIT=0; export VID_NET_WAIT; C start; ready 'a start without GitHub'; grep -q "^connect spec-folder: GitHub could not be read, so the folder stays at $(at "$H0") and nothing can be handed in yet: " "$T/out" && [ "$(git rev-parse HEAD)" = "$H0" ] || fail 'without GitHub'; mv "$HOMR.away" "$HOMR"; unset VID_NET_WAIT
# a pull request merged by hand, the folder there, then put aside by the planner
rm -rf "$T/o"; git clone -q "$HOMR" "$T/o"; ( cd "$T/o"; git checkout -q main 2>/dev/null || :; echo 'by hand' >> PRD.md; git commit -qam 'merged by hand'; git push -q "$HOMR" HEAD:main ); C start; ready 'a start at a merge by hand'; [ "$(git rev-parse HEAD)" = "$(git -C "$T/o" rev-parse HEAD)" ] || fail 'the folder is not at main'
ch_p; rm -f .vid/home-at; G state-save; [ "$(hm_h)" = "$H" ] || fail 'the planner did not put its main back'; S; C start; ready 'a start after main was put back'; [ "$(git rev-parse HEAD)" = "$H" ] && ! grep -q 'by hand' PRD.md || fail 'the folder is held at a commit the spec does not have'
# a commit made here
echo mine >> PRD.md; ch_quick 'made here'; M=$(git rev-parse HEAD); C start; ready 'a start over a commit made here'; [ "$(git rev-parse HEAD)" = "$M" ] && grep -qF 'commits made here are not in the spec, so the folder stays' "$T/out" || fail 'a commit made here was dropped, or is not said'; git reset -q --hard "$H"
# what is the delivery's refuses, or is refused; the end
A=$(hm_ls | cksum; hm_ls "$STR" | cksum); hm_zero; for a in --run '--state owner/shop-state' '--take-over yes'; do C start $a; [ "$RC" = 1 ] && grep -q '^connect spec-folder: .* nothing was done here$' "$T/out" && ! grep -q '^connect: ready' "$T/out" || fail "start $a (exit $RC)"; done
VID_CALLER=mode; export VID_CALLER; C start; unset VID_CALLER; [ "$RC" = 1 ] || fail "/vid mode's start"; for a in 'lock-take s9' state-save; do G $a; [ "$RC" != 0 ] || fail "github.sh $a does not refuse"; done
ch_row 'with no sign-in' 'at once, with no sign-in'; ch_draft '/vid fix: seen: the old words ; right: at once ; stays: the rest'; RC=0; sh "$CHECKS/land.sh" "$DN" --words yes > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] && [ "$(git rev-parse HEAD)" = "$H" ] || fail 'a draft lands in a spec folder'
C end; [ "$RC" = 0 ] && [ ! -s "$T/out" ] && [ ! -s "$T/err" ] || fail "the end (exit $RC)"; none 'the end'
# without the file the end is the delivery's: the records and the spec saved, the lock freed
ch_p; CLAUDE_CODE_SESSION_ID=s1; export CLAUDE_CODE_SESSION_ID; mkdir -p checks; printf 'exec sh "%s/github.sh" "$@"\n' "$CHECKS" > checks/github.sh; hm_ls "$STR" | grep -q ' vid-state/lock$' || fail 'the delivery holds no lock before its end'
hm_edit 'at the end'; C end; [ "$RC" = 0 ] && [ "$(hm_h)" = "$(git rev-parse HEAD)" ] && ! hm_ls "$STR" | grep -q ' vid-state/lock$' || fail "the delivery's end does not save or free (exit $RC)"; unset CLAUDE_CODE_SESSION_ID; S
# too far apart
SC=$(sed -n 's/^SPECCONTRACT=\([0-9]*\).*/\1/p' "$CHECKS/lib.sh"); rm -rf "$T/o"; git init -q "$T/o"; git --git-dir="$HOMR" show vid/in-charge:in-charge | sed "s/^spec-contract: .*/spec-contract: $((SC + 2))/" > "$T/o/in-charge"; ( cd "$T/o"; git add in-charge; git commit -qm x; git push -qf "$HOMR" HEAD:vid/in-charge )
C start; [ "$RC" = 1 ] && grep -q '^connect spec-folder: .*update the plugin; nothing was done here$' "$T/out" && ! grep -q '^connect: ready' "$T/out" || fail "too far apart (exit $RC)"
# the file gone: the delivery's own start, which this folder cannot pass
rm .vid/spec-folder; C start; [ "$RC" = 1 ] && grep -q '^connect mode: GitHub manual keeps ' "$T/out" || fail 'without the file the start is not the delivery'"'"'s'
echo 'spec-folder-connect: ok'
