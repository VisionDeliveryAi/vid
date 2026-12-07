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
# manual, at two widths) as they stood before the line, and face-panel-kit runs those tests.
# Gated on the plugin's hooks/face/ beside checks/. Env: CHECKS.
# selftest-reads: the files hooks/face/console.tsx, hooks/face/consolesvg.ts, hooks/face/consolemodel.ts, hooks/face/register.test.tsx — the files it reads by name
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
M="$P/hooks/face/consolemodel.ts"; R="$P/hooks/face/register.test.tsx"
grep -qF 'As DevAgent ${g.name} last posted it on GitHub, ' "$M" && grep -qF 'DevAgent ${g.name} has posted nothing yet' "$M" || fail 'consolemodel.ts does not make the line above a view, with its no-post form'
[ "$(grep -c 'postedLine(' "$C")" = 1 ] || fail 'console.tsx does not draw the line once'
awk '/^  function devagentsView\(/ { f = 1 } f && /postedLine\(/ { ok = 1 } f && /^  }/ { f = 0 } END { exit !ok }' "$C" || fail 'the line is drawn outside the DevAgents tab (devagentsView)'
awk '/^  function devagentView\(/ { f = 1 } f && /postedLine\(|last posted/ { bad = 1 } f && /^  }/ { f = 0 } END { exit bad }' "$C" || fail "the DevAgent console's own view draws the line"
[ "$(grep -c "^test('BL2-1 D3.6 " "$R")" -ge 2 ] || fail "the panel's tests do not hold the line's two tests"
for h in "'devagent-120': '69361-5686ab6a-944f5d6e'" "'devagent-56': '70846-265bb009-8dffdb80'" "'today-120': '91327-7a00165d-9c73726f'" "'today-56': '73039-71c7c636-94dfedc1'" \
  "'decisions-120': '126457-2f3a2693-7f7d0d5c'" "'decisions-56': '119758-19cffbd0-578e0fbf'" "'project-120': '57949-a81e13fb-31aa0f84'" "'project-56': '58530-1b2443da-74cf013f'" \
  "'manual-project-120': '55998-3559e477-4be2aa5c'" "'manual-project-56': '56579-36a4c159-5ce4e8c5'" "'card-120': '42740-e8ec3037-33d482d2'" "'card-56': '43687-ce789b1d-dec177d2'" \
  "'finding-120': '108174-dd6a0fd9-eb09efa5'" "'finding-56': '109116-9baf8c9-b09a14fc'"; do
  grep -qF "$h" "$R" || fail "the DevAgent console's drawing is no longer fingerprinted as it was: $h"
done
echo 'face-console-look: the design'"'"'s tokens, none of the owner'"'"'s colours; the DevAgents tab'"'"'s line, the DevAgent console as it was'
