#!/bin/sh
# Purpose: selftest case — a hosted deploy onto a base the team's own infrastructure code owns: the dev setup record's
# `infrastructure: provided` and its `resources:` command, on the fixture project with a local bare repository as origin and the
# stand-in host (fixtures/devagent-host.sh, which logs every call), resources: writing each TARGET it sees to a file. With no
# production yet, a rehearsal reports no backup yet and resources: does not run. With resources: exiting 0, a staging deploy calls
# the host as the same record without the two lines does, its reports the same, resources: seeing staging; two production deploys
# pass, seeing production; a staging with --seed production sees production then staging. With resources: exiting 3, a staging, a
# production, a rehearsal, a rollback, a restore (with --lose-writes) and a staging take-down are each refused, exit 1, naming
# resources: and the team's infrastructure, the host's log holding the log-in alone, no results branch and no instance folder made,
# each seeing the TARGET it touches, and one exiting 124 at once is named by that exit; live, production and stop --ask answer as without the option; then a rollback recovers the
# first commit. A failed production deploy's kept report is pushed while resources: fails, which does not run for it. A record with
# provided and no resources:, with another value, or with no host: is refused on a deploy, exit 1, nothing run; the first is
# not refused by live or production. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/deployer/deploy.sh — the script it runs by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
command -v nc > /dev/null 2>&1 && command -v curl > /dev/null 2>&1 || { echo 'devagent-provided-infra: no nc or curl, skipped' >&2; exit 0; }
DP=$CHECKS/../devagent/deployer/deploy.sh; FHT=$(cd "$CHECKS/selftest/fixtures" && pwd -P)/devagent-host.sh
T=$(cd "$(mktemp -d)" && pwd -P)
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "devagent-provided-infra: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
FH=$T/host; mkdir -p "$FH"; DEVAGENT_ENVIRONMENTS=$T/envs; export FH DEVAGENT_ENVIRONMENTS
up() { nc -z -w 1 127.0.0.1 "$1" > /dev/null 2>&1; }
free() { p=$1; while up "$p"; do p=$((p + 1)); done; echo "$p"; }
FH_STAGING_PORT=$(free 47950); FH_PRODUCTION_PORT=$(free $((FH_STAGING_PORT + 1))); export FH_STAGING_PORT FH_PRODUCTION_PORT
SA=http://127.0.0.1:$FH_STAGING_PORT; PA=http://127.0.0.1:$FH_PRODUCTION_PORT
sp_project; cd "$T"; W=$T/work; S0=$W/plain.txt; S=$W/dev-setup.txt; O="git -C $T/origin.git"
down() { for a in $(sed 's/-[0-9]*$//' "$W/rehearsal/live" 2>/dev/null); do sh "$DP" stop --setup "$S0" --ask "$a" > /dev/null 2>&1 || true; done
  sh "$FHT" down > /dev/null 2>&1 || true; for f in "$T"/listen-*; do [ -f "$f" ] && kill "$(cat "$f")" 2> /dev/null || true; done; }
trap 'down; rm -rf "$T"' EXIT
C1=$(git -C "$T/dev" rev-parse HEAD); echo two > "$T/dev/two.txt"; ( cd "$T/dev" && git add -A && sp_git commit -qm two && git push -q origin main ); C2=$(git -C "$T/dev" rev-parse HEAD)
cat > "$S0" <<X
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
production-logs: the host's log page for production
start: echo "start \$RUN_ID \$TARGET" >> "\$SP_T/starts"; nc -lk 127.0.0.1 "\$PORT" > /dev/null 2>&1 & echo \$! > "\$SP_T/listen-\$RUN_ID"
stop: echo "\$RUN_ID" >> "\$SP_T/stops"
run: sh tests/runner.sh
seed: sh "$FHT" seed
migrate: sh "$FHT" migrate
backup: sh "$FHT" backup
restore: sh "$FHT" restore
kept: sh "$FHT" kept
seam: SEAM-001 real
duty: log-in — done — the host's tool is logged in
duty: environments — done — the team's own, checked by resources:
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
{ cat "$S0"; echo 'infrastructure: provided'; echo "resources: echo \"\$TARGET\" >> \"$T/seen\"; exit \"\$(cat \"$T/rc\")\""; } > "$S"
dp() { RC=0; : > "$FH/calls"; : > "$T/seen"; sh "$DP" "$@" > "$T/out" 2>&1 || RC=$?; }
has() { $O rev-parse -q --verify "refs/heads/vid-results/$1" > /dev/null; }
tree() { $O ls-tree -r --name-only "vid-results/$1" | tr '\n' ' '; }
shw() { $O show "vid-results/$1:$1/$2"; }
steps() { shw "$1" deploy.xml | sed -n 's/.*<testcase name="\([^"]*\)".*/\1/p' | tr '\n' ' '; }
calls() { awk '{ print $1 " " $2 }' "$FH/calls" | tr '\n' ','; }
seen() { tr '\n' ' ' < "$T/seen"; }
refs() { $O for-each-ref --format='%(refname)' refs/heads/vid-results | LC_ALL=C sort; }
dirs() { find "$W" -type d \( -name 'deploy-*' \) -prune -print 2>/dev/null | LC_ALL=C sort; }
# (a) no production yet, resources: failing: the rehearsal's no backup yet, resources: not run
echo 3 > "$T/rc"; dp deploy --setup "$S" --target rehearsal --ask deploy-30 --commit "$C1"
[ "$RC" = 0 ] && shw deploy-30-1 report.txt | grep -qx 'outcome: no backup yet' && [ ! -s "$T/seen" ] || fail "a rehearsal before production: exit $RC, resources: saw $(seen)"
# (b) resources: passing: a staging as without the two lines, then two productions, then production data on staging
echo 0 > "$T/rc"; dp deploy --setup "$S0" --ask deploy-5 --commit "$C1"; [ "$RC" = 0 ] && has deploy-5-1 || fail "the staging without the option: exit $RC"; K0=$(calls)
dp deploy --setup "$S" --ask deploy-6 --commit "$C1"; [ "$RC" = 0 ] && grep -qx 'pushed vid-results/deploy-6-1' "$T/out" || fail "the staging with the option: exit $RC"
[ "$(calls)" = "$K0" ] && [ "$K0" = 'login none,migrate staging,deploy staging,seed staging,' ] || fail "the staging's calls: $(calls), without the option $K0"
[ "$(seen)" = 'staging ' ] || fail "resources: saw $(seen) on a staging"
[ "$(tree deploy-6-1 | sed 's/deploy-6-1/X/g')" = "$(tree deploy-5-1 | sed 's/deploy-5-1/X/g')" ] && [ "$(steps deploy-6-1)" = "$(steps deploy-5-1)" ] || fail "the staging's report files or steps differ: $(tree deploy-6-1); $(steps deploy-6-1)"
for f in report.txt staging.txt duties.txt; do [ "$(shw deploy-6-1 $f)" = "$(shw deploy-5-1 $f)" ] || fail "the staging's $f differs: $(shw deploy-6-1 $f)"; done
dp deploy --setup "$S" --target production --ask deploy-20 --commit "$C1"; [ "$RC" = 0 ] && has deploy-20-1 && [ "$(seen)" = 'production ' ] || fail "the first production: exit $RC, saw $(seen)"
[ "$(steps deploy-20-1)" = 'backup checkout migrate deploy ready ' ] && [ "$(calls)" = 'login none,migrate production,deploy production,' ] || fail "the first production: $(steps deploy-20-1); $(calls)"
echo 'record: order 1' >> "$FH/production.data"
dp deploy --setup "$S" --target production --ask deploy-21 --commit "$C2"; [ "$RC" = 0 ] && has deploy-21-1 && [ "$(seen)" = 'production ' ] || fail "the second production: exit $RC, saw $(seen)"
[ "$(steps deploy-21-1)" = 'backup checkout migrate deploy ready ' ] && [ "$(calls)" = 'login none,backup production,migrate production,deploy production,' ] || fail "the second production: $(steps deploy-21-1); $(calls)"
dp deploy --setup "$S" --ask deploy-7 --commit "$C2" --seed production; [ "$RC" = 0 ] && has deploy-7-1 && [ "$(seen)" = 'production staging ' ] || fail "a staging on production data: exit $RC, saw $(seen)"
# (c) resources: failing: every attempt refused before any step, each seeing what it touches; nothing pushed, no folder made
echo 3 > "$T/rc"; R0=$(refs); D0=$(dirs)
for a in "staging|deploy --ask deploy-8 --commit $C2" "production|deploy --target production --ask deploy-21 --commit $C2" "production|deploy --target rehearsal --ask deploy-31 --commit $C2" \
  "production|rollback --ask deploy-21" "production|restore --ask deploy-21 --lose-writes" "staging|stop --target staging --report deploy-50 --commit $C2"; do
  # shellcheck disable=SC2086
  dp ${a#*|} --setup "$S"; [ "$RC" = 1 ] && grep -q 'resources:' "$T/out" && grep -q "team's infrastructure" "$T/out" && [ "$(calls)" = 'login none,' ] || fail "resources: failing, ${a#*|}: exit $RC, calls $(calls)"
  [ "$(seen)" = "${a%%|*} " ] || fail "resources: saw $(seen) for ${a#*|}"
  [ "$(refs)" = "$R0" ] && [ "$(dirs)" = "$D0" ] || fail "resources: failing, ${a#*|} pushed or made a folder: $(refs | tail -n 1); $(dirs | tail -n 1)"; done
for c in live production "stop --ask deploy-7"; do
  # shellcheck disable=SC2086
  dp $c --setup "$S0"; A0=$RC:$(cat "$T/out"); dp $c --setup "$S"; [ "$RC:$(cat "$T/out")" = "$A0" ] && [ "$RC" = 0 ] && [ ! -s "$T/seen" ] || fail "$c with the option: $RC:$(cat "$T/out"), without $A0"; done
echo 124 > "$T/rc"; dp deploy --setup "$S" --ask deploy-8 --commit "$C2"; [ "$RC" = 1 ] && grep -q 'resources: exited 124 for TARGET=staging' "$T/out" || fail "a resources: exiting 124 at once: exit $RC"
echo 0 > "$T/rc"; dp rollback --setup "$S" --ask deploy-21; [ "$RC" = 0 ] && grep -q "^recovered $C1 — " "$T/out" || fail "the rollback after the refusals: exit $RC"
# (d) a failed production's kept report pushed while resources: fails, resources: not run for it
: > "$FH/fail-migrate"; dp deploy --setup "$S" --target production --ask deploy-22 --commit "$C2"; [ "$RC" = 4 ] && ! has deploy-22-1 || fail "a failed production with no judgement: exit $RC"
echo 3 > "$T/rc"; dp deploy --setup "$S" --target production --ask deploy-22 --commit "$C2" --product-change no; rm -f "$FH/fail-migrate"
[ "$RC" = 0 ] && grep -qx 'pushed vid-results/deploy-22-1' "$T/out" && shw deploy-22-1 report.txt | grep -qx 'outcome: failed migrate' && [ ! -s "$T/seen" ] || fail "the kept report's push: exit $RC, resources: saw $(seen)"
# (e) the shapes: provided with no resources:, another value, provided with no host:; refused on a deploy, nothing run
echo 0 > "$T/rc"; grep -v '^resources:' "$S" > "$W/e1.txt"; sed 's/^infrastructure: provided$/infrastructure: built/' "$S" > "$W/e2.txt"; grep -v '^host:' "$S" > "$W/e3.txt"
for e in e1:resources: e2:built e3:host:; do : > "$T/starts"; dp deploy --setup "$W/${e%%:*}.txt" --ask deploy-9 --commit "$C1"
  [ "$RC" = 1 ] && grep -q "${e#*:}" "$T/out" && [ ! -s "$FH/calls" ] && [ ! -s "$T/seen" ] && [ ! -s "$T/starts" ] && ! has deploy-9-1 || fail "${e%%:*}: exit $RC, calls $(calls)"; done
for c in live production; do dp $c --setup "$S0"; A0=$RC:$(cat "$T/out"); dp $c --setup "$W/e1.txt"; [ "$RC:$(cat "$T/out")" = "$A0" ] && [ "$RC" = 0 ] || fail "$c with provided and no resources:: $RC:$(cat "$T/out")"; done
echo 'devagent-provided-infra: ok'
