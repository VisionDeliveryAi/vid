#!/bin/sh
# Purpose: the dev side's start, printed for the owner in GitHub auto (v0.26.10.28.8, R4, R10). Run in the project, from the plugin's own
# checks/ (`sh "${CLAUDE_PLUGIN_ROOT}/checks/devagent-start.sh"`), so the paths it prints are the plugin's real folder.
#   devagent-start.sh        in GitHub auto (the owner's newest `setup-answered key=github-mode` line of .vid/plan/setup says auto), in order
#                            (0.26.10.28.8, R12): the line that makes the work folder, with its compaction point (FB-8 E4); the job note, filled in, to save as it is; the default
#                            (PD §15), /vid:vid-devagent '<note>' in a new Claude Code conversation in the work folder, and what closing it does
#                            with each agents: (0.26.11.1.3, R5), a line the note leaves to that conversation's one question; then the other
#                            choice, the command line, dm.sh up, with its need of agents: command; and the lines for check, list, used and down. In GitHub manual (GM-1 S1),
#                            an old team answer (FB-1 C1: retired), or with no answer recorded, it prints nothing. Exit 0
#                            PD §2.6: with a registry (lib.sh's devagents), the start lines by name in place of the job note: while
#                            .vid/tw/log holds no `routing` line, the stage holder's alone, with the switch of a DevAgent that runs today
#                            in both modes (dm.sh down on its old note, then the new start in the same folder; or that conversation
#                            closed and the new line typed in a new one there); once routing began, every DevAgent's, in the registry's order
#                            Their first line, the repository and the name alone, holds on any computer with ViD's plugin; the one that names this
#                            plugin's folder says it is for this computer alone
#   devagent-start.sh mode   auto, manual, team (FB-1 C1: an old, retired answer) or none: the owner's recorded answer (a `github-mode:` line written by hand is no answer)
# It writes nothing, makes no folder and starts nothing. repo: and labels-prefix: are read where ViD reads them (ARCHITECTURE.md's vid-code
# block, then .vid/tw/settings). model: is devagent/dev-manager/dm.sh's MODEL0, and the effort its EFFORT0, read from that file. The work folder and the note go beside
# the project, in the folder that holds it, or in $HOME when that folder lies in ViD's records. Paths are single-quoted, so a space holds.
# serves: tickets
set -eu
HERE=$(cd "$(dirname "$0")" && pwd -P); . "$HERE/lib.sh"; ROOT=$(dirname "$HERE")
die() { echo "devagent-start: $*" >&2; exit 1; }
mode() { ghmode; }   # GM-1 S1: lib.sh's reading, manual among them
case ${1:-} in mode) mode; exit 0 ;; '') ;; *) die "usage: devagent-start.sh [mode]" ;; esac
[ "$(mode)" = auto ] || exit 0
# sq <text>: single-quoted for a shell, a ' inside written '\''
sq() { printf "'%s'" "$(printf %s "$1" | sed "s/'/'\\\\''/g")"; }
# invid <folder>: the nearest folder at or above it that holds .vid, as dm.sh reads it; nothing when none
invid() { d=$1; while :; do [ ! -e "$d/.vid" ] || { echo "$d"; return 0; }; [ "$d" != / ] || return 0; d=$(dirname "$d"); done; }
codekey() { [ -f ARCHITECTURE.md ] && sed -n '/^```vid-code[[:space:]]*$/,/^```[[:space:]]*$/p' ARCHITECTURE.md | sed -n "s/^$1:[[:space:]]*//p" | head -n 1 | sed 's/[[:space:]]*$//'; }
DM=$ROOT/devagent/dev-manager/dm.sh
[ -f "$DM" ] || die "no $DM: run this script from the plugin's own checks/"
MODEL=$(sed -n 's/^MODEL0=\([^ ]*\).*/\1/p' "$DM" | head -n 1); [ -n "$MODEL" ] || die "$DM names no MODEL0"
EFFORT=$(sed -n 's/^EFFORT0=\([^ ]*\).*/\1/p' "$DM" | head -n 1); [ -n "$EFFORT" ] || die "$DM names no EFFORT0"
REPO=$(codekey repo || true); PFX=$(codekey labels-prefix || true); [ -n "$REPO" ] || { REPO=$(skey repo); PFX=$(skey labels-prefix); }
P=$(git rev-parse --show-toplevel 2>/dev/null || pwd -P); P=$(cd "$P" && pwd -P); NAME=$(basename "$P")
# the work folder itself is checked, as dm.sh checks it (one already there may hold .vid), not only the folder it goes in; a project
# whose folder is at / (/app, say) puts both in $HOME, since / is no folder a user can write in
B=$(dirname "$P"); [ "$B" != / ] && [ -z "$(invid "$B/$NAME-devagent")" ] || B=${HOME:-}
[ -n "$B" ] && [ -d "$B" ] && [ "$(cd "$B" && pwd -P)" != / ] && [ -z "$(invid "$(cd "$B" && pwd -P)/$NAME-devagent")" ] || die "no folder outside ViD's records to put the work folder in: write the job note by hand, its work: outside any folder that holds .vid"
B=$(cd "$B" && pwd -P)
WK=$B/$NAME-devagent; NT=$B/$NAME-devagent-note.txt
SJ=$WK/.claude/settings.json   # FB-8 E4: the conversation's compaction point, made with the folder, never over a settings file there
# PD §2.6: a registry, the start lines by name; the old, nameless loop is switched before any other DevAgent starts
if [ -n "$(devagents)" ]; then RP=${REPO:-'<owner/name>'}; TB=$(printf '\t')
  # a gpt- model: that DevAgent is a Codex conversation's
  starts() { case $2 in gpt-*) . "$ROOT/devagent/harness/codex.sh"; echo "\$vid:vid-devagent $RP $(sq "$1")"; echo; echo "Type that in a new Codex conversation, not a Claude Code one, with ViD's plugin installed there, opened in that folder with: $(h_open "$2" "$EFFORT"), or in the Codex app on that model, with full access."; return 0 ;; esac
    echo "/vid:vid-devagent $RP $(sq "$1")"; echo; echo "The line holds on any computer: it needs ViD's plugin there, gh signed in with write access to $RP, git and Docker, and reads the rest from GitHub. Open that conversation, in that folder, with: claude --model $2 --effort $EFFORT"; echo; echo "Or, the other choice, the command line, for a run with no conversation to watch it: it needs agents: command in that folder's dm-note.txt (made with that line alone when there is none), written there first; then, on any computer, the line above starts it, and that conversation may be closed. On this computer alone, whose ViD folder it names, and for this version of ViD alone (after an update, ask for the line again), this one line in that folder starts it too:"; echo; echo "sh $(sq "$DM") up $RP $(sq "$1")"; }
  echo "DevAgent, ViD's own dev side, works this project's tickets (you answered GitHub auto) as the DevAgents of the registry, each by its name. You start each one; ViD starts nothing and does not wait for them."
  [ -n "$REPO" ] || { echo; echo "The code repository is not recorded yet: write it where <owner/name> stands, before you start."; }
  if ! grep -q '^routing ' .vid/tw/log 2>/dev/null; then SN=$(devagents | awk -F"$TB" '$4 == 1 { print $1; exit }')
    SM=$(devagents | awk -F"$TB" -v m="$MODEL" '$4 == 1 { print ($6 == "-" ? m : $6); exit }'); case $SM in gpt-*) CV=Codex ;; *) CV='Claude Code' ;; esac
    cat <<EOF

First $SN alone, the one that does stage work. The other DevAgents' lines come once it has declared itself on the registry issue: run this again then, so the old loop with no name never runs beside named ones.

If DevAgent runs today on this computer, switch it to its name in the same folder, $(sq "$WK"):
- with agents: command, stop it with sh $(sq "$DM") down $(sq "$NT"), then start it with a line below, in that folder;
- with agents: conversation, close that conversation, then type the line below in a new $CV conversation opened in that folder.
Keep that folder through the switch: its first save under its name carries its notes from there.

Start it in a $CV conversation of its own, the default, opened in that folder (or, if no DevAgent ran before, in an empty folder of its own), by typing

EOF
    starts "$SN" "$SM"
  else echo; echo "Each DevAgent's start, in the registry's order: the default, its first line typed in a new Claude Code conversation (Codex where its lines say so) opened in its own work folder (an empty folder at its first start, its own old one at a restart); or, the other choice, the command line, for a run with no conversation to watch it, run its last line in that folder, which needs agents: command in that folder's dm-note.txt first. The one that does stage work keeps its folder: its deployment records are there."
    devagents | while IFS="$TB" read -r n tk ln st en md rest; do [ "$md" != - ] || md=$MODEL; echo; echo "$n ($([ "$st" = 1 ] && echo 'stage work, ')lanes: $ln):"; echo; starts "$n" "$md"; done; fi
  exit 0; fi
TL=604800; AT=10800; AU=500   # the seconds from a start to its stop (seven days), one agent's seconds (three hours, above the floor of 7200), one agent's turns
cat <<EOF
DevAgent, ViD's own dev side, works this project's tickets (you answered GitHub auto). You start it, on this machine; ViD starts nothing and does not wait for it.

1. Make DevAgent's work folder:

mkdir -p $(sq "$WK/.claude") && { [ -e $(sq "$SJ") ] || printf '{\n  "model": "$MODEL",\n  "effortLevel": "$EFFORT",\n  "autoCompactWindow": 300000\n}\n' > $(sq "$SJ"); }

2. Save this job note, exactly as it is, to $NT (a folder that already exists, outside this project and the work folder):

\`\`\`
repo: $REPO
labels-prefix:${PFX:+ $PFX}
work: $WK
time-limit: $TL
agent-time-limit: $AT
agent-turn-limit: $AU
model: $MODEL
\`\`\`

EOF
if [ -n "$REPO" ]; then echo "- repo: and labels-prefix: are this project's, as ViD reads them."; else echo "- repo: is empty: the code repository is not recorded yet. Write it after repo:, as owner/name, before you start."; fi
cat <<EOF
- work: is the dev side's work folder, outside this project and outside ViD's records. Step 1 makes it, with DevAgent's model and effort and the point at which a conversation in it is made smaller, unless its settings are there already.
- time-limit: $TL is a default you may change: the seconds from a start to its stop, seven days. DevAgent says so an hour before, then stops and says how to start it again; it picks up where it stopped.
- agent-time-limit: $AT is a default you may change: one agent's seconds, three hours. Keep it generous: an agent stopped twice at its limit leaves its ticket until the owner reopens it, so a low limit costs a ticket's wait, not a restart.
- agent-turn-limit: $AU is a default you may change: one agent's turns, in the same spirit.
- model: must be written in exactly this form, the full name an agent's first message shows. Every agent runs on it, at $EFFORT effort.
- agents: is left out: /vid:vid-devagent asks once whether DevAgent's agents run in that conversation, where you see each agent's work (agents: conversation, the default, no sign-in needed, the conversation kept open), or through the command line (agents: command, the claude command signed in, its loop running apart from the conversation), and writes your answer in the note. Without that line, dm.sh reads the note as agents: command.

3. Start it in a Claude Code conversation of its own, the default: open a new Claude Code conversation in the work folder (cd $(sq "$WK") && claude --model $MODEL --effort $EFFORT) and type

/vid:vid-devagent $(sq "$NT")

It starts DevAgent and shows each pass as it ends; say stop there to stop it. With the default, agents: conversation, that conversation is DevAgent: closing it stops DevAgent until the conversation is opened again, in the work folder, with the same line. With the command line, agents: command, closing that conversation ends only the view: DevAgent runs on.

Or, the other choice, the command line, for a run with no conversation to watch it: it needs agents: command in the note, so write that line at the note's end first (once the conversation has written the default there, up refuses the note); then paste this one line into a terminal. It holds for this version of ViD alone: after an update, ask for the line again.

sh $(sq "$DM") up $(sq "$NT")

The other commands:
- What it needs, starting nothing: sh $(sq "$DM") check $(sq "$NT")
- What is alive, in its work folder: cd $(sq "$WK") && sh $(sq "$DM") list
- The time and turns used so far: cd $(sq "$WK") && sh $(sq "$DM") used
- Stop it: sh $(sq "$DM") down $(sq "$NT")
EOF
