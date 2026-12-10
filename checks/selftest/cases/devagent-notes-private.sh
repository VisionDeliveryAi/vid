#!/bin/sh
# Purpose: selftest case — DevAgent's notes leave out the host's command lines the deployer writes again before each deploy, on the fake gh.
# A conversation's work folder holds a dev setup record with every line the dev side writes (the host, its addresses, its log-in, deploy,
# take-down and log lines, the sign-ins, mail, clock, duties, real checks, differences, seams, infrastructure, resources and ready lines) and a
# hosted production's instance files. Its save pushes the record without its `host-login:`, `deploy:`, `production-logs:`, `resources:` and
# `ready:` lines and with every other line, `infrastructure: provided` among them, in order; the instance
# files all; and the folder's own record unchanged. A lost folder's restore brings the record back as the notes hold it: still hosted, its
# addresses and its sign-in lines those of before. A named DevAgent's claim leaves the same lines out: notes pushed by hand holding them,
# the claim its next save makes once main exists holds every other line, in order. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh — the script it runs by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-notes-private: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; NB=refs/heads/vid-dev/notes
note() { printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 3600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$1" > "$T/note.$2"; }
W=$T/w; mkdir -p "$W/tickets"; note "$W" 1; RC=0; sh "$DM" here "$T/note.1" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here ($RC)"
cat > "$W/dev-setup.txt" <<'R'
repo: owner/code
engines: alpha
host: hostco
staging-address: https://staging.toy.example.invalid
production-address: https://toy.example.invalid
host-login: hostco whoami --token made-up-token
deploy: hostco deploy --app toy --target "$TARGET"
host-down: hostco scale --app toy --count 0
production-logs: hostco logs --app toy --since 1h
signin: tester https://staging.toy.example.invalid/login
production-signin: checker https://toy.example.invalid/login
mail: the test inbox at the host's mail page
clock: the host's clock setting, by its page
duty: log-in — done — the host's tool logged in by the owner
real: #3-1 done — the sign-up run on staging
differs: staging sends no mail but to the test inbox
seam: ROW-001 real
infrastructure: provided
resources: hostco resources --app toy --target "$TARGET"
ready: hostco wait --app toy --target "$TARGET"
R
sed '/^host-login:/d; /^deploy:/d; /^production-logs:/d; /^resources:/d; /^ready:/d' "$W/dev-setup.txt" > "$T/kept"; cp "$W/dev-setup.txt" "$T/whole"
P=$W/production; mkdir -p "$P/p1-1/checkout"; echo p1-1 > "$P/live"; echo p1-1 > "$P/hosted"; echo 1111111 > "$P/p1-1/commit"; echo 0000000 > "$P/p1-1/prev"
echo none > "$P/p1-1/backup"; echo https://toy.example.invalid > "$P/p1-1/addr"; echo 0 > "$P/p1-1/port"
echo 'claimed: the record' > "$W/tickets/1.txt"
RC=0; DM_WORK=$W sh "$DM" next > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next ($RC)"
git -C "$T/code.git" show "$NB:dev-setup.txt" > "$T/pushed" 2>/dev/null || fail 'the record was not saved'
! grep -Eq '^(host-login|deploy|production-logs|resources|ready):' "$T/pushed" || fail "the notes hold a command line written again before each deploy: $(grep -E '^(host-login|deploy|production-logs|resources|ready):' "$T/pushed")"
grep -qx 'infrastructure: provided' "$T/pushed" || fail 'the notes lack the infrastructure: line'
cmp -s "$T/pushed" "$T/kept" || fail "the notes' record is not every other line, in order: $(diff "$T/kept" "$T/pushed" | head -n 5)"
for f in production/live production/hosted production/p1-1/commit production/p1-1/prev production/p1-1/backup production/p1-1/addr production/p1-1/port; do
  git -C "$T/code.git" cat-file -e "$NB:$f" 2>/dev/null || fail "the notes lack $f"; done
cmp -s "$W/dev-setup.txt" "$T/whole" || fail "the save changed the folder's own record"
# a lost folder: back as the notes hold it, still hosted, its sign-ins as before
W2=$T/w2; mkdir -p "$W2"; note "$W2" 2; RC=0; sh "$DM" here "$T/note.2" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here in a lost folder ($RC)"
cmp -s "$W2/dev-setup.txt" "$T/kept" || fail "the lost folder's record is not the one the notes hold: $(diff "$T/kept" "$W2/dev-setup.txt" 2>&1 | head -n 5)"
[ "$(cat "$W2/production/hosted" 2>/dev/null)" = p1-1 ] && [ "$(cat "$W2/production/p1-1/addr" 2>/dev/null)" = https://toy.example.invalid ] && grep -qx 'host: hostco' "$W2/dev-setup.txt" || fail 'the lost folder came back unhosted'
[ "$(grep -E '^(signin|production-signin|staging-address|production-address):' "$W2/dev-setup.txt")" = "$(grep -E '^(signin|production-signin|staging-address|production-address):' "$T/whole")" ] || fail "the lost folder's sign-in or address lines are not those of before"
# a named DevAgent's claim: started while the code repository has no main, then main made and notes pushed by hand holding a `ready:` and
# a `host-login:` line; its next save claims the name, and the claim's commit holds neither line
git init -q --bare "$T/c2.git"; git -C "$T/c2.git" symbolic-ref HEAD refs/heads/main; echo "$T/c2.git" > "$T/gh/remote"
printf 'vid: registry\nlabels-prefix: \ndevagent-form: 1\ndevagent: toy-n | token: toy-n | engineer: ann | time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit: 500\n' > "$T/reg"
gh issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label registry > /dev/null
W3=$T/w3; mkdir -p "$W3"; RC=0; (cd "$W3" && sh "$DM" here owner/code toy-n) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "a named here before main ($RC)"
git -C "$T/s" push -q "$T/c2.git" HEAD:refs/heads/main
git init -q "$T/h"; cp "$T/whole" "$T/h/dev-setup.txt"; git -C "$T/h" add dev-setup.txt; git -C "$T/h" -c user.email=a@b -c user.name=a commit -qm 'notes by hand'; git -C "$T/h" push -q "$T/c2.git" HEAD:refs/heads/vid-dev/notes-toy-n
[ ! -f "$W3/dm-claimed" ] || fail 'the name was claimed before main'
RC=0; (cd "$W3" && DM_WORK=$W3 sh "$DM" next) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the named next ($RC)"
CC=$(git -C "$T/c2.git" log --format=%H --grep='the name claimed' refs/heads/vid-dev/notes-toy-n | head -n 1); [ -n "$CC" ] || fail 'the named next made no claim'
git -C "$T/c2.git" show "$CC:dev-setup.txt" > "$T/claimed" 2>/dev/null || fail "the claim's commit dropped the record"
! grep -Eq '^(host-login|ready):' "$T/claimed" || fail "the claim's commit holds a command line written again before each deploy: $(grep -E '^(host-login|ready):' "$T/claimed")"
cmp -s "$T/claimed" "$T/kept" || fail "the claim's record is not every other line, in order: $(diff "$T/kept" "$T/claimed" | head -n 5)"
echo 'devagent-notes-private: ok'
