#!/bin/sh
# Purpose: selftest case — the registry's form 2, the one that reads ViD's messages (docs/specs/DEVAGENT-COMMS-DESIGN.md §6.4): a named
# DevAgent that reads form 1 (this plugin's dm.sh with the form set back) stops at a registry of form 2, at check and at next, with the
# line that says to update ViD's plugin on this machine, and declares nothing; this DevAgent reads form 2 and form 1 alike, and stops at
# form 3. The registry's body as ViD writes it carries form 2: devagent-registry-issue. Skips where devagent/ is absent (a project's
# layout). Env: CHECKS.
# selftest-reads: the files devagent/net.sh, devagent/own-session.sh, devagent/harness/claude.sh, devagent/test-manager/run.sh, devagent/dev-manager/dm.sh — the old DevAgent's copy is made of them
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DV=$(cd "$CHECKS/.." && pwd -P)/devagent
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "dm-form-2: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake
mkdir -p "$T/old/devagent/dev-manager" "$T/old/devagent/test-manager"; cp "$DV/net.sh" "$DV/own-session.sh" "$T/old/devagent"; cp -R "$DV/harness" "$T/old/devagent/harness"; cp "$DV/test-manager/run.sh" "$T/old/devagent/test-manager/run.sh"; sed 's/^DMFORM=[0-9]*;/DMFORM=1;/' "$DV/dev-manager/dm.sh" > "$T/old/devagent/dev-manager/dm.sh"; grep -q '^DMFORM=1;' "$T/old/devagent/dev-manager/dm.sh" || fail 'the old DevAgent could not be made'
body() { printf 'vid: registry\nlabels-prefix: vid:\ndevagent-form: %s\ndevagent: toy-a | token: toy-a | engineer: ann | time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit: 500\n' "$1" > "$T/reg"; }
said() { for k in $(ls "$T/gh/issues/1/comments" 2>/dev/null); do head -n 1 "$T/gh/issues/1/comments/$k"; done | grep -c '^vid: devagent toy-a' || true; }
nx() { RC=0; (cd "$T/w" && DM_WORK=$T/w sh "$1/dev-manager/dm.sh" next) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next failed ($RC)"; }
body 1; gh issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label vid:registry > /dev/null
mkdir -p "$T/w"; (cd "$T/w" && sh "$DV/dev-manager/dm.sh" here owner/code toy-a) > "$T/out" 2>&1 || fail 'here owner/code toy-a failed'
body 2; gh issue edit 1 -R owner/code --body-file "$T/reg" > /dev/null
L="the registry issue #1 is of devagent-form 2, and this DevAgent reads form 1: update ViD's plugin on this machine, then start it again"
nx "$T/old/devagent"; [ "$(cat "$T/out")" = "stop $L" ] || fail 'a DevAgent of form 1 did not stop at form 2 with the update line'
RC=0; (cd "$T/w" && PATH="$T/bin:$PATH" sh "$T/old/devagent/dev-manager/dm.sh" check owner/code toy-a) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -qxF "missing: $L" "$T/out" || fail "the check of a DevAgent of form 1 did not name the update ($RC)"
[ "$(said)" = 0 ] || fail 'a DevAgent of form 1 declared itself at form 2'
nx "$DV"; [ "$(cat "$T/out")" = none ] && [ "$(said)" = 1 ] || fail 'this DevAgent does not read form 2'
body 1; gh issue edit 1 -R owner/code --body-file "$T/reg" > /dev/null; nx "$DV"; [ "$(cat "$T/out")" = none ] || fail 'this DevAgent does not read form 1 any more'
body 3; gh issue edit 1 -R owner/code --body-file "$T/reg" > /dev/null; nx "$DV"; grep -q '^stop the registry issue #1 is of devagent-form 3, and this DevAgent reads form 2: update' "$T/out" || fail 'this DevAgent did not stop at form 3'
exit 0
