#!/bin/sh
# Purpose: selftest case — a hosted deploy's readiness by the dev setup record's ready: command, for a staging or production reachable
# only inside the team's own network. On the fixture project with a local bare repository as origin and the stand-in host
# (fixtures/devagent-host.sh, which logs its calls and here serves nothing), the hosted addresses local ports nothing serves, and a
# curl on PATH that logs each call and never answers. With ready:, a staging deploy passes, pushed, its deploy.xml ready step
# without failure, the command run once seeing the staging's BASE_URL and TARGET staging, and the address never called; two
# production deploys likewise, TARGET production; a rollback of the second says recovered. A ready: exiting 3 fails the step,
# deploy.xml naming `ready: exit 3` (and one exiting 124 at once, `ready: exit 124`); one running past ready-seconds: fails it as past its limit; after a rollback, a failing
# ready: says production is down and names ready:. A record with ready: and no host: is refused on a deploy, exit 1, nothing
# run, and live answers for it as for the same record without the line. Skips where devagent/ is absent (a project's layout).
# Env: CHECKS.
# selftest-reads: the files devagent/deployer/deploy.sh — the script it runs by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
command -v nc > /dev/null 2>&1 || { echo 'devagent-ready-command: no nc, skipped' >&2; exit 0; }
DP=$CHECKS/../devagent/deployer/deploy.sh; FHT=$(cd "$CHECKS/selftest/fixtures" && pwd -P)/devagent-host.sh
T=$(cd "$(mktemp -d)" && pwd -P)
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "devagent-ready-command: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
FH=$T/host; mkdir -p "$FH" "$T/bin"; DEVAGENT_ENVIRONMENTS=$T/envs; export FH DEVAGENT_ENVIRONMENTS; : > "$FH/no-serve"
up() { nc -z -w 1 127.0.0.1 "$1" > /dev/null 2>&1; }
free() { p=$1; while up "$p"; do p=$((p + 1)); done; echo "$p"; }
FH_STAGING_PORT=$(free 47930); FH_PRODUCTION_PORT=$(free $((FH_STAGING_PORT + 1))); export FH_STAGING_PORT FH_PRODUCTION_PORT
SA=http://127.0.0.1:$FH_STAGING_PORT; PA=http://127.0.0.1:$FH_PRODUCTION_PORT
# a curl that logs each call and gets no answer, as from outside a private network
printf '#!/bin/sh\nprintf "%%s\\n" "$*" >> "%s/curl-calls"\nprintf 000\nexit 7\n' "$T" > "$T/bin/curl"; chmod +x "$T/bin/curl"; PATH=$T/bin:$PATH; export PATH
sp_project; cd "$T"; W=$T/work; S=$W/dev-setup.txt; O="git -C $T/origin.git"
trap 'for f in "$T"/listen-*; do [ -f "$f" ] && kill "$(cat "$f")" 2> /dev/null || true; done; rm -rf "$T"' EXIT
C1=$(git -C "$T/dev" rev-parse HEAD); echo two > "$T/dev/two.txt"; ( cd "$T/dev" && git add -A && sp_git commit -qm two && git push -q origin main ); C2=$(git -C "$T/dev" rev-parse HEAD)
printf '#!/bin/sh\necho "$TARGET $BASE_URL $(pwd -P)" >> "%s/rseen"\nr=$(cat "%s/rrc")\n[ "$r" != sleep ] || { sleep 30; exit 0; }\nexit "$r"\n' "$T" "$T" > "$T/ready.sh"
cat > "$S" <<X
repo: $T/origin.git
engines: alpha beta
environments: 1
case-limit: 3
ready-seconds: 5
host: fakehost
staging-address: $SA
production-address: $PA
host-login: sh "$FHT" login
deploy: sh "$FHT" deploy
ready: sh "$T/ready.sh"
production-logs: the host's log page for production
start: echo "start \$RUN_ID \$TARGET" >> "\$SP_T/starts"; nc -lk 127.0.0.1 "\$PORT" > /dev/null 2>&1 & echo \$! > "\$SP_T/listen-\$RUN_ID"
stop: echo "\$RUN_ID" >> "\$SP_T/stops"
run: sh tests/runner.sh
migrate: sh "$FHT" migrate
backup: sh "$FHT" backup
restore: sh "$FHT" restore
kept: sh "$FHT" kept
duty: log-in — done — the host's tool is logged in
duty: environments — done — staging and production on the host
duty: outside-services — done — each setting set by name
duty: sending-domain — not needed — the product sends no email
duty: deploy-notes — done — DEPLOYMENT.md in the work folder
duty: captures — not needed — no staging run yet
duty: service-switch-on — not needed — no outside service changes
duty: backups — done — daily backups on
duty: point-in-time-recovery — done — seven days
duty: storage-versioning — not needed — no stored files
duty: dns — done — the domain points at production
duty: https — done — the host's certificate
duty: monitoring — done — the host's alerts
X
dp() { RC=0; : > "$FH/calls"; : > "$T/rseen"; : > "$T/curl-calls"; sh "$DP" "$@" > "$T/out" 2>&1 || RC=$?; }
has() { $O rev-parse -q --verify "refs/heads/vid-results/$1" > /dev/null; }
shw() { $O show "vid-results/$1:$1/$2"; }
rdy() { shw "$1" deploy.xml | grep '<testcase name="ready"'; }
seen() { awk '{ print $1 " " $2 }' "$T/rseen" | tr '\n' ','; }
echo 0 > "$T/rrc"
# (a) a staging: ready: run once, in the instance's checkout, seeing its address and staging; the address never called
dp deploy --setup "$S" --ask deploy-5 --commit "$C1"; [ "$RC" = 0 ] && grep -qx 'pushed vid-results/deploy-5-1' "$T/out" || fail "a staging with ready: exiting 0: exit $RC"
shw deploy-5-1 report.txt | grep -qx 'outcome: passed' && rdy deploy-5-1 > /dev/null && ! shw deploy-5-1 deploy.xml | grep -q '<failure' || fail "the staging's ready step: $(shw deploy-5-1 deploy.xml 2>&1)"
[ "$(seen)" = "staging $SA," ] && grep -q " $W/staging/deploy-5-1/checkout\$" "$T/rseen" || fail "ready: saw: $(cat "$T/rseen")"
! grep -qF "$SA" "$T/curl-calls" || fail "the staging's address was called: $(cat "$T/curl-calls")"
# (b) two productions, TARGET production
dp deploy --setup "$S" --target production --ask deploy-20 --commit "$C1"; [ "$RC" = 0 ] && has deploy-20-1 && [ "$(seen)" = "production $PA," ] || fail "the first production with ready:: exit $RC, saw $(seen)"
! grep -qF "$PA" "$T/curl-calls" || fail "the production's address was called: $(cat "$T/curl-calls")"
dp deploy --setup "$S" --target production --ask deploy-21 --commit "$C2"; [ "$RC" = 0 ] && has deploy-21-1 && [ "$(seen)" = "production $PA," ] || fail "the second production with ready:: exit $RC, saw $(seen)"
! shw deploy-21-1 deploy.xml | grep -q '<failure' || fail "the second production's steps: $(shw deploy-21-1 deploy.xml)"
# (c) a rollback of the second: recovered, its readiness by ready:
dp rollback --setup "$S" --ask deploy-21; [ "$RC" = 0 ] && grep -q "^recovered $C1 — " "$T/out" && [ "$(seen)" = "production $PA," ] || fail "a rollback with ready:: exit $RC, saw $(seen)"
! grep -qF "$PA" "$T/curl-calls" || fail "the rollback called the address: $(cat "$T/curl-calls")"
# (d) a ready: exiting 3 fails the step
echo 3 > "$T/rrc"; dp deploy --setup "$S" --ask deploy-6 --commit "$C1" --product-change no; [ "$RC" = 0 ] && shw deploy-6-1 report.txt | grep -qx 'outcome: failed ready' || fail "a ready: exiting 3: exit $RC"
rdy deploy-6-1 | grep -q 'failure message="ready: exit 3"' || fail "the failed ready step: $(rdy deploy-6-1)"
echo 124 > "$T/rrc"; dp deploy --setup "$S" --ask deploy-6 --commit "$C1" --product-change no; [ "$RC" = 0 ] && rdy deploy-6-2 | grep -q 'failure message="ready: exit 124"' || fail "a ready: exiting 124 at once: exit $RC, $(rdy deploy-6-2 2>&1)"
# (e) a ready: past ready-seconds: fails it as past its limit
echo sleep > "$T/rrc"; sed 's/^ready-seconds: .*/ready-seconds: 2/' "$S" > "$W/two.txt"
dp deploy --setup "$W/two.txt" --ask deploy-7 --commit "$C1" --product-change no; [ "$RC" = 0 ] && shw deploy-7-1 report.txt | grep -qx 'outcome: failed ready' || fail "a ready: past its limit: exit $RC"
rdy deploy-7-1 | grep -q 'failure message="ready: past its limit"' || fail "the ready step past its limit: $(rdy deploy-7-1)"
# after a rollback, a failing ready: is production down, naming ready:
echo 3 > "$T/rrc"; dp rollback --setup "$S" --ask deploy-21; [ "$RC" = 1 ] && grep -q 'production is down' "$T/out" && grep -q 'ready:' "$T/out" || fail "a rollback whose ready: fails: exit $RC"
dp production --setup "$S"; grep -q '^production down' "$T/out" || fail "production after a rollback whose ready: failed: $(cat "$T/out")"
# (f) ready: with no host: refused on a deploy, nothing run; live as for the record without it
grep -vE '^(host|staging-address|production-address|host-login|deploy|production-logs):' "$S" > "$W/local.txt"; grep -v '^ready:' "$W/local.txt" > "$W/plain.txt"
echo 0 > "$T/rrc"; : > "$T/starts"; dp deploy --setup "$W/local.txt" --ask deploy-8 --commit "$C1"
[ "$RC" = 1 ] && grep -q 'ready:' "$T/out" && grep -q 'host:' "$T/out" && [ ! -s "$FH/calls" ] && [ ! -s "$T/rseen" ] && [ ! -s "$T/starts" ] && ! has deploy-8-1 || fail "ready: with no host:: exit $RC, $(cat "$FH/calls" "$T/starts")"
dp live --setup "$W/local.txt"; L1=$RC:$(cat "$T/out"); dp live --setup "$W/plain.txt"; [ "$L1" = "$RC:$(cat "$T/out")" ] && [ "$RC" = 0 ] || fail "live with ready: and no host:: $L1"
echo 'devagent-ready-command: ok'
