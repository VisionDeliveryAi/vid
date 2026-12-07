#!/bin/sh
# Purpose: selftest case — EC-6.1, EC-6.3 (ECOSYSTEM): `github.sh eco-propose <candidate folder> "<words>"`, Orders proposing I-07 v2
# (drafted) on the made-up hub (fixtures/eco-hub.sh) in GitHub auto. One new branch vid-eco/orders-1 on the hub, its one commit on
# the hub's main holding the candidate's file and the page pages/vid-eco-orders-1.html (impact's result in it); one pull request from
# it into main; impact's result its first comment; nothing pushed from this machine and nothing merged (the hub's main unchanged).
# Every call names the hub alone (gh auth status aside), and the code repository's write calls stay spec-publish's alone, so a call
# eco-propose's switch allows to another repository is refused. A second proposal takes vid-eco/orders-2. In develop eco-propose is
# refused before any gh call (the hand form is lay's). The real check runs; the break cases are eco-propose-break's. Env: CHECKS.
# selftest-reads: the files checks/github.sh — the script it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-propose: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
G=$CHECKS/github.sh
IF=interfaces/I-07/interface.md; B=$ECO_BARE
cand() { _c=$T/$1; shift; rm -rf "$_c"; mkdir -p "$_c"; while [ $# -ge 2 ]; do mkdir -p "$_c/$(dirname "$1")"; cp "$2" "$_c/$1"; shift 2; done; }
calls() { if [ -f "$FAKEGH/log" ]; then wc -l < "$FAKEGH/log" | tr -d ' '; else echo 0; fi; }
eco_hub_show "$IF" > "$T/i0"; { cat "$T/i0"; printf 'v2 | drafted | due 2027-02-01\n'; } > "$T/i1"; cand c1 "$IF" "$T/i1"
cd "$T/orders"

# develop: refused, no gh call
eco_mode develop || fail 'the scene is wrong: Orders could not be put in develop'
N0=$(calls); if sh "$G" eco-propose "$T/c1" 'Propose I-07 v2, drafted' > "$T/out" 2>&1; then fail 'eco-propose ran in develop'; fi
[ "$(calls)" = "$N0" ] || fail 'eco-propose called gh in develop'; grep -q 'lay' "$T/out" || fail 'the refusal in develop does not point to the hand form, lay'

eco_mode auto || fail 'the scene is wrong: Orders could not be put in GitHub auto'
M0=$(git --git-dir="$B" rev-parse refs/heads/main); N0=$(calls)
sh "$G" eco-propose "$T/c1" 'Propose I-07 v2, drafted, for the order lines' > "$T/out" 2>&1 || fail 'eco-propose failed'
C=$(git --git-dir="$B" rev-parse -q --verify refs/heads/vid-eco/orders-1) || fail 'no branch vid-eco/orders-1 on the hub'
[ "$(git --git-dir="$B" for-each-ref refs/heads/vid-eco/ | grep -c .)" = 1 ] || fail 'more than one branch made'
[ "$(git --git-dir="$B" rev-parse "$C^")" = "$M0" ] && ! git --git-dir="$B" rev-parse -q --verify "$C^2" > /dev/null || fail "the branch is not one commit on the hub's main"
git --git-dir="$B" diff --name-only "$M0" "$C" > "$T/files"
printf '%s\n' "$IF" pages/vid-eco-orders-1.html | sort | cmp -s - "$T/files" || fail "the commit changes more or less than the candidate's file and its page: $(paste -sd ' ' "$T/files")"
git --git-dir="$B" show "$C:$IF" | cmp -s - "$T/i1" || fail "the candidate's $IF is not committed as it is"
git --git-dir="$B" show "$C:pages/vid-eco-orders-1.html" | grep -q '^system shop — .*pins I-07 v1' || fail "the page does not hold impact's result"
[ "$(git --git-dir="$B" rev-parse refs/heads/main)" = "$M0" ] || fail "the hub's main moved: something was merged"
! grep -q 'acme-eco/hub push' "$FAKEGH/writes" 2>/dev/null || fail 'something was pushed to the hub from this machine'
P=$(grep -l '^vid-eco/orders-1$' "$ECO_HD"/prs/*/head | head -n 1) || fail 'no pull request from vid-eco/orders-1'; P=$(dirname "$P")
[ "$(grep -l '^vid-eco/' "$ECO_HD"/prs/*/head | grep -c .)" = 1 ] && [ "$(cat "$P/base")" = main ] && [ "$(cat "$P/state")" = OPEN ] || fail 'not one open pull request into main'
grep -qF 'Propose I-07 v2, drafted, for the order lines' "$P/body" || fail "the pull request does not carry the owner's words"
[ "$(ls "$P/comments" | grep -c .)" = 1 ] && grep -q '^system shop — .*pins I-07 v1' "$P/comments/1" && grep -q '^impact payload ' "$P/comments/1" || fail "impact's result is not the first comment"
grep -q "#${P##*/}" "$T/out" || fail 'eco-propose does not say the pull request it opened'
# every call on the hub alone; the code repository's writes need spec-publish's switch
sed -n "$((N0 + 1)),\$p" "$FAKEGH/log" > "$T/calls"; [ -s "$T/calls" ] || fail 'no gh call logged'
! grep -v -e '^gh auth status$' -e 'acme-eco/hub' "$T/calls" | grep . || fail "a call not on the hub: $(grep -v -e '^gh auth status$' -e 'acme-eco/hub' "$T/calls" | head -n 1)"
! grep -q 'owner/code' "$T/calls" || fail 'eco-propose called the code repository'
grep -q "'pr create') \[ \"\${SPUB:-}\" = yes \] || gref" "$G" && grep -q '"repos/\$REPO/git/blobs"|"repos/\$REPO/git/trees"|"repos/\$REPO/git/commits"|"repos/\$REPO/git/refs")' "$G" ||
  fail "the code repository's pr create and git data are not refused outside spec-publish"
grep -q "'pr create') \[ \"\${ECOPUB:-}\" = yes \] && \[ \$# -eq 12 \] && \[ \"\$3\" = --repo \] && hx \"\$4\"" "$G" || fail 'the hub'"'"'s pr create is not limited to eco-propose, on the hub'

# a second proposal: the next branch
{ cat "$T/i1"; printf 'v3 | drafted\n'; } > "$T/i2"; cand c2 "$IF" "$T/i2"
sh "$G" eco-propose "$T/c2" 'Propose I-07 v3 too' > "$T/out" 2>&1 || fail 'the second eco-propose failed'
git --git-dir="$B" rev-parse -q --verify refs/heads/vid-eco/orders-2 > /dev/null || fail 'the second proposal is not on vid-eco/orders-2'
git --git-dir="$B" cat-file -e refs/heads/vid-eco/orders-2:pages/vid-eco-orders-2.html || fail 'the second page is not pages/vid-eco-orders-2.html'
exit 0
