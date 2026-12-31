#!/bin/sh
# Purpose: selftest case — the spec's texts gain no name that is one tool's own (SPEC-ON-CODEX R2 to R4), as devagent-tool-names.sh has it for
# DevAgent's. The skills a person starts for a spec, their passes and vid-criteria are searched for the tools' own names; the ones there today,
# which skills/CODEX.md says how to read on Codex, are listed below with their number, and may fall but not grow. A name planted in a copy is
# found. Each of the eleven skills has the line that sends a Codex conversation to CODEX.md under its title, no other skill has it, and the Codex
# manifest lists those eleven, vid-devagent and vid-app (which says itself what Codex does with it), each a skill that is there. vid-help names the same thirteen. CODEX.md
# puts every open question into the message that ends the turn, and says what to type for the design, in ViD's app and elsewhere (INIT-FIXES-5 F4), and what the sandbox refuses of ViD's updates (CODEX-REPAIRS R2). Env: CHECKS.
# selftest-reads: the whole tree — the texts of the spec's skills, every skill's head and the manifest
set -eu
R=$(cd "$CHECKS/.." && pwd -P); [ -d "$R/skills/vid-init" ] && [ -f "$R/.codex-plugin/plugin.json" ] || { echo 'needs skills/ and .codex-plugin/'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "spec-codex-names: $*" >&2; exit 1; }
ELEVEN='vid-add vid-create-prd vid-design vid-ecosystem vid-fix vid-help vid-incorporate vid-init vid-stage vid-test-inventory vid-update'
NAMES='(Bash|Agent|Task|Read|Write|Edit|MultiEdit|Grep|Glob|Skill|Shell|WebFetch|WebSearch|Artifact) tool([^a-z-]|$)|run_in_background|subagent_type|TaskOutput|TodoWrite|AskUserQuestion|NotebookEdit|KillShell|BashOutput|SendMessage|ExitPlanMode|apply_patch|spawn_agent|wait_agent|close_agent|write_stdin|exec_command|update_plan|request_user_input|claude -p|codex (exec|app-server)|CLAUDE_[A-Z_]+|CODEX_[A-Z_]+|600000'
# found <root>: `<skill> <name> <how often>`, a line each, a skill's own text and its passes together; CLAUDE_PLUGIN_ROOT is CODEX.md's first line
found() { ( cd "$1/skills" && for s in $ELEVEN vid-criteria; do find "$s" -name '*.md' -exec cat {} + | grep -oE "$NAMES" | sed 's/[^A-Za-z0-9_]*$//; s/ /-/g' | grep -v '^CLAUDE_PLUGIN_ROOT$' | LC_ALL=C sort | uniq -c | awk -v s="$s" '{ print s, $2, $1 }'; done ) || true; }
# vid-create-prd's twelfth is the fixed head every pass file opens with, in passes/choice-reader.md (INIT-PHASES R10)
cat > "$T/known" <<'K'
vid-add Agent-tool 1
vid-add CLAUDE_CODE_SESSION_ID 3
vid-add Skill-tool 2
vid-add run_in_background 1
vid-create-prd Agent-tool 12
vid-create-prd CLAUDE_CODE_SESSION_ID 2
vid-create-prd codex-exec 1
vid-create-prd run_in_background 2
vid-design Agent-tool 4
vid-design Artifact-tool 2
vid-design CLAUDE_CODE_SESSION_ID 2
vid-design run_in_background 2
vid-ecosystem Agent-tool 1
vid-fix Agent-tool 5
vid-fix CLAUDE_CODE_SESSION_ID 2
vid-fix Skill-tool 1
vid-fix run_in_background 2
vid-incorporate Agent-tool 2
vid-incorporate CLAUDE_CODE_SESSION_ID 3
vid-incorporate Skill-tool 1
vid-incorporate run_in_background 2
vid-init Agent-tool 1
vid-init CLAUDE_CODE_SESSION_ID 2
vid-init Skill-tool 1
vid-init run_in_background 1
vid-stage Agent-tool 2
vid-stage CLAUDE_CODE_SESSION_ID 2
vid-stage run_in_background 2
vid-test-inventory Agent-tool 12
vid-test-inventory CLAUDE_CODE_SESSION_ID 2
vid-test-inventory Skill-tool 1
vid-test-inventory run_in_background 5
vid-update 600000 1
K
more() { found "$1" | awk 'NR == FNR { K[$1 " " $2] = $3; next } $3 > K[$1 " " $2] + 0 { print $1 ": " $2 " (" $3 ", " K[$1 " " $2] + 0 " before)" }' "$T/known" -; }
M=$(more "$R"); [ -z "$M" ] || { printf '%s\n' "$M" >&2; fail "a text of the spec names more of one tool than before: say there what is to be done, and in skills/CODEX.md how"; }
mkdir -p "$T/c"; cp -R "$R/skills" "$T/c/skills"; for w in 'use the Grep tool' 'call spawn_agent' 'with run_in_background'; do cp "$R/skills/vid-stage/SKILL.md" "$T/c/skills/vid-stage/SKILL.md"; echo "- $w here." >> "$T/c/skills/vid-stage/SKILL.md"; [ -n "$(more "$T/c")" ] || fail "a planted name is not found: $w"; done
# the line, the manifest, the card
L="**In a Codex conversation,** read \`../CODEX.md\` (from this file's folder) whole first."
for s in $ELEVEN; do [ "$(awk '/^# / { getline; getline; print; exit }' "$R/skills/$s/SKILL.md")" = "$L" ] || fail "$s has no line for Codex under its title"; done
[ "$(grep -lF "$L" "$R"/skills/*/SKILL.md | wc -l | tr -d ' ')" = 11 ] || fail 'a skill no person starts on Codex has the line'
[ "$(grep -o '"\./skills/[a-z-]*/"' "$R/.codex-plugin/plugin.json" | sed 's|"./skills/||; s|/"||' | LC_ALL=C sort | tr '\n' ' ')" = "$(printf '%s\n' $ELEVEN vid-devagent vid-app | LC_ALL=C sort | tr '\n' ' ')" ] || fail 'the Codex manifest does not list exactly those eleven and vid-devagent'
H=$(grep '^In a Codex conversation these work' "$R/skills/vid-help/SKILL.md") || fail 'vid-help does not say which verbs work on Codex'; for s in $ELEVEN vid-devagent vid-app; do case $H in *[\ ]"${s#vid-}"[,\ \;]*) ;; *) fail "vid-help does not name $s for Codex" ;; esac; done
tr '\n' ' ' < "$R/skills/vid-criteria/SKILL.md" | grep -qF "Where there is no second model, a second fresh agent that does not see the first one's answer" || fail 'the second score of a harm has no way without a second model (R8)'
grep '^- \*\*Questions\*\*' "$R/skills/CODEX.md" | grep -qF "Each question that is still open stands whole in the message that ends your turn, one you put in a question box or in the middle of the turn too." || fail "CODEX.md does not say that an open question stands in the message that ends the turn (CODEX-TRY-FIXES R1)"
grep '^- \*\*Questions\*\*' "$R/skills/CODEX.md" | grep -qF "What a text says to show at an approval stands whole in that message too, however long it is: a page beside it is no substitute." || fail 'CODEX.md lets an approval be asked without what it is about (INIT-LOOK-FIXES L1)'
grep '^- \*\*The design\*\*' "$R/skills/CODEX.md" | grep -qF "The person types \`\$vid:vid-design draw\`, in ViD's app (\`VID_APP\` is \`1\`) in the same chat, elsewhere in a second conversation in the same folder, and \"done\" there; then \`reconcile\` to ViD." || fail 'CODEX.md does not say what to type for the design, and where (INIT-FIXES-5 F4)'
U=$(grep "^- \*\*ViD's updates\.\*\*" "$R/skills/CODEX.md") || fail "CODEX.md has no point on ViD's updates (CODEX-REPAIRS R2)"
for w in '`update: look again — …`' "outside its sandbox" 'With nothing printed, say nothing.' "ViD could not look for a new version of itself today: Codex did not let it. \`\$vid:vid-update off\` ends these looks." '`question` is run as it is' '`on` and `off` are run outside the sandbox at once' "with the script's full path, to type in a terminal" '"In Codex", and give the person the new version with the commands there, whole' 'stand in the message that ends your turn'; do case $U in *"$w"*) ;; *) fail "CODEX.md, ViD's updates, does not say: $w" ;; esac; done
echo 'spec-codex-names: ok'
