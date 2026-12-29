#!/bin/sh
# Purpose: selftest case — the dev side's model in one place (v0.26.10.28.3 R4). Of devagent/, only dm.sh's default line, MODEL0=, and the two frozen files,
# agents/grader.md and agents/second-reviewer.md, name dm.sh's default model; any other file, or a second line of dm.sh, fails. A job note's model: is what
# start passes as --model and what the agent's first message must show: an agent on it starts and its line in agents.txt names it; one that shows the default
# under it is stopped by its pid. 0.26.10.28.8 (R6): check refuses a model: no first message can show (a short name, no claude- prefix), naming
# MODEL0's form. The default is claude-opus-5-6, and EFFORT0 beside it medium: every role's start passes both, an effort in the environment never outranking it; in
# the conversation's way start prints both, and here prints them with the line that opens the conversation on them. At the loop's first dev manager on another model, one halt whose words, in dm-report.txt and the stopped report, name both
# models and the line to write, and no second agent. A started agent's job note says where its scratch files go. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the whole tree — every file of devagent/, for the default model's name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); DM=$RT/devagent/dev-manager/dm.sh
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "devagent-model: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
M=$(sed -n 's/^MODEL0=\([^ ]*\).*/\1/p' "$DM"); [ -n "$M" ] || fail 'dm.sh has no default model line, MODEL0='
[ "$M" = claude-opus-5-6 ] || fail "the default model is $M"; E=$(sed -n 's/^EFFORT0=\([^ ]*\).*/\1/p' "$DM"); [ "$E" = medium ] || fail "the default effort is '$E', not medium"
# the name: dm.sh's default line, and the two frozen files, alone
(cd "$RT" && grep -rlF -- "$M" devagent | sort) > "$T/names"
printf 'devagent/agents/grader.md\ndevagent/agents/second-reviewer.md\ndevagent/dev-manager/dm.sh\n' > "$T/allowed"
comm -23 "$T/names" "$T/allowed" > "$T/out"; [ ! -s "$T/out" ] || fail "the model's name outside dm.sh's default and the two frozen files"
[ "$(grep -cF -- "$M" "$DM")" = 1 ] || { grep -nF -- "$M" "$DM" > "$T/out"; fail 'dm.sh names the model beyond its default line'; }
# a note's model: passed as --model and checked against the first message
W=$T/work; mkdir -p "$W/c1" "$T/bin"; DM_WORK=$W; export DM_WORK; O=claude-other-model-1
printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\nmodel: %s\n' "$W" "$O" > "$W/dm-note.txt"
cat > "$T/bin/claude" <<'C'
#!/bin/sh
printf '%s\n' "$*" >> "$FC_LOG"; [ -z "${CLAUDE_CODE_EFFORT_LEVEL:-}" ] || echo "effort from the environment" >> "$FC_LOG"; echo "$$" >> "$FC_LOG.pids"
printf '{"type":"system","subtype":"init","model":"%s"}\n' "$FC_MODEL"
[ "${FC_MODE:-}" != hang ] || exec sleep 60
printf '{"type":"result","subtype":"success","is_error":false,"duration_ms":1000,"num_turns":1,"result":"done"}\n'
C
printf '#!/bin/sh\nexit 0\n' > "$T/bin/gh"; chmod +x "$T/bin/gh"; PATH=$T/bin:$PATH; export PATH   # a GitHub with no comment there: start reads the ticket's (PT-20)
chmod +x "$T/bin/claude"; FC_LOG=$T/fc; DM_AGENT_CLAUDE=$T/bin/claude; export FC_LOG DM_AGENT_CLAUDE; : > "$FC_LOG"; printf 'ticket: 3\nrows: none\nthe job\n' > "$W/job"
A=$(FC_MODEL=$O sh "$DM" start builder "$W/job" "$W/c1" 2> "$T/out") || fail "an agent on the note's model did not start"
grep -qxF "Your scratch files go in $W/agents/$A/tmp/ and nowhere else, unless your task gives you a folder of your own. Delete nothing outside the clone you work in, that folder and what your role file or this note names." "$W/agents/$A/note" || fail "the job note does not say where scratch files go: $(cat "$W/agents/$A/note")"   # INIT-FIXES-6
grep -q -- "--model $O " "$FC_LOG" || { cp "$FC_LOG" "$T/out"; fail "the start did not pass the note's model"; }
sh "$DM" wait "$A" > "$T/out" 2>&1 || fail "wait on an agent on the note's model"; [ "$(cut -f3 "$W/agents.txt")" = "$O" ] || fail "agents.txt: $(cat "$W/agents.txt")"; sh "$DM" take "$A" > /dev/null
RC=0; FC_MODEL=$M FC_MODE=hang sh "$DM" start builder "$W/job" "$W/c1" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q "showed $M, not $O" "$T/out" || fail "the default model was not refused under the note's model"
p=$(tail -n 1 "$FC_LOG.pids"); ! kill -0 "$p" 2>/dev/null || fail 'the refused agent still runs'
# 0.26.10.28.8 (R6): check refuses a model: no first message can show, naming MODEL0's form, and takes MODEL0 itself; the fake gh first, so check reaches no real GitHub
. "$CHECKS/selftest/fixtures/tickets.sh"; gh_fake
for v in opus opus-5-5 sonnet 'Claude-Opus'; do printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\nmodel: %s\n' "$W" "$v" > "$T/n1"
  sh "$DM" check "$T/n1" > "$T/out" 2>&1 || true; grep -qF "missing: the job note's model:, the exact name a first message shows, as $M (not '$v')" "$T/out" || fail "check took model: $v"; done
sed "s/^model: .*/model: $M/" "$T/n1" > "$T/n2"; sh "$DM" check "$T/n2" > "$T/out" 2>&1 || true; ! grep -q "the job note's model:" "$T/out" || fail "check refused model: $M"
printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\nmodel: %s \n' "$W" "$O" > "$W/dm-note.txt"; : > "$FC_LOG"
A=$(FC_MODEL=$O sh "$DM" start builder "$W/job" "$W/c1" 2> "$T/out") || fail "an agent on the note's model, written with a trailing space, did not start"; grep -qF -- "--model $O --effort medium --settings" "$FC_LOG" || fail 'start passed the model with its trailing space, or no medium effort'; sh "$DM" wait "$A" > /dev/null 2>&1 || true; sh "$DM" take "$A" > /dev/null 2>&1 || true
# with no model: in the note, every role's start, on the default model and effort, whatever effort the environment names
sed -i.bak '/^model:/d' "$W/dm-note.txt"; for r in dev-manager setup test-author test-analyst builder deployer fixer grader stage-grader second-reviewer; do : > "$FC_LOG"
  A=$(CLAUDE_CODE_EFFORT_LEVEL=max PATH="$T/bin:$PATH" FC_MODEL=$M sh "$DM" start $r "$W/job" "$W/c1" 2> "$T/out") || fail "$r did not start on the default"; grep -qF -- "--model claude-opus-5-6 --effort medium " "$FC_LOG" || { cp "$FC_LOG" "$T/out"; fail "$r's start lacks the default model or the medium effort"; }
  ! grep -q 'effort from the environment' "$FC_LOG" || fail "$r's start leaves the environment's effort, which outranks its own"; sh "$DM" wait "$A" > /dev/null 2>&1 || true; sh "$DM" take "$A" > /dev/null 2>&1 || true; done
# the loop's first dev manager on a model the note does not name: one halt, its words naming both models and the line to write, no second agent
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
W2=$T/w2; mkdir -p "$W2/tickets"; gh issue create -R owner/code --title t1 --body x --label ticket > /dev/null
printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 300\nagent-time-limit: 600\nagent-turn-limit: 40\nmodel: %s\n' "$W2" "$O" > "$W2/note.txt"
cp "$T/bin/claude" "$T/bin/claude.dm"; : > "$FC_LOG.pids"; mkdir -p "$W2/agents/dev-manager-0"; echo claude-stale-0 > "$W2/agents/dev-manager-0/refused"; touch -t 203001010000 "$W2/agents/dev-manager-0/refused"   # a stale refusal, newer than any, never named
( cd "$W2" && DM_WORK=$W2 DM_TICK=1 DM_FIRST=5 FC_MODEL=$M FC_MODE=hang sh "$DM" loop "$W2/note.txt" ) > "$T/out" 2>&1 || true
W3="its first message showed the model $M, not the job note's $O; write the line model: $M in the job note"
grep -qF "$W3" "$W2/dm-report.txt" || { cat "$W2/dm-report.txt" >> "$T/out" 2>/dev/null; fail "the halt does not name both models and the line to write"; }
git -C "$T/code.git" show refs/heads/vid-results/stopped-1:stopped-1/results.txt 2> /dev/null | grep -qF "$W3" || fail 'the stopped report does not carry those words'
! grep -q claude-stale-0 "$W2/dm-report.txt" || fail "the halt names an earlier dev manager's refused model"
[ "$(grep -c 'the loop stopped' "$W2/dm-report.txt")" = 1 ] && [ "$(ls "$W2/agents" | grep -c .)" = 2 ] || fail "not one halt and one agent: $(ls "$W2/agents" | tr '\n' ' ')"
for p in $(cat "$FC_LOG.pids"); do ! kill -0 "$p" 2>/dev/null || fail 'a refused dev manager still runs'; done
exit 0
