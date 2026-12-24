#!/bin/sh
# Purpose: selftest case — a taken ticket moved to another DevAgent through the first one's release (FP-P4 §10, DevAgent's side). On the fake
# gh and a registry issue, toy-a's and toy-b's work folders, a ticket labelled for both, `vid: claimed toy-a` then ViD's `vid: move toy-b`:
# toy-a's next prints `release <n>` and toy-b's `wait <n>`; `next --wait` returns at the release at once. `dm.sh mark <n> released` posts
# `vid: released toy-a` with `by: DM` and reads it back, `released`. Then the marks start again: toy-b's next prints `claim <n>`, and toy-a's,
# with its label still on the issue, `wait <n>`, never `claim`; once toy-b claims, toy-b reads `work` and toy-a `wait`. A `vid: move` past the
# first 100 comments, the list's cut, is still seen. The dev manager's release route stops the ticket's work, closes its own pull request and
# deletes its branch, then marks the release. Skips where devagent/ is absent. Env: CHECKS.
# selftest-reads: the files devagent/agents/dev-manager.md — the document it reads by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); DM=$RT/devagent/dev-manager/dm.sh; DMA=$RT/devagent/agents/dev-manager.md
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-release: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; g() { gh "$@" > /dev/null; }
cm() { printf '%s\n' "$2" > "$T/c"; g issue comment "$1" -R owner/code --body-file "$T/c"; }
printf 'vid: registry\nlabels-prefix: vid:\ndevagent-form: 1\n' > "$T/reg"
for l in 'toy-a | token: toy-a | engineer: ann' 'toy-b | token: toy-b | engineer: bo'; do printf 'devagent: %s | time-limit: 600 | agent-time-limit: 600 | agent-turn-limit: 40\n' "$l" >> "$T/reg"; done
g issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label vid:registry
for x in a b; do mkdir -p "$T/w$x"; RC=0; (cd "$T/w$x" && sh "$DM" here owner/code "toy-$x") > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here owner/code toy-$x failed ($RC)"; done
nx() { RC=0; (cd "$T/w$1" && DM_WORK=$T/w$1 sh "$DM" next) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next in toy-$1's folder failed ($RC)"; }
is() { nx "$1"; [ "$(cat "$T/out")" = "$2" ] || { printf 'wanted:\n%s\n' "$2" >&2; fail "toy-$1: $3"; }; }
g issue create -R owner/code --title t2 --body x --label vid:ticket,vid:dev-toy-a,vid:dev-toy-b; cm 2 "$(printf 'vid: claimed toy-a\nby: DM')"
is a 'work 2' 'its own claimed ticket'
is b 'wait 2' "another's claimed ticket"
cm 2 "$(printf 'vid: move toy-b\nby: RM')"
is a 'release 2' 'a vid: move on its own ticket does not read release'
is b 'wait 2' 'the move before the release'
s=$(date +%s); RC=0; (cd "$T/wa" && DM_WORK=$T/wa DM_SELFTEST_NEXT=30 DM_TICK=10 sh "$DM" next --wait) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && grep -qx 'release 2' "$T/out" && [ $(($(date +%s) - s)) -lt 10 ] || fail 'next --wait did not return at the release'
RC=0; (cd "$T/wa" && DM_WORK=$T/wa sh "$DM" mark 2 released) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = released ] || fail "mark 2 released ($RC)"
k=$(ls "$FAKEGH/issues/2/comments" | sort -n | tail -n 1); [ "$(cat "$FAKEGH/issues/2/comments/$k")" = "$(printf 'vid: released toy-a\nby: DM')" ] || fail "the release's form: $(cat "$FAKEGH/issues/2/comments/$k")"
is b 'claim 2' 'the released ticket is not open to the move'"'"'s target'
is a 'wait 2' 'the released DevAgent, its label still on, does not wait'
RC=0; (cd "$T/wb" && DM_WORK=$T/wb sh "$DM" mark 2 claimed) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = mine ] || fail "toy-b's claim after the release did not read mine ($RC)"
is b 'work 2' 'its claim after the release'
is a 'wait 2' 'the claim after the release'
# a move past the list's first 100 comments
g issue create -R owner/code --title t3 --body x --label vid:ticket,vid:dev-toy-a; cm 3 'vid: claimed toy-a'; d=$FAKEGH/issues/3/comments; k=1; while [ "$k" -lt 101 ]; do k=$((k + 1)); echo "DM: note $k" > "$d/$k"; done; printf 'vid: move toy-b\nby: RM\n' > "$d/102"
is a 'wait 2
release 3' 'a vid: move past the first 100 comments is not seen'
# the route
P=$(awk '/^## A pass/ { on = 1; next } on && /^## / { exit } on' "$DMA" | tr '\n' ' ' | tr -s ' ')
for w in '`release <n>`' 'stop each agent and run of that ticket' 'close its own pull request for the ticket and delete its branch `ticket-<n>`' 'the commits staying on the closed pull request' \
  'a line `released to <token>` in its record' '`sh dm.sh mark <n> released`' 'Nothing more on that ticket'; do
  printf '%s' "$P" | grep -qF -- "$w" || fail "a pass lacks: $w"; done
echo 'devagent-release.sh: ok'
