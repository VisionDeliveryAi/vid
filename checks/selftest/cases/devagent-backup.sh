#!/bin/sh
# Purpose: selftest case — a job a model did not do goes to the next of three, and is never called done meanwhile. In a conversation, for each tool of
# devagent/harness/, and on the command line with a stand-in claude that ends as it is told: a row declined and a row not named go to the next model, by the
# order default, backup 1, backup 2, a name that repeats passed over, a model outside it refused; what the first did stands. An empty hand-back, a flagged
# message, an unknown model and a model's own limit send the whole job on; the whole account's limit, no network, an overload and a sign-out ask the same
# model again and tell the user once; a red test, a question, a refuses:, a dispute: or a wait in a hand-back goes its own route. An agent stopped while alive, at its time or
# turn limit, by its user or with its conversation goes to no other model, and one that was cut off before anyone stopped it does. After the third the rows are named open.
# A hand-over stays owed until its backup starts, or the record says why none does: no other helper of that ticket starts, list names it, and nobody is told of a backup before it has started. A
# grade is asked whole again; the early reader and a pass beside the builder keep their own path; an agent begun before this has no rows file and nothing is
# said of it. The ticket's record gets one line a job, agents.txt keeps its columns, and the two helper types run on the names claude.sh gives. Skips
# where devagent/ is absent. Env: CHECKS.
# selftest-reads: the whole tree — every file of devagent/harness/, agents/devagent-backup-1.md and -2.md, and devagent/dev-manager/dm.sh by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); DM=$RT/devagent/dev-manager/dm.sh; T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; mkdir -p "$T/home" "$T/bin"; HOME=$T/home; export HOME
unset CLAUDECODE CLAUDE_PID CLAUDE_CODE_SESSION_ID CODEX_THREAD_ID DM_HARNESS 2>/dev/null || true
fail() { echo "devagent-backup, ${H:-}: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
has() { grep -qF -- "$1" "$T/out" || fail "not said: $1"; }; hasnt() { ! grep -qF -- "$1" "$T/out" || fail "said: $1"; }
note() { mkdir -p "$W" "$T/c"; printf 'labels-prefix: \nwork: %s\ntime-limit: 3600\nagent-time-limit: %s\nagent-turn-limit: 40\nagents: %s\n%s' "$W" "${2:-600}" "$1" "${3:-}" > "$W/dm-note.txt"; DM_WORK=$W; export DM_WORK; }
job() { printf 'ticket: %s\nrows: %s\n%s\n' "${TN:-3}" "$1" "${2:-the job}" > "$W/job"; }
# s <role> <rows> [<model>]: a helper started, its id in A, the hand-overs of the lines before it put out of the way; so: the same with them standing; no: a start that is refused
s() { rm -f "$W"/agents/*/owed; so "$@"; }
no() { job "$2" "${4:-}"; RC=0; sh "$DM" start "$1" "$W/job" "$T/c" ${3:+"$3"} > "$T/out" 2>&1 < /dev/null || RC=$?; [ "$RC" = 1 ] || fail "start $1 ${3:-} was not refused ($RC)"; }
so() { job "$2" "${4:-}"; sh "$DM" start "$1" "$W/job" "$T/c" ${3:+"$3"} > "$T/out" 2>&1 < /dev/null || fail "start $1 ${3:-}"; A=$(sed -n 1p "$T/out"); }
# e <hand-back> [<words>]: that helper ended, in a conversation
e() { printf '%b' "$1" > "$W/agents/$A/handback"; sh "$DM" 'done' "$A" 5 ${2:+"$2"} > "$T/out" 2>&1 < /dev/null || fail 'done'; }
rec() { [ "$(tail -n 1 "$W/tickets/3.txt")" = "model: $A $1" ] || { tail -n 1 "$W/tickets/3.txt" >&2; fail "the record does not say: $1"; }; }
one() { sed -n "s/^\(.* \)*$1=\([^ ]*\).*/\2/p" "$2" | head -n 1; }
for H in claude codex; do W=$T/$H; DM_HARNESS=$H; export DM_HARNESS; note conversation; HF=$RT/devagent/harness/$H.sh; M0=$(one MODEL0 "$HF"); M0=${M0:-$(one MODEL0 "$DM")}; M1=$(one BACKUP1 "$HF"); M2=$(one BACKUP2 "$HF"); [ -n "$M0" ] && [ -n "$M1" ] && [ -n "$M2" ] || fail "the names: $M0, $M1, $M2"
  s builder 'ROW-1 ROW-2 ROW-3 ROW-4 ROW-5 ROW-6 ROW-7 ROW-8'; has "model: $M0"; hasnt 'devagent-backup'; grep -q '^Begin the why with question, refuses:, dispute:, red' "$W/agents/$A/note" || fail 'the helper is not told the words of its own routes'
  # a row declined and one not named go on; a question, a refuses:, a dispute:, a red test and a wait do not; the ticket's record holds who did what
  mkdir -p "$W/tickets"; printf 'claimed' > "$W/tickets/3.txt"
  e 'did: ROW-1\nnot done: ROW-2 | red team material, declined\nnot done: ROW-4 | question: which limit?\nnot done: ROW-5 | refuses: ROW-5 [1]\nnot done: ROW-6 | dispute: the text\nnot done: ROW-7 | red after three tries\nnot done: ROW-8 | waits for ROW-4\n'
  has "next: ROW-2 ROW-3 to one fresh builder on $M1: "; has "dm.sh start builder <job note> '$T/c' $M1"; has 'own route: ROW-4 ROW-5 ROW-6 ROW-7 ROW-8: '; has 'left out: ROW-3 | its did: and not done: lines do not name it'; hasnt 'rows: all'
  [ "$(sed -n 1p "$W/tickets/3.txt")" = claimed ] || fail 'the line was written into another one'; rec "$M0 | did: ROW-1 | left: ROW-2 ROW-3 ROW-4 ROW-5 ROW-6 ROW-7 ROW-8"
  s builder ROW-1; e 'not done: ROW-1 | red: the test still fails\n'; has 'own route: ROW-1'; hasnt 'next:'; hasnt 'left:'
  s builder ROW-1; e 'did: ROW-1\n'; has 'rows: all 1 done, by its own word'; hasnt 'next:'; rec "$M0 | did: ROW-1 | left: none"
  # the order, to its end; the backup is told its model; a grade is made whole again; dm-report.txt says each once
  s grader 'ROW-1 ROW-2' "$M1"; grep -q "You run on $M1, whatever" "$W/agents/$A/note" || fail 'a backup is not told its model'; [ "$H" = codex ] || has 'the helper type vid:devagent-backup-1, which runs on'
  e 'did: ROW-1\nnot done: ROW-2 | declined\n'; has "next: ROW-2 to one fresh grader on $M2: "; has 'a grade or a sort is made whole again, every row of it, in a fresh blind copy'
  s grader ROW-2 "$M2"; e ''; has 'all three models left: ROW-2'; has 'It stays open: no report, comment or record says it is done'; hasnt 'next:'; rec "$M2 | did: none | left: ROW-2"; grep -q "all three models left ROW-2 of #3, the last $A on $M2: ended with no text" "$W/dm-report.txt" || fail 'dm-report.txt does not say that all three left it'
  for i in 1 2; do s setup none "$M1"; e 'half of it\n' 'the service cut this off'; ! grep -q "$M2, a backup" "$W/dm-report.txt" || [ "$i" = 2 ] || fail 'a backup is said to take over that nobody started'; so setup none "$M2"; e 'done\n'; A=${A%-*}-$((${A##*-} - 1)); grep -qx "model: $A $M1 | failed: the service cut this off" "$W/tickets/3.txt" || fail 'the record lacks the cut-off job'; done; [ "$(grep -c "$M1 did not do its job: the service cut this off; $M2, a backup" "$W/dm-report.txt")" = 1 ] || fail 'dm-report.txt says one reason twice, or not at all'
  s deployer none; e 'I will not.\nnot done: declined, production\n'; has "next: the whole job to one fresh deployer on $M1: "; has 'nothing is deployed twice'; rec "$M0 | failed: declined, production"
  s setup none; e 'not done: question: which port?\n'; has 'own route: the whole job: question: which port?'; hasnt 'next:'; rec "$M0 | failed: question: which port?"
  s setup none; e 'all of it\n'; hasnt 'next:'; rec "$M0 | ended"
  RC=0; job ROW-1; sh "$DM" start builder "$W/job" "$T/c" "$M0-x" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] || fail 'a model outside the order was taken'; has "it runs on $M0, then $M1, then $M2"
  # a hand-over is owed until its backup starts or the record says why none does; and until one has started, nobody is told that one takes over
  : > "$W/dm-report.txt"; TN=4; ls_() { sh "$DM" list > "$T/out" 2>&1 || fail list; }; s test-author 'ROW-1 ROW-2'; e 'did: ROW-1\nnot done: ROW-2 | declined it\n'; O=$A; has "next: ROW-2 to one fresh test-author on $M1: "; has "no backup for $O: <why>"
  ! grep -q 'a backup' "$W/dm-report.txt" || fail 'dm-report.txt says a backup takes over that nobody started'; w="owed $O ticket 4: ROW-2 to one fresh test-author on $M1, not started"
  no test-reader none; no builder ROW-2; has "$w"; no test-author ROW-2; has "$w"; no test-author ROW-1 "$M1"; has "$w"; no builder ROW-2 "$M1"; has "$w"; ls_; has "$w"; hasnt none
  sh "$DM" take "$O" > "$T/out" 2>&1; hasnt 'next:'; TN=5; so builder ROW-2; e 'did: ROW-2\n'; TN=4; so test-author 'ROW-2' "$M1"; has "tell your user: $M0 did not do its job: declined it; $M1, a backup, takes over what it left"; [ "$(sed -n 1p "$T/out")" = "$A" ] || fail 'the first line of start is not the id'
  [ "$(grep -c "$M0 did not do its job: declined it; $M1, a backup, takes over what it left" "$W/dm-report.txt")" = 1 ] || fail 'dm-report.txt does not say the backup that started'; e 'did: ROW-2\n'; so builder ROW-2; e 'did: ROW-2\n'; ls_; hasnt owed
  # a reason: with none it answers nothing; it may stand above the model: lines; an old one, of an agent of the same number, answers nothing new
  so test-author ROW-2; e 'not done: ROW-2 | declined\n'; O=$A; echo "no backup for $O: " >> "$W/tickets/4.txt"; no builder ROW-2; has "owed $O"; { echo "no backup for $O: ViD's answer settles the row"; cat "$W/tickets/4.txt"; } > "$T/r"; cat "$T/r" > "$W/tickets/4.txt"; so builder ROW-2; e 'did: ROW-2\n'; ls_; hasnt owed
  k=$(($(ls "$W/agents" | wc -l) + 1)); echo "no backup for builder-$k: of before" >> "$W/tickets/4.txt"; so builder ROW-2; [ "$A" = "builder-$k" ] || fail "the number is not $k"; e ''; no builder ROW-2; has "owed $A"
  # merged by dm.sh ends it, main merged into the branch does not; two at once are taken one by one; a job on no ticket is answered in dm-report.txt
  echo "merged main $(printf %040d 7) into the branch" >> "$W/tickets/4.txt"; ls_; has "owed $A"; echo "merged $(printf %040d 7)" >> "$W/tickets/4.txt"; ls_; hasnt owed
  TN=6; so grader 'ROW-1 ROW-2'; O=$A; mkdir -p "$T/c2"; job 'ROW-1 ROW-2'; B=$(sh "$DM" start grader "$W/job" "$T/c2" | sed -n 1p); e 'did: ROW-1\nnot done: ROW-2 | declined\n'; A=$B; e 'did: ROW-1\nnot done: ROW-2 | declined\n'; for i in 1 2; do ls_; [ "$(grep -c '^owed ' "$T/out")" = $((3 - i)) ] || fail "not $((3 - i)) hand-overs owed"; so grader 'ROW-1 ROW-2' "$M1"; e 'did: ROW-1 ROW-2\n'; done; ls_; hasnt owed
  TN=-; so setup none; e ''; no setup none; has "owed $A ticket -: the whole job to one fresh setup on $M1, not started; start it, or write in dm-report.txt"; echo "2026-01-01T00:00:00Z no backup for $A: not needed" >> "$W/dm-report.txt"; so setup none; e 'did it\n'; ls_; hasnt owed; TN=3
  # begun before this: no such file, nothing held
  s builder ROW-1; e ''; rm "$W/agents/$A/owed"; so builder ROW-1; e 'did: ROW-1\n'
  # a model's own trouble, then the whole account's: the whole job, or the same model again
  while IFS= read -r l; do s builder 'ROW-1 ROW-2'; e '' "$l"; has "next: ROW-1 ROW-2 to one fresh builder on $M1: "; done <<K
API Error: unable to respond to this request, which appears to violate our Usage Policy (network attacks)
There's an issue with the selected model ($M0). It may not exist or you may not have access to it.
You've reached your limit for this model. Switch to another model, or try again after 7pm.
Selected model is at capacity. Please try a different model.
flagged: unauthorized access techniques
stream disconnected before completion: Incomplete response returned, reason: content_filter
an error nobody knows
K
  while IFS= read -r l; do : > "$W/dm-report.txt"; for i in 1 2; do s builder 'ROW-1 ROW-2'; e '' "$l"; has "next: ROW-1 ROW-2 again on $M0, no sooner than 20"; hasnt "$M1"; done; [ "$(grep -cF "$M0 waits, for the whole account or service: $l" "$W/dm-report.txt")" = 1 ] || fail 'the user is not told of a wait once'; done <<'K'
You've hit your weekly limit, resets Dec 28 at 9am
API Error: 529 overloaded_error
Unable to connect to the API: connection refused
unexpected status 401 Unauthorized: signed out
K
  s builder 'ROW-1 ROW-2' "$M1"; e 'did: ROW-1\n' "You've hit your usage limit"; has "next: ROW-2 again on $M1, "
  # ended by its user, by dm.sh stop, or with its conversation: today's rule, on its own model
  s builder ROW-1; e '' stopped; has "stopped: ROW-1: by the rule of a stopped agent, on $M0; no other model"; hasnt 'next:'
  s builder ROW-1; sh "$DM" stop "$A" > "$T/out" 2>&1; has 'stopped: ROW-1'; [ -f "$W/agents/$A/stopped" ] || fail 'a helper stopped at work is not marked'
  s builder ROW-1; sh "$DM" here "$W/dm-note.txt" > "$T/out" 2>&1 < /dev/null || true; has "$A was not done when the conversation closed"; [ -f "$W/agents/$A/stopped" ] || fail 'a helper whose conversation closed is not marked'
  sh "$DM" take "$A" > "$T/out" 2>&1; has 'stopped: ROW-1'; hasnt 'next:'; sh "$DM" take "$A" > "$T/out" 2>&1; [ ! -s "$T/out" ] || fail 'a second take says it again'
  # the two jobs that keep their own path; an agent begun before this
  s test-author 'ROW-1 ROW-2' '' 'beside: the builder'; e 'did: ROW-1\nnot done: ROW-2 | declined\n'; has 'next: nobody: ROW-2 stay open doubts'
  s test-author 'ROW-1 ROW-2' '' 'beside: the builder'; e ''; has "next: ROW-1 ROW-2 to one fresh test-author on $M1: "; s test-author 'ROW-1 ROW-2' "$M1" 'beside: the builder'; e ''; has 'next: nobody: ROW-1 ROW-2 stay open doubts'
  k=$(wc -l < "$W/tickets/3.txt"); s builder ROW-1; rm "$W/agents/$A/rows"; e ''; [ "$(cat "$T/out")" = "$A done: its hand-back is $W/agents/$A/handback" ] && [ "$(wc -l < "$W/tickets/3.txt")" = "$k" ] || fail 'an agent begun before the update is read as a new one'
  [ -z "$(awk -F'\t' 'NF != 5' "$W/agents.txt")" ] || fail 'agents.txt has other columns'
  # a note's model: begins the order: a backup's own name there is passed over the second time
  note conversation 600 "model: $M1
"; s builder ROW-1; e ''; has "to one fresh builder on $M2: "; s builder ROW-1 "$M2"; e ''; has 'both models left: ROW-1'; done
unset DM_HARNESS; H='claude -p'
# the command line: the words are the log's own; a stand-in claude ends as $T/end says
cat > "$T/bin/claude" <<'C'
#!/bin/sh
m=$(printf '%s\n' "$*" | sed 's/.*--model \([^ ]*\).*/\1/'); printf '{"type":"system","subtype":"init","model":"%s"}\n' "$m"; case $(cat "$BK_END") in hang) exec sleep 300 ;; dies) echo 'some last words' >&2; exit 1 ;; esac; cat "$BK_END"
C
chmod +x "$T/bin/claude"; DM_AGENT_CLAUDE=$T/bin/claude; BK_END=$T/end; export DM_AGENT_CLAUDE BK_END; W=$T/cl; note command; M0=$(one MODEL0 "$DM"); M1=$(one BACKUP1 "$RT/devagent/harness/claude.sh"); M2=$(one BACKUP2 "$RT/devagent/harness/claude.sh")
res() { printf '{"type":"result","subtype":"%s","is_error":%s,"duration_ms":7000,"num_turns":3,"result":"%s"}\n' "$1" "$2" "$3" > "$T/end"; }
tk() { RC=0; sh "$DM" wait "$A" > "$T/w" 2>&1 || RC=$?; sh "$DM" take "$A" > "$T/out" 2>&1 || fail 'take'; }
res success false 'did: ROW-1\nnot done: ROW-2 | declined'; s builder 'ROW-1 ROW-2'; tk; [ "$RC" = 0 ] || fail wait; has 'did: ROW-1'; has "next: ROW-2 to one fresh builder on $M1: "; rec "$M0 | did: ROW-1 | left: ROW-2"
sh "$DM" take "$A" > "$T/out" 2>&1; hasnt 'next:'
! grep -q 'a backup' "$W/dm-report.txt" 2>/dev/null || fail 'dm-report.txt says a backup takes over that nobody started'; no builder ROW-2; has "owed $A"; res success false 'did: ROW-2'; so builder ROW-2 "$M1"; has "$M1, a backup, takes over what it left"; tk; hasnt 'next:'; so builder ROW-2; tk
res success true "There is an issue with the selected model ($M0). It may not exist"; s builder ROW-1; tk; [ "$RC" = 3 ] && grep -qx 'ended: no hand-back' "$T/w" || fail "wait on a cut-off agent ($RC)"; has "next: ROW-1 to one fresh builder on $M1: "; [ ! -f "$W/agents/$A/stopped" ] || fail 'a cut-off agent is marked as stopped'
echo dies > "$T/end"; s setup none; tk; has 'next: the whole job to one fresh setup'; rec "$M0 | failed: some last words"
# cut off, then `stop` from habit: it was not alive, so it is the model's failure still
res success true 'flagged'; s builder ROW-1; sh "$DM" wait "$A" > /dev/null 2>&1 || true; sh "$DM" stop "$A" > "$T/out" 2>&1; has "next: ROW-1 to one fresh builder on $M1: "; [ ! -f "$W/agents/$A/stopped" ] || fail 'stop marked an agent that had ended by itself'
res success true "You've hit your session limit, resets 3pm"; s builder ROW-1; tk; has "next: ROW-1 again on $M0, no sooner than"; has 'resets 3pm'
res error_max_turns true ''; s builder ROW-1; tk; has 'stopped: ROW-1'; hasnt 'next:'
echo hang > "$T/end"; s builder ROW-1; sh "$DM" stop "$A" > "$T/out" 2>&1; has 'stopped: ROW-1'; [ -f "$W/agents/$A/stopped" ] || fail 'an agent stopped at work is not marked'
note command 1; s builder ROW-1; sleep 1; tk; [ "$RC" = 3 ] && grep -q '^stopped at its time limit' "$T/w" || fail 'the time limit'; has 'stopped: ROW-1'; hasnt 'next:'
# the early reader is one a ticket: failed, the ticket goes on without it
note command; mkdir -p "$W/tickets"; echo '- T5 the grade' > "$W/tickets/3-plain.md"; res success true flagged; s test-reader none; tk; has 'next: the ticket goes on without its early reader'; hasnt "$M1"
# what a script cannot do, the dev manager file says: a step the manager itself will not do ends in left:, or on a run, a grade or a deploy in lost, never as a question or a blocked label; so does what every model left
H='the texts'; D=$RT/devagent/agents/dev-manager.md; txt() { grep -qF -- "$1" "$D" || { : > "$T/out"; fail "dev-manager.md does not say: $1"; }; }
txt 'as the dev manager, is never a blocked label nor a question'; txt 'naming the step and your model; on a run, a grade or a deploy issue, its `lost <chunk> <k>` line, the reason in `dm-report.txt`'; txt 'that issue'"'"'s own `lost <chunk> <k>` line, the reason in `dm-report.txt`. Tell your user'; txt 'no backup for <agent id>: <why>'; txt 'a question still open is not'; txt 'or `done` before it in a conversation, said `stopped: …`'; txt 'a model that failed is not a stopped agent, and does not count here'
# the two helper types
H='helper types'; for i in 1 2; do f=$RT/agents/devagent-backup-$i.md; [ "$(sed -n 's/^model: *//p' "$f")" = "$(one "BACKUP$i" "$RT/devagent/harness/claude.sh")" ] && grep -qx "name: devagent-backup-$i" "$f" && [ "$(sed -n 's/^effort: *//p' "$f")" = "$(one EFFORT0 "$DM")" ] || fail "devagent-backup-$i.md runs on another model or effort than claude.sh and dm.sh say"; done
! grep -hiE '^(model: *|(MODEL0|BACKUP1)=.*)(claude-opus-5([^-0-9.]|$)|.*fable)' "$RT"/agents/devagent-backup-*.md "$RT"/devagent/harness/*.sh "$DM" || fail 'a model the dev side never runs on is named'
exit 0
