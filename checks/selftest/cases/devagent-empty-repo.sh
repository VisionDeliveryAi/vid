#!/bin/sh
# Purpose: selftest case — PARALLEL-DEVAGENTS §2.4, an empty repository stays empty, DevAgent's half, on the fake gh: while the code repository
# has no main, a conversation-mode DevAgent, nameless or named, pushes no branch at its idle next or at its stop, and says so once in
# dm-report.txt; the declaration and the `vid: stopped` comments still go; once main exists, the next save pushes vid-dev/notes-<token>. (The
# round's half, the skeleton published from `base: none`, needs only that the repository has no branch.) Skips where devagent/ is absent. Env: CHECKS.
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-empty-repo: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main
gh_fake; g() { gh "$@" > /dev/null; }
cm() { printf '%s\n' "$2" > "$T/c"; g issue comment "$1" -R owner/code --body-file "$T/c"; }
heads() { for k in $(ls "$T/gh/issues/$1/comments" 2>/dev/null | sort -n); do head -n 1 "$T/gh/issues/$1/comments/$k"; done; }
refs() { git -C "$T/code.git" for-each-ref --format='%(refname)' refs/; }
said() { grep -c 'the code repository has no main yet' "$T/w$1/dm-report.txt" 2>/dev/null || true; }
nx() { RC=0; (cd "$T/w$1" && DM_WORK=$T/w$1 sh "$DM" ${2:-next} ${3:+"$3"}) > "$T/out" 2>&1 || RC=$?; }
# nameless, with no registry: its idle next and its stop push nothing
mkdir -p "$T/wj"; printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$T/wj" > "$T/nj"
(cd "$T/wj" && sh "$DM" here "$T/nj") > "$T/out" 2>&1 || fail 'here with a job note on an empty repository failed'
nx j; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = none ] || fail "a nameless idle next on an empty repository ($RC)"
[ -z "$(refs)" ] || fail "a nameless idle next pushed to an empty repository: $(refs | tr '\n' ' ')"
nx j stopped 'the time limit: 600s'; [ -z "$(refs)" ] || fail "a nameless stop pushed to an empty repository: $(refs | tr '\n' ' ')"
[ "$(said j)" = 1 ] || fail "the nameless folder said the empty repository $(said j) times, not once"
# named: the declaration goes, the notes and the stopped report do not; said once
printf 'vid: registry\nlabels-prefix: \ndevagent-form: 1\ndevagent: toy-a | token: toy-a | engineer: ann | stage | time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit: 500\n' > "$T/reg"
g issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label registry
g issue create -R owner/code --title 'the skeleton' --body 'base: none' --label ticket,dev-toy-a; cm 2 'vid: claimed toy-a'
mkdir -p "$T/wa"; RC=0; (cd "$T/wa" && sh "$DM" here owner/code toy-a) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here owner/code toy-a on an empty repository failed ($RC)"
nx a; [ "$RC" = 0 ] || fail "a named next on an empty repository failed ($RC)"; nx a
heads 1 | grep -qx 'vid: devagent toy-a | engineer: ann' || fail 'the declaration did not go on an empty repository'
[ -z "$(refs)" ] || fail "a named idle next pushed to an empty repository: $(refs | tr '\n' ' ')"
nx a stopped "the user's stop"; [ "$RC" = 0 ] || fail "the named stop on an empty repository failed ($RC): $(cat "$T/out")"
[ -z "$(refs)" ] || fail "a named stop pushed to an empty repository: $(refs | tr '\n' ' ')"
heads 2 | grep -qx "vid: stopped the user's stop" || fail 'the vid: stopped comment did not go on an empty repository'
[ "$(said a)" = 1 ] || fail "the named folder said the empty repository $(said a) times, not once"
# main made: the next save pushes the notes under the token, and nothing else
git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main
echo 'a line' > "$T/wa/tickets.note"; nx a
[ "$(refs | sort | tr '\n' ' ')" = 'refs/heads/main refs/heads/vid-dev/notes-toy-a ' ] || fail "once main exists the save pushed: $(refs | tr '\n' ' ')"
exit 0
