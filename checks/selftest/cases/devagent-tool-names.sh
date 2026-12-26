#!/bin/sh
# Purpose: selftest case — a shared text of DevAgent's gains no name that is one tool's own: what only Claude Code or only Codex has is said in
# devagent/harness/. The texts any conversation reads (README.md, the roles, the test manager's, dm.sh, the vid-devagent skill, the Stop hook) are
# searched for the tools' own names; the ones there today, which harness/codex.md says how to read on Codex, are listed below with their number in
# each file, and may fall but not grow. A name planted in a copy is found, so the search itself is proved. Skips where devagent/ is absent. Env: CHECKS.
# selftest-reads: the whole tree — every text of devagent/ and of the vid-devagent skill
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
R=$(cd "$CHECKS/.." && pwd -P); T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "devagent-tool-names: $*" >&2; exit 1; }
# the names: `the <word> tool`, a tool's name of one word that no English sentence holds, a command line of one tool, an environment name of one tool's
NAMES='(Bash|Agent|Task|Read|Write|Edit|MultiEdit|Grep|Glob|Skill|Shell|WebFetch|WebSearch) tool([^a-z-]|$)|run_in_background|subagent_type|TaskOutput|TodoWrite|AskUserQuestion|NotebookEdit|KillShell|BashOutput|SendMessage|ExitPlanMode|apply_patch|spawn_agent|wait_agent|close_agent|write_stdin|exec_command|update_plan|request_user_input|claude -p|codex (exec|app-server)|CLAUDE_[A-Z_]+|CODEX_[A-Z_]+|600000'
# found <root>: `<file> <name> <how often>`, a line each; CLAUDE_PLUGIN_ROOT, the plugin's folder in every call, is codex.md's first line and not counted
found() { ( cd "$1" && for f in devagent/README.md devagent/dev-manager/dm.sh devagent/agents/*.md devagent/test-manager/*.md skills/vid-devagent/SKILL.md hooks/devagent-stop.sh; do
    grep -oE "$NAMES" "$f" 2>/dev/null | sed 's/[^A-Za-z0-9_]*$//; s/ /-/g' | grep -v '^CLAUDE_PLUGIN_ROOT$' | LC_ALL=C sort | uniq -c | awk -v f="$f" '{ print f, $2, $1 }'; done ) || true; }
cat > "$T/known" <<'K'
devagent/README.md CLAUDE_CODE_EFFORT_LEVEL 1
devagent/README.md claude--p 2
devagent/dev-manager/dm.sh CLAUDE_CODE_SESSION_ID 1
devagent/dev-manager/dm.sh CLAUDE_PID 7
devagent/dev-manager/dm.sh CODEX_THREAD_ID 1
devagent/dev-manager/dm.sh claude--p 2
devagent/agents/dev-manager.md Agent-tool 1
devagent/agents/dev-manager.md Write-tool 2
devagent/agents/dev-manager.md run_in_background 1
skills/vid-devagent/SKILL.md Bash-tool 2
skills/vid-devagent/SKILL.md claude--p 1
skills/vid-devagent/SKILL.md run_in_background 3
hooks/devagent-stop.sh Bash-tool 1
hooks/devagent-stop.sh CLAUDE_PID 2
hooks/devagent-stop.sh CLAUDE_PROJECT_DIR 2
hooks/devagent-stop.sh run_in_background 1
K
# more <root>: what is new there, or more than before
more() { found "$1" | awk 'NR == FNR { K[$1 " " $2] = $3; next } $3 > K[$1 " " $2] + 0 { print $1 ": " $2 " (" $3 ", " K[$1 " " $2] + 0 " before)" }' "$T/known" -; }
M=$(more "$R"); [ -z "$M" ] || { printf '%s\n' "$M" >&2; fail 'a shared text names more of one tool than before: say it in devagent/harness/ (h_how, h_brief, codex.md), and here what is to be done'; }
# the search finds what it should
mkdir -p "$T/c/skills/vid-devagent" "$T/c/hooks"; cp -R "$R/devagent" "$T/c/devagent"; cp "$R/skills/vid-devagent/SKILL.md" "$T/c/skills/vid-devagent"; cp "$R/hooks/devagent-stop.sh" "$T/c/hooks"
for w in 'use the Grep tool' 'call spawn_agent' 'with run_in_background' 'the Bash tool'; do cp "$R/devagent/agents/builder.md" "$T/c/devagent/agents/builder.md"; echo "- $w here." >> "$T/c/devagent/agents/builder.md"; [ -n "$(more "$T/c")" ] || fail "a planted name is not found: $w"; done
# each tool name a shared text does hold is one codex.md says how to read
for w in 'the Agent tool' "the Bash tool's timeout at 600000" 'The Write tool' '`run_in_background`'; do grep -qF "$w" "$R/devagent/harness/codex.md" || fail "codex.md does not say how to read: $w"; done
echo 'devagent-tool-names: ok'
