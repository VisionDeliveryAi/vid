#!/bin/sh
# Purpose: selftest case — EC-3.1, EC-3.7, EC-4.4 (ECOSYSTEM): GitHub auto's round and a step held by the hub, checks/round.sh on the
# ticket writer's toy and the fake gh, the made-up hub (fixtures/eco-hub.sh) G-1 of Orders open. The hub's read is lane B1's
# `ecosystem.sh read`, run as it is: a scratch copy of checks/ puts a spy in ecosystem.sh's place that logs every call and runs
# the real one; stages.sh is the real one.
# With no vid-ecosystem block: the round's read, step and wait run no ecosystem.sh at all and make no call on the hub. The toy
# joins the hub (its block, stage 1 needing gate orders/G-1 met): next refuses S02, S03 and S04 (stage 1) `by=outside`, publishing
# none; the step's work left counts them, so it never says `nothing-left`; the step runs the hub's read after the code
# repository's, and the signature holds the hub's main. A quiet wait's tick makes one GET on the hub, its main, and no other call
# on it; a hub merge (G-1 met) ends the wait `new` with one GET; the step then prints `hub-changed <main>`, the refusal key
# changes (lib.sh rkey, the seen main in it), and next publishes S02. Made-up data only; nothing reaches the network. Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/ into its scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME T
fail() { echo "eco-round-held: $*" >&2; sed 's/^/    /' "$T/out" >&2 2>/dev/null; exit 1; }
# the scratch copy of checks/: the spy in ecosystem.sh's place, the real one beside it
mkdir "$T/checks"; for f in "$CHECKS"/*; do [ "$(basename "$f")" = selftest ] || cp -R "$f" "$T/checks/"; done
mkdir -p "$T/checks/selftest"; cp -R "$CHECKS/selftest/fixtures" "$T/checks/selftest/"; CHECKS=$T/checks; export CHECKS
mv "$CHECKS/ecosystem.sh" "$CHECKS/ecosystem-real.sh"
cat > "$CHECKS/ecosystem.sh" <<'EOD'
#!/bin/sh
# eco-round-held's spy: every call logged in $T/eco-calls, then the real ecosystem.sh
H=$(cd "$(dirname "$0")" && pwd); echo "$*" >> "$T/eco-calls"; exec sh "$H/ecosystem-real.sh" "$@"
EOD
. "$CHECKS/selftest/fixtures/eco-hub.sh"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
eco_world > "$T/out" 2>&1 || fail 'the scene is wrong: the made-up hub could not be made'
tw_toy "$T/toy"; tw_skel || fail "the skeleton round failed: $(cat "$T/werr" "$T/sk" 2>/dev/null | tail -n 3)"
mkdir -p .vid/decide; echo 1 > .vid/decide/merged-tickets   # the skeleton's ticket #1 merged and closed, as its round left it
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $* failed: $RC"; }
wt() { RC=0; VID_WAIT_TICK=1 VID_WAIT_MAX=$1 sh "$CHECKS/round.sh" wait > "$T/out" 2>&1 || RC=$?; }
ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
hubreads() { grep '^acme-eco/hub ' "$FAKEGH/reads" 2>/dev/null || true; }
rkey_() { ( LC_ALL=C; export LC_ALL; HERE=$CHECKS; . "$CHECKS/lib.sh"; rkey ); }
sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=33'; sh "$CHECKS/github.sh" lock-take t > "$T/out" 2>&1 || fail 'no lock'

# no block: no ecosystem.sh, no call on the hub
: > "$FAKEGH/reads"; rd read; rd step; wt 2
[ ! -s "$T/eco-calls" ] || fail "with no vid-ecosystem block the round ran ecosystem.sh: $(cat "$T/eco-calls")"
[ -z "$(hubreads)" ] || fail "with no vid-ecosystem block the round called the hub: $(hubreads)"
! grep -q '^hub ' .vid/round/seen || fail 'with no vid-ecosystem block the signature holds a hub line'

# the toy joins the hub; stage 1 needs gate orders/G-1, open
printf '\n```vid-ecosystem\necosystem: acme-eco/hub\nsystem: desk\n```\n' >> ARCHITECTURE.md
awk -v l="outside: STAGE-1 needs gate orders/G-1 met — $(eco_link systems/orders/system.md "$ECO_C1")" '{ print } /^row: ROW-004 -> STAGE-0$/ { print l }' STAGES.md > "$T/s" && cat "$T/s" > STAGES.md
g add -A; g commit -qm 'the toy joins the hub'; tw_ratify 'Yes, publish it' || fail 'the plan could not be ratified again'
rd step; grep -qx 'read' "$T/eco-calls" 2>/dev/null || fail "the step ran no hub read: $(cat "$T/eco-calls" 2>/dev/null)"
ok '^eco-index$'   # EC-3.7: the bare standing line (Desk's index not on the hub), new at this read, printed by the step
M0=$(git --git-dir="$ECO_BARE" rev-parse refs/heads/main); grep -qx "hub $M0" .vid/round/seen || fail "the signature does not hold the hub's main: $(grep '^hub' .vid/round/seen || echo none)"
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; for s in S02 S03 S04; do ok "^refused start $s: .*gate orders/G-1 not met"; done; no '^published'
K0=$(rkey_); grep -q "^start S02 $K0\$" .vid/decide/refused || fail "S02's refusal is not kept under the refusal key: $(cat .vid/decide/refused)"
rd step; no '^nothing-left'
rd step; no '^nothing-left'; rd next; no '^refused start S02'; no '^published'

# the wait's tick: one GET on the hub, its main, and no other call on it
: > "$FAKEGH/reads"; wt 3; grep -qx timeout "$T/out" || fail "a quiet wait did not time out: $(cat "$T/out")"
[ -n "$(hubreads)" ] || fail 'the wait made no call on the hub'
[ -z "$(hubreads | grep -vx 'acme-eco/hub GET repos/acme-eco/hub/commits/main')" ] || fail "the wait's tick made a hub call but its main's GET: $(hubreads | grep -vx 'acme-eco/hub GET repos/acme-eco/hub/commits/main' | head -n 2)"
grep -c '^read$' "$T/eco-calls" > "$T/n0" || true
# a hub merge: G-1 met. The wait ends new, with one GET
sed 's/^gate | G-1 | due 2026-12-15 | open$/gate | G-1 | due 2026-12-15 | met 2026-12-01 | https:\/\/github.com\/acme-eco\/orders\/pull\/9/' "$T/eco/system.md" > "$T/met.md"
M1=$(eco_hub_merge 'Orders: G-1 met' systems/orders/system.md "$T/met.md")
: > "$FAKEGH/reads"; wt 5; grep -qx new "$T/out" || fail "a hub merge did not wake the wait: $(cat "$T/out")"
[ "$(hubreads)" = 'acme-eco/hub GET repos/acme-eco/hub/commits/main' ] || fail "the waking tick did not make one GET on the hub's main alone: $(hubreads | tr '\n' ';')"
[ "$(grep -c '^read$' "$T/eco-calls")" = "$(cat "$T/n0")" ] || fail 'the wait ran the hub read'
# the step: hub-changed, the refusal key moved; next publishes S02
rd step; ok "^hub-changed $M1\$"; no '^idle$'; grep -qx "hub $M1" .vid/round/seen || fail "the signature does not hold the new hub main"
K1=$(rkey_); [ "$K1" != "$K0" ] || fail 'a hub merge did not change the refusal key'
rd next; ok '^published '; grep -q '^published [0-9]* kind=step step=S02 ' .vid/tw/log || fail "S02 was not published once G-1 is met: $(cat "$T/out")"

# EC-4.4 (A4): the hub's read fails (its fetch into .vid/hub.git) while its main's GET works, and the hub moved: the step's signature
# and the wait's tick hold the same main, so the wait does not end new at once
mv .vid/hub.git "$T/hub-git-kept"; echo 'not a repository' > .vid/hub.git
printf '# E-002: a second rule\n\nWords.\n' > "$T/e2"; M2=$(eco_hub_merge 'E-002' decisions/E-002.md "$T/e2")
rd step; grep -q "the hub's read failed" "$T/out" || fail 'the scene is wrong: the hub'"'"'s read did not fail'
wt 3; grep -qx timeout "$T/out" || fail "with the hub's read failing and the hub moved, the wait did not time out: $(cat "$T/out")"
exit 0
