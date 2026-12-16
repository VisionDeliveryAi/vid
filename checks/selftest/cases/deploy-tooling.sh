#!/bin/sh
# Purpose: selftest case — a deploy that fails on the release's own tooling (docs/specs/DEVAGENT-COMMS-DESIGN.md §5.3), devagent/deployer/deploy.sh
# on the fixture project with a local bare repository as origin: `--product-change tooling` writes `change: tooling` in report.txt and no
# `product change:` line, for a failed staging step, a plant of the rehearsal, a production deploy judged after its failure (its kept report
# pushed, nothing deployed again); yes and no are written as before. A hosted take-down's is devagent-down's.
# With no flag, the refusal names the third answer. Another word is refused; a take-down refuses yes, and a judgement with no failed host-down: of it kept. A `real: … not done —
# tooling: <why>` line reaches staging.txt as written. The role files say when each is used. Skips where devagent/ is absent (a project's
# layout). Env: CHECKS.
# selftest-reads: the files devagent/agents/dev-manager.md, devagent/agents/deployer.md — the documents it reads by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
command -v nc > /dev/null 2>&1 || { echo 'deploy-tooling: no nc, skipped' >&2; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); DP=$RT/devagent/deployer/deploy.sh
T=$(mktemp -d)
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "deploy-tooling: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
DP_PORT=48100; DP_PRODUCTION_PORT=48300; DP_REHEARSAL_PORT=48500; DEVAGENT_ENVIRONMENTS=$T/envs; export DP_PORT DP_PRODUCTION_PORT DP_REHEARSAL_PORT DEVAGENT_ENVIRONMENTS
sp_project; cd "$T"; W=$T/work; S=$W/dev-setup.txt; O="git -C $T/origin.git"
down() { sh "$DP" stop --setup "$S" --target production > /dev/null 2>&1 || true; a=$(sed 's/-[0-9]*$//' "$W/staging/live" 2>/dev/null) && sh "$DP" stop --setup "$S" --ask "$a" > /dev/null 2>&1 || true; for f in "$T"/listen-*; do [ -f "$f" ] && kill "$(cat "$f")" 2> /dev/null || true; done; }
trap 'down; rm -rf "$T"' EXIT
C=$(git -C "$T/dev" rev-parse HEAD)
cat > "$S" <<X
repo: $T/origin.git
engines: alpha beta
environments: 2
case-limit: 3
ready-seconds: 5
start: nc -lk 127.0.0.1 "\$PORT" > /dev/null 2>&1 & echo \$! > "\$SP_T/listen-\$RUN_ID"
run: sh tests/runner.sh
backup: cp "\$DATA_DIR/data.txt" "\$DUMP"
restore: cp "\$DUMP" "\$DATA_DIR/data.txt"
migrate: [ ! -f "\$SP_T/bad" ] || { echo 'the release script misreads its own version' >&2; exit 3; }; echo "migrated by \$RUN_ID" >> "\$DATA_DIR/data.txt"
production-seed: echo "sample: customer-1, labelled sample data" >> "\$DATA_DIR/data.txt"
kept: echo 'kept: none — the toy keeps no permanent records'
real: #5-1 not done — tooling: the check script exits before it signs in
X
dp() { RC=0; sh "$DP" "$@" > "$T/out" 2>&1 || RC=$?; }
has() { $O rev-parse -q --verify "refs/heads/vid-results/$1" > /dev/null; }
rp() { $O show "vid-results/$1:$1/report.txt" > "$T/rp"; }
tool() { rp "$1"; grep -qx "outcome: failed $2" "$T/rp" && [ "$(grep -c '^change: tooling$' "$T/rp")" = 1 ] && ! grep -q '^product change:' "$T/rp" || { cp "$T/rp" "$T/out"; fail "$1's report does not say change: tooling alone"; }; }
# staging: a failed start, with no flag, then judged
sed 's|^start: .*|start: exit 4|' "$S" > "$W/bad.txt"; cp "$S" "$W/good.txt"
dp deploy --setup "$W/bad.txt" --ask deploy-5 --commit "$C"; [ "$RC" = 4 ] && grep -q 'failed start, nothing pushed' "$T/out" && grep -q -- '--product-change .*tooling' "$T/out" && ! has deploy-5-1 || fail "a failed start with no judgement: $RC, or tooling not named"
dp deploy --setup "$W/bad.txt" --ask deploy-5 --commit "$C" --product-change tooling; [ "$RC" = 0 ] || fail "the failed start judged tooling exited $RC"; tool deploy-5-1 start
dp deploy --setup "$S" --ask deploy-5 --commit "$C" --product-change scripts; [ "$RC" = 1 ] && grep -q "tooling, not 'scripts'" "$T/out" && ! has deploy-5-2 || fail 'another word than yes, no and tooling'
# the plant, with each answer
dp deploy --setup "$S" --ask deploy-5 --commit "$C" --fail-step verify --product-change tooling; [ "$RC" = 0 ] || fail "a tooling plant exited $RC"; tool deploy-5-2 verify
for a in yes no; do n=$([ "$a" = yes ] && echo 1 || echo 2); dp deploy --setup "$S" --ask deploy-6 --commit "$C" --fail-step verify --product-change "$a"; [ "$RC" = 0 ] && rp "deploy-6-$n" && grep -qx "product change: $a" "$T/rp" && ! grep -q '^change:' "$T/rp" || fail "a $a plant is not written as before"; done
# a passed staging: the real check's tooling answer as written, no change line
dp deploy --setup "$S" --ask deploy-5 --commit "$C"; [ "$RC" = 0 ] || fail "the deploy exited $RC"; $O show vid-results/deploy-5-3:deploy-5-3/staging.txt > "$T/st"; grep -qxF 'real: #5-1 not done — tooling: the check script exits before it signs in' "$T/st" || { cp "$T/st" "$T/out"; fail "the real check's tooling answer did not reach staging.txt"; }
# a take-down: yes refused, a judgement of nothing refused; done and failed with no flag, no change line
dp stop --setup "$S" --target staging --report deploy-7 --commit "$C" --product-change yes; [ "$RC" = 1 ] && grep -q 'is no or tooling' "$T/out" && ! has deploy-7-1 || fail 'a take-down took another answer than tooling'
dp stop --setup "$S" --target staging --report deploy-7 --commit "$C" --product-change tooling; [ "$RC" = 1 ] && grep -q 'no failed host-down: of deploy-7 is kept here' "$T/out" && ! has deploy-7-1 || fail 'a take-down judged before it ran'
dp stop --setup "$S" --target staging --report deploy-7 --commit "$C"; [ "$RC" = 0 ] && rp deploy-7-1 && grep -qx 'outcome: down' "$T/rp" && ! grep -q 'change:' "$T/rp" || fail 'a passed take-down says a change'
dp stop --setup "$S" --target staging --report deploy-7 --commit "$C"; [ "$RC" = 0 ] && rp deploy-7-2 && grep -qx 'outcome: failed down — no staging runs here' "$T/rp" && ! grep -q 'change:' "$T/rp" || fail 'a failed take-down with no flag is not as before'
# production: judged after its failure, the kept report pushed, nothing deployed again
dp deploy --setup "$S" --target production --ask deploy-20 --commit "$C"; [ "$RC" = 0 ] || fail "the first production deploy exited $RC"
: > "$T/bad"; dp deploy --setup "$S" --target production --ask deploy-21 --commit "$C"; [ "$RC" = 4 ] && ! has deploy-21-1 || fail "a failed production migrate: $RC"; n=$(ls "$W/production/backups" | wc -l)
dp deploy --setup "$S" --target production --ask deploy-21 --commit "$C" --product-change tooling; [ "$RC" = 0 ] || fail "the judged production deploy exited $RC"; tool deploy-21-1 migrate; [ "$(ls "$W/production/backups" | wc -l)" = "$n" ] || fail 'the judgement deployed again'
rm -f "$T/bad"; dp rollback --setup "$S" --ask deploy-21; [ "$RC" = 0 ] || fail "the recovery after it exited $RC"
# the rehearsal
dp deploy --setup "$S" --target rehearsal --ask deploy-30 --commit "$C" --fail-step boot --product-change tooling; [ "$RC" = 0 ] || fail "a rehearsal's tooling plant exited $RC"; tool deploy-30-1 boot
# the role files
j() { tr -s '[:space:]' ' ' < "$1"; }
for f in dev-manager deployer; do j "$RT/devagent/agents/$f.md" | grep -qF -- '--product-change tooling' || fail "$f.md does not name --product-change tooling"; done
j "$RT/devagent/agents/deployer.md" | grep -qF 'real: #<issue>-<n> not done — tooling: <why>' || fail "deployer.md does not name a real check's tooling answer"
exit 0
