#!/bin/sh
# Purpose: selftest case — a named DevAgent with nothing to do says why (FP-P4 §9). On the fake gh and a registry issue, toy-a's work folder:
# with one open ticket issue that carries no `dev-` label and no mark, next prints `none`, then `unlabelled 1`; a ticket with a mark is not
# counted; with the issue labelled for another DevAgent, `none` alone. The command line's loop writes the line in dm-report.txt once while it
# stands, and follow shows it. The dev manager and vid-devagent's step 11 say it once. Skips where devagent/ is absent. Env: CHECKS.
# selftest-reads: the files devagent/agents/dev-manager.md, skills/vid-devagent/SKILL.md — the skill text and the document it reads by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); DM=$RT/devagent/dev-manager/dm.sh; DMA=$RT/devagent/agents/dev-manager.md; VD=$RT/skills/vid-devagent/SKILL.md
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-unlabelled: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; g() { gh "$@" > /dev/null; }
cm() { printf '%s\n' "$2" > "$T/c"; g issue comment "$1" -R owner/code --body-file "$T/c"; }
printf 'vid: registry\nlabels-prefix: vid:\ndevagent-form: 1\n' > "$T/reg"
for l in 'toy-a | token: toy-a | engineer: ann' 'toy-b | token: toy-b | engineer: bo'; do printf 'devagent: %s | time-limit: 600 | agent-time-limit: 600 | agent-turn-limit: 40\n' "$l" >> "$T/reg"; done
g issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label vid:registry
W=$T/wa; mkdir -p "$W"; RC=0; (cd "$W" && sh "$DM" here owner/code toy-a) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here owner/code toy-a failed ($RC)"
nx() { RC=0; (cd "$W" && DM_WORK=$W sh "$DM" next) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next failed ($RC)"; }
is() { nx; [ "$(cat "$T/out")" = "$1" ] || { printf 'wanted:\n%s\n' "$1" >&2; fail "$2"; }; }
is none 'nothing at all'
g issue create -R owner/code --title t2 --body x --label vid:ticket
is 'none
unlabelled 1' 'an unlabelled ticket is not said'
g issue create -R owner/code --title t3 --body x --label vid:ticket; cm 3 'vid: claimed toy-b'
is 'none
unlabelled 1' 'a marked ticket was counted'
g issue edit 2 -R owner/code --add-label vid:dev-toy-b
is none 'a ticket labelled for another DevAgent was counted'
g issue edit 2 -R owner/code --remove-label vid:dev-toy-b
sed 's/time-limit: 600 /time-limit: 4 /' "$T/reg" > "$T/reg4"; g issue edit 1 -R owner/code --body-file "$T/reg4"   # the loop's own short limit
# the command line's loop: once in dm-report.txt while it stands, and follow shows it
sed 's/^agents: .*/agents: command/' "$W/dm-note.txt" > "$T/n"; cat "$T/n" > "$W/dm-note.txt"
M=$(cd "$W" && DM_WORK=$W sh "$DM" follow | sed -n 's/^mark: //p'); [ -n "$M" ] || fail 'follow gave no mark'
RC=0; (cd "$W" && DM_WORK=$W DM_TICK=1 sh "$DM" loop "$W/dm-note.txt") > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the loop failed ($RC)"
S="1 tickets carry no DevAgent's label: ViD labels them from its running /vid run, which may not be running."
[ "$(grep -cF " $S" "$W/dm-report.txt")" = 1 ] || { cat "$W/dm-report.txt" > "$T/out"; fail 'the loop did not write the unlabelled line once'; }
(cd "$W" && DM_WORK=$W DM_FOLLOW=3 DM_FOLLOW_TICK=1 sh "$DM" follow "$M") > "$T/out" 2>&1 || fail 'follow failed'
grep -q "^unlabelled: .* $S\$" "$T/out" || fail 'follow did not show the unlabelled line'
# the words
grep -qF '`unlabelled <k>`' "$DMA" && grep -qF "\`<k> tickets carry no DevAgent's label: ViD labels them from its running /vid run, which may not be running.\`" "$DMA" || fail 'dev-manager.md does not say the unlabelled line'
grep -qF '**`unlabelled <k>`:**' "$VD" && grep -qF '**Each `unlabelled: …` line:**' "$VD" || fail 'vid-devagent does not say the unlabelled line'
echo 'devagent-unlabelled: ok'
