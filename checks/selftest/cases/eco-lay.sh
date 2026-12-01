#!/bin/sh
# Purpose: selftest case — EC-6.4 (ECOSYSTEM): the hand form, `ecosystem.sh lay <candidate folder> <dir>`, from Orders' side in
# develop (its clone; fixtures/eco-hub.sh). It lays the candidate's files out at their hub paths and the page of the pull request,
# pages/vid-eco-orders-<n>.html, holding impact's result (Shop waits on the gate the candidate meets); nothing else is laid out and
# nothing is sent (no gh call). The next number follows the pages on the hub's main; a folder that holds files already, a candidate
# holding a page, one holding an interface's changes/<release>.md (an engineer's, never ViD's) and one that changes nothing are refused. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-lay: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
E=$CHECKS/ecosystem.sh
cd "$T/orders"; eco_mode develop || fail 'the scene is wrong: Orders could not be put in develop with its clone'
SM=systems/orders/system.md
cand() { _c=$T/$1; shift; rm -rf "$_c"; mkdir -p "$_c"; while [ $# -ge 2 ]; do mkdir -p "$_c/$(dirname "$1")"; cp "$2" "$_c/$1"; shift 2; done; }
calls() { if [ -f "$FAKEGH/log" ]; then wc -l < "$FAKEGH/log" | tr -d ' '; else echo 0; fi; }
refused() { _n=$(calls); if sh "$E" lay "$@" > "$T/out" 2>&1; then fail "lay $* was not refused"; fi; [ "$(calls)" = "$_n" ] || fail 'a refused lay called gh'; }
eco_hub_show "$SM" > "$T/s0"
sed 's/^gate | G-1 | due 2026-12-15 | open$/gate | G-1 | due 2026-12-15 | met 2026-11-28 | https:\/\/github.com\/acme-eco\/orders\/pull\/9/' "$T/s0" > "$T/s1"
cand c1 "$SM" "$T/s1"

N0=$(calls); sh "$E" lay "$T/c1" "$T/laid" > "$T/out" 2>&1 || fail 'lay failed'
[ "$(calls)" = "$N0" ] || fail 'lay called gh: the hand form sends nothing'
cmp -s "$T/laid/$SM" "$T/s1" || fail "the candidate's $SM is not laid out as it is"
P=$T/laid/pages/vid-eco-orders-1.html; [ -f "$P" ] || fail 'the page pages/vid-eco-orders-1.html is not laid out'
[ "$( (cd "$T/laid" && find . -type f) | grep -c .)" = 2 ] || fail "lay laid out more than the candidate's file and the page: $( (cd "$T/laid" && find . -type f) | paste -sd ' ' -)"
grep -q 'system shop — .*waits on gate orders/G-1 met (STAGE-2)' "$P" || fail "the page does not hold impact's result (Shop waits on the gate)"
grep -q 'vid-eco/orders-1' "$T/out" || fail 'lay does not say the branch a person opens the pull request from'

refused "$T/c1" "$T/laid"   # the folder holds files already
cand c2 "$SM" "$T/s1" pages/x.html "$T/s1"; refused "$T/c2" "$T/laid2"
cand c3 "$SM" "$T/s1" interfaces/I-07/changes/r1.md "$T/s1"; refused "$T/c3" "$T/laid3"
cand c5 "$SM" "$T/s0"; refused "$T/c5" "$T/laid5"   # a candidate that changes nothing on the hub
[ ! -e "$T/laid2" ] && [ ! -e "$T/laid3" ] && [ ! -e "$T/laid5" ] || fail 'a refused lay laid something out'

# once that page is on the hub's main, the next is number 2
eco_hub_merge 'Orders: G-1 met' "$SM" "$T/s1" pages/vid-eco-orders-1.html "$P" > /dev/null || fail 'the scene is wrong: the page could not be merged'
eco_clone_sync || fail 'the clone could not be refreshed'
sed 's/due 2026-12-15/due 2026-12-20/' "$T/s1" > "$T/s2"; cand c4 "$SM" "$T/s2"
sh "$E" lay "$T/c4" "$T/laid4" > "$T/out" 2>&1 || fail 'the second lay failed'
[ -f "$T/laid4/pages/vid-eco-orders-2.html" ] || fail 'the next page is not number 2, after the one on the hub'"'"'s main'
exit 0
