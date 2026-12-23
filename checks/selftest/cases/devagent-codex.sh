#!/bin/sh
# Purpose: selftest case — DevAgent in a Codex conversation: one dm.sh, the tool's own part in devagent/harness/. On the fake gh and a docker stub, with no
# claude to run: in a Codex session (CODEX_THREAD_ID) check reads `ready`, refuses agents: command, a claude- model and a sandboxed session, and takes a
# gpt- one; in a Claude one started from there (CLAUDECODE) the note is Claude's again, and DM_HARNESS outranks both; a harness with no file is refused.
# here writes no Claude settings, names codex.md and the line that opens Codex; start prints Codex's model and starts nothing, its note naming that model;
# done and take work. The Stop hook tells each tool to wait in its own words. ViD's list of DevAgents takes a gpt- model. The Codex manifest has ViD's
# version, the one skill and the one hook, and every harness has the functions dm.sh calls. Skips where devagent/ is absent. Env: CHECKS.
# selftest-reads: the whole tree — every file of devagent/harness/, and the two manifests and checks/planner.sh by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); DM=$RT/devagent/dev-manager/dm.sh; T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-codex: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
unset CLAUDECODE DM_HARNESS CODEX_SANDBOX CODEX_SANDBOX_NETWORK_DISABLED; CODEX_THREAD_ID=t-1; export CODEX_THREAD_ID
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; W=$T/work; mkdir -p "$W" "$T/c1"; printf '#!/bin/sh\necho stub\n' > "$T/bin/docker"; printf '#!/bin/sh\necho "$*" >> "%s"\nexit 1\n' "$T/claude-runs" > "$T/bin/claude"; chmod +x "$T/bin/docker" "$T/bin/claude"
NT=$T/note.txt; printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 3600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$W" > "$NT"
ck() { RC=0; sh "$DM" check "$1" > "$T/out" 2>&1 || RC=$?; }
ck "$NT"; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = ready ] || fail "check in a Codex session ($RC)"
sed 's/^agents: .*/agents: command/' "$NT" > "$T/nc"; ck "$T/nc"; [ "$RC" = 1 ] && grep -q '^missing: agents: conversation: on Codex' "$T/out" || fail 'check took agents: command on Codex'
for m in claude-opus-5-6 gpt-6/x o; do { cat "$NT"; echo "model: $m"; } > "$T/nm"; ck "$T/nm"; [ "$RC" = 1 ] && grep -q "^missing: the job note's model:.*as gpt-.*(not '$m')" "$T/out" || fail "check took model: $m on Codex"; done
{ cat "$NT"; echo 'model: gpt-6.3-other'; } > "$T/ng"; ck "$T/ng"; [ "$RC" = 0 ] || fail 'check refused a gpt- model on Codex'
RC=0; CODEX_SANDBOX=seatbelt sh "$DM" check "$NT" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q '^missing: full access' "$T/out" || fail 'check took a sandboxed session'
RC=0; CLAUDECODE=1 sh "$DM" check "$T/ng" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q 'as claude-' "$T/out" || fail 'a Claude session started from a Codex one was read as Codex'
RC=0; CLAUDECODE=1 DM_HARNESS=codex sh "$DM" check "$T/ng" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail 'DM_HARNESS does not name the harness'
RC=0; DM_HARNESS=none sh "$DM" check "$NT" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q "no harness 'none'" "$T/out" || fail 'an unknown harness was taken'
M=$(sed -n 's/^MODEL0=\([^ ]*\).*/\1/p' "$RT/devagent/harness/codex.sh")
RC=0; sh "$DM" here "$NT" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && [ ! -e "$W/.claude" ] && grep -qF "read $RT/devagent/harness/codex.md whole" "$T/out" && [ -f "$RT/devagent/harness/codex.md" ] && grep -qF "&& codex -m $M " "$T/out" || fail "here on Codex ($RC)"
DM_WORK=$W; export DM_WORK; printf 'ticket: 3\nthe job\n' > "$W/job"
sh "$DM" start grader "$W/job" "$T/c1" > "$T/out" 2>&1 || fail 'start on Codex'; A=$(sed -n 1p "$T/out"); grep -qx "model: $M" "$T/out" && grep -qx 'effort: medium' "$T/out" && grep -q "^You run on $M, " "$W/agents/$A/note" || fail 'start printed or noted another model'
[ ! -e "$W/agents/$A/pid" ] || fail 'start began a process'; echo 'the verdicts' > "$W/agents/$A/handback"; sh "$DM" done "$A" 5 > "$T/out" 2>&1 || fail 'done'; [ "$(sh "$DM" take "$A")" = 'the verdicts' ] || fail 'take'
[ "$(cut -f3 "$W/agents.txt")" = "$M" ] || fail 'agents.txt names another model'; [ ! -e "$T/claude-runs" ] || { cp "$T/claude-runs" "$T/out"; fail 'claude was run'; }
grep -q 'The mode is never asked' "$RT/devagent/harness/codex.md" || fail 'codex.md lets a Codex session offer agents: command'
# the Stop hook, while DevAgent works
printf 'state\tworking\tx\n' > "$W/live.txt"; echo next > "$W/dm-outcome.txt"
hk() { (cd "$W" && unset CLAUDE_PROJECT_DIR && echo '{}' | sh "$RT/hooks/devagent-stop.sh") > "$T/out" 2>&1; grep -q '"decision":"block"' "$T/out" || fail 'the Stop hook let the turn end'; }
DM_HARNESS=codex; export DM_HARNESS; hk; grep -q 'polled until it exits' "$T/out" && ! grep -q 'Bash tool' "$T/out" || fail 'the hook speaks to Codex of Claude'; unset DM_HARNESS; hk; grep -q "Bash tool's timeout at 600000" "$T/out" || fail 'the hook changed for Claude'
grep -qF '/^(claude|gpt)-[a-z0-9]' "$RT/checks/planner.sh" || fail "ViD's list of DevAgents takes no gpt- model"
# the start lines ViD prints for a gpt- DevAgent name one place, a Codex conversation (seen in a live run: two lines still said Claude Code)
(. "$CHECKS/selftest/fixtures/tw-toy.sh"; tw_toy "$T/p" && [ "$(pwd -P)" = "$T/p" ] && sh "$CHECKS/planner.sh" setup github-mode auto --words w && sh "$CHECKS/planner.sh" setup devagent "a | lanes: devagent | stage | engineer: eng-one | model: $M" --words w) > "$T/out" 2>&1 || fail 'the registry refused a gpt- model'
(cd "$T/p" && sh "$CHECKS/devagent-start.sh") > "$T/out" 2>&1 || fail 'devagent-start.sh'; grep -qF "\$vid:vid-devagent owner/code 'a'" "$T/out" && grep -q '^Start it in a Codex conversation of its own' "$T/out" && ! grep -q 'a new Claude Code conversation\|in a Claude Code conversation' "$T/out" || fail 'the start lines of a gpt- DevAgent'
v() { sed -n 's/^ *"version": "\([^"]*\)".*/\1/p' "$RT/$1/plugin.json"; }; [ -n "$(v .codex-plugin)" ] && [ "$(v .codex-plugin)" = "$(v .claude-plugin)" ] || fail "the Codex manifest is at $(v .codex-plugin), ViD at $(v .claude-plugin)"
grep -qF '"skills": ["./skills/vid-devagent/"]' "$RT/.codex-plugin/plugin.json" && grep -qF 'hooks/devagent-stop.sh' "$RT/.codex-plugin/plugin.json" || fail 'the Codex manifest lacks the skill or the hook'
for h in "$RT"/devagent/harness/*.sh; do for f in h_model h_open h_ready h_here h_start h_end h_turns modelof; do grep -q "^$f() {" "$h" || fail "${h##*/} has no $f"; done; done
exit 0
