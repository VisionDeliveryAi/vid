#!/bin/sh
# Purpose: selftest case — the start lines with a registry (PD §2.6), checks/devagent-start.sh on TW's toy in GitHub auto, from a copy of
# the plugin whose folder holds a space (the dev side beside checks/, or a stub dm.sh holding MODEL0). No registry: today's job note as it
# is, no named line. A registry, and no `routing` line in .vid/tw/log: the stage holder's start lines alone (/vid:vid-devagent <repo>
# <name>, and dm.sh up <repo> <name> for the background), with the switch for both modes (dm.sh down on the old note, then the new start
# in the same folder; or that conversation closed and the new line typed in a new one there), no job note and no other DevAgent's line.
# Routing begun: every DevAgent's lines, in the registry's order, and no switch. It writes nothing. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "devagent-start-lines: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
PL="$T/the plugin"; mkdir -p "$PL/devagent/dev-manager"; cp -R "$CHECKS" "$PL/checks"
if [ -f "$CHECKS/../devagent/dev-manager/dm.sh" ]; then cp -R "$CHECKS/../devagent/." "$PL/devagent/"; else printf '#!/bin/sh\nMODEL0=claude-opus-5-6   # a stub: the dev side is not beside checks/\nEFFORT0=medium\n' > "$PL/devagent/dev-manager/dm.sh"; fi
DM="$PL/devagent/dev-manager/dm.sh"
pr() { RC=0; sh "$PL/checks/devagent-start.sh" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "devagent-start.sh exited $RC"; }
has() { grep -qF -- "$1" "$T/out" || fail "no line holding: $1"; }; hasnt() { ! grep -qF -- "$1" "$T/out" || fail "a line holding: $1"; }
tw_toy "$T/p"; sh "$CHECKS/planner.sh" setup github-mode auto --words 'your own DevAgent' > /dev/null 2>&1 || fail 'github-mode auto was refused'
WK=$(dirname "$(pwd -P)")/p-devagent; NT=$WK-note.txt
# no registry: the job note, as today
pr; has "work: $WK"; has 'agent-turn-limit: 500'; has "/vid:vid-devagent '$NT'"; hasnt "/vid:vid-devagent owner/code"
# a registry, the stage holder not declared: its lines alone, with the switch
sh "$CHECKS/planner.sh" setup devagent 'Toy A | lanes: devagent | stage | engineer: eng-one
toy b | lanes: - | engineer: eng-two | model: claude-other-1' --words 'two DevAgents' > "$T/out" 2>&1 || fail 'the registry was refused'
find . -path ./.git -prune -o -type f -print | LC_ALL=C sort | xargs cksum > "$T/s0"
M0=$(sed -n 's/^MODEL0=\([^ ]*\).*/\1/p' "$DM"); pr; has "/vid:vid-devagent owner/code 'Toy A'"; has "sh '$DM' up owner/code 'Toy A'"; has "claude --model $M0 --effort medium"; hasnt claude-other-1
has "sh '$DM' down '$NT'"; has "close that conversation"; has "$WK"
hasnt "'toy b'"; hasnt 'agent-turn-limit: 500'; hasnt "/vid:vid-devagent '$NT'"
[ "$(find . -path ./.git -prune -o -type f -print | LC_ALL=C sort | xargs cksum)" = "$(cat "$T/s0")" ] || fail 'devagent-start.sh wrote a file'
# routing begun: every DevAgent's lines, in order, no switch
printf 'routing stage=toy-a before=0 at=2026-11-28T09:00:00Z\n' >> .vid/tw/log
pr; has "/vid:vid-devagent owner/code 'Toy A'"; has "/vid:vid-devagent owner/code 'toy b'"; has "sh '$DM' up owner/code 'toy b'"; has "claude --model $M0 --effort medium"; has 'claude --model claude-other-1 --effort medium'
[ "$(grep -n "/vid:vid-devagent owner/code 'Toy A'" "$T/out" | cut -d: -f1)" -lt "$(grep -n "/vid:vid-devagent owner/code 'toy b'" "$T/out" | cut -d: -f1)" ] || fail 'the lines are not in the registry order'
hasnt "sh '$DM' down '$NT'"; hasnt 'agent-turn-limit: 500'
# CODEX-REPAIRS R3: one on a gpt- model beside one on Claude: its own line, and the command line in the Claude block alone. The stub has no Codex file
[ -f "$PL/devagent/harness/codex.sh" ] || { echo 'devagent-start-lines: ok, but for Codex: no devagent/'; exit 0; }
sed 's/claude-other-1/gpt-6.2-sol/' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; pr; has "/vid:vid-devagent owner/code 'Toy A'"; grep -qxF "\$vid:vid-devagent owner/code 'toy b'" "$T/out" || fail "toy b's line is not Codex's"
b=$(grep -n '^toy b (' "$T/out" | cut -d: -f1); a=$(grep -n '^Toy A (' "$T/out" | cut -d: -f1); [ "$a" -lt "$b" ] || fail 'the blocks are not in order'
[ -z "$({ sed -n "1,${a}p" "$T/out"; sed -n "$b,\$p" "$T/out"; } | grep -E 'agents: command|command line|dm\.sh' || true)" ] || fail 'the command line is offered outside the Claude block'
sed -n "$a,${b}p" "$T/out" | grep -qF 'agents: command' || fail 'the Claude block lost the command line'
# two names that are one number are two DevAgents
printf 'devagent: 01 | lanes: - | engineer: e\ndevagent: 1 | lanes: - | engineer: e | model: gpt-6.2-sol\n' >> .vid/tw/settings; pr; grep -qxF "/vid:vid-devagent owner/code '01'" "$T/out" && grep -qxF "\$vid:vid-devagent owner/code '1'" "$T/out" || fail '01 and 1 are read as one DevAgent'
echo 'devagent-start-lines: ok'
