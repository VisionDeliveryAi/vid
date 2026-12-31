#!/bin/sh
# Purpose: selftest case — the texts of ViD's own update (SELF-UPDATE-SPEC R2, R7, R8, R10, section 5): each caller runs the plugin's own look and names the
# vid-update skill; the skill fetches the question's words from update.sh, where alone they stand, and holds the three commands in their order for Claude Code and Codex, and their warnings, and says never to run
# them; help and the README name it; the waiting run looks before its wait, and its command, run as the skill writes it, on stand-ins, ends without the wait when the look has
# a line, and waits when it has none or fails, with `queue.sh said Q<n>;` in front too; connect's start and DevAgent's do. Skips where skills/ is absent. Env: CHECKS.
# selftest-reads: the whole tree — the skills, README.md, docs/tutorials/START-HERE.md and devagent/, the texts it reads by name
set -eu
R=$CHECKS/..; S=$R/skills; [ -d "$S/vid-update" ] || [ -d "$S/vid-connect" ] || { echo 'needs skills/'; exit 77; }
fail() { echo "update-texts: $*" >&2; exit 1; }
flat() { tr '\n' ' ' < "$1" | tr -s ' '; }
has() { _f=$1; shift; for _w in "$@"; do flat "$_f" | grep -qF -- "$_w" || fail "${_f#"$R"/} does not say: $_w"; done; }
# the run's own command, taken from the text: a line of the look ends it, so it is said and not lost behind the wait
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; mkdir -p "$T/plugin/checks" "$T/p/checks"
CM=$(sed -n 's/^1\. `\(.*sh checks\/round\.sh wait --long\)`, by the Bash tool.*/\1/p' "$S/vid-run/SKILL.md"); [ -n "$CM" ] || fail "the run's wait command was not found in vid-run"
printf '#!/bin/sh\n[ "$1" = look ] || exit 2\ncat "%s/look"\nexit "$(cat "%s/rc")"\n' "$T" "$T" > "$T/plugin/checks/update.sh"; printf '#!/bin/sh\necho "waited: $*"\n' > "$T/p/checks/round.sh"; printf '#!/bin/sh\necho "$*" >> "%s/said"\n' "$T" > "$T/p/checks/queue.sh"
run() { printf '%b' "$1" > "$T/look"; echo "$2" > "$T/rc"; : > "$T/said"; OUT=$(cd "$T/p" && CLAUDE_PLUGIN_ROOT=$T/plugin sh -c "$3$CM") || fail "the run's command ends in an error: look says '$1', exit $2"; [ "$OUT" = "$4" ] || fail "the run's command, the look saying '$1', exit $2: $OUT"; }
for q in '' 'sh checks/queue.sh said Q3; '; do run 'update: ask\n' 0 "$q" 'update: ask'; run 'update: one\nupdate: two\n' 0 "$q" 'update: one
update: two'; run '' 0 "$q" 'waited: wait --long'; run '' 1 "$q" 'waited: wait --long'; [ "$(cat "$T/said")" = "${q:+said Q3}" ] || fail 'the question said in front of the wait is not recorded'; done
L='sh "${CLAUDE_PLUGIN_ROOT}/checks/update.sh" look'; U=$S/vid-update/SKILL.md; [ -f "$U" ] || fail 'no skill vid-update'
for k in vid-develop vid-fix vid-deploy vid-init vid-devagent vid-run; do has "$S/$k/SKILL.md" "$L" '`update: ask`' '`vid-update` skill'; done
has "$S/vid-run/SKILL.md" "$L | grep . || sh checks/round.sh wait --long"; has "$S/vid-connect/SKILL.md" '`update:`' '`update: ask`' '`vid-update` skill' 'newer checks/ from <v>: this conversation runs <own>'; has "$S/vid-connect/SPEC-FOLDER.md" '`update:` line'
grep -qF 'sh "$HERE/update.sh" look' "$CHECKS/connect.sh" || fail "connect.sh's start does not look"
has "$U" '`sh "${CLAUDE_PLUGIN_ROOT}/checks/update.sh" question` alone, not in one command with others' 'Only when this turn is about to end, run' 'as the last command before the wait the turn ends beside, or before the pause or stop where a person reads you' 'put them once, as they stand, never in a box, in the message that ends the turn' 'On Codex, where a turn does not end beside a wait, run it and say them at once' 'No answer is no yes' 'never in a box' 'Nobody answers it for the person' '**Never run them.**' 'Close every ViD conversation and stop every DevAgent' 'there is no ViD until' '--scope local' 'put the file back with git' 'An older version is not promised to work' 'git ls-remote --tags' 'checks/records-version' 'Stop DevAgent first' "ViD's hook is trusted again"
[ "$(grep -E '^(claude|codex) plugin ' "$U")" = 'claude plugin marketplace remove vid
claude plugin marketplace add VisionDeliveryAi/vid#v<version>
claude plugin install vid@vid
codex plugin marketplace remove vid
codex plugin marketplace add VisionDeliveryAi/vid --ref v<version>
codex plugin add vid@vid' ] || fail 'the commands are not the ones proved, in their order'
# CODEX-REPAIRS R2: the look's line for the conversation is never said to the person, wherever `update:` lines are said to one
X='`update: look again …` is for you, not for the person: `skills/CODEX.md`, "ViD'"'"'s updates"'
for f in "$S/vid-connect/SKILL.md" "$S/vid-connect/SPEC-FOLDER.md" "$U" "$R/devagent/harness/codex.md"; do [ ! -e "$f" ] || has "$f" "$X"; done
grep -qF 'update: look again' "$S/CODEX.md" && grep -qF 'say "look again — ' "$CHECKS/update.sh" || fail "the line of update.sh and CODEX.md's differ"
[ ! -f "$R/README.md" ] || has "$R/README.md" 'it says that a new version is out, and Codex may ask you to allow the look'
# the question's words stand in update.sh alone (UPDATE-QUESTION-SPEC R1)
[ "$(grep -cF 'May it update itself on this computer? Once a day' "$CHECKS/update.sh")" = 1 ] || fail "update.sh does not hold the question's words once"
for f in "$S" "$R/devagent" "$R/README.md" "$R/docs/tutorials"; do [ ! -e "$f" ] || ! grep -rqF 'May it update itself on this computer' "$f" || fail "the question's words stand in ${f#"$R"/} too"; done
! flat "$U" | grep -qF 'before the next command' || fail 'vid-update still orders the question said before the next command'
has "$S/vid-help/SKILL.md" '**/vid:vid-update**' 'checks/update.sh" status'; has "$S/LAYERS.md" 'vid-update'
[ ! -f "$R/README.md" ] || has "$R/README.md" 'claude plugin marketplace update vid' 'claude plugin update vid@vid' '10:00 Central European time' 'A hotfix is never installed by itself'
[ ! -f "$R/docs/tutorials/START-HERE.md" ] || has "$R/docs/tutorials/START-HERE.md" '/vid:vid-update'
[ ! -d "$R/devagent" ] || { has "$R/devagent/README.md" 'codex plugin marketplace upgrade vid'; has "$R/devagent/harness/codex.md" 'skills/vid-update/SKILL.md' 'At `update: ask` run that text'"'"'s `question` and say its words at once'; }
echo 'update-texts: ok'
