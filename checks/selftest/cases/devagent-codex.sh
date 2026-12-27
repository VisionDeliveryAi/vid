#!/bin/sh
# Purpose: selftest case — DevAgent in a Codex conversation: one dm.sh, the tool's own part in devagent/harness/. On the fake gh and a docker stub, with no
# claude to run: in a Codex session (CODEX_THREAD_ID) check reads `ready`, refuses agents: command, a claude- model and a sandboxed session, and takes a
# gpt- one; in a Claude one started from there (CLAUDECODE) the note is Claude's again, and DM_HARNESS outranks both; a harness with no file is refused.
# here writes no Claude settings, names codex.md and the line that opens Codex, and for a model that will not go on the line that opens the conversation on the
# next one, nothing of ViD's setup, a backup that is the first model already not named (TRUST-FIXES C); on Claude its two lines are as they were; start prints Codex's model and starts nothing, its note naming that model;
# done and take work. check says what Codex says of ViD's Stop hook (a stub codex app-server): trusted passes; untrusted, modified, off and not there are
# missing, one stale copy beside a trusted one too; no answer, or no Codex of this conversation's version to ask, is `unchecked:`, and holds nothing back. A note with no agents: line is refused by check, up
# and loop, which say what to write. A second conversation (another CODEX_THREAD_ID) in one work folder is refused by here until the user's own words, the
# same one is not, nor any after stopped. start refuses a job note with no rows: line, prints how a helper is run, and writes in its note what it must know;
# done names each row left out and the next model's helper, and, where the third left it out too, the user; a hand-back with nothing in it leaves out every row, and a rows: line holds ids alone or none. The Stop hook tells each tool to wait in its own words; on Codex, where nothing begins a turn, it lets none
# end beside a wait or a helper at work, as it does on Claude, and a long wait there leaves no record in .waits, polled to its end. ViD's list of DevAgents takes a gpt- model. The Codex manifest has ViD's
# version, the DevAgent skill (spec-codex-names has the whole list) and the one hook, and every harness has the functions dm.sh calls. Skips where devagent/ is absent. Env: CHECKS.
# selftest-reads: the whole tree — every file of devagent/harness/, and the two manifests and checks/planner.sh by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); DM=$RT/devagent/dev-manager/dm.sh; T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-codex: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
unset CLAUDECODE CLAUDE_PID CLAUDE_CODE_SESSION_ID DM_HARNESS CODEX_SANDBOX CODEX_SANDBOX_NETWORK_DISABLED; CODEX_THREAD_ID=t-1; export CODEX_THREAD_ID
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; W=$T/work; mkdir -p "$W" "$T/c1"; printf '#!/bin/sh\necho stub\n' > "$T/bin/docker"; printf '#!/bin/sh\necho "$*" >> "%s"\nexit 1\n' "$T/claude-runs" > "$T/bin/claude"; 
# a stub codex: app-server answers initialize, then hooks/list from $T/hooks, one `<trust> <enabled>` line a copy of the hook; `mute` answers nothing
cat > "$T/bin/codex" <<'C'
#!/bin/sh
case ${1:-} in --version) echo 'codex-cli 1.2.3'; exit 0 ;; app-server) ;; *) exit 9 ;; esac
while IFS= read -r l; do case $l in
  *'"method":"initialize"'*) [ "$(cat "$STUB_HOOKS")" != mute ] || exit 0; echo '{"id":1,"result":{"userAgent":"stub"}}' ;;
  *'"method":"hooks/list"'*) printf '{"id":2,"result":{"data":[{"cwd":"/x","hooks":[{"key":"other","command":"sh /o.sh","enabled":true,"trustStatus":"untrusted"}'
    while read -r t e; do printf ',{"key":"vid@vid:x","command":"DM_HARNESS=codex sh \\"/p/hooks/devagent-stop.sh\\"","enabled":%s,"trustStatus":"%s"}' "$e" "$t"; done < "$STUB_HOOKS"
    echo '],"warnings":[],"errors":[]}]}}' ;; esac; done
C
chmod +x "$T/bin/docker" "$T/bin/claude" "$T/bin/codex"; STUB_HOOKS=$T/hooks; DM_CODEX=$T/bin/codex; export STUB_HOOKS DM_CODEX; echo 'trusted true' > "$T/hooks"
NT=$T/note.txt; printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 3600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$W" > "$NT"
ck() { RC=0; sh "$DM" check "$1" > "$T/out" 2>&1 || RC=$?; }
ck "$NT"; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = ready ] || fail "check in a Codex session ($RC)"
# the Stop hook's trust, as Codex says it
for h in 'untrusted true' 'modified true' 'trusted false' ''; do printf '%s\n' "$h" | sed '/^$/d' > "$T/hooks"; ck "$NT"; [ "$RC" = 1 ] && grep -q "^missing: .*ViD's Stop hook" "$T/out" && grep -qx '1 missing' "$T/out" || fail "check took a Stop hook that is '${h:-not there}'"; done
printf 'trusted true\nmodified true\n' > "$T/hooks"; ck "$NT"; [ "$RC" = 1 ] || fail 'check took a stale copy of the hook beside a trusted one'
echo mute > "$T/hooks"; ck "$NT"; [ "$RC" = 0 ] && grep -q "^unchecked: whether Codex trusts ViD's Stop hook" "$T/out" && grep -qx ready "$T/out" || fail 'check with no answer from Codex'; echo 'trusted true' > "$T/hooks"
RC=0; (unset DM_CODEX; CODEX_VERSION=9.9.9 sh "$DM" check "$NT") > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && grep -q "^unchecked: whether Codex trusts" "$T/out" || fail 'another version of Codex was asked than the conversation runs on'
# no agents: line: nothing starts, and it is said what to write
grep -v '^agents:' "$NT" > "$T/n0"; ck "$T/n0"; [ "$RC" = 1 ] && grep -q '^missing: agents: conversation: .*Write the line agents: conversation in the job note' "$T/out" || fail 'check took a note with no agents: line'
for c in up loop; do RC=0; DM_WORK=$W sh "$DM" $c "$T/n0" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q 'not started: on Codex there is no loop: agents: conversation, and dm.sh here' "$T/out" && [ ! -e "$W/dm-loop.pid" ] || fail "$c on Codex ($RC)"; done
sed 's/^agents: .*/agents: command/' "$NT" > "$T/nc"; ck "$T/nc"; [ "$RC" = 1 ] && grep -q '^missing: agents: conversation: on Codex' "$T/out" || fail 'check took agents: command on Codex'
for m in claude-opus-5-6 gpt-6/x o; do { cat "$NT"; echo "model: $m"; } > "$T/nm"; ck "$T/nm"; [ "$RC" = 1 ] && grep -q "^missing: the job note's model:.*as gpt-.*(not '$m')" "$T/out" || fail "check took model: $m on Codex"; done
{ cat "$NT"; echo 'model: gpt-6.3-other'; } > "$T/ng"; ck "$T/ng"; [ "$RC" = 0 ] || fail 'check refused a gpt- model on Codex'
RC=0; CODEX_SANDBOX=seatbelt sh "$DM" check "$NT" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q '^missing: full access' "$T/out" || fail 'check took a sandboxed session'
RC=0; CLAUDECODE=1 sh "$DM" check "$T/ng" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q 'as claude-' "$T/out" || fail 'a Claude session started from a Codex one was read as Codex'
RC=0; CLAUDECODE=1 DM_HARNESS=codex sh "$DM" check "$T/ng" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail 'DM_HARNESS does not name the harness'
RC=0; DM_HARNESS=none sh "$DM" check "$NT" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q "no harness 'none'" "$T/out" || fail 'an unknown harness was taken'
M=$(sed -n 's/^MODEL0=\([^ ]*\).*/\1/p' "$RT/devagent/harness/codex.sh"); M2=$(sed -n 's/^BACKUP1=\([^ ]*\).*/\1/p' "$RT/devagent/harness/codex.sh"); M3=$(sed -n 's/.* BACKUP2=\([^ ]*\).*/\1/p' "$RT/devagent/harness/codex.sh"); [ "$M $M2 $M3" = 'gpt-6.2-sol gpt-6.3-astra gpt-6.1-terra' ] || fail "the models: $M, $M2, $M3"
RC=0; sh "$DM" here "$NT" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && [ ! -e "$W/.claude" ] && grep -qF "read $RT/devagent/harness/codex.md whole" "$T/out" && [ -f "$RT/devagent/harness/codex.md" ] && grep -qF "&& codex -m $M " "$T/out" || fail "here on Codex ($RC)"
nl2() { sed -n "/^DevAgent's conversation and its helpers run on /{n;p;}" "$T/out"; }
[ "$(nl2)" = "if that model will not do a step, or start a helper for one, or is cut off: close this conversation and open it on $M2, with: cd '$W' && codex -m $M2 -c model_reasoning_effort=medium -s danger-full-access, and change nothing else: its helpers still begin on $M. If that one will not either: $M3, the same way. A ticket that was left is reopened in ViD after that" ] || fail 'here on Codex does not name the way to the next model'
grep -q "^DevAgent's conversation .*; one opened on anything else, but for that, is closed, then opened again with: " "$T/out" && ! grep -q "plan setup\|model: out" "$T/out" || fail 'here on Codex says to close a conversation on a backup, or names a setup'
mkdir "$T/w3"; { sed "s|^work: .*|work: $T/w3|" "$NT"; echo "model: $M2"; } > "$T/n3"; RC=0; sh "$DM" here "$T/n3" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && nl2 | grep -q "open it on $M3, with: .* codex -m $M3 .*still begin on $M2\. A ticket that was left" && ! nl2 | grep -q 'If that one' || fail "here with model: the first backup ($RC)"
mkdir "$T/w4"; sed "s|^work: .*|work: $T/w4|" "$NT" > "$T/n4"; RC=0; CLAUDECODE=1 sh "$DM" here "$T/n4" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && [ "$(grep "^DevAgent's conversation and" "$T/out")" = "DevAgent's conversation and its helpers run on claude-opus-5-6, effort medium; one opened on anything else is closed, then opened again with: cd '$T/w4' && claude --model claude-opus-5-6 --effort medium" ] &&
  [ "$(nl2)" = "if that model will not do a step of this conversation's own, or is cut off: the next is claude-opus-5-5, then claude-sonnet-5-5. A helper goes there by itself; this conversation does not: tell your user. It runs on the job note's claude-opus-5-6; write the line model: claude-opus-5-5 in the job note, the exact name the first message shows, or leave model: out for claude-opus-5-6; then it is opened again as above, with that name" ] || fail "here's two lines on Claude changed ($RC)"
for w in 'with the line `here` printed for the next model after the one you run on' '`open DevAgent on <that model>, then reopen this ticket`' 'no further backup is left' 'the one exception to' 'opened on a later name of that list is right as it is'; do grep -qF -- "$w" "$RT/devagent/harness/codex.md" || fail "codex.md lacks: $w"; done
grep -qF 'On Codex there is one exception' "$RT/devagent/agents/dev-manager.md" || fail 'dev-manager.md does not name the exception'
DM_WORK=$W; export DM_WORK; printf 'ticket: 3\nthe job\n' > "$W/job"
RC=0; sh "$DM" start grader "$W/job" "$T/c1" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q 'no grader started: .*rows:' "$T/out" && [ -z "$(ls "$W/agents" 2>/dev/null)" ] || fail 'start took a job note with no rows: line'
echo 'rows: ROW-001 ROW-002, HOS-003 ROW-004' >> "$W/job"; RC=0; sh "$DM" start grader "$W/job" "$T/c1" gpt-6-sol > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q "it runs on $M, then $M2, then $M3" "$T/out" || fail 'start took a model of no order'
sh "$DM" start grader "$W/job" "$T/c1" > "$T/out" 2>&1 || fail 'start on Codex'; A=$(sed -n 1p "$T/out"); grep -qx "model: $M" "$T/out" && grep -qx 'effort: medium' "$T/out" && grep -q "^- You run on $M, " "$W/agents/$A/note" || fail 'start printed or noted another model'
[ ! -e "$W/agents/$A/pid" ] || fail 'start began a process'; grep -q '^how: spawn one agent .*codex\.md' "$T/out" && grep -q '^before done: ' "$T/out" || fail 'start does not say how a helper is run'
for w in 'at most 200 lines' 'polled until it exits' 'yield_time_ms 300000 on the empty poll' '// @exec: {"yield_time_ms": 310000}' 'for the rows ROW-001 ROW-002 HOS-003 ROW-004' '  did: ' '  not done: '; do grep -qF -- "$w" "$W/agents/$A/note" || fail "the helper's note lacks: $w"; done
printf 'the verdicts\n\n- **did:** `ROW-001`, ROW-004.\nnot done: ROW-002 | the model declined\n' > "$W/agents/$A/handback"; cp "$W/agents/$A/handback" "$T/hb"; sh "$DM" done "$A" 5 > "$T/out" 2>&1 || fail 'done'; [ "$(sh "$DM" take "$A")" = "$(cat "$T/hb")" ] || fail 'take'
[ "$(grep '^left out: ' "$T/out")" = "left out: ROW-002 | the model declined
left out: HOS-003 | its did: and not done: lines do not name it" ] && grep -q "^next: ROW-002 HOS-003 to one fresh grader on $M2: .*dm.sh start grader <job note> '$T/c1' $M2\$" "$T/out" || fail 'done does not name the rows left out, and what comes next'
# those rows on the second model, and what it leaves out on the third; what that one leaves out too is the user's to know, and is on record. An empty hand-back leaves out every row
printf 'ticket: 3\nrows: ROW-002 HOS-003\n' > "$W/job2"; sh "$DM" start grader "$W/job2" "$T/c1" "$M2" > "$T/o2" 2>&1 || { cp "$T/o2" "$T/out"; fail 'start on the second model'; }; B=$(sed -n 1p "$T/o2"); grep -qx "model: $M2" "$T/o2" && grep -qx 'effort: medium' "$T/o2" && grep -q "^- You run on $M2, " "$W/agents/$B/note" || fail 'the second helper is not on the second model'
sh "$DM" done "$B" 6 > "$T/out" 2>&1 || fail 'done with an empty hand-back'; [ "$(grep -c '^left out: .* | ended with no text$' "$T/out")" = 2 ] && grep -q "^next: ROW-002 HOS-003 to one fresh grader on $M3: " "$T/out" || fail 'an empty hand-back left out no row'
B=$(sh "$DM" start grader "$W/job2" "$T/c1" "$M3" 2>/dev/null | sed -n 1p); printf 'did: ROW-002\nnot done: HOS-003 | declined\n' > "$W/agents/$B/handback"; sh "$DM" done "$B" 6 > "$T/out" 2>&1 || fail 'done on the third model'; grep -qx 'left out: HOS-003 | declined' "$T/out" && grep -qx 'all three models left: HOS-003' "$T/out" && ! grep -q '^next: ' "$T/out" && grep -q "all three models left HOS-003 of #3, the last $B on $M3: declined" "$W/dm-report.txt" || fail 'a row the third model left out too is not handed to the user'
for b in 'ROW-002, and the rest' 'all of them' 'none ROW-002' ''; do printf 'ticket: 3\nrows: %s\n' "$b" > "$W/job4"; RC=0; sh "$DM" start fixer "$W/job4" "$T/c1" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q 'no fixer started: .*rows:' "$T/out" || fail "a rows: line of words was read as no rows: $b"; done
printf 'ticket: 3\nrows: ROW-002\n' > "$W/job3"; X=$(sh "$DM" start fixer "$W/job3" "$T/c1" 2>/dev/null | sed -n 1p); echo 'did: ROW-002' > "$W/agents/$X/handback"; sh "$DM" done "$X" 1 > "$T/out" 2>&1 && grep -qx 'rows: all 1 done, by its own word' "$T/out" || fail 'done with every row done'
[ "$(cut -f3 "$W/agents.txt" | tr '\n' ' ')" = "$M $M2 $M3 $M " ] || fail 'agents.txt names another model'; [ ! -e "$T/claude-runs" ] || { cp "$T/claude-runs" "$T/out"; fail 'claude was run'; }
grep -q 'The mode is never asked' "$RT/devagent/harness/codex.md" || fail 'codex.md lets a Codex session offer agents: command'
for w in '`yield_time_ms` 300000 on the empty poll' '`// @exec: {"yield_time_ms": 310000}`' '`timeout_ms` 300000'; do grep -qF -- "$w" "$RT/devagent/harness/codex.md" || fail "codex.md names no length for a poll: $w"; done
# the long wait on Codex: no record while it lives, polled to its end
t0=$(date +%s); ( DM_SELFTEST_NEXT=4 DM_TICK=1 exec sh "$DM" next --wait --long ) > "$T/w" 2>&1 < /dev/null & P=$!; n=0; while kill -0 "$P" 2>/dev/null; do [ -z "$(ls "$W/.waits" 2>/dev/null)" ] || { kill "$P"; fail 'a wait on Codex says that it wakes the conversation'; }; n=$((n + 1)); [ "$n" -lt 300 ] || { kill "$P"; fail 'the wait does not end'; }; sleep 0.2; done
RC=0; wait "$P" || RC=$?; n=$(($(date +%s) - t0)); [ "$RC" = 0 ] && [ "$n" -ge 3 ] && grep -qx none "$T/w" || { cp "$T/w" "$T/out"; fail "the wait on Codex ($RC, $n)"; }
# one conversation a work folder, for a named start
printf 'vid: registry\nlabels-prefix: \ndevagent-form: 2\ndevagent: toy-a | token: toy-a | engineer: ann | model: %s | time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit: 500\n' "$M" > "$T/reg"; gh issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label registry > /dev/null
mkdir "$T/w2"; hr() { RC=0; (cd "$T/w2" && unset DM_WORK && CODEX_THREAD_ID=$1 && export CODEX_THREAD_ID && shift && sh "$DM" here owner/code toy-a "$@") > "$T/out" 2>&1 || RC=$?; }
RC=0; (cd "$T/w2" && unset DM_WORK && sh "$DM" check owner/code toy-a) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q "in the work folder's dm-note.txt" "$T/out" || fail 'a named check with no agents: line'
hr t-1; [ "$RC" = 0 ] && [ "$(sed -n 1,2p "$T/w2/dm-claimed" | tr '\n' ' ')" = 'codex t-1 ' ] || fail "a named start's here ($RC)"; hr t-1; [ "$RC" = 0 ] || fail 'the same conversation was refused'
hr t-2; [ "$RC" = 1 ] && grep -q "started in another conversation on this machine, codex's t-1, .*cannot be seen from here. Close that conversation first" "$T/out" || fail "a second conversation in the folder was taken ($RC)"
hr t-2 ' '; [ "$RC" = 1 ] || fail 'empty words were taken'; hr t-2 'the old one is closed'; [ "$RC" = 0 ] && [ "$(sed -n 2p "$T/w2/dm-claimed")" = t-2 ] || fail "the user's own words ($RC)"; hr t-1; [ "$RC" = 1 ] || fail 'the first conversation came back unasked'
(cd "$T/w2" && CODEX_THREAD_ID=t-2 DM_WORK=$T/w2 sh "$DM" stopped "the user's stop: done for today") > "$T/out" 2>&1 || true; hr t-3; [ "$RC" = 0 ] || fail 'a conversation that said its stop is still in the way'
mkdir -p "$T/c2"; Y=$(sh "$DM" start second-reviewer "$W/job3" "$T/c2" 2>/dev/null | sed -n 1p); grep -q '^- You judge, and change no file' "$W/agents/$Y/note" && ! grep -q '^- You judge' "$W/agents/$A/note" || fail 'the role that only judges is not told so, or another is'
# the Stop hook, while DevAgent works
printf 'state\tworking\tx\n' > "$W/live.txt"; echo next > "$W/dm-outcome.txt"
hk() { (cd "$W" && unset CLAUDE_PROJECT_DIR && echo '{}' | sh "$RT/hooks/devagent-stop.sh") > "$T/out" 2>&1; grep -q '"decision":"block"' "$T/out" || fail 'the Stop hook let the turn end'; }
DM_HARNESS=codex; export DM_HARNESS; hk; grep -q "in the foreground, polled until it exits, as $RT/devagent/harness/codex.md says.* next --wait --long" "$T/out" && ! grep -q 'Bash tool' "$T/out" || fail 'the hook speaks to Codex of Claude'
# a helper at work ($Y), then a living wait's record: Codex's turn is held beside each, Claude's ends
free() { (cd "$W" && unset CLAUDE_PROJECT_DIR DM_HARNESS && echo '{}' | sh "$RT/hooks/devagent-stop.sh") > "$T/out" 2>&1; [ ! -s "$T/out" ] || fail "the hook holds a Claude turn beside $1"; }
free 'a helper at work'; mkdir "$W/agents/$Y/done"; mkdir -p "$W/.waits"; echo "$(($(date +%s) + 600)) next -" > "$W/.waits/$$"; hk; free 'a living wait'; rm "$W/.waits/$$"
unset DM_HARNESS; hk; grep -q "Bash tool's run_in_background), then end the turn" "$T/out" || fail 'the hook changed for Claude'
grep -qF '/^(claude|gpt)-[a-z0-9]' "$RT/checks/planner.sh" || fail "ViD's list of DevAgents takes no gpt- model"
# the start lines ViD prints for a gpt- DevAgent name one place, a Codex conversation (seen in a live run: two lines still said Claude Code)
(. "$CHECKS/selftest/fixtures/tw-toy.sh"; tw_toy "$T/p" && [ "$(pwd -P)" = "$T/p" ] && sh "$CHECKS/planner.sh" setup github-mode auto --words w && sh "$CHECKS/planner.sh" setup devagent "a | lanes: devagent | stage | engineer: eng-one | model: $M" --words w) > "$T/out" 2>&1 || fail 'the registry refused a gpt- model'
(cd "$T/p" && sh "$CHECKS/devagent-start.sh") > "$T/out" 2>&1 || fail 'devagent-start.sh'; grep -qF "\$vid:vid-devagent owner/code 'a'" "$T/out" && grep -q '^Start it in a Codex conversation of its own' "$T/out" && ! grep -q 'a new Claude Code conversation\|in a Claude Code conversation' "$T/out" || fail 'the start lines of a gpt- DevAgent'
v() { sed -n 's/^ *"version": "\([^"]*\)".*/\1/p' "$RT/$1/plugin.json"; }; [ -n "$(v .codex-plugin)" ] && [ "$(v .codex-plugin)" = "$(v .claude-plugin)" ] || fail "the Codex manifest is at $(v .codex-plugin), ViD at $(v .claude-plugin)"
grep -qF '"./skills/vid-devagent/"' "$RT/.codex-plugin/plugin.json" && grep -qF 'hooks/devagent-stop.sh' "$RT/.codex-plugin/plugin.json" || fail 'the Codex manifest lacks the skill or the hook'
for h in "$RT"/devagent/harness/*.sh; do for f in h_model h_open h_runs h_ready h_here h_start h_end h_turns modelof h_words h_turned h_waits h_brief h_how; do grep -q "^$f() {" "$h" || fail "${h##*/} has no $f"; done; done
exit 0
