#!/bin/sh
# Purpose: selftest case — EC-7.1 (ECOSYSTEM): `ecosystem.sh impact`, the mechanical part, on the made-up hub (fixtures/eco-hub.sh),
# from Orders' side in develop (its clone). On a payload (`impact <candidate folder>`, against the hub's main): an interface change
# names each system that pins that interface (Shop pins I-07 v1) or waits on the changed version by an outside: line; a gate's change
# names the systems waiting on it and is no hard break; a changed outside/ file names the systems citing it. The hard breaks of EC-5.2
# are flagged: a pinned version retired, removed, or its served-until moved earlier; a line of a read form that does not parse; a
# version pinned only by an index the payload itself adds. An unpinned version retired is none. On a hub pull request (`impact #<n>`)
# the same from its head against its base. Every system named is `not judged`, never `fine`. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-impact: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
E=$CHECKS/ecosystem.sh
cd "$T/orders"; eco_mode develop || fail 'the scene is wrong: Orders could not be put in develop with its clone'
IF=interfaces/I-07/interface.md; SM=systems/orders/system.md
# cand <folder> <hub path> <file> …: a candidate folder of hub paths
cand() { _c=$T/$1; shift; rm -rf "$_c"; mkdir -p "$_c"; while [ $# -ge 2 ]; do mkdir -p "$_c/$(dirname "$1")"; cp "$2" "$_c/$1"; shift 2; done; }
impact() { sh "$E" impact "$@" > "$T/out" 2>&1 || fail "impact $* failed"; }
has() { grep -qxF -- "$1" "$T/out" || fail "impact does not say: $1"; }
sys() { grep -q "^system $1 — .*$2" "$T/out" || fail "impact does not name $1 for: $2"; }
nobreak() { ! grep -q '^hard-break ' "$T/out" || fail "a hard break is flagged where there is none ($1)"; }
brk() { grep -q "^hard-break $1 — .*$2" "$T/out" || fail "no hard break flagged for $1 ($2)"; }
nofine() { ! grep -q '^verdict [^ ]* fine' "$T/out" || fail 'a system that has not judged is shown fine'; }
eco_hub_show "$IF" > "$T/i0"; eco_hub_show "$SM" > "$T/s0"; eco_hub_show outside/billing.md > "$T/b0"

# a change to v1's rows (its words): Shop pins I-07 v1 and waits on it in STAGE-1; Orders, its provider, is not named
sed 's/places an order through I-07/places an order, with its lines, through I-07/' "$T/i0" > "$T/i1"
cand c1 "$IF" "$T/i1"; impact "$T/c1"
grep -q '^impact payload ' "$T/out" || fail 'the result does not say it is a payload'
has "file changed $IF"; sys shop 'pins I-07 v1'; sys shop 'waits on I-07 v1 published (STAGE-1)'
! grep -q '^system orders ' "$T/out" || fail 'the provider is named, though no index of it pins or waits on I-07'
has 'verdict shop not judged'; nofine; nobreak 'a row'"'"'s words'

# v1 retired, removed, its served-until moved earlier: each a hard break naming Shop, which pins it
sed 's/^v1 | published 2026-10-01$/v1 | retired 2026-11-30/' "$T/i0" > "$T/i2"; cand c2 "$IF" "$T/i2"; impact "$T/c2"; brk 'I-07 v1' 'retired.*shop'
sed 's/^v1 | published 2026-10-01$/v1 | published 2026-10-01 | served-until 2026-12-31/' "$T/i0" > "$T/i3"; cand c3 "$IF" "$T/i3"; impact "$T/c3"; brk 'I-07 v1' 'served-until.*shop'
sed 's/^v1 | published 2026-10-01$/v2 | published 2026-11-01/' "$T/i0" > "$T/i4"; cand c4 "$IF" "$T/i4"; impact "$T/c4"; brk 'I-07 v1' 'removed.*shop'
# a line of the form that does not parse: a hard break at its place
sed 's/^v1 | published 2026-10-01$/v1 | published 2026-13-45/' "$T/i0" > "$T/i5"; cand c5 "$IF" "$T/i5"; impact "$T/c5"; brk "$IF:2" 'date'

# a gate's change names its waiters and is no hard break; a changed outside file names who cites it
sed 's/^gate | G-1 | due 2026-12-15 | open$/gate | G-1 | due 2026-12-15 | met 2026-11-28 | https:\/\/github.com\/acme-eco\/orders\/pull\/9/' "$T/s0" > "$T/s1"
cmp -s "$T/s0" "$T/s1" && fail 'the scene is wrong: the gate line was not changed'
cand c6 "$SM" "$T/s1"; impact "$T/c6"; has "file changed $SM"; sys shop 'waits on gate orders/G-1 met (STAGE-2)'; nobreak 'a gate met'; nofine
{ cat "$T/b0"; printf 'notice | 2026-11-29 | the receipt call takes a currency | 2027-02-01 | https://billing.example.invalid/notices/13\n'; } > "$T/b1"
cand c7 outside/billing.md "$T/b1"; impact "$T/c7"; sys shop 'cites outside/billing'; nobreak 'a notice'

# an unpinned version retired is no break; pinned by an index the same payload adds, it is
{ cat "$T/i0"; printf 'v2 | published 2026-11-01\n'; } > "$T/v2"
eco_hub_merge 'I-07 v2 published' "$IF" "$T/v2" > /dev/null || fail 'the scene is wrong: v2 could not be merged'; eco_clone_sync || fail 'the clone could not be refreshed'
sed 's/^v2 | published 2026-11-01$/v2 | retired 2026-11-30/' "$T/v2" > "$T/v2r"; cand c8 "$IF" "$T/v2r"; impact "$T/c8"; nobreak 'an unpinned v2 retired'
{ printf '<!-- vid: generated from desk at %s; do not edit -->\n```vid-ecosystem\necosystem: acme-eco/hub\nsystem: desk\n' "$ECO_ORDERS"
  printf 'consumes: I-07 v2 >= orders-client 2.0.0 via SEAM-001 — %s\n```\n' "$(eco_link "$IF")"; } > "$T/desk"
cand c9 "$IF" "$T/v2r" systems/desk/index.md "$T/desk"; impact "$T/c9"; brk 'I-07 v2' 'retired.*desk'

# a hub pull request: its head against its base; the gate's waiters named, not judged
N=$(eco_hub_pr g1-met 'G-1 met' "$SM" "$T/s1") || fail 'the scene is wrong: the pull request could not be made'
H=$(git --git-dir="$ECO_BARE" rev-parse "refs/pull/$N/head"); H12=$(printf '%s' "$H" | cut -c1-12)
impact "#$N"; grep -q "^impact #$N at $H12 " "$T/out" || fail "the result does not name #$N at its head $H12"
has "file changed $SM"; sys shop 'waits on gate orders/G-1 met (STAGE-2)'; nobreak 'the pull request of a gate met'; has 'verdict shop not judged'; nofine
exit 0
