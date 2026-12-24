#!/bin/sh
# Purpose: selftest case — ViD's quiet flag reaches DevAgent (FP-P4 §6). On the fake gh, a job note's start: a ticket whose newest comment is
# ViD's `vid: quiet` after its `vid: claimed` prints `quiet <n>`; a `DM: awake — …` after it, a sign of the dev side, ends that and the ticket
# reads `work` again. The same for a close run issue after its `vid: started`, the quiet line in its place among the asks. A ticket whose
# `vid: quiet` comes after its first 100 comments, the list's cut, is still seen, its comments read whole. `quiet` calls for work: `next --wait`
# returns at it at once. The dev manager answers it with `list`, the ticket's agents and runs waited on or taken over, and `DM: awake — …`
# with `by: DM`; vid-devagent's step 11 says the line. An accepted ticket reads `merge` whatever its `vid: quiet` (FP-P4 review). Skips where devagent/ is absent. Env: CHECKS.
# selftest-reads: the files devagent/agents/dev-manager.md, skills/vid-devagent/SKILL.md — the skill text and the document it reads by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); DM=$RT/devagent/dev-manager/dm.sh; DMA=$RT/devagent/agents/dev-manager.md; VD=$RT/skills/vid-devagent/SKILL.md
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-quiet-line: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; g() { gh "$@" > /dev/null; }; W=$T/work; mkdir -p "$W/tickets"; DM_WORK=$W; export DM_WORK
printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\n' "$W" > "$W/dm-note.txt"
cm() { printf '%s\n' "$2" > "$T/c"; g issue comment "$1" -R owner/code --body-file "$T/c"; }
Q=$(printf 'vid: quiet\nno sign from the dev side since 2026-11-30T22:13:00Z')
nx() { RC=0; sh "$DM" next > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next failed ($RC)"; }
is() { nx; [ "$(cat "$T/out")" = "$1" ] || { printf 'wanted:\n%s\n' "$1" >&2; fail "$2"; }; }
g issue create -R owner/code --title t1 --body x --label ticket; cm 1 'vid: claimed'
printf 'close: S01\ncommit: abc\n\n- chunk p1c1, alpha: ROW-001\n' > "$T/rb"; g issue create -R owner/code --title 'Close run: S01' --body-file "$T/rb" --label run
cm 2 "$(printf 'vid: started\nby: DM')"; cm 2 'vid: reported p1c1-1'
is 'wait 2
work 1' 'the start'
cm 1 "$Q"
is 'wait 2
quiet 1' 'a ticket with an unanswered vid: quiet does not read quiet'
cm 1 "$(printf 'DM: awake — the builder works the ticket\nby: DM')"
is 'wait 2
work 1' 'a DM: awake after the quiet still reads quiet'
cm 2 "$Q"
is 'quiet 2
work 1' 'a close run with an unanswered vid: quiet does not read quiet'
cm 2 "$(printf 'DM: awake — nothing waits: every chunk is reported\nby: DM')"
is 'wait 2
work 1' 'the close run still reads quiet after DM: awake'
# a quiet past the list's 100 comments: read whole
g issue create -R owner/code --title t3 --body x --label ticket; cm 3 'vid: claimed'; d=$FAKEGH/issues/3/comments; k=1; while [ "$k" -lt 101 ]; do k=$((k + 1)); echo "vid: note $k" > "$d/$k"; done; printf '%s\n' "$Q" > "$d/102"
is 'wait 2
work 1
quiet 3' 'a vid: quiet past the first 100 comments is not seen'
# next --wait returns at it at once, the one line that calls for work
g issue close 1 -R owner/code
s=$(date +%s); RC=0; DM_SELFTEST_NEXT=30 DM_TICK=10 sh "$DM" next --wait > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && grep -qx 'quiet 3' "$T/out" && [ $(($(date +%s) - s)) -lt 10 ] || fail 'next --wait did not return at a quiet line'
# an accepted ticket with an unanswered vid: quiet reads merge, never quiet: acceptance means merge now
g issue create -R owner/code --title t4 --body x --label ticket; cm 4 'vid: claimed'
rm -rf "$T/s"; git clone -q "$T/code.git" "$T/s" 2>/dev/null; git -C "$T/s" checkout -q -B t-4 origin/main; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m t-4; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/t-4; H=$(git -C "$T/s" rev-parse HEAD)
g pr create -R owner/code --head t-4 --base main --title x --body 'ticket: #4'; cm 5 "vid: decide $H"; cm 5 "$(printf 'vid: decision %s\nticket: accepted' "$H")"; cm 4 "$Q"
is 'wait 2
quiet 3
merge 4' 'an accepted ticket with an unanswered vid: quiet does not read merge'
# the words
P=$(awk '/^## A pass/ { on = 1; next } on && /^## / { exit } on' "$DMA" | tr '\n' ' ' | tr -s ' ')
for w in '`quiet <n>`' 'ViD has heard no sign of the dev side on #<n>' '`sh dm.sh list`' 'waited on or taken over as step 2 says' '`DM: awake — <what the ticket waits on now>`' 'with `by: DM` on its second line'; do
  printf '%s' "$P" | grep -qF -- "$w" || fail "a pass lacks: $w"; done
grep -qF '**`quiet <n>`:**' "$VD" || fail 'vid-devagent does not say the quiet line'
echo 'devagent-quiet-line: ok'
