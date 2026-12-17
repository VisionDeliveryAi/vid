#!/bin/sh
# Purpose: selftest case — EW-6, the DevAgent console's look (its port to the approved design): the console draws with the
# design's own tokens, never the owner's panel's colours. Convicts unless hooks/face/console.tsx names none of the owner's
# panel's colours (INK.claude, TINT.claude, LINE, FILL), and unless hooks/face/consolesvg.ts carries the design's light and
# dark tokens with the dark ones under prefers-color-scheme. The panel's test kit reads no file, so this reads the sources.
# BL2-1 D3.6: ViD's DevAgents tab draws, above the chosen view, `As DevAgent <name> last posted it on GitHub, <time> · read <time>`,
# or `DevAgent <name> has posted nothing yet · read <time>`: convicts unless hooks/face/consolemodel.ts makes both forms in one
# function, console.tsx draws it in its DevAgents tab alone (once, in devagentsView, never in the DevAgent console's own view), the
# panel's tests hold the line's two tests, and the DevAgent console's own drawing stays byte for byte as it was: the panel's tests
# keep their fourteen fingerprints of that drawing (its four views in GitHub auto, its project, a card and a finding in GitHub
# manual, at two widths) as they stood before the line (its project's four as LIVE-PANELS §8 draws it: every stage under way with the
# accent, and named in Stage now; all fourteen again with its S1: each piece's name, and a picture's own colours alone), and
# face-panel-kit runs those tests.
# Gated on the plugin's hooks/face/ beside checks/. Env: CHECKS.
# selftest-reads: the files hooks/face/console.tsx, hooks/face/consolesvg.ts, hooks/face/consolemodel.ts, hooks/face/console.test.tsx — the files it reads by name
set -eu
P=$(cd "$CHECKS/.." && pwd -P); C="$P/hooks/face/console.tsx"; S="$P/hooks/face/consolesvg.ts"
[ -f "$C" ] || { echo 'needs the plugin'"'"'s hooks/face/'; exit 77; }
fail() { echo "face-console-look: $*" >&2; exit 1; }
[ -f "$S" ] || fail 'no hooks/face/consolesvg.ts: the console draws no picture of the design'
grep -nE '\bINK\.claude\b|\bTINT\.claude\b|\bLINE\b|\bFILL\b' "$C" && fail "console.tsx draws with the owner's panel colours"
for t in "bg: '#f6f7f5'" "accent: '#1f6f5c'" "'warn-soft': '#fbf0de'" "'hub-soft': '#e6ecf6'" "bg: '#141917'" "accent: '#5fc2a6'" "'warn-soft': '#3a2d17'" "'hub-soft': '#1e2a3d'"; do
  grep -qF "$t" "$S" || fail "consolesvg.ts lacks the design's token $t"
done
grep -qF '@media (prefers-color-scheme: dark)' "$S" || fail 'consolesvg.ts has no dark block'
M="$P/hooks/face/consolemodel.ts"; R="$P/hooks/face/console.test.tsx"
grep -qF 'As DevAgent ${g.name} last posted it on GitHub, ' "$M" && grep -qF 'DevAgent ${g.name} has posted nothing yet' "$M" || fail 'consolemodel.ts does not make the line above a view, with its no-post form'
[ "$(grep -c 'postedLine(' "$C")" = 1 ] || fail 'console.tsx does not draw the line once'
awk '/^  function devagentsView\(/ { f = 1 } f && /postedLine\(/ { ok = 1 } f && /^  }/ { f = 0 } END { exit !ok }' "$C" || fail 'the line is drawn outside the DevAgents tab (devagentsView)'
awk '/^  function devagentView\(/ { f = 1 } f && /postedLine\(|last posted/ { bad = 1 } f && /^  }/ { f = 0 } END { exit bad }' "$C" || fail "the DevAgent console's own view draws the line"
[ "$(grep -c "^test('BL2-1 D3.6 " "$R")" -ge 2 ] || fail "the panel's tests do not hold the line's two tests"
for h in "'devagent-120': '57839-fcf05c43-e45443b'" "'devagent-56': '59324-e7574b68-f3edd8e'" "'today-120': '66099-2598985-54c619c6'" "'today-56': '52975-a162457e-5af54dc8'" \
  "'decisions-120': '93167-82c96c30-3a080f1'" "'decisions-56': '87152-832e7438-ccd88cdb'" "'project-120': '49987-a56bed49-c7b77c87'" "'project-56': '50584-80cdcb5d-6e38244'" \
  "'manual-project-120': '48618-8e7db8f8-f3993c6'" "'manual-project-56': '49215-3b01a845-7a751357'" "'card-120': '33373-bc5d6208-7b61f5b5'" "'card-56': '34320-3ddff90d-83794af5'" \
  "'finding-120': '77002-ee45665e-cb81b1b8'" "'finding-56': '77944-7b4edae-c61c9381'"; do
  grep -qF "$h" "$R" || fail "the DevAgent console's drawing is no longer fingerprinted as it was: $h"
done
echo 'face-console-look: the design'"'"'s tokens, none of the owner'"'"'s colours; the DevAgents tab'"'"'s line, the DevAgent console as it was'
