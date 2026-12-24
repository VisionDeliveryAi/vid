#!/bin/sh
# Purpose: DevAgent's Stop hook — the plugin's hook at the end of a turn. In the conversation way (dm-note.txt's agents:
# conversation) the conversation is DevAgent's dev manager, and nothing wakes it once its turn has ended. So while the session's
# folder (CLAUDE_PROJECT_DIR, else the folder it runs in) is a DevAgent work folder whose agents: is conversation, whose live.txt
# says working or waiting, and whose last outcome of dm.sh next or check (dm-outcome.txt, which dm.sh writes) is neither an end
# line nor a missing: stop, it blocks the turn's end, its reason the wait to run again: dm.sh next --wait, in the foreground. It
# blocks again and again on purpose (stop_hook_active does not lift it): each block runs a wait of up to 9 minutes, never a busy
# loop. Anywhere else it lets the turn end. It reads with the shell's own builtins, starts nothing in any other folder, and writes
# nothing anywhere: its one output is the block. It always exits 0.
while IFS= read -r _l || [ -n "$_l" ]; do _l=''; done 2>/dev/null
W=''; for d in "${CLAUDE_PROJECT_DIR:-}" "$PWD"; do [ -n "$d" ] && [ -f "$d/dm-note.txt" ] && { W=$d; break; }; done
[ -n "$W" ] || exit 0
TAB=$(printf '\t'); CR=$(printf '\r')
# the note's first agents: line, its spaces and line ends trimmed (dm.sh's conv)
a=''; while IFS= read -r l || [ -n "$l" ]; do case $l in agents:*) a=${l#agents:}; break ;; esac; l=''; done < "$W/dm-note.txt"
while :; do case $a in ' '*|"$TAB"*) a=${a#?} ;; *' '|*"$TAB"|*"$CR") a=${a%?} ;; *) break ;; esac; done
[ "$a" = conversation ] || exit 0
l=''; { IFS= read -r l || true; } < "$W/live.txt" 2>/dev/null || exit 0
case $l in "state${TAB}working${TAB}"*|"state${TAB}waiting${TAB}"*) ;; *) exit 0 ;; esac
o=''; [ ! -f "$W/dm-outcome.txt" ] || { IFS= read -r o < "$W/dm-outcome.txt" || true; }
case ${o%"$CR"} in end|missing) exit 0 ;; esac
case $0 in */*) HD=${0%/*} ;; *) HD=. ;; esac
R=${CLAUDE_PLUGIN_ROOT:-$(cd "$HD/.." && pwd -P)}
# esc <text>: as a JSON string's inside: each backslash and double quote escaped
esc() { e=$1; out=''; while [ -n "$e" ]; do c=${e%"${e#?}"}; e=${e#?}; case $c in '\'|'"') out="$out\\$c" ;; *) out="$out$c" ;; esac; done; printf '%s' "$out"; }
t="in the foreground with the Bash tool's timeout at 600000"; [ "${DM_HARNESS:-}" != codex ] || t="polled until it exits, as $R/devagent/harness/codex.md says of each tool these words name"
q="'"; WQ=$(printf '%s' "$W" | sed "s/'/'\\\\''/g")
s=${l#state"$TAB"}; s=${s%%"$TAB"*}
printf '{"decision":"block","reason":"%s"}\n' "$(esc "DevAgent's live.txt says $s: it still has work, or waits for it. Run its wait again, as it stands here, since a shorter one only costs more turns, $t: DM_WORK=$q$WQ$q sh \"$R/devagent/dev-manager/dm.sh\" next --wait — and go on as its lines say.")"
exit 0
