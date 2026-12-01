#!/bin/sh
# Purpose: selftest case — EC-3.4, EC-7.3.2 (ECOSYSTEM): `ecosystem.sh judged-pr #<n> <head> fine|breaks "<why>"` and `impact #<n>
# post`, on a made-up hub pull request (fixtures/eco-hub.sh), Shop judging. GitHub manual: judged-pr records `judged-pr` in
# .vid/hub/log and posts nothing; `impact #<n>` shows the recorded verdict as not posted; `impact #<n> post` posts it once, as
# `ViD shop at <head12>: breaks … because …`, and records `posted`; a second post posts nothing. GitHub auto: judged-pr posts the
# verdict itself and records `posted`. Develop: `impact #<n>` fetches the pull request into .vid/hub.git, never into the owner's
# clone. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-impact-post: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
E=$CHECKS/ecosystem.sh
IF=interfaces/I-07/interface.md; TB=$(printf '\t')
eco_mode develop || fail 'the scene is wrong: the owner'"'"'s clone could not be made'   # the clone, made before the pull request
eco_hub_show "$IF" > "$T/i0"; sed 's/places an order through I-07/places an order, with its lines, through I-07/' "$T/i0" > "$T/i1"
N=$(eco_hub_pr i07-rows "I-07 v1: a row's words" "$IF" "$T/i1") || fail 'the scene is wrong: the pull request could not be made'
H=$(git --git-dir="$ECO_BARE" rev-parse "refs/pull/$N/head"); H12=$(printf '%s' "$H" | cut -c1-12); C=$ECO_HD/prs/$N/comments
ncom() { ls "$C" 2>/dev/null | grep -c . || true; }
WHY="the order state shown because v1's state field is renamed"

# GitHub manual: recorded alone
eco_mode manual || fail 'the scene is wrong: Shop could not be put in GitHub manual'
sh "$E" judged-pr "#$N" "$H" breaks "$WHY" > "$T/out" 2>&1 || fail 'judged-pr failed in GitHub manual'
grep -q "${TB}judged-pr${TB}$N${TB}$H${TB}breaks${TB}$WHY\$" .vid/hub/log || fail 'judged-pr is not recorded in .vid/hub/log'
[ "$(ncom)" = 0 ] || fail 'judged-pr posted a comment in GitHub manual'
! grep -q "${TB}posted${TB}" .vid/hub/log || fail 'a post is recorded though nothing was posted'
sh "$E" impact "#$N" > "$T/out" 2>&1 || fail "impact #$N failed"
grep -qxF "verdict shop breaks — $WHY (recorded here, not posted)" "$T/out" || fail 'impact does not show the recorded verdict as not posted'
[ "$(ncom)" = 0 ] || fail 'impact posted without post'
sh "$E" impact "#$N" post > "$T/out" 2>&1 || fail "impact #$N post failed"
[ "$(ncom)" = 1 ] && grep -qxF "ViD shop at $H12: breaks $WHY" "$C/1" || fail "impact #$N post did not post the recorded verdict once, as ViD shop at $H12: breaks …"
grep -q "${TB}posted${TB}$N${TB}$H\$" .vid/hub/log || fail 'the post is not recorded'
sh "$E" impact "#$N" post > "$T/out" 2>&1 || fail "a second impact #$N post failed"
[ "$(ncom)" = 1 ] || fail 'a verdict already posted was posted again'
sh "$E" impact "#$N" > "$T/out" 2>&1 || fail "impact #$N failed"
grep -qxF "verdict shop breaks — $WHY" "$T/out" || fail 'the posted verdict is not read back from its comment'

# GitHub auto: judged-pr posts
eco_mode auto || fail 'the scene is wrong: Shop could not be put in GitHub auto'
sh "$E" judged-pr "#$N" "$H" fine 'the rows Shop reads are unchanged' > "$T/out" 2>&1 || fail 'judged-pr failed in GitHub auto'
[ "$(ncom)" = 2 ] && grep -qxF "ViD shop at $H12: fine" "$C/2" || fail "judged-pr did not post ViD shop at $H12: fine in GitHub auto"
[ "$(grep -c "${TB}posted${TB}$N${TB}$H\$" .vid/hub/log)" = 2 ] || fail "GitHub auto's post is not recorded"
sh "$E" impact "#$N" > "$T/out" 2>&1 || fail "impact #$N failed"; grep -qxF 'verdict shop fine' "$T/out" || fail 'the newest verdict at the head is not the one shown'

# develop: impact #<n> fetches into .vid/hub.git, not the clone
eco_mode develop || fail 'the scene is wrong: Shop could not be put in develop'; rm -rf .vid/hub.git
git -C "$T/hub-clone" for-each-ref > "$T/refs0"
sh "$E" impact "#$N" > "$T/out" 2>&1 || fail "impact #$N failed in develop"
[ "$(git --git-dir=.vid/hub.git rev-parse "refs/hub/pr/$N" 2>/dev/null)" = "$H" ] || fail "develop's impact #$N did not fetch the pull request into .vid/hub.git"
git -C "$T/hub-clone" for-each-ref > "$T/refs1"; cmp -s "$T/refs0" "$T/refs1" || fail "develop's impact #$N changed the owner's clone"
! git -C "$T/hub-clone" cat-file -e "$H^{commit}" 2>/dev/null || fail "develop's impact #$N fetched into the owner's clone"
exit 0
