#!/bin/sh
# Purpose: selftest case — the share's one skill names DevAgent's side, and only where it differs. skills/vid-share/SKILL.md has a
# section "DevAgent's side", before its first step, that says how the side is chosen (/vid:vid-share devagent, or a folder holding
# dm-note.txt and no .vid/), runs the plugin's scripts (${CLAUDE_PLUGIN_ROOT}/checks/share.sh and github.sh), builds with
# --devagent '<work folder>', reads .vid/shares/ as the work folder's shares/, asks no logs folder, names the run's default
# <yyyy-mm>-devagent-<project>, and says where to share from in the conversation way while DevAgent works or waits (another
# folder, or after "stop"). DevAgent's skill and its README each point to /vid:vid-share devagent and copy none of the share's
# commands. Needs skills/ and devagent/ (ViD's layout). Env: CHECKS.
# selftest-reads: the files skills/vid-share/SKILL.md, skills/vid-devagent/SKILL.md, devagent/README.md — the skill texts and the README
set -eu
R=$CHECKS/..; [ -d "$R/skills/vid-share" ] && [ -d "$R/devagent" ] || { echo 'needs skills/ and devagent/'; exit 77; }
fail() { echo "share-devagent-skill: $*" >&2; exit 1; }
S=$R/skills/vid-share/SKILL.md; D=$R/skills/vid-devagent/SKILL.md; RM=$R/devagent/README.md
at() { grep -nF -- "$1" "$S" | head -n 1 | cut -d: -f1; }
need() { n=$(at "$1"); [ -n "$n" ] || fail "the share skill does not say: $1"; echo "$n"; }
H=$(need "## DevAgent's side"); B=$(need '## 1. Build'); [ "$H" -lt "$B" ] || fail "DevAgent's side comes after the first step"
for w in '/vid:vid-share devagent' 'dm-note.txt' 'no `.vid/`' 'sh "${CLAUDE_PLUGIN_ROOT}/checks/share.sh"' 'sh "${CLAUDE_PLUGIN_ROOT}/checks/github.sh"' \
  "--devagent '<work folder>'" '`<work folder>/shares/`' '<yyyy-mm>-devagent-<project>' 'No logs folder is asked' \
  'from a conversation opened in another folder' '"stop"'; do
  n=$(need "$w"); [ "$n" -gt "$H" ] && [ "$n" -lt "$B" ] || fail "not in DevAgent's section: $w"; done
for f in "$D" "$RM"; do
  grep -qF '/vid:vid-share devagent' "$f" || fail "${f#"$R"/} does not point to /vid:vid-share devagent"
  ! grep -qE 'share\.sh"? (build|pack|scan)|github\.sh"? share-' "$f" || fail "${f#"$R"/} copies the share's commands"; done
echo 'share-devagent-skill: ok'
