#!/bin/sh
# Purpose: selftest case — DA-LAUNCH (PARALLEL-DEVAGENTS §15): a DevAgent starts, by default, as a Claude Code conversation of its own; the
# command line is the other choice, named so, with its need of agents: command. A text case on the plugin's files: vid-devagent's question
# recommends conversation whatever the sign-in, in the owner's words, and names "the command line"; its description and its head put the
# conversation first; devagent/README.md recommends the conversation with no condition; devagent-start.sh's print, with no registry and with
# one (before routing and after), calls the conversation the default and dm.sh up the command line, with its need of agents: command;
# job-note.example, vid-run's stop and quiet lines (the named ones too) and vid-help say the same; vid-help and the two GitHub auto tutorials
# say that with the default closing the conversation stops DevAgent; no text says closing it leaves DevAgent running, but of the command
# line; the GitHub auto tutorial's stop 7 says the DevAgent takes only tickets carrying its label, put on by ViD's running session, and its
# trouble table names a DevAgent declared while no run reads it (FP-P1 §10, F-41). Skips where skills/, docs/ or devagent/ is absent. Env: CHECKS.
# selftest-reads: the files skills/vid-devagent/SKILL.md, devagent/README.md, devagent/job-note.example, skills/vid-run/SKILL.md, skills/vid-help/SKILL.md — the skill texts, the document and the file it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
P=$(cd "$CHECKS/.." && pwd -P)
TD=docs; TD=$TD/tutorials   # built in two pieces: a shipped file of checks/ names no path into docs/ (release-set)
for f in skills/vid-devagent/SKILL.md skills/vid-run/SKILL.md skills/vid-help/SKILL.md devagent/README.md devagent/job-note.example devagent/dev-manager/dm.sh "$TD/TUTORIAL-GITHUB-AUTO.md" "$TD/OVERVIEW-GITHUB-AUTO.md"; do
  [ -f "$P/$f" ] || { echo "needs $f"; exit 77; }; done
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "devagent-launch-default: $*" >&2; exit 1; }
SK=$P/skills/vid-devagent/SKILL.md; RM=$P/devagent/README.md; JN=$P/devagent/job-note.example; RN=$P/skills/vid-run/SKILL.md; HL=$P/skills/vid-help/SKILL.md
TU=$P/$TD/TUTORIAL-GITHUB-AUTO.md; OV=$P/$TD/OVERVIEW-GITHUB-AUTO.md
# holds <what> <text> <word>…: the text holds each word; lacks <what> <text> <word>…: none of them
holds() { h=$1; x=$2; shift 2; for w in "$@"; do printf '%s\n' "$x" | grep -qF -- "$w" || fail "$h does not say: $w"; done; }
lacks() { h=$1; x=$2; shift 2; for w in "$@"; do ! printf '%s\n' "$x" | grep -qF -- "$w" || fail "$h says: $w"; done; }
# first <what> <text> <a> <b>: the text holds a, and b after it
first() { awk -v a="$3" -v b="$4" 'BEGIN { RS = "\001" } { i = index($0, a); j = index($0, b); exit !(i > 0 && j > i) }' <<EOF || fail "$1 does not say \"$3\" before \"$4\""
$2
EOF
}
# recs <file>: its lines joined into one record a paragraph, a list item or a table row, so a wrapped sentence reads whole
recs() { awk 'function out() { if (r != "") print r; r = "" } /^[[:space:]]*$/ { out(); next } /^[[:space:]]*([-*] |\||#|```|[0-9]+\. )/ { out() } { r = (r == "" ? $0 : r " " $0) } END { out() }' "$1"; }
# open <what> <file>: no record says closing the conversation leaves DevAgent running, unless it says so of the command line
open() { x=$(recs "$2" | grep -iE 'clos(e|es|ed|ing),? (the |this |that )?(devagent )?conversation' | grep -iE 'runs on|only (the|this|your) view|does not end when|does not stop|leaves (it|devagent|the dev side) running' | grep -vF 'command line' || true)
  [ -z "$x" ] || fail "$1 says closing the conversation leaves DevAgent running, not of the command line alone: $x"; }
# the question: conversation recommended whatever the sign-in, in the owner's words, the other choice named the command line
q=$(grep -F '**The mode.**' "$SK" | head -n 1); [ -n "$q" ] || fail 'vid-devagent has no step for the mode'
holds "vid-devagent's question" "$q" 'recommend `conversation` whatever' "in this conversation, where you see each agent's work (the default)" 'the command line' \
  'through the claude command, its loop running apart from this conversation, which shows each pass in three lines'
lacks "vid-devagent's question" "$q" 'loggedIn' '`claude auth status`' 'not on the PATH'
lacks 'vid-devagent' "$(cat "$SK")" 'recommend `command`' 'recommending `command`' 'and `command` otherwise'
# its description and its head: the conversation first, as the default
d=$(sed -n 's/^description: //p' "$SK" | head -n 1); holds "vid-devagent's description" "$d" 'by default' 'the command line'
first "vid-devagent's description" "$d" 'by default' 'the claude command'
h=$(awk '/^DevAgent.s agents run in one of two ways/ { f = 1; next } f && /^- / { print; n++ } f && n == 2 { exit }' "$SK")
first "vid-devagent's head" "$h" '**`agents: conversation` (the default):**' '**`agents: command` (the command line, the other choice):**'
open 'vid-devagent' "$SK"
# devagent/README.md: the question's recommendation with no condition; the conversation first, the command line second with its need
r=$(grep -F 'With no `agents:` line, `/vid:vid-devagent` asks once' "$RM" | head -n 1); [ -n "$r" ] || fail "README.md does not say what /vid:vid-devagent asks"
holds 'README.md' "$r" 'recommending the conversation, the default, whatever'; lacks 'README.md' "$r" 'when `claude` is not signed in'
first 'README.md' "$(cat "$RM")" '**In a conversation of its own, the default.**' '**The other choice, the command line,'
holds "README.md's command line" "$(recs "$RM" | grep -F '**The other choice, the command line,')" 'agents: command' 'before `up`'
holds "README.md's named start" "$(recs "$RM" | grep -F '**Several DevAgents, by name**')" 'the default' 'the command line' 'agents: command' 'dm-note.txt'
first "README.md's named start" "$(recs "$RM" | grep -F '**Several DevAgents, by name**')" '/vid:vid-devagent <owner/repo> <name>' 'up <owner/repo> <name>'
open 'README.md' "$RM"
# job-note.example: its head names the conversation, the default, then the command line with its need
j=$(sed -n '/^#/p' "$JN" | sed 's/^# *//' | tr '\n' ' '); holds 'job-note.example' "$j" 'the default' 'the command line' 'agents: command'
first 'job-note.example' "$j" '/vid:vid-devagent' 'dm.sh up'; first 'job-note.example' "$j" 'the default' 'the command line'
# devagent-start.sh: no registry, then a registry before routing and after
tw_toy "$T/p"; sh "$CHECKS/planner.sh" setup github-mode auto --words 'your own DevAgent' > /dev/null 2>&1 || fail 'github-mode auto was refused'
DM=$P/devagent/dev-manager/dm.sh; WK=$(dirname "$(pwd -P)")/p-devagent; NT=$WK-note.txt
pr() { RC=0; sh "$CHECKS/devagent-start.sh" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "devagent-start.sh exited $RC"; }
ln() { grep -nF -- "$1" "$T/out" | head -n 1 | cut -d: -f1; }
# order <what> <conversation line> <up line>: the conversation's line, then the command line's sentence after it with its need, then dm.sh up
order() { c=$(ln "$2"); o=$(awk -v c="${c:-0}" 'NR > c && index($0, "the other choice, the command line") { print NR; exit }' "$T/out"); u=$(ln "$3")
  [ -n "$c" ] && [ -n "$o" ] && [ -n "$u" ] && [ "$c" -lt "$o" ] && [ "$o" -lt "$u" ] || fail "$1: not the conversation, then the command line, then dm.sh up: ${c:-none} ${o:-none} ${u:-none}"
  sed -n "${o}p" "$T/out" | grep -qF 'agents: command' || fail "$1: the command line's sentence does not say it needs agents: command: $(sed -n "${o}p" "$T/out")"
  [ -z "$(sed -n "1,$((c - 1))p" "$T/out" | grep -F -- "$3" || true)" ] || fail "$1: dm.sh up is offered before the conversation"; }
pr; holds "the start's print" "$(cat "$T/out")" 'Start it in a Claude Code conversation of its own, the default:' 'With the default, agents: conversation, that conversation is DevAgent: closing it stops DevAgent until'
order "the start's print" "/vid:vid-devagent '$NT'" "sh '$DM' up '$NT'"; lacks "the start's print" "$(cat "$T/out")" 'the first way'; open "the start's print" "$T/out"
sh "$CHECKS/planner.sh" setup devagent 'Toy A | lanes: devagent | stage | engineer: eng-one
toy b | lanes: - | engineer: eng-two' --words 'two DevAgents' > /dev/null 2>&1 || fail 'the registry was refused'
pr; holds "the start's print, by name" "$(cat "$T/out")" 'a Claude Code conversation of its own, the default'
order "the start's print, by name" "/vid:vid-devagent owner/code 'Toy A'" "sh '$DM' up owner/code 'Toy A'"
holds "the start's print, by name" "$(sed -n "${o}p" "$T/out")" 'dm-note.txt'
printf 'routing stage=toy-a before=0 at=2026-11-28T09:00:00Z\n' >> .vid/tw/log
pr; holds "the start's print, routed" "$(grep -F "Each DevAgent's start" "$T/out")" 'the default'; lacks "the start's print, routed" "$(grep -F "Each DevAgent's start" "$T/out")" 'the command line'
order "the start's print, routed" "/vid:vid-devagent owner/code 'toy b'" "sh '$DM' up owner/code 'toy b'"
# vid-run: the stop and quiet lines, and the named ones, the conversation first as the default, the command line second with its need
for k in '| `flag devagent-quiet <items>' '| `flag devagent-stopped <id>'; do
  x=$(grep -F -- "$k" "$RN" | head -n 1); [ -n "$x" ] || fail "vid-run has no line $k"
  holds "vid-run's line $k" "$x" 'the default' 'the command line' 'agents: command'; first "vid-run's line $k" "$x" '/vid:vid-devagent' ' up <'; done
# CODEX-REPAIRS R3: for a named DevAgent the start line is the flag's, of its own program: no row writes one, and the command line goes with Claude's alone
SL='its start line, as the flag gives it, in its work folder'
for k in '| `flag devagent-quiet <items>' '| `flag devagent-stopped <id>' '| `flag devagent-waiting <token>' '| `flag devagent-stopped <token> <id>' '| `flag devagent-retiring <token>'; do
  x=$(grep -F -- "$k" "$RN" | head -n 1); [ -n "$x" ] || fail "vid-run has no line $k"; holds "vid-run's line $k" "$x" "$SL" 'none where it gives none'; done
for k in '| `flag devagent-quiet <items>' '| `flag devagent-stopped <id>' '| `flag devagent-waiting <token>' '| `flag devagent-stopped <token> <id>'; do x=$(grep -F -- "$k" "$RN" | head -n 1); for w in 'only when that line begins with `/vid:`' 'agents: command'; do holds "vid-run's line $k" "$x" "$w"; done; done
lacks 'vid-run' "$(cat "$RN")" 'vid:vid-devagent <owner/repo> <name>'
holds "vid-connect's start of the dev side" "$(grep -F -- "- The dev side's start" "$P/skills/vid-connect/SKILL.md")" '`/vid:vid-devagent <owner/repo> <name>`' '`$vid:vid-devagent <owner/repo> <name>`'
# vid-help: the start, and what closing the conversation does
x=$(grep -F -- '- **GitHub auto**' "$HL" | head -n 1); holds "vid-help's GitHub auto line" "$x" 'by default' 'the command line' 'agents: command'
first "vid-help's GitHub auto line" "$x" '/vid:vid-devagent <job note>' 'dm.sh up <job note>'
x=$(grep -F -- '| **/vid:vid-devagent** |' "$HL" | head -n 1); holds "vid-help's /vid:vid-devagent line" "$x" 'by default' 'closing the conversation stops DevAgent until' 'the command line'
open 'vid-help' "$HL"
# the tutorials: with the default, closing the conversation stops the dev side
holds 'TUTORIAL-GITHUB-AUTO.md' "$(cat "$TU")" '| Close the conversation, or quit Claude Code | With the default, the dev side stops' 'With the default, closing the DevAgent conversation stops the dev side'
holds 'OVERVIEW-GITHUB-AUTO.md' "$(recs "$OV")" 'With the default, closing the conversation stops the dev side'
# FP-P1 §10 (F-41): stop 7 says the DevAgent takes only tickets its label is on, which ViD's running session puts there; the trouble
# table has the row for a DevAgent declared while no run reads it
holds "TUTORIAL-GITHUB-AUTO.md's stop 7" "$(recs "$TU" | grep -F '**How to tell it worked.** The conversation shows the check' || true)" 'It takes only tickets carrying its label, `dev-jobdigest-search-a`, which ViD'"'"'s run puts on them after it reads the declaration. Keep the run of stop 3 going in its own conversation.'
holds "TUTORIAL-GITHUB-AUTO.md's trouble table" "$(cat "$TU")" '| The DevAgent declared itself but claims nothing, and the ticket carries no `dev-<name>` label | ViD'"'"'s run is not running, so it has not read the declaration | `/vid:vid-run` in the project'"'"'s folder; the label comes at its next round |'
open 'TUTORIAL-GITHUB-AUTO.md' "$TU"; open 'OVERVIEW-GITHUB-AUTO.md' "$OV"
echo 'devagent-launch-default: ok'
