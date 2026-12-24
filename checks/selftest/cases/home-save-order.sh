#!/bin/sh
# Purpose: selftest case — a save puts the spec in its home, then the records (SPEC-ON-GITHUB R2, R5). The home's main is HEAD, its vid/<x> the
# project's refs/vid/<x>, vid/in-charge the record less the words and the state repository; the records hold no packed copy. A save with no change
# in the spec makes no call to the home. A records push that fails leaves the old records and the home ahead, and the next save ends it with no
# call to the home; so does a save cut off before this folder kept what it had pushed; so, twice, does one from another folder with another export and another applied/1,
# the commits of the save cut off kept on branches; and a commit amended after a save stays in the home while the saved records name it. A home push that fails leaves the records as they were, with GitHub's words. home-save: nothing while the
# home holds what stands, else the save, its refusal with the reason last; nothing with no home. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"; . "$CHECKS/selftest/fixtures/home.sh"
fail() { echo "home-save-order: ${m:-}: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
m=
hm_checks; hm_project "$T/a"; G home-save; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail 'home-save with no home says or does something'
hm_ref export 'an export'; hm_home; H=$(git rev-parse HEAD)
[ "$(hm_h)" = "$H" ] && [ "$(hm_h vid/export)" = "$(git rev-parse refs/vid/export)" ] || fail 'the home does not hold the spec'
git --git-dir="$(rr_at $HOM)" show vid/in-charge:in-charge > "$T/ic"; grep -q '^in-charge toy since=[^ ]* by=toy$' "$T/ic" && [ "$(sed -n 2p "$T/ic")" = "state-repo: $STR" ] && sed -n 3p "$T/ic" | grep -qxE 'spec-contract: [0-9]+' && [ "$(sed -n 4p "$T/ic")" = 'stages-closed: -' ] && [ "$(grep -c . "$T/ic")" = 4 ] || { cat "$T/ic" >&2; fail 'vid/in-charge is not the record less its words'; }
has() { git --git-dir="$(rr_at $STR)" cat-file -e "vid-state/records:$1" 2>/dev/null; }
! has home.bundle && has home.head && has tw/home-first && has tw/in-charge && ! has home-at || fail 'the records are not the home'"'"'s kind'
G home-save; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail 'home-save after a save did something'
hm_zero; echo a >> .vid/tell/ana.md; G state-save; [ "$RC" = 0 ] && grep -q 'the records saved' "$T/out" && [ "$(hm_calls)" = 0 ] || fail "a save with no change in the spec called the home $(hm_calls) times"
# another folder, at the saved records; then the first one's save is cut off between its two pushes
mkdir "$T/b"; cd "$T/b"; G state-restore $STR; [ "$RC" = 0 ] || fail 'a second folder could not restore'
cd "$T/a"; R0=$(rr_head $STR); hm_edit one; hm_ref applied/1 'taken over in a'; hm_no $STR; G home-save; [ "$RC" = 1 ] && tail -n 1 "$T/out" | grep -q 'refused — the records could not be pushed' || fail "a refused records push is not home-save's refusal, its reason last (exit $RC)"
[ "$(rr_head $STR)" = "$R0" ] && [ "$(hm_h)" = "$(git rev-parse HEAD)" ] || fail 'the home is not ahead of the old records'
hm_yes $STR; cp -R "$T/a" "$T/a2"; cd "$T/a2"; cp "$T/b/.vid/home-at" .vid/home-at; G state-save; [ "$RC" = 0 ] && ! grep -q kept "$T/out" || fail "a save cut off before .vid/home-at was written is not ended by the next (exit $RC)"
git --git-dir="$(rr_at $STR)" update-ref refs/heads/vid-state/records "$R0"; cd "$T/a"; cp -R "$T/a" "$T/a3"; cd "$T/a3"; hm_zero; G home-save; [ "$RC" = 0 ] && [ "$(rr_head $STR)" != "$R0" ] && [ "$(hm_calls)" = 0 ] || fail 'the next save did not end it, or called the home again'
git --git-dir="$(rr_at $STR)" update-ref refs/heads/vid-state/records "$R0"; O=$(git rev-parse HEAD); OX=$(git rev-parse refs/vid/applied/1)
for k in 1 2; do cp -R "$T/b" "$T/c$k"; cd "$T/b"; G lock-take s1; hm_edit "b$k"; hm_ref export "the export in b$k"; hm_ref applied/1 "taken over in b$k"; OE=$(hm_h vid/export); G state-save; [ "$RC" = 0 ] || fail "another folder did not end it (round $k, exit $RC)"
  [ "$(hm_h)" = "$(git rev-parse HEAD)" ] && [ "$(hm_h vid/applied/1)" = "$(git rev-parse refs/vid/applied/1)" ] || fail 'the home is not what the other folder saved'
  hm_ls > "$T/ls"; grep -q "^$O vid-kept/[^ ]*Z\$" "$T/ls" && grep -q "^$OX vid-kept/[^ ]*Z-vid-applied-1\$" "$T/ls" || { cat "$T/ls" >&2; fail "the cut off save's commits are on no branch (round $k)"; }
  grep -qx "ViD github: commits not made by this delivery were on the home's main: kept on vid-kept/[^ ]*Z" "$T/out" || fail 'the kept branch is not said'
  # cut off again, in the folder that stands beside: its home push goes over the one just made
  R0=$(rr_head $STR); cp -R "$T/b" "$T/d$k"; cd "$T/d$k"; hm_edit "d$k"; hm_ref applied/1 "taken over in d$k"; hm_no $STR; G state-save; [ "$RC" = 1 ] || fail 'the stand-in for a cut did not cut'; hm_yes $STR; O=$(git rev-parse HEAD); OX=$(git rev-parse refs/vid/applied/1); sleep 1; done
# a home push that fails
cd "$T/b"; hm_edit last; R0=$(rr_head $STR); hm_ls > "$T/l1"; hm_no $HOM; G state-save; [ "$RC" = 1 ] && [ "$(rr_head $STR)" = "$R0" ] && grep -q 'refused — .*GH013: a rule protects this repository' "$T/out" || fail 'a refused home push did not stop the save with GitHub'"'"'s words'; hm_ls | cmp -s - "$T/l1" || fail 'a refused home push moved something'
hm_yes $HOM; G state-save; [ "$RC" = 0 ] || fail 'the save after it was refused'
# amended after a save, then cut off: the saved records still name what was there
O=$(git rev-parse HEAD); OE=$(git rev-parse refs/vid/export); git -c core.hooksPath=/dev/null commit -q --amend -m 'last, in other words'; hm_ref export 'the export again'; hm_no $STR; G state-save; [ "$RC" = 1 ] && [ "$(hm_h)" = "$(git rev-parse HEAD)" ] || fail 'the stand-in for a cut did not cut'
mkdir "$T/f"; cd "$T/f"; G state-restore $STR; [ "$RC" = 0 ] && [ "$(git rev-parse HEAD) $(git rev-parse refs/vid/export)" = "$O $OE" ] || fail 'the home does not hold the commits the saved records name'
cd "$T/b"; hm_yes $STR; G state-save; [ "$RC" = 0 ] && ! grep -q 'not made by this delivery' "$T/out" || fail 'the save after it was refused, or calls its own commit someone else'"'"'s'
echo false > "$(dirname "$(rr_at $HOM)")/private"; hm_edit public; R0=$(rr_head $STR); G state-save; [ "$RC" = 1 ] && [ "$(rr_head $STR)" = "$R0" ] && grep -q 'is not a private repository' "$T/out" || fail 'a home made public was saved to'
echo 'home-save-order: ok'
