#!/bin/sh
# Purpose: selftest case — three setup passes in all for a feature that stays due, then none (AUTO-START R1; devagent/dev-manager/dm.sh): no hand-back, no line written, `failed — …`, unknown words, together: 1,
# together: 4 with no shares:, a due that three runs show, silence, the turns used up, every model failed (one try): three setup lines, then stuck, said once in dm-report.txt with number, day and why. A
# pass ended by a closed conversation, by the user or by an account that was out is no try. From one again: a run with it on, a changed run: or cap, speed-again; not a pass that changes run: itself. A
# true reason after three passes: off, no message. The loop goes through all three and does not halt. The words that ask for it again pass the check of ViD's messages (writer.sh words).
# Then ViD's side (R11, R1's last paragraph; checks/speed.sh), on the writer's toy: stuck said once, with number, day and why, again at another number or day; `again` puts one `do` on that DevAgent's
# board, its command on a quoted line, which DevAgent's reader finds; an unknown DevAgent, another word and GitHub manual are refused and nothing is posted. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh, checks/writer.sh, checks/speed.sh, checks/tell.sh, devagent/harness/claude.sh — the scripts it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
T=$(cd "$(mktemp -d)" && pwd -P); L=''; trap '[ -z "$L" ] || kill "$L" 2>/dev/null || true; rm -rf "$T"' EXIT; fail() { echo "speed-stuck: $*" >&2; cat "$T/out" "$T/err" "$W"/speed* >&2 2>/dev/null || true; exit 1; }
. "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/speed-lib.sh"
sp_work; head_; F='side by side'; day=$(date -u +%Y-%m-%d); new() { rm -rf "$W"/speed* "$W/agents" "$W/dm-report.txt"; }
stuck() { is ''; is ''; [ "$(cut -f1-3 "$W/speed")" = "$F	stuck	$1" ] || fail "not stuck with: $1"; [ "$(grep -c "$F: no more setup passes after 3 tries, the last on $day: $1\$" "$W/dm-report.txt")" = 1 ] || fail "the report does not say it once: $1"; }
# three <first why> <later why> <done's word> <hand-back> <record line>…: three passes that end so
three() { a=$1; b=$2; shift 2; is "setup $F — $a"; pass "$@"; is "setup $F (try 2 of 3) — $b"; pass "$@"; is "setup $F (try 3 of 3) — $b"; pass "$@"; stuck "$b"; }
new; rec; three 'the record has no split: line' 'the setup did not finish' stopped -
new; rec; three 'the record has no split: line' 'the setup ended without an answer' - 'I looked' 
new; rec 'split: files' 'together: 1'; three 'the record says together: 1' 'failed — case x differed' - x 'split: files' 'together: failed — case x differed'
new; rec 'split: files' 'together: 1'; three 'the record says together: 1' 'the record says together: none — it is hard' - x 'split: files' 'together: none — it is hard'
new; rec 'split: files' 'together: 1'; three 'the record says together: 1' 'the record has a number of rows and no shares: line' - x 'split: files' 'together: 4'
# a person asks: from one again
sh "$DM" speed-again "$F" > /dev/null 2>&1 || fail 'speed-again failed'; is "setup $F — the record has a number of rows and no shares: line"; ! sh "$DM" speed-again rows > /dev/null 2>&1 || fail 'speed-again takes any word'
# three runs show it; then a run with it on
new; rec 'split: files' 'together: 3' 'shares: x'; for n in 1 2 3; do ran "$F" due 'the tests were not whole side by side'; nx; [ -s "$T/out" ] || fail "run $n: no line"; pass - x; done; is ''; ran "$F" due 'the tests were not whole side by side'; stuck 'the tests were not whole side by side'
ran "$F" on '3 at once'; is ''; ran "$F" due '4 test files could not be sorted'; is "setup $F — 4 test files could not be sorted"
# a memory hold that runs end again and again, a helper used all the while: the first of two such runs leaves it on, and does not begin the tries again
E='several environments'; new; for n in 1 2 3; do rec 'split: none — cap' 'max-environments: 3' 'environments-held: memory — 8 GB'; sed 's/^environments: 1/environments: 2/' "$W/dev-setup.txt" > "$T/x"; cp "$T/x" "$W/dev-setup.txt"
  ran "$E" on '2 at once'; printf '%s\tfree\n' "$E" > "$W/speed.runs"; nx; ran "$E" due 'there was room'; nx; grep -q "^setup $E" "$T/out" || fail "memory, round $n: no line"; pass - x; done; ran "$E" due 'there was room'; nx; ! grep -q "^setup $E" "$T/out" && grep -q "^$E	stuck" "$W/speed" || fail 'a memory hold: a fourth pass'
# the cap set to what there is: what a run showed calls for nothing, and it is off, said with no reason in the record too
new; rec 'split: none — cap'; ran "$E" due 'there was room'; nx; grep -q "^setup $E — there was room" "$T/out" || fail 'the scene: no line'; rec 'split: none — cap' 'max-environments: 1'; nx; ! grep -q "^setup $E" "$T/out" && grep -q "^$E	off	cap	record" "$W/speed" || fail 'due at the cap, or not off'
# more set than the cap allows: off at once, no setup; the cap raised to what is set: nothing to say, and no setup
two() { rec 'split: none — cap' "$@"; sed 's/^environments: 1/environments: 2/' "$W/dev-setup.txt" > "$T/x"; cp "$T/x" "$W/dev-setup.txt"; nx; ! grep -q "^setup $E" "$T/out" || fail "a setup for it: $*"; }
new; two 'max-environments: 1'; grep -q "^$E	off	cap	record" "$W/speed" || fail 'two set, one allowed: not off'; two 'max-environments: 2'; ! grep -q "^$E	" "$W/speed" || fail 'the cap raised to what is set: still off'
# a pass that changes run: itself counts on; run: changed by hand begins again
new; rec; pass - x; RUNL='sh other'; is "setup $F (try 2 of 3) — the setup ended without an answer"; new; rec; begin; RUNL='sh more'; rec; echo x > "$W/agents/$PA/handback"; sh "$DM" next > /dev/null 2>&1; sh "$DM" 'done' "$PA" 5 > /dev/null 2>&1; is "setup $F (try 2 of 3) — the setup ended without an answer"
RUNL='sh third'; rec; is "setup $F — the record has no split: line"; unset RUNL
# a stop for silence; and what is no try: the account out, the user, a closed conversation
new; rec; begin; sh "$DM" stop "$PA" > /dev/null 2>&1; is "setup $F (try 2 of 3) — the setup did not finish: it went silent"
new; rec; pass 'You have hit your weekly limit' -; is "setup $F — the record has no split: line"; pass "the user's stop" -; is "setup $F — the record has no split: line"
begin; cp "$W/dm-note.txt" "$T/note"; sh "$DM" here "$T/note" > /dev/null 2>&1 || true; [ -d "$W/agents/$PA/done" ] || fail 'the scene: here did not end it'; is "setup $F — the record has no split: line"; [ ! -s "$W/speed.tries" ] || fail 'one of these was counted'
# every model failed: one try
new; rec; nx; cp "$T/out" "$T/job"; for m in '' $(sed -n 's/^BACKUP1=\([^ ]*\) BACKUP2=\([^ ;]*\).*/\1 \2/p' "$CHECKS/../devagent/harness/claude.sh"); do PA=$(sh "$DM" start setup "$T/job" "$T/c" $m 2> "$T/err" | sed -n 1p); [ -n "$PA" ] || fail "no start on ${m:-the default}"; [ ! -s "$W/speed.tries" ] || fail 'a model that failed is a try of its own'
  sh "$DM" 'done' "$PA" 5 'flagged by the provider' > /dev/null 2>&1; nx; done; is "setup $F (try 2 of 3) — the setup did not finish: it failed on every model"
# the first model writes a number and is cut off; its backup, whose line is due no longer, is still the same try
new; rec 'split: files' 'together: 1'; nx; cp "$T/out" "$T/job"; PA=$(sh "$DM" start setup "$T/job" "$T/c" 2> "$T/err" | sed -n 1p); rec 'split: files' 'together: 3' 'shares: x'; sh "$DM" 'done' "$PA" 5 'flagged by the provider' > /dev/null 2>&1
PA=$(sh "$DM" start setup "$T/job" "$T/c" "$(sed -n 's/^BACKUP1=\([^ ]*\).*/\1/p' "$CHECKS/../devagent/harness/claude.sh")" 2> "$T/err" | sed -n 1p); [ -n "$PA" ] || fail 'the backup was not started'; echo x > "$W/agents/$PA/handback"; sh "$DM" 'done' "$PA" 5 > /dev/null 2>&1; [ "$(cut -f1,2 "$W/speed.tries")" = "$F	1" ] || fail 'a pass and its backup are not one try'
# a true reason at the third: off, nothing said
new; rec; pass - x; pass - x; pass - x 'split: none — needs cfg.txt'; is ''; grep -q "^$F	off	needs cfg.txt" "$W/speed" && ! grep -q 'no more setup' "$W/dm-report.txt" 2>/dev/null || fail 'a feature rightly off is called stuck'
printf 'Try again to run test files side by side. The command:\n> sh dm.sh speed-again "side by side"\n' > "$T/w"; sh "$CHECKS/writer.sh" words "$T/w" > "$T/out" 2>&1 || fail 'the words that ask again are refused'
# the loop, its dev manager doing what the first line says, its setup passes out of turns: three passes, then none, and no halt
new; rec; rm -rf "$W/dm-note.txt"; sed 's/^agents: .*/agents: command/' "$T/note" > "$T/n2"; M0=$(sed -n 's/^MODEL0=\([^ ]*\).*/\1/p' "$DM")
cat > "$T/bin/claude" <<C
#!/bin/sh
printf '{"type":"system","subtype":"init","model":"$M0"}\n'
case "\$PWD" in "$T/c") printf '{"type":"result","subtype":"error_max_turns","is_error":true,"duration_ms":7,"num_turns":40,"result":""}\n'; exit 0 ;; esac
sh "$DM" next | grep '^setup ' > "$T/job" && { echo pass >> "$T/passes"; i=\$(sh "$DM" start setup "$T/job" "$T/c"); sh "$DM" wait "\$i"; sh "$DM" take "\$i"; } > "$T/dmo" 2>&1
printf '{"type":"result","subtype":"success","is_error":false,"duration_ms":7,"num_turns":3,"result":"done"}\n'
C
chmod +x "$T/bin/claude"; DM_TICK=1; export DM_TICK; sh "$DM" loop "$T/n2" > "$T/loop" 2>&1 < /dev/null & L=$!
n=0; until grep -q 'no more setup passes after 3 tries' "$W/dm-report.txt" 2>/dev/null; do n=$((n + 1)); [ "$n" -lt 90 ] && kill -0 "$L" 2>/dev/null || { cat "$W/dm-report.txt" "$T/loop" "$T/dmo" >&2; fail 'the loop did not come to three tries'; }; sleep 1; done; sleep 4
kill -0 "$L" 2>/dev/null || fail 'the loop halted'; echo now > "$W/dm-stop"; wait "$L" 2>/dev/null || true; L=''; [ "$(wc -l < "$T/passes" | tr -d ' ')" = 3 ] && grep -q 'it used up its turns' "$W/speed" || fail 'not three passes, or not why'
# ViD's side
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true; rm -rf "$T/gh" "$T/code.git" "$T/s"; . "$CHECKS/selftest/fixtures/tell.sh"; fail() { echo "speed-stuck, ViD: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }; SP=$CHECKS/speed.sh; te_toy "$T/toy"
printf 'devagent: Ada | lanes: devagent | stage | engineer: eng-a\ndevagent: Bea | lanes: - | engineer: eng-b\n' >> .vid/tw/settings; mkdir -p .vid/results
st() { printf 'ada\t%s\t%s\tstuck\t%s\tpr-1\t%s\n' "$1" "$F" "$2" "" > .vid/results/speed.txt; sh "$SP" say > "$T/out" 2>&1 || fail 'say failed'; }
W3='speed I could not get DevAgent Ada to run its test files side by side. It tried 3 times, the last on 28 December, and will not try again by itself. Why, as far as it knows: case x differed. This costs time only: test runs take longer, and their results are just as safe. It tries again when the command that runs your tests or your limit of test environments changes, or when you tell me: "try side by side again for DevAgent Ada".'
st 1 '3 tries, last 2026-12-28 — failed — case x differed'; [ "$(cat "$T/out")" = "$W3" ] || fail 'not the message of the spec'; st 2 '3 tries, last 2026-12-28 — the setup did not finish'; [ ! -s "$T/out" ] || fail 'said twice'
st 3 '3 tries, last 2027-01-02 — the setup did not finish'; grep -q 'the last on 2 January' "$T/out" || fail 'another day is not said'
ni() { ls "$G/issues" | wc -l | tr -d ' '; }; a=$(ni); for x in "Zed|$F" "Ada|rows"; do ! sh "$SP" again "${x%%|*}" "${x#*|}" > "$T/out" 2>&1 || fail "again took $x"; done; [ "$(ni)" = "$a" ] || fail 'a refused word posted something'
sh "$SP" again 'DevAgent Ada' "$F" > "$T/out" 2>&1 || fail 'again was refused'; grep -q '^told ' "$T/out" || fail 'again does not say it was told'; N=$(sed -n 's/^ada \([0-9]*\)$/\1/p' .vid/tell/boards); [ "$(ncom "$N")" = 1 ] && last "$N" | grep -q ' — do$' && last "$N" | grep -qxF '> sh dm.sh speed-again "side by side"' || fail "not one do with the command on the board: $(last "$N")"
sh "$SP" again ada 'several environments' > "$T/out" 2>&1 && last "$N" | grep -qxF '> sh dm.sh speed-again "several environments"' || fail 'again for the environments'
cp .vid/tw/settings "$T/s0"; printf 'devagent: DevAgent Ada | lanes: - | engineer: eng-c\n' >> .vid/tw/settings; sh "$SP" again 'DevAgent Ada' "$F" > "$T/out" 2>&1 || :; [ "$(sed -n 's/ [0-9]*$//p' .vid/tell/boards | sort | paste -sd , -)" = ada,devagent-ada ] || fail "the exact name does not win: $(cat .vid/tell/boards)"; cat "$T/s0" > .vid/tw/settings
te_manual; a=$(ncom "$N"); ! sh "$SP" again Ada "$F" > "$T/out" 2>&1 && [ "$(ncom "$N")" = "$a" ] || fail 'GitHub manual asked a DevAgent'; st 9 '4 tries, last 2027-01-03 — x'; [ ! -s "$T/out" ] || fail 'GitHub manual says it'
echo 'speed-stuck: ok'
