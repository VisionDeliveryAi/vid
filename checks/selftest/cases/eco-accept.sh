#!/bin/sh
# Purpose: selftest case — EC-8 (ECOSYSTEM): `accept`, the ecosystem owner's verb, on the made-up hub (fixtures/eco-hub.sh) from
# Shop's folder in GitHub auto. A hub pull request from Orders adds I-07 v2 (a new major version); a comment of Orders' names its
# first head, then the head moves (the provider team's interfaces/I-07/changes/2.0.md added) and Shop's comment names the new
# head. `accept #<n>` alone shows the page: what the change is and that it needs the owner's ratification, each system breaks,
# fine or not judged by the comments naming the current head alone (Shop fine; Orders, whose comment names the old head, not
# judged), check's result, the schema difference there, and the line `/vid:vid-ecosystem accept #<n> <head12> "<your words>"`;
# nothing merged, nothing posted, nothing recorded. The head without words, or empty words, is refused, nothing merged. With the
# owner's words and that head, under .vid/ecosystem's `bypass: yes`: one `gh pr merge` on the hub alone, at that head (the hub's
# new main a merge whose second parent is it), nothing pushed, the owner's words posted on the pull request, `accepted <n>
# <head> <words>` in .vid/hub/log, and --admin said. The real check and impact run. Env:
# CHECKS.
# selftest-reads: the files checks/ecosystem.sh — the script it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-accept: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
eco_mode auto || fail 'the scene is wrong: GitHub auto could not be set'
E=$CHECKS/ecosystem.sh
[ -f "$E" ] && grep -q '^  accept)' "$E" || fail 'there is no ecosystem.sh accept'
acc() { RC=0; sh "$E" accept "$@" > "$T/out" 2>&1 || RC=$?; }
ok() { grep -qF -- "$1" "$T/out" || fail "the page does not say: $1"; }
TB=$(printf '\t')

# Orders proposes I-07 v2; Orders' comment names its first head; the head moves; Shop's comment names the new one
eco_hub_show interfaces/I-07/interface.md > "$T/i2"; printf 'v2 | drafted | due 2027-02-01\n' >> "$T/i2"
N=$(eco_hub_pr vid-eco/orders-1 'I-07 v2' interfaces/I-07/interface.md "$T/i2") || fail 'the scene is wrong: no pull request'
H0=$(eco_bg rev-parse "refs/pull/$N/head"); C=$ECO_HD/prs/$N/comments
printf 'ViD orders at %s: fine\n' "$(printf %.12s "$H0")" > "$C/1"; mkdir -p "$ECO_HD/prs/$N/cby"; echo orders-pm > "$ECO_HD/prs/$N/cby/1"
printf '# I-07 2.0\n\nThe order state gains a value.\n' > "$T/ch"
H=$(eco_hub_move "$N" 'the schema difference' interfaces/I-07/changes/2.0.md "$T/ch") || fail 'the scene is wrong: the head did not move'
H12=$(printf %.12s "$H"); printf 'ViD shop at %s: fine\n' "$H12" > "$C/2"; echo shop-pm > "$ECO_HD/prs/$N/cby/2"
M0=$(eco_bg rev-parse refs/heads/main)

# the page alone: nothing merged, posted or recorded
acc "#$N"; [ "$RC" = 0 ] || fail "accept #$N (the page) failed ($RC)"
ok "/vid:vid-ecosystem accept #$N $H12 \"<your words>\""; ok 'new major version'; ok 'needs your ratification'
grep -qE '^ +shop: fine' "$T/out" || fail "Shop's verdict at the head is not shown fine"
grep -qE '^ +orders: not judged' "$T/out" || fail "Orders, whose comment names an older head, is not shown not judged"
grep -i 'check' "$T/out" | grep -qi 'pass' || fail "check's result is not shown as passing"
ok 'interfaces/I-07/changes/2.0.md'
[ "$(eco_bg rev-parse refs/heads/main)" = "$M0" ] && ! grep -q 'pr merge' "$FAKEGH/writes" 2>/dev/null || fail 'the page merged something'
[ "$(ls "$C" | grep -c .)" = 2 ] || fail 'the page posted a comment'; ! grep -q 'accepted' .vid/hub/log 2>/dev/null || fail 'the page recorded an acceptance'

# the head without words, empty words, words without the head: refused, nothing merged
acc "#$N" "$H12"; [ "$RC" != 0 ] || fail 'the head without the owner'"'"'s words was taken'
acc "#$N" "$H12" ''; [ "$RC" != 0 ] || fail 'empty words were taken'
acc "#$N" 'Yes, accept it'; [ "$RC" != 0 ] || fail 'words without the head were taken'
[ "$(eco_bg rev-parse refs/heads/main)" = "$M0" ] && ! grep -q 'pr merge' "$FAKEGH/writes" 2>/dev/null || fail 'a refused accept merged'

# EC-8.4: github.sh hub-merge is accept's alone: without the owner's words, or with empty ones, refused naming accept's door
GS=$CHECKS/github.sh
RC=0; sh "$GS" hub-merge "$N" "$H" > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] || fail 'hub-merge merged with no owner'"'"'s words'
ok "sh checks/ecosystem.sh accept #$N $H12 \"<words>\""
RC=0; sh "$GS" hub-merge "$N" "$H" --words ' ' > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] || fail 'hub-merge merged with empty words'
[ "$(eco_bg rev-parse refs/heads/main)" = "$M0" ] && ! grep -q 'pr merge' "$FAKEGH/writes" 2>/dev/null || fail 'hub-merge merged without the owner'"'"'s words'

# the owner's words and that head: merged at the head on the hub alone, the words posted, accepted recorded
printf 'bypass: yes\n' > .vid/ecosystem
acc "#$N" "$H12" 'Yes, accept I-07 v2'; [ "$RC" = 0 ] || fail "the owner's words at the head did not merge ($RC)"
M1=$(eco_bg rev-parse refs/heads/main); [ "$M1" != "$M0" ] && [ "$(eco_bg rev-parse "$M1^2")" = "$H" ] || fail "the hub's main is not a merge of the head $H12"
[ "$(grep -c 'pr merge' "$FAKEGH/writes")" = 1 ] && grep -q "^acme-eco/hub pr merge $N\$" "$FAKEGH/writes" || fail "not one merge on the hub: $(cat "$FAKEGH/writes")"
! grep -q ' push ' "$FAKEGH/writes" || fail 'something was pushed'
grep -qF 'Yes, accept I-07 v2' "$C/3" 2>/dev/null || fail "the owner's words were not posted on the pull request"
grep -q "^[0-9TZ:-]*${TB}accepted${TB}$N${TB}$H${TB}Yes, accept I-07 v2\$" .vid/hub/log || fail "accepted is not recorded: $(cat .vid/hub/log 2>/dev/null)"
ok '--admin'

# EC-8 (A3): a pull request that only deletes an interface no index pins, and one touching a hub-own path alone (no form), are
# accepted: the candidate holds the forms' files alone, and with none impact has no file to judge
eco_hub_show interfaces/I-07/interface.md > "$T/i9"; eco_hub_merge 'I-09 published' interfaces/I-09/interface.md "$T/i9" > /dev/null || fail 'the scene is wrong: I-09 could not be merged'
acc1() { h=$(eco_bg rev-parse "refs/pull/$1/head"); h12=$(printf %.12s "$h")
  acc "#$1"; [ "$RC" = 0 ] || fail "$2: the page failed ($RC)"; ok "/vid:vid-ecosystem accept #$1 $h12 \"<your words>\""
  acc "#$1" "$h12" "Yes, accept $2"; [ "$RC" = 0 ] || fail "$2: not accepted ($RC)"
  [ "$(eco_bg rev-parse 'refs/heads/main^2')" = "$h" ] || fail "$2: the hub's main is not a merge of its head"; }
N4=$(eco_hub_pr vid-eco/orders-4 'I-09 removed' interfaces/I-09/interface.md -) || fail 'the scene is wrong: no deletion pull request'
acc1 "$N4" 'the removal of I-09'
printf '# Q1\n\nWords.\n' > "$T/q1"
N5=$(eco_hub_pr vid-eco/hub-5 'the roadmap' 'roadmap/Q1 plan.md' "$T/q1") || fail 'the scene is wrong: no roadmap pull request'
acc1 "$N5" 'the roadmap'
echo 'eco-accept: ok'
