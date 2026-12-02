#!/bin/sh
# Purpose: selftest case — ECOSYSTEM's acceptance test (docs/specs/ECOSYSTEM.md §15), end to end on made-up systems: Orders
# provides `I-07 v1`, Shop consumes it, Core stewards the outside billing store, Desk joins with no INVENTORY.md; the hub a local
# bare repository (fixtures/eco-hub.sh), gh the fake, every call to it logged. (a) Shop in GitHub auto: a baseline, then a read
# that fetches; a quiet read fetches nothing; Orders' additive change merged on the hub reads `hub-changed`, judged relevant it
# stands `hub-pending` at each read until `judged --answered`. (b) Orders proposes a breaking I-07 v2: `impact` names Shop, Shop's
# round judges it `breaks` (posted, GitHub auto), the page shows it; accept without words or with empty words merges nothing,
# words at a head that moved are refused, the words at the current head merge it on the hub alone, `accepted` recorded. (d) Core's
# billing notice on outside/billing.md: hub-changed, the change read in .vid/round/hub, Shop (whose block cites that file) judges
# it relevant, its door sets SEAM-002's probe back to unpaid (owed), and `judged --answered` closes it. Develop: Shop's read,
# judged and status, and Desk's join (baseline recorded, its systems/desk/ folder proposed by index and lay, the read listing its
# seam with no INVENTORY.md row), make no gh call at all. (c) GitHub auto's round on the ticket writer's toy, a consumer whose
# stage 1 needs I-07 v2 published: its steps refused `by=outside` (event and words), work left; a quiet wait's tick one GET; the
# hub merge publishing v2 wakes the wait, the step reads `hub-changed`, the step is admitted and published. Across it all the hub
# saw one merge, the owner's, and no push. Red on b633e43f: moot, there is no checks/ecosystem.sh there. Made-up data only;
# nothing reaches the network. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME T
fail() { echo "eco-acceptance: $*" >&2; sed 's/^/    /' "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/eco-hub.sh"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
E=$CHECKS/ecosystem.sh
eco_world > "$T/out" 2>&1 || fail 'the scene is wrong: the made-up hub could not be made'
# the toy for (c), built now (its gh_fake lays the fake again); its round runs last
tw_toy "$T/toy" > "$T/out" 2>&1; tw_skel || fail "the scene is wrong: the toy's skeleton round failed: $(cat "$T/werr" "$T/sk" 2>/dev/null | tail -n 3)"
mkdir -p .vid/decide; echo 1 > .vid/decide/merged-tickets
# every gh call logged
mv "$T/bin/gh" "$T/bin/gh-fake"; printf '#!/bin/sh\necho "$*" >> "%s"\nexec "%s" "$@"\n' "$T/calls" "$T/bin/gh-fake" > "$T/bin/gh"; chmod +x "$T/bin/gh"; : > "$T/calls"
calls() { grep -c . "$T/calls" 2>/dev/null || true; }
fetches() { grep -c '^acme-eco/hub url$' "$FAKEGH/reads" 2>/dev/null || true; }
hubmerges() { grep -c '^acme-eco/hub pr merge' "$FAKEGH/writes" 2>/dev/null || true; }
rd() { sh "$E" read > "$T/out" 2> "$T/err" || { cat "$T/err" >> "$T/out"; fail "the read failed: $(head -n 1 "$T/err")"; }; }
ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
TB=$(printf '\t'); IF=interfaces/I-07/interface.md; BF=outside/billing.md

# (a) Shop in GitHub auto: the baseline, a read that fetches, a quiet read that fetches nothing
cd "$T/shop"; eco_mode auto || fail 'the scene is wrong: GitHub auto could not be set'
sh "$E" baseline > "$T/out" 2>&1 || fail 'the baseline was refused'
rd; [ "$(fetches)" -ge 1 ] || fail 'the first read fetched nothing'
f0=$(fetches); rd; [ ! -s "$T/out" ] || fail 'a quiet read printed a line'; [ "$(fetches)" = "$f0" ] || fail 'a quiet read fetched the hub'
# Orders' additive change: REQ-103, defined at Orders' new commit, a row of I-07 v1
cd "$T/orders"; printf 'REQ-103 | functional | T1 | another system cancels an order through I-07 | fail-if: a cancelled order is still kept open | serves: ordering | phase: pilot | feature: FEAT-01\n' > "$T/r3"
awk -v r="$(cat "$T/r3")" '{ print } /^REQ-102 / { print r }' PRD.md > "$T/p" && cat "$T/p" > PRD.md && eco_g commit -qam 'Orders: REQ-103' || fail 'the scene is wrong: Orders could not commit'
O2=$(git rev-parse HEAD); cd "$T/shop"
eco_hub_show "$IF" | sed "s/^defined-at: .*/defined-at: $O2 REQ-101 REQ-102 REQ-103/" > "$T/i"; cat "$T/r3" >> "$T/i"
MA=$(eco_hub_merge 'I-07 v1: REQ-103, additive' "$IF" "$T/i") || fail 'the scene is wrong: the additive change could not be merged'
rd; ok "^hub-changed $MA\$"
sh "$E" judged "$MA" --pending "$IF" > "$T/out" 2>&1 || fail 'judged --pending was refused'
rd; ok "^hub-pending $(printf %.12s "$MA") $IF\$"; no '^hub-changed'
f0=$(fetches); rd; ok "^hub-pending $(printf %.12s "$MA") $IF\$"; [ "$(fetches)" = "$f0" ] || fail 'a quiet read with a pending path fetched the hub'
sh "$E" judged "$MA" --answered "$IF" > "$T/out" 2>&1 || fail 'judged --answered was refused'
rd; no '^hub-pending'

# (b) Orders proposes a breaking I-07 v2
eco_hub_show "$IF" > "$T/v2"; printf 'v2 | drafted | due 2027-02-01\n' >> "$T/v2"
N=$(eco_hub_pr vid-eco/orders-1 'I-07 v2: the order state loses a value' "$IF" "$T/v2") || fail 'the scene is wrong: no pull request'
H0=$(eco_bg rev-parse "refs/pull/$N/head"); H012=$(printf %.12s "$H0")
sh "$E" impact "#$N" > "$T/out" 2>&1 || fail "impact #$N failed"
ok "^impact #$N at $H012 "; ok '^system shop — .*pins I-07'
rd; ok "^hub-proposal #$N $H012\$"
sh "$E" judged-pr "#$N" "$H0" breaks "the shown state loses a value because v2 drops it" > "$T/out" 2>&1 || fail "Shop's judged-pr was refused"
grep -q "${TB}judged-pr${TB}$N${TB}$H0${TB}breaks" .vid/hub/log && grep -q "${TB}posted${TB}$N${TB}$H0\$" .vid/hub/log || fail "Shop's verdict is not recorded and posted: $(cat .vid/hub/log)"
acc() { RC=0; sh "$E" accept "$@" > "$T/out" 2>&1 || RC=$?; }
M0=$(eco_bg rev-parse refs/heads/main)
acc "#$N"; [ "$RC" = 0 ] || fail "accept #$N (the page) failed ($RC)"; grep -qE '^ +shop: breaks' "$T/out" || fail "the page does not show Shop's breaks"
acc "#$N" "$H012"; [ "$RC" != 0 ] || fail "the head without the owner's words was taken"
acc "#$N" "$H012" ' '; [ "$RC" != 0 ] || fail 'empty words were taken'
printf '# I-07 2.0\n\nThe order state loses its held value.\n' > "$T/ch"
H1=$(eco_hub_move "$N" 'the schema difference' interfaces/I-07/changes/2.0.md "$T/ch") || fail 'the scene is wrong: the head did not move'
acc "#$N" "$H012" 'Yes, accept I-07 v2'; [ "$RC" != 0 ] || fail 'words at a head that moved were taken'; ok 'moved'
[ "$(eco_bg rev-parse refs/heads/main)" = "$M0" ] && [ "$(hubmerges)" = 0 ] || fail 'a refused accept merged'
acc "#$N" "$(printf %.12s "$H1")" 'Yes, accept I-07 v2'; [ "$RC" = 0 ] || fail "the owner's words at the head did not merge ($RC)"
MB=$(eco_bg rev-parse refs/heads/main); [ "$(eco_bg rev-parse "$MB^2")" = "$H1" ] || fail "the hub's main is not a merge of the head"
[ "$(hubmerges)" = 1 ] || fail "not one merge on the hub: $(cat "$FAKEGH/writes")"
grep -q "${TB}accepted${TB}$N${TB}$H1${TB}Yes, accept I-07 v2\$" .vid/hub/log || fail 'accepted is not recorded'
rd; ok "^hub-changed $MB\$"; sh "$E" judged "$MB" > "$T/out" 2>&1 || fail 'judged was refused'

# (d) Core's billing notice; Shop's SEAM-002 paid before it
grep -q "^consumes: outside/billing via SEAM-002 " ARCHITECTURE.md || fail "the scene is wrong: Shop's block does not cite outside/billing"
sed 's/^\(seam | SEAM-002 .*\)| credentials: not-yet | probe: unreachable-risk(credentials not-yet) |/\1| credentials: ready | probe: probed(2026-11-10) |/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
grep -q '^seam | SEAM-002 .*probe: probed(2026-11-10)' INVENTORY.md || fail 'the scene is wrong: SEAM-002 is not paid'; eco_g commit -qam 'SEAM-002 probed' || fail 'the scene is wrong: no commit'
eco_hub_show "$BF" > "$T/b"; printf 'notice | 2026-12-01 | the receipt call needs a new key | 2027-01-31 | https://billing.example.invalid/notices/14\n' >> "$T/b"
MD=$(eco_hub_merge 'Billing: a notice' "$BF" "$T/b") || fail 'the scene is wrong: the notice could not be merged'
rd; ok "^hub-changed $MD\$"
grep -qx "file${TB}M${TB}$BF" .vid/round/hub && grep -q 'the receipt call needs a new key' .vid/round/hub || fail ".vid/round/hub does not hold the notice: $(head -n 5 .vid/round/hub)"
sh "$E" judged "$MD" --pending "$BF" > "$T/out" 2>&1 || fail 'judged --pending of the notice was refused'
rd; ok "^hub-pending $(printf %.12s "$MD") $BF\$"
sed 's/| credentials: ready | probe: probed(2026-11-10) |/| credentials: ready | probe: owed |/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md && eco_g commit -qam 'SEAM-002 unpaid: the billing notice' || fail 'the door could not land'
grep -q '^seam | SEAM-002 .*probe: owed' INVENTORY.md || fail 'SEAM-002 is not unpaid'
sh "$E" judged "$MD" --answered "$BF" > "$T/out" 2>&1 || fail 'judged --answered of the notice was refused'
rd; no '^hub-pending'; no '^eco-seam SEAM-002'

# develop: Shop's reads and Desk's join make no gh call
eco_mode develop || fail 'the scene is wrong: develop could not be set'; eco_clone_sync || fail 'the scene is wrong: the clone could not be refreshed'
c0=$(calls); rd; sh "$E" judged "$(git -C "$T/hub-clone" rev-parse HEAD)" > "$T/out" 2>&1 || fail "develop's judged was refused"
sh "$E" status S02 > "$T/out" 2>&1 || fail "develop's status failed"
mkdir -p "$T/desk" && cd "$T/desk" && git init -q || fail 'the scene is wrong: no Desk'
printf '# Desk — PRD\n\n```vid-prd\nREQ-201 | functional | T1 | an agent sees the order behind a ticket | fail-if: a ticket shows another order | serves: help | phase: pilot | feature: FEAT-01\n```\n' > PRD.md
printf '# Desk — ARCHITECTURE\n\n| Module | Responsibility | Owned tables/data | Public surface | Dependents |\n|---|---|---|---|---|\n| desk | the help desk | none | the pages | none |\n' > ARCHITECTURE.md
printf '.vid/\n' > .gitignore; eco_g add -A && eco_g commit -qm 'Desk: the spec' || fail 'the scene is wrong: no Desk commit'
eco_mode develop "$T/desk-clone" || fail 'the scene is wrong: develop could not be set for Desk'
printf '\n```vid-ecosystem\necosystem: acme-eco/hub\nsystem: desk\nconsumes: I-07 v1 >= orders-client 1.2.0 via SEAM-001 — %s\n```\n' "$(eco_link "$IF" "$ECO_C1")" >> ARCHITECTURE.md
eco_g commit -qam 'Desk joins the hub' || fail 'the block did not commit'; DB=$(git rev-parse HEAD)
sh "$E" baseline > "$T/out" 2>&1 || fail "Desk's baseline failed"
grep -q "${TB}baseline${TB}$(git -C "$T/desk-clone" rev-parse refs/heads/main)\$" .vid/hub/log || fail "Desk's baseline is not the clone's main"
mkdir -p "$T/cand/systems/desk"; sh "$E" index > "$T/cand/systems/desk/index.md" 2> "$T/out" || fail "Desk's index failed"
sh "$E" lay "$T/cand" "$T/laid" > "$T/out" 2>&1 || fail "Desk's lay failed"
sed -n 1p "$T/laid/systems/desk/index.md" | grep -qxF "<!-- vid: generated from desk at $DB; do not edit -->" || fail "the proposed folder does not hold Desk's index"
rd; ok '^eco-seam SEAM-001 .*INVENTORY.md'
[ "$(calls)" = "$c0" ] || fail "develop called gh: $(sed -n "$((c0 + 1)),\$p" "$T/calls" | head -n 3)"

# (c) GitHub auto's round on the toy: stage 1 needs I-07 v2 published, the hub holding it drafted
cd "$T/toy"
rdr() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $* failed: $RC"; }
wt() { RC=0; VID_WAIT_TICK=1 VID_WAIT_MAX=$1 sh "$CHECKS/round.sh" wait > "$T/out" 2>&1 || RC=$?; }
hubreads() { grep '^acme-eco/hub ' "$FAKEGH/reads" 2>/dev/null || true; }
sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=33'; sh "$CHECKS/github.sh" lock-take t > "$T/out" 2>&1 || fail 'no lock'
printf '\n```vid-ecosystem\necosystem: acme-eco/hub\nsystem: shop\n```\n' >> ARCHITECTURE.md
awk -v l="outside: STAGE-1 needs I-07 v2 published — $(eco_link "$IF" "$ECO_C1")" '{ print } /^row: ROW-004 -> STAGE-0$/ { print l }' STAGES.md > "$T/s" && cat "$T/s" > STAGES.md
g add -A; g commit -qm 'the toy joins the hub'; tw_ratify 'Yes, publish it' || fail 'the plan could not be ratified again'
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rdr step; rdr next; for s in S02 S03 S04; do ok "^refused start $s: .*I-07 v2 not published"; done; no '^published'
grep -q 'refused phase=admission by=outside .*step=S02' .vid/metrics-events || fail "no refused by=outside event for S02: $(grep refused .vid/metrics-events | tail -n 2)"
rdr step; no '^nothing-left'
: > "$FAKEGH/reads"; wt 3; grep -qx timeout "$T/out" || fail "a quiet wait did not time out: $(cat "$T/out")"
[ -z "$(hubreads | grep -vx 'acme-eco/hub GET repos/acme-eco/hub/commits/main')" ] || fail "the wait's tick made a hub call but its main's GET"
eco_hub_show "$IF" | sed 's/^v2 | drafted | due 2027-02-01$/v2 | published 2026-12-01/' > "$T/v2p"; grep -q '^v2 | published' "$T/v2p" || fail 'the scene is wrong: v2 is not drafted on the hub'
MC=$(eco_hub_merge 'I-07 v2 published' "$IF" "$T/v2p") || fail 'the scene is wrong: v2 could not be published'
: > "$FAKEGH/reads"; wt 5; grep -qx new "$T/out" || fail "the hub merge publishing v2 did not wake the wait: $(cat "$T/out")"
rdr step; ok "^hub-changed $MC\$"
rdr next; ok '^published '; grep -q '^published [0-9]* kind=step step=S02 ' .vid/tw/log || fail "S02 was not published once v2 is: $(cat "$T/out")"

# across it all: one merge on the hub, the owner's, and no push
[ "$(hubmerges)" = 1 ] && ! grep -q '^acme-eco/hub push' "$FAKEGH/writes" || fail "the hub saw another merge or a push: $(grep acme-eco/hub "$FAKEGH/writes")"
echo 'eco-acceptance: ok'
