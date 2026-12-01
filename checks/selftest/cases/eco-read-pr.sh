#!/bin/sh
# Purpose: selftest case — EC-3.2, EC-3.3 (ECOSYSTEM): the read of the hub's open pull requests. On the made-up hub
# (fixtures/eco-hub.sh), Shop in GitHub auto with join's baseline: a new pull request is fetched into .vid/hub.git, listed in
# .vid/round/hub (its head against its base, its file and difference) and printed `hub-proposal #<n> <head12>` at every read until
# this system judges that head (a `judged-pr` record of .vid/hub/log, written here directly: judged-pr is another part's); a moved
# head is a proposal again. With 101 open pull requests (two pages of the listing) every one is listed, the oldest, on the second
# page, included.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-read-pr: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
eco_mode auto || fail 'the scene is wrong: GitHub auto could not be set'
E=$CHECKS/ecosystem.sh
rd() { sh "$E" read > "$T/out" 2> "$T/err" || { cat "$T/err" >> "$T/out"; fail "the read failed: $(head -n 1 "$T/err")"; }; }
fetches() { grep -c '^acme-eco/hub url$' "$FAKEGH/reads" 2>/dev/null || true; }
jpr() { printf '2026-11-30T10:00:00Z\tjudged-pr\t%s\t%s\tfine\tShop does not use what it changes\n' "$1" "$2" >> .vid/hub/log; }

sh "$E" baseline > "$T/out" 2>&1 || fail 'the baseline was refused'
rd; [ ! -s "$T/out" ] || fail 'the first read after the baseline prints something'
eco_hub_show interfaces/I-07/interface.md > "$T/i"; printf 'v2 | drafted | due 2027-02-01\n' >> "$T/i"
N=$(eco_hub_pr vid-eco/orders-1 'I-07 v2 drafted' interfaces/I-07/interface.md "$T/i") || fail 'the scene is wrong: the pull request could not be made'
H1=$(git --git-dir="$ECO_BARE" rev-parse "refs/pull/$N/head")
f0=$(fetches); rd
[ "$(fetches)" = $((f0 + 1)) ] || fail 'a new pull request did not make the read fetch once'
git --git-dir=.vid/hub.git cat-file -e "$H1^{commit}" || fail 'the pull request'"'"'s head is not in .vid/hub.git'
grep -qx "hub-proposal #$N $(printf %.12s "$H1")" "$T/out" || fail "the read does not print hub-proposal #$N <head12>"
grep -q 'interfaces/I-07/interface.md' .vid/round/hub && grep -q 'v2 | drafted | due 2027-02-01' .vid/round/hub || fail '.vid/round/hub does not list the pull request'"'"'s file and difference'
! grep -q '^hub-changed' "$T/out" || fail 'a pull request alone prints hub-changed'
rd; grep -qx "hub-proposal #$N $(printf %.12s "$H1")" "$T/out" || fail 'the unjudged proposal stops showing'
jpr "$N" "$H1"; rd; [ ! -s "$T/out" ] || fail 'a proposal judged at its head still prints a line'

# a moved head is a proposal again
H2=$(eco_hub_move "$N" 'I-07 v2: its date' interfaces/I-07/interface.md "$T/i") || fail 'the scene is wrong: the head could not be moved'
rd; grep -qx "hub-proposal #$N $(printf %.12s "$H2")" "$T/out" || fail 'a moved head is not a proposal again'
jpr "$N" "$H2"; rd; [ ! -s "$T/out" ] || fail 'the moved head judged still prints a line'

# 101 open pull requests: every one listed, the oldest on the second page included
i=1; while [ $i -le 100 ]; do printf 'free text %s\n' "$i" > "$T/s"
  eco_hub_pr "vid-eco/desk-$i" "Desk $i" "systems/desk-$i/system.md" "$T/s" > /dev/null || fail 'the scene is wrong: a pull request could not be made'; i=$((i + 1)); done
printf 'v2 | drafted | due 2027-03-01\n' >> "$T/i"
H3=$(eco_hub_move "$N" 'I-07 v2: a later date' interfaces/I-07/interface.md "$T/i") || fail 'the scene is wrong: the head could not be moved'
rd; [ "$(grep -c '^pr	' .vid/hub/seen)" = 101 ] || fail ".vid/hub/seen holds $(grep -c '^pr	' .vid/hub/seen) open pull requests, not 101"
[ "$(grep -c '^hub-proposal #' "$T/out")" = 101 ] || fail "the read prints $(grep -c '^hub-proposal #' "$T/out") proposals, not 101"
grep -qx "hub-proposal #$N $(printf %.12s "$H3")" "$T/out" || fail 'the oldest open pull request, the 101st listed, is left out'
exit 0
