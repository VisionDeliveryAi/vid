#!/bin/sh
# Purpose: selftest case — a DevAgent started on a computer that never ran the planner. checks/devagent-start.sh prints, with a registry,
# the start by the repository and the name, says that line holds on any computer, and says of the one line that names this plugin's folder
# that it is for this computer alone. The printed line's own words then start the DevAgent from another copy of the plugin, with a home of
# its own, in an empty folder, the planner's project and plugin both away: check, here and next, its note from the registry issue on
# GitHub; the command line there too, by agents: command. What is missing there is said: a git that may not read the repository though
# gh is signed in, and a name the registry issue does not hold. Skips where devagent/ is absent. Env: CHECKS.
# selftest-reads: its fixture alone — it copies the shipped scripts to run them, and reads none
set -eu
unset CLAUDE_CODE_SESSION_ID CLAUDE_PID VID_CALLER 2>/dev/null || true
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
R=$(cd "$CHECKS/.." && pwd -P); T=$(cd "$(mktemp -d)" && pwd -P); HOME=$T/home; mkdir -p "$HOME"; export HOME
trap 'for p in $(cat "$T"/w*/dm-loop.pid 2>/dev/null | grep -E "^[0-9]+$"); do kill -TERM "$p" 2>/dev/null || true; done; rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "devagent-other-computer: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
copy() { mkdir -p "$1/checks"; cp "$R"/checks/*.sh "$1/checks/"; cp -R "$R/devagent" "$1/devagent"; }
# the planner's computer: its print, with a registry
copy "$T/planner"; tw_toy "$T/p"; sh "$CHECKS/planner.sh" setup github-mode auto --words 'your own DevAgent' > /dev/null 2>&1 || fail 'github-mode auto was refused'
sh "$CHECKS/planner.sh" setup devagent 'Toy A | lanes: devagent | stage | engineer: eng-one' --words 'one DevAgent' > "$T/out" 2>&1 || fail 'the registry was refused'
for w in before after; do
  [ "$w" = before ] || printf 'routing stage=toy-a before=0 at=2026-11-28T09:00:00Z\n' >> .vid/tw/log
  sh "$T/planner/checks/devagent-start.sh" > "$T/out" 2>&1 || fail 'devagent-start.sh failed'
  L=$(grep '^/vid:vid-devagent ' "$T/out" || true); [ "$L" = "/vid:vid-devagent owner/code 'Toy A'" ] || fail "$w routing, the start by the name: $L"
  grep -q 'holds on any computer: it needs' "$T/out" || fail "$w routing, the print does not say its line holds on another computer"
  u=$(grep -nF "sh '$T/planner/devagent/dev-manager/dm.sh' up " "$T/out" | cut -d: -f1); [ -n "$u" ] && sed -n "$((u - 2))p" "$T/out" | grep -q 'On this computer alone' || fail "$w routing, the line that names the plugin's folder is not said to be this computer's alone"
done
# the other computer: nothing of the planner's but GitHub
cd "$T"; mv p p-away; mv planner planner-away; copy "$T/other plugin"; DM="$T/other plugin/devagent/dev-manager/dm.sh"; HOME=$T/home2; mkdir -p "$HOME"
printf '#!/bin/sh\necho stub\n' > "$T/bin/docker"; cat > "$T/bin/claude" <<'C'
#!/bin/sh
case "$1 ${2:-}" in 'auth --help') printf '  status [options]\n' ;; 'auth status') echo '{"loggedIn": true}' ;; esac
C
chmod +x "$T/bin/docker" "$T/bin/claude"; DM_TICK=1; export DM_TICK
{ printf 'vid: registry\nlabels-prefix: vid:\ndevagent-form: 1\n'; for a in 'Toy A' 'Toy B'; do echo "devagent: $a | token: $(printf %s "$a" | tr 'A-Z ' 'a-z-') | engineer: eng-one | time-limit: 600 | agent-time-limit: 7200 | agent-turn-limit: 77"; done; } > "$T/reg"
N=$(gh_issue 'ViD: the DevAgent registry' "$T/reg"); eval "set -- ${L#/vid:vid-devagent }"
dm() { d=$1; shift; mkdir -p "$T/$d"; RC=0; (cd "$T/$d" && DM_WORK=$T/$d sh "$DM" "$@") > "$T/out" 2>&1 || RC=$?; }
dm wa check "$@"; [ "$RC" = 0 ] && [ "$(tail -n 1 "$T/out")" = ready ] || fail "check on the other computer ($RC)"
dm wa here "$@"; [ "$RC" = 0 ] || fail "here on the other computer ($RC)"; dm wa next; [ "$RC" = 0 ] && grep -qx none "$T/out" || fail "next on the other computer ($RC)"
grep -qx 'agent-turn-limit: 77' "$T/wa/dm-note.txt" && grep -qx "work: $T/wa" "$T/wa/dm-note.txt" && [ -d "$T/wa/clones/dm/.git" ] || fail 'its note and clone are not from GitHub'
grep -rqF -e p-away -e planner "$T/wa" --include='*.txt' && fail "its folder names the planner's computer"
# the command line there, by the folder's agents: command
mkdir -p "$T/wb"; echo 'agents: command' > "$T/wb/dm-note.txt"; dm wb up owner/code 'Toy B'; [ "$RC" = 0 ] && grep -q '^the loop runs, pid ' "$T/out" || fail "the command line on the other computer ($RC)"
dm wb down owner/code 'Toy B'; [ "$RC" = 0 ] || fail "down on the other computer ($RC)"
# what is missing is said: a mistyped name, by the registry issue it is not on; a git that may not read
dm wc check owner/code 'Toy Z'; grep -q "^waiting: .*registry issue #$N is there without this name" "$T/out" || fail 'a name the registry issue does not hold is not said as one'
mv "$T/code.git" "$T/code-away"; dm wd check owner/code 'Toy A'; mv "$T/code-away" "$T/code.git"
[ "$RC" = 1 ] && grep -q '^missing: git reading owner/code' "$T/out" || fail "a repository git cannot read is not said ($RC)"
echo 'devagent-other-computer: ok'
