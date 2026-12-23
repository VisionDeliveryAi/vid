#!/bin/sh
# Purpose: selftest case — what others put on the home's branches (SPEC-ON-GITHUB R2). A commit made by hand on main during a run is kept on
# vid-kept/<time>, said in one line, and the save goes on; a main put back to an earlier commit, or removed, is brought forward, nothing kept; one
# that moves again during the save refuses it. With no lock held, or the lock lost to another session between the first read and the push, nothing
# of the other's moves; the same when another folder saved in between. A home someone else opened refuses the save, nothing moves, and what its
# file says is kept in .vid/home-claim. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"; . "$CHECKS/selftest/fixtures/home.sh"
fail() { echo "home-foreign: ${m:-}: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
m=
hm_checks; hm_project "$T/a"; hm_home; hm_git; HR=$(rr_at $HOM)
hand() { rm -rf "$T/hand"; git clone -q "$HR" "$T/hand" 2>/dev/null; echo "$1" > "$T/hand/byhand"; git -C "$T/hand" add byhand; git -C "$T/hand" commit -qm "$1"; git -C "$T/hand" push -q origin HEAD:main 2>/dev/null; BH=$(git -C "$T/hand" rev-parse HEAD); }
good() { [ "$RC" = 0 ] && [ "$(hm_h)" = "$(git rev-parse HEAD)" ] && [ "$(rr_head $STR)" = "$(cat .vid/state-at)" ] || fail "$1 (exit $RC)"; }
hand 'by hand'; hm_edit one; G state-save; good 'a commit by hand stopped the save'; hm_ls | grep -q "^$BH vid-kept/[^ ]*Z\$" || fail 'the commit by hand is on no branch'; [ "$(tail -n 1 "$T/out" | grep -c "were on the home's main: kept on vid-kept/")" = 1 ] || fail 'the kept branch is not said'
N=$(hm_ls | grep -c vid-kept/); git --git-dir="$HR" update-ref refs/heads/main "$(git rev-parse HEAD~1)"; hm_edit two; G state-save; good 'a rewound main was not brought forward'
git --git-dir="$HR" update-ref -d refs/heads/main; hm_edit three; G state-save; good 'a removed main was not put back'; [ "$(hm_ls | grep -c vid-kept/)" = "$N" ] || fail 'an earlier commit of the spec was put aside'
# a second surprise in one save
hand 'again by hand'; cat > "$T/onpush" <<Y
[ "\$1" != 2 ] || { cd "$T/hand" && git commit -q --allow-empty -m 'and once more' && git push -q origin HEAD:main; }
Y
hm_edit four; hm_zero; R0=$(rr_head $STR); G state-save; [ "$RC" = 1 ] && grep -q 'changed again during the save' "$T/out" && [ "$(rr_head $STR)" = "$R0" ] && [ "$(hm_h)" = "$(git -C "$T/hand" rev-parse HEAD)" ] || fail "a second surprise was not refused, or something moved (exit $RC)"
rm -f "$T/onpush"; G state-save; good 'the save after it was refused'
# two put aside at the same second of the clock: the first one's branch is never written over
printf '#!/bin/sh\ncase "$*" in *%%H-%%M-%%SZ*) echo 2026-12-21T10-00-00Z ;; *) exec "%s" "$@" ;; esac\n' "$(command -v date)" > "$T/hmbin/date"; chmod +x "$T/hmbin/date"; for k in one two; do hand "at one time, $k"; hm_edit "t$k"; G state-save; [ $k = two ] || { good 'the first at one time was refused'; X1=$BH; }; done
[ "$RC" = 1 ] && hm_ls | grep -q "^$X1 vid-kept/2026-12-21T10-00-00Z\$" && [ "$(hm_h)" = "$BH" ] || fail 'a commit put aside was written over by the next'; rm -f "$T/hmbin/date"; hash -r; G state-save; good 'the save after it was refused'
# the lock lost between the first read and the push
mkdir "$T/b"; cd "$T/b"; G state-restore $STR; [ "$RC" = 0 ] || fail 'a second folder could not restore'; cd "$T/a"
hand 'a third'; hm_edit five; printf '[ "$1" != 1 ] || { cd "%s"; VID_LOCK_COLD=0 sh "%s/github.sh" lock-take s2; }\n' "$T/b" "$CHECKS" > "$T/onpush"; hm_zero; hm_ls > "$T/l1"; R0=$(rr_head $STR); G state-save
[ "$(rr_lock $STR)" = s2 ] || fail 'the stand-in for the other session did not take the lock'; [ "$RC" = 1 ] && grep -q "put aside only under this session's lock" "$T/out" && hm_ls | cmp -s - "$T/l1" && [ "$(rr_head $STR)" = "$R0" ] || fail "a session that lost the lock moved another's commits (exit $RC)"
rm -f "$T/onpush"; rr_free $STR; G state-save; [ "$RC" = 1 ] && hm_ls | cmp -s - "$T/l1" || fail 'commits were put aside with no lock held'
G lock-take s1; printf '[ "$1" != 1 ] || git --git-dir="%s" update-ref refs/heads/vid-state/records "%s"\n' "$(rr_at $STR)" "$(git --git-dir="$(rr_at $STR)" rev-parse "$R0~1")" > "$T/onpush"; hm_zero; G state-save; [ "$RC" = 1 ] && grep -q 'another folder saved meanwhile' "$T/out" && hm_ls | cmp -s - "$T/l1" || fail 'commits were put aside after another folder saved'
rm -f "$T/onpush"; git --git-dir="$(rr_at $STR)" update-ref refs/heads/vid-state/records "$R0"; G state-save; good 'the save under the lock was refused'
# someone else opened it
git --git-dir="$HR" show vid/in-charge:in-charge | grep -v '^state-repo:' > "$T/c"; echo 'in-charge ben since=2026-12-20T10:00:00Z by=ben' >> "$T/c"; cp "$T/c" "$T/hand/in-charge"; X=$(git --git-dir="$HR" commit-tree "$(printf '100644 blob %s\tin-charge\n' "$(git --git-dir="$HR" hash-object -w "$T/c")" | git --git-dir="$HR" mktree)" -m opened); git --git-dir="$HR" update-ref refs/heads/vid/in-charge "$X"
hm_edit six; hm_ls > "$T/l1"; for k in 1 2; do G state-save; [ "$RC" = 1 ] && grep -q 'ben opened the spec since 2026-12-20 to plan it' "$T/out" && hm_ls | cmp -s - "$T/l1" && [ "$(rr_head $STR)" = "$(cat .vid/state-at)" ] || fail "a home someone else opened was written to (save $k, exit $RC)"; cmp -s "$T/c" .vid/home-claim || fail 'the claim is not kept as it was found'; done
# taken over, as a start writes it: the next push goes over the claim
{ echo 'in-charge ben since=2026-12-20T10:00:00Z by=ben words="-"'; echo 'in-charge toy since=2026-12-21T10:00:00Z by=toy words="mine again"'; } >> .vid/tw/in-charge; G state-save; good 'the save after the take-over was refused'; [ ! -e .vid/home-claim ] && git --git-dir="$HR" show vid/in-charge:in-charge | grep -q '^in-charge toy since=2026-12-21T10:00:00Z by=toy$' || fail 'the take-over did not reach the home'
echo 'home-foreign: ok'
