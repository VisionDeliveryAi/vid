#!/bin/sh
# Purpose: selftest case — a commit of OVERVIEW.md alone leaves a tested version tested (INIT-PHASES R2): the staging record and the production candidate stand, the full run and the
# receipt of the commit before still count, a scoped staging receipt too, `deploy-check` for both says ready, and no commit is counted since a closed stage, on the stage cases' toy; a commit of any other file still moves each of them. Env: CHECKS.
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "overview-candidate: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/stages.sh"
dc() { sh checks/metrics.sh deploy-check --target "$@" > "$T/out" 2>&1 || :; }
ov() { printf '# x\n\n## product\nname: X\nline: %s\n' "$1" > OVERVIEW.md; g add OVERVIEW.md; g commit -qm 'texts for people'; }
st_close_repo "$T/repo"; g rm -q STAGES.md; g commit -qam 'one stage: no STAGES.md'; st_rcpt; st_keep ROW-001 ROW-002 ROW-003 ROW-004 ROW-006
dc staging --record; grep -q '^deploy-check staging ready' "$T/out" || fail 'the first staging check is not ready'
B=$(git rev-parse --short=12 HEAD); printf 'deploy-gate gate=2 state=start candidate=%s env=staging at=2026-10-20T10:00:00Z\ndeploy-gate gate=2 state=end result=pass at=2026-10-20T10:00:01Z\n' "$B" >> .vid/metrics-events
dc production; grep -qx 'deploy-check production ready' "$T/out" || fail 'production is not ready'
sum() { sh checks/stages.sh candidate --target production 2>&1 | cut -d' ' -f1-3 > "$T/cp" || :; }; sum; cp "$T/cp" "$T/cp0"; grep -q "^candidate $B head" "$T/cp0" || fail 'no candidate to keep'
ov one
dc production; grep -qx 'deploy-check production ready' "$T/out" || fail 'a commit of OVERVIEW.md undoes the production candidate or the full run'
dc staging; grep -q '^deploy-check staging ready rows=0' "$T/out" && grep -q "^base: $B .*tests=full" "$T/out" || fail 'a commit of OVERVIEW.md undoes the receipt of staging'
sum; cmp -s "$T/cp" "$T/cp0" || fail "the production candidate moved: $(cat "$T/cp")"
printf 'x\n' >> app/main.py; g commit -qam code; dc production; grep -q 'is not HEAD' "$T/out" || fail 'a commit of the code moves nothing'
# a scoped staging receipt
printf '# changed\n' >> tests/invariants/test_a.py; g commit -qam 'ROW-001 test changed'; h=$(git rev-parse --short=12 HEAD); r=$h.live.sel-1.xml; sh checks/metrics.sh change-set --base "$B" | grep -v '^change-set ' > ".vid/ledger-results/$r.rows"
{ echo '<r>'; while read -r i _x; do printf '<case name="tests/invariants/test_%s.py::t[%s]" status="passed" time="0.1"/>\n' "$(st_file "$i")" "$i"; done < ".vid/ledger-results/$r.rows"; echo '</r>'; } > ".vid/ledger-results/$r"
dc staging; grep -q '^unmet no staging receipt current for ' "$T/out" || fail 'no receipt yet, and staging is ready'; printf 'ledger-run seconds=3 kind=scoped report=%s status=0 role=orchestrator request=K1 type=staging rows=2 at=2026-10-20T10:00:01Z\n' "$r" >> .vid/metrics-events
dc staging; grep -q '^deploy-check staging ready' "$T/out" || fail 'the scoped receipt does not count'; ov two; dc staging; grep -q '^deploy-check staging ready' "$T/out" || fail 'a commit of OVERVIEW.md undoes the staging receipt'
# a closed stage: no commit since it
st_close_repo "$T/st"; st_rcpt ROW-004=failed; st_keep ROW-001 ROW-002; sh checks/metrics.sh stage-close --stage 1 --record > "$T/out" 2>&1 || fail 'the close was not recorded'; ov one; sed 's/^run:.*/run: stopped owner asked/' .vid/RUN-STATE.md > "$T/rs"; cat "$T/rs" > .vid/RUN-STATE.md
sh checks/stages.sh deploy --platform none > "$T/out" 2>&1 || :; grep -q "^since: 0 commits since stage 1's close" "$T/out" || fail 'OVERVIEW.md is a commit to ship'; sh checks/metrics.sh > "$T/out" 2>&1 || :; grep -q "^since stage 1's close: 0 commits" "$T/out" || fail 'metrics counts OVERVIEW.md as a commit since the close'
exit 0
