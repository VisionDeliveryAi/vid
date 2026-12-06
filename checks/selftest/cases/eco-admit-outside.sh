#!/bin/sh
# Purpose: selftest case — EC-4.3 (ECOSYSTEM): admission and an unmet `outside:` line, on the made-up hub (fixtures/eco-hub.sh), G-1
# of Orders open there. Develop (Shop, its clone the mirror): stage 1 needs gate orders/G-1 met; `plan.sh start S01` is refused,
# `refused phase=admission by=outside … step=S01` recorded, its words naming `gate orders/G-1 not met (hub <main12>)`; the dry
# admission (`plan.sh admit S01`) says held, recording nothing. G-1 met on the hub's main and the owner's clone refreshed: S01 is
# admitted. GitHub auto (the planner's toy, its block naming the hub, stage 1 needing G-1, the hub fetched into .vid/hub.git and
# seen as a read leaves it): S02 of stage 1 refused by=outside with the same words; G-1 met, fetched and seen: S02 is refused by
# nothing of the hub's. GitHub manual: the start is not refused for the hub; the publish warning `warning publish S02 outside
# gate orders/G-1 not met (hub <main12>) <the risk>` stands beside the others, and none once G-1 is met. A step of a stage with no
# `outside:` line is never held by it. Made-up data only; nothing reaches the network. Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/'s scripts into its scratch project
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
. "$CHECKS/selftest/fixtures/planner-toy.sh"
fail() { echo "eco-admit-outside: $*" >&2; sed 's/^/    /' "$T/out" >&2 2>/dev/null; exit 1; }
eco_world > "$T/out" 2>&1 || fail 'the scene is wrong: the made-up hub could not be made'
P=$CHECKS/plan.sh; TB=$(printf '\t')
G1=$(eco_link systems/orders/system.md "$ECO_C1")
# g1met: G-1 met on the hub's main, merged as a hub change lands
g1met() { sed 's/^gate | G-1 | due 2026-12-15 | open$/gate | G-1 | due 2026-12-15 | met 2026-12-01 | https:\/\/github.com\/acme-eco\/orders\/pull\/9/' "$T/eco/system.md" > "$T/met.md"
  grep -q '| met 2026-12-01 |' "$T/met.md" || fail 'the scene is wrong: G-1 could not be written met'; eco_hub_merge 'Orders: G-1 met' systems/orders/system.md "$T/met.md" > /dev/null; }
# seen_: the hub fetched into .vid/hub.git and its main seen, as the read leaves them (EC-3.3)
seen_() { sh "$CHECKS/github.sh" hub-fetch > "$T/out" 2>&1 || fail 'the hub could not be fetched'; mkdir -p .vid/hub
  printf 'main\t%s\n' "$(git --git-dir=.vid/hub.git rev-parse refs/hub/main)" > .vid/hub/seen; }
m12() { git --git-dir="$ECO_BARE" rev-parse refs/heads/main | cut -c1-12; }
st() { RC=0; sh "$P" start "$1" > "$T/out" 2>&1 || RC=$?; }
nev() { grep -c '^refused phase=admission by=outside ' .vid/metrics-events 2>/dev/null || true; }

# ---- develop: Shop, stage 1 needs G-1, which is open
cd "$T/shop"; eco_mode develop || fail 'the scene is wrong: no develop clone'
sed 's|^outside: STAGE-1 needs I-07 v1 published — .*|outside: STAGE-1 needs gate orders/G-1 met — '"$G1"'|' STAGES.md > "$T/s" && cat "$T/s" > STAGES.md
awk '/^```vid-plan$/ { print; print "step S01 | name: place an order | modules: web orders | builds-on: - | rows: ROW-001 ROW-002"
  print "step S02 | name: the receipt | modules: web billing | builds-on: - | rows: ROW-003"; print "shared: tests/"; s = 1; next } s && /^```$/ { s = 0 } !s' .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md
eco_g commit -qam 'Shop: stage 1 waits on Orders G-1'
mkdir -p checks; cp "$CHECKS"/*.sh "$CHECKS/lawfiles" checks/ 2>/dev/null || true; echo 'checks/' >> .git/info/exclude   # the rules read their scripts at the home
sh "$CHECKS/event.sh" "stage name=develop state=start session=t records=29"
sh "$P" change create 'two steps' --trigger initial --expect 'both build' > "$T/out" 2>&1 || fail 'the plan could not be recorded'
M=$(m12); sh "$P" admit S01 > "$T/out" 2>&1 || true
grep -q "^admit${TB}S01${TB}held${TB}.*gate orders/G-1 not met (hub $M)" "$T/out" || fail "develop's dry admission does not hold S01 on the hub's open G-1"
[ "$(nev)" = 0 ] || fail 'the dry admission recorded a refusal'
st S01; [ "$RC" != 0 ] || fail 'develop admitted S01 while stage 1 needs gate orders/G-1, open on the hub'
grep -qF "gate orders/G-1 not met (hub $M)" "$T/out" || fail "the refusal does not say gate orders/G-1 not met (hub $M)"
grep -q '^refused phase=admission by=outside attempt=[0-9TZ-]*[0-9a-f]* step=S01 ' .vid/metrics-events || fail 'no refused phase=admission by=outside … step=S01 event'
grep -q '^step-start step=S01 ' .vid/metrics-events && fail 'a held step was started'
# G-1 met, the owner's clone refreshed: admitted
g1met; st S01; [ "$RC" != 0 ] || fail 'S01 was admitted before the owner refreshed the clone'
eco_clone_sync; st S01; [ "$RC" = 0 ] || fail "S01 was not admitted once G-1 is met on the clone's main"
grep -q '^step-start step=S01 ' .vid/metrics-events || fail 'no step-start for S01'

# ---- GitHub auto: the planner's toy joins the hub; stage 1 needs G-1 (open again on a fresh hub main)
eco_hub_merge 'Orders: G-1 open again' systems/orders/system.md "$T/eco/system.md" > /dev/null
pt_toy "$T/toy"; git init -q; printf '.vid/\n' > .gitignore
printf '\n```vid-ecosystem\necosystem: acme-eco/hub\nsystem: desk\n```\n' >> ARCHITECTURE.md
awk -v l="outside: STAGE-1 needs gate orders/G-1 met — $G1" '{ print } /^row: ROW-004 -> STAGE-0$/ { print l }' STAGES.md > "$T/s" && cat "$T/s" > STAGES.md
grep -q '^outside: STAGE-1 needs gate orders/G-1 met' STAGES.md || fail 'the scene is wrong: no outside: line in the toy'
eco_g add -A; eco_g commit -qm 'the toy joins the hub'; eco_mode auto; seen_; M=$(m12)
st S02; [ "$RC" != 0 ] || fail 'GitHub auto admitted S02 while stage 1 needs gate orders/G-1, open on the hub'
grep -qF "gate orders/G-1 not met (hub $M)" "$T/out" || fail "GitHub auto's refusal does not say gate orders/G-1 not met (hub $M)"
grep -q '^refused phase=admission by=outside .* step=S02 ' .vid/metrics-events || fail 'no by=outside refusal of S02 in GitHub auto'
N0=$(nev); st S01; ! grep -q 'G-1' "$T/out" || fail 'S01, of stage 0 with no outside: line, was held by the hub'; [ "$(nev)" = "$N0" ] || fail 'a step of a stage with no outside: line was refused by=outside'
g1met; st S02; [ "$RC" != 0 ] && grep -qF "gate orders/G-1 not met (hub $M)" "$T/out" || fail 'S02 was let go before a read saw the hub move'
seen_; N0=$(nev); st S02
[ "$(nev)" = "$N0" ] || fail 'S02 was refused by=outside once G-1 is met on the seen main'; ! grep -q 'G-1' "$T/out" || fail 'the hub still holds S02 once G-1 is met'

# ---- GitHub manual: a warning, the start not refused for the hub
eco_hub_merge 'Orders: G-1 open again' systems/orders/system.md "$T/eco/system.md" > /dev/null; seen_; M=$(m12); eco_mode manual
mkdir -p .vid/round .vid/tw/out; git rev-parse HEAD > .vid/tw/applied
sh "$P" warnings S02 > "$T/out" 2>&1 || fail 'the publish warnings could not be read'
grep -q "^warning${TB}publish${TB}S02${TB}outside${TB}gate orders/G-1 not met (hub $M)${TB}." "$T/out" || fail 'GitHub manual has no publish warning `outside` for S02 while G-1 is open'
sh "$P" warnings S01 > "$T/out" 2>&1 || fail 'the publish warnings could not be read'; ! grep -q "${TB}outside${TB}" "$T/out" || fail 'S01, of a stage with no outside: line, has the outside warning'
N0=$(nev); st S03; ! grep -q 'G-1' "$T/out" || fail 'GitHub manual refused a start for the hub'; [ "$(nev)" = "$N0" ] || fail 'GitHub manual recorded a by=outside refusal'
g1met; seen_; sh "$P" warnings S02 > "$T/out" 2>&1 || fail 'the publish warnings could not be read'
! grep -q "${TB}outside${TB}" "$T/out" || fail 'the outside warning stands once G-1 is met'
exit 0
