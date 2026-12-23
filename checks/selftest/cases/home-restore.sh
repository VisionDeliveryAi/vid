#!/bin/sh
# Purpose: selftest case — a restore takes the spec from its home (SPEC-ON-GITHUB R3). In an empty folder, one behind, one ahead of the commit
# the records name and one with commits of its own beside it, the folder is at that commit and refs/vid/* are as the records list them; the commits it
# held alone are on a branch vid-kept/<time>, named in the last line; with an uncommitted change to a tracked file it is refused, nothing changed. A
# folder whose records are current makes no call to the home. No access to the home is a refusal that names it, an empty one is not taken for it; a
# commit the home lacks comes from the records' packed copy when they hold one, an empty one counting as none, else refused; an empty folder stays
# empty at each refusal. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"; . "$CHECKS/selftest/fixtures/home.sh"
fail() { echo "home-restore: ${m:-}: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
m=
hm_checks; hm_project "$T/a"; hm_ref export 'an export'; hm_home; R=$(rr_at $STR); HR=$(rr_at $HOM)
at() { [ "$RC" = 0 ] || fail "$1: refused (exit $RC)"; { git rev-parse HEAD; git for-each-ref --format='%(objectname) %(refname)' refs/vid/; } | cmp -s - "$T/want" || fail "$1: the folder is not what the records name"; [ -z "$(git status --porcelain --untracked-files=no)" ] || fail "$1: the files are not the commit's"; [ -z "$(git for-each-ref refs/vid-take)" ] || fail "$1: a scratch ref is left"; }
want() { { git rev-parse HEAD; git for-each-ref --format='%(objectname) %(refname)' refs/vid/; } > "$T/want"; }
no() { [ "$RC" = 1 ] && grep -q "$2" "$T/out" || fail "$1: not refused as '$2' (exit $RC)"; [ -z "$(ls -A)" ] || fail "$1: the empty folder is not empty any more"; }
want; mkdir "$T/b"; cd "$T/b"; G state-restore $STR; at 'an empty folder'; [ "$(git symbolic-ref --short HEAD)" = main ] && [ -z "$(git remote)" ] || fail 'an empty folder: not on main, or a remote is kept'; cmp -s .vid/home-at "$T/a/.vid/home-at" || fail 'an empty folder: .vid/home-at is not what the saving folder has'
hm_zero; G state-restore; [ "$RC" = 0 ] && [ "$(hm_calls)" = 0 ] && G home-save && [ ! -s "$T/out" ] || fail 'a current folder called the home'
cp -R "$T/b" "$T/ahead"; cp -R "$T/b" "$T/beside"; cp -R "$T/b" "$T/dirty"; cp -R "$T/b" "$T/detached"
cd "$T/ahead"; hm_edit one; hm_edit 'two, never saved'; X1=$(git rev-parse HEAD)
cd "$T/a"; git fetch -q "$T/ahead" HEAD; git -c core.hooksPath=/dev/null merge -q --ff-only FETCH_HEAD~1; hm_ref export 'the next export'; hm_ref applied/1 'taken over'; G state-save; [ "$RC" = 0 ] || fail 'the toy could not save'; want
cd "$T/b"; G state-restore; at 'a folder behind'; ! grep -q vid-kept "$T/out" || fail 'a folder behind: something was kept'
cd "$T/ahead"; G state-restore; at 'a folder ahead'; tail -n 1 "$T/out" | grep -q 'kept here on the branch vid-kept/' || fail 'a folder ahead: its kept branch is not in the last line'; [ "$(git for-each-ref --format='%(objectname)' refs/heads/vid-kept/)" = "$X1" ] || fail 'a folder ahead: its commit is on no branch'
cd "$T/beside"; hm_edit 'beside, never saved'; hm_ref applied/1 'another take-over'; hm_ref applied/7 'one of its own'; X1=$(git rev-parse HEAD); X2=$(git rev-parse refs/vid/applied/1); X3=$(git rev-parse refs/vid/applied/7); G state-restore; at 'a folder beside'; [ "$(git for-each-ref --format='%(objectname)' refs/heads/vid-kept/ | sort)" = "$(printf '%s\n' "$X1" "$X2" "$X3" | sort)" ] || fail 'a folder beside: not every commit of its own is on a branch'
cd "$T/detached"; git checkout -q --detach; hm_edit 'detached, never saved'; X1=$(git rev-parse HEAD); G state-restore; at 'a detached folder'; git for-each-ref --format='%(objectname)' refs/heads/vid-kept/ | grep -qx "$X1" || fail 'a detached folder: its commit is on no branch'
cd "$T/dirty"; hm_edit 'never saved'; echo 'not committed' >> PRD.md; git rev-parse HEAD > "$T/h1"; cksum PRD.md > "$T/p1"; G state-restore; [ "$RC" = 1 ] && grep -q 'the project is not behind the saved one' "$T/out" && git rev-parse HEAD | cmp -s - "$T/h1" && cksum PRD.md | cmp -s - "$T/p1" && [ -z "$(git for-each-ref refs/heads/vid-kept/)" ] || fail 'a folder with uncommitted changes was not refused, or changed'
# the home ahead of the records: the folder goes to the commit they name
cd "$T/a"; hm_edit three; hm_no $STR; G state-save; [ "$RC" = 1 ] || fail 'the stand-in for a cut did not cut'; hm_yes $STR; mkdir "$T/e"; cd "$T/e"; G state-restore $STR; at 'a home ahead'
# no access; unread; public
mkdir "$T/n"; cd "$T/n"; D=$(dirname "$HR"); mv "$D" "$T/away"; G state-restore $STR; no 'no access' "you can open the records in $STR but not the spec's home $HOM: its owner lets you in on GitHub"; mv "$T/away" "$D"
echo "$T/nowhere.git" > "$D/remote"; VID_NET_WAIT=0; export VID_NET_WAIT; G state-restore $STR; no 'out of reach' "the spec's home $HOM could not be read"; echo "$HR" > "$D/remote"; unset VID_NET_WAIT
# a commit the home lacks
B=$(sed -n 1p "$T/want"); git --git-dir="$HR" for-each-ref --format='delete %(refname)' refs/heads/ | git --git-dir="$HR" update-ref --stdin; G state-restore $STR; no 'no packed copy' "the spec's home $HOM does not hold the commit"
R0=$(rr_head $STR); pack() { rm -rf "$T/rw"; git clone -q "$R" "$T/rw" -b vid-state/records 2>/dev/null; cat "$1" > "$T/rw/home.bundle"; git -C "$T/rw" add -f home.bundle; git -C "$T/rw" commit -qm packed; git -C "$T/rw" push -q origin HEAD:vid-state/records 2>/dev/null; }
pack /dev/null; G state-restore $STR; no 'an empty packed copy' "does not hold the commit"
(cd "$T/b" && git bundle create -q "$T/bundle" --all); pack "$T/bundle"; G state-restore $STR; at 'a packed copy'; hm_edit four; G lock-take s1; G state-save; [ "$RC" = 0 ] && [ "$(hm_h)" = "$(git rev-parse HEAD)" ] && [ "$(hm_h vid/applied/1)" = "$(git rev-parse refs/vid/applied/1)" ] && ! git --git-dir="$R" cat-file -e vid-state/records:home.bundle 2>/dev/null || fail 'the save after a packed copy did not fill the home, or kept the packed copy'
echo 'home-restore: ok'
