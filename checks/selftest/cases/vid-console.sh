#!/bin/sh
# Purpose: selftest case — BL-B5, ViD's console in GitHub auto: .vid/face/console.json, written whole by checks/next-page.sh console at
# the start of github.sh state-save and of round.sh wait, on the ticket writer's toy (fixtures/tw-toy.sh) and the fake gh, the checks
# run from a copy. With no github-mode answer and in GitHub manual `console` refuses in one line and neither a save nor a wait writes a
# file. In GitHub auto the first save writes format 1 of kind vid; a second save with nothing changed leaves the file byte for byte
# (content and time) although the board's as-of moved: it makes the board again (queue.sh keys, traced) but runs no planner.sh steps
# (the board's steps from .vid/face/plan.cache); a settings change that moves the waiting count reaches the file at the next save, and a
# spec change in the working tree alone (STAGES.md, HEAD and the plan block unchanged) reaches the board at the next write. At the
# next save a held row reaches findings, a re-plan reaches replans and its renamed step the board's stages, a summary reaches stages
# from its newest candidate; end.sh complete writes completion.outcome `met`, and `unmet <n>` where run: complete stood before, and the
# file's completion follows; with no completion.outcome the report is drawn with `unknown` and the write succeeds. findings.md, each
# stage's md and completion.md equal their records byte for byte; the board equals what watch.sh's parse gives for the same
# `next-page.sh board` body (fixtures/watch-project.sh's board issue), but for its title and as-of.
# A re-plan after a `round.sh next` that saved nothing reaches the file at the wait's start, before its first tick. A write that fails
# (.vid/face made unwritable) leaves the old file, writes .vid/console.failed, lets the save go on, and the wait prints `console failed —
# <why>` once; the next good write removes it. The text: vid-run's skill names the ViD console once, with the owner answering in the
# chat. The file is the DevAgent console's own (mode auto, the project's fields, no DevAgent's), its cards ViD's decision records:
# DECISIONS.md's entries, an ask's decision made by decide.sh, each row's newest decision, an owner's ruling, a re-plan with its
# decision record, newest first; and the
# DevAgents the registry names, in its order, each with its view as ViD last read it from GitHub (BL2-1 D3.5), posted and read, and with
# none, the why: not read yet, the failed read's line, or nothing of it posted; a view cut off is none. LIVE-PANELS §4: the findings',
# the summaries' and the completion's paths are written from the project's folder, the file names no folder of the machine it is made on,
# and repo is the code repository's name (ARCHITECTURE.md's vid-code block, else the settings'). PACE-TAB: `pace`, the history of the
# plan's accepted tests, in its place, kept while nothing it reads changed, and old while the plan cannot be read.
# Needs jq (skips without it). Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/ into its scratch folder
# selftest-reads: the files skills/vid-run/SKILL.md — the skill text it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
command -v jq > /dev/null 2>&1 || { echo 'vid-console: needs jq'; exit 77; }
T=$(mktemp -d); trap 'chmod -R u+w "$T" 2>/dev/null; rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "vid-console: $*" >&2; [ ! -f "$T/out" ] || sed -n 1,20p "$T/out" >&2; exit 1; }
tw_toy "$T/toy"; P=$PWD; C=$T/checks; mkdir "$C"; for f in "$CHECKS"/*; do [ "${f##*/}" = selftest ] || cp -R "$f" "$C/"; done
GS=$C/github.sh; NP=$C/next-page.sh; J=.vid/face/console.json; F=.vid/console.failed
q() { jq -r "$1" "$J"; }
mode() { printf 'setup-answered key=github-mode value="%s" words="the toy, %s" at=2026-12-01T09:00:00Z\n' "$1" "$1" >> .vid/plan/setup; }
save() { sh "$GS" state-save > "$T/out" 2>&1 || fail "state-save failed ($1)"; }
wt() { RC=0; VID_WAIT_MAX=2 VID_WAIT_TICK=1 sh "$C/round.sh" wait > "$T/wo" 2>&1 || RC=$?; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$GS" state-restore > "$T/out" 2>&1 || fail 'a first session was refused'

# an unknown verb: exit 2, and the usage names console among the verbs
RC=0; sh "$NP" no-such-verb > "$T/out" 2>&1 || RC=$?
[ "$RC" = 2 ] && [ "$(grep -c . "$T/out")" = 1 ] && grep -q '^ViD next-page: usage — sh checks/next-page.sh .* | console$' "$T/out" || fail "an unknown verb did not get exit 2 and a usage naming console ($RC)"

# no github-mode answer (the toy's answer is no mode), then GitHub manual: refused in one line, and neither a save nor a wait writes it
for m in none manual; do [ "$m" = none ] || mode manual
  RC=0; sh "$NP" console > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] && [ "$(grep -c . "$T/out")" = 1 ] && grep -q 'refused' "$T/out" || fail "$m: next-page.sh console did not refuse in one line"
  save "$m"; wt; [ ! -e "$J" ] && [ ! -e "$F" ] || fail "$m: a console file was written"; done

# GitHub auto: the first save makes the file
mode auto; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'the run'"'"'s lock could not be taken'   # a wait runs under the run's lock
save 'the first in GitHub auto'
[ -f "$J" ] || fail 'the first save in GitHub auto wrote no .vid/face/console.json'
jq -e . "$J" > /dev/null 2>&1 || fail 'console.json does not parse'
[ "$(q .format)" = 1 ] && [ "$(q .kind)" = vid ] || fail "console.json is not format 1 of kind vid: $(q .format) $(q .kind)"
for k in written title board findings replans stages completion; do [ "$(jq --arg k "$k" 'has($k)' "$J")" = true ] || fail "console.json has no $k"; done
[ "$(q .title)" = JobDigest ] || fail "the title is not the product's: $(q .title)"
[ "$(q '.board | type')" = object ] && [ -n "$(q .board.asOf)" ] || fail "the board is not read: $(q .boardWhy)"
[ "$(q .findings)" = null ] && [ "$(q '.stages | length')" = 0 ] && [ "$(q .completion)" = null ] || fail 'a record the toy lacks is drawn'
# the DevAgent console's own file (the owner, 3 Dec: ViD's console is its drawing): its fields as ViD fills them, the project's and no
# DevAgent's; every card one of ViD's decision records, its fields a record's or empty, of the console's families, newest first (a card
# with no time after); DECISIONS.md's four entries among them, of the product family
for k in mode name login lanes project projectRight counts now next tickets agents runs log questions standIns form cards; do [ "$(jq --arg k "$k" 'has($k)' "$J")" = true ] || fail "console.json has no $k"; done
[ "$(q .mode)" = auto ] && [ "$(q .projectRight)" = true ] && [ "$(q .project)" = JobDigest ] && [ -z "$(q .name)$(q .login)" ] && [ "$(q '.lanes | length')" = 0 ] || fail "the console's own fields are not ViD's: $(jq -c '{mode, name, login, lanes, project, projectRight}' "$J")"
jq -e '.cards | length > 0 and all(.[]; (keys - ["id", "family", "what", "who", "why", "when", "module", "moved"] | length) == 0 and (.family | IN("P", "B", "T", "A", "O")) and .id != "" and .what != "" and .who != "")' "$J" > /dev/null || fail "a card is not a record's: $(jq -c '.cards[0]' "$J")"
jq -e '[.cards[].when] | (map(select(. != "")) | . == (sort | reverse)) and (index("") as $i | $i == null or (.[$i:] | all(. == "")))' "$J" > /dev/null || fail "the cards are not newest first: $(jq -c '[.cards[].when]' "$J")"
[ "$(q '[.cards[] | select(.id | test("^D-[0-9]+$")) | select(.family == "P" and .who == "the spec (DECISIONS.md)") | .id] | join(",")')" = D-001,D-002,D-003,D-004 ] || fail "DECISIONS.md's entries are not the cards': $(q '[.cards[].id]')"
[ "$(q '.cards[] | select(.id == "D-002") | .why')" = 'the law' ] || fail "a decision's why is not its record's"
[ "$(q '.devagents | length')" = 0 ] || fail "a DevAgent is listed while the registry names none: $(q .devagents)"

# nothing changed: the board is made again (queue.sh keys, traced) but the planner is not (its steps from the keyed plan cache, which the
# first save kept: a run of it under console writes the cache again), and the file is left byte for byte, its time too, though the
# board's as-of moved. (planner.sh is not stubbed: the plan cache's key reads it)
[ -s .vid/face/plan.cache ] || fail 'the first save kept no plan cache'
mv "$C/queue.sh" "$C/queue.real.sh"; printf '#!/bin/sh\necho "$*" >> "%s/queue.trace"\nexec sh "%s/queue.real.sh" "$@"\n' "$T" "$C" > "$C/queue.sh"
cp "$J" "$T/j0"; touch "$T/mark"; sleep 2; : > "$T/queue.trace"; save 'the second'
cmp -s "$J" "$T/j0" || fail 'a save with nothing changed changed the file'
[ -z "$(find "$J" -newer "$T/mark")" ] || fail 'a save with nothing changed wrote the file again'
grep -q '^keys' "$T/queue.trace" || fail 'a save with nothing changed did not make the board again (no queue.sh keys)'
[ -z "$(find .vid/face/plan.cache -newer "$T/mark")" ] || fail 'a save with nothing changed ran planner.sh steps (the plan cache was made again)'
mv "$C/queue.real.sh" "$C/queue.sh"
# a settings change that moves the waiting count (the compaction question, asked while .claude/settings.json sets no autoCompactWindow)
grep -v '^context-window ' .vid/metrics-events > "$T/ev" && cat "$T/ev" > .vid/metrics-events; save 'the compaction question open'
w0=$(q .board.counts.waiting); mkdir -p .claude; printf '{\n  "autoCompactWindow": 300000\n}\n' > .claude/settings.json; save 'the compaction point set'
[ "$(q .board.counts.waiting)" = $((w0 - 1)) ] || fail "a settings change that moves the waiting count did not reach the file: $w0 then $(q .board.counts.waiting)"
# a spec change in the working tree alone (HEAD and the plan block unchanged) makes the next write read the plan again: FEAT-03 moved to
# stage 2 in STAGES.md puts step S03 in stage 2 on the board; put back, in stage 1 again
s03() { q '[.board.stages[] | select(any(.waves[].steps[]; .id == "S03")) | .n][0]'; }
[ "$(s03)" = 1 ] || fail "the toy's step S03 is not in stage 1: $(s03)"; cp STAGES.md "$T/stages.md"; h0=$(git rev-parse HEAD)
sed -e 's/^STAGE-1 | The daily digest | features: FEAT-01 FEAT-03/STAGE-1 | The daily digest | features: FEAT-01/' -e 's/^STAGE-2 | Synonym-aware search | features: FEAT-02/STAGE-2 | Synonym-aware search | features: FEAT-02 FEAT-03/' "$T/stages.md" > STAGES.md
cmp -s STAGES.md "$T/stages.md" && fail 'the toy'"'"'s STAGES.md did not change'
sh "$NP" console > "$T/out" 2>&1 || fail 'the write after a working-tree spec change failed'
[ "$(git rev-parse HEAD)" = "$h0" ] && [ "$(s03)" = 2 ] || fail "a working-tree spec change did not reach the board: S03 in stage $(s03)"
cp "$T/stages.md" STAGES.md; sh "$NP" console > "$T/out" 2>&1 || fail 'the write after STAGES.md was put back failed'; [ "$(s03)" = 1 ] || fail "STAGES.md put back did not reach the board: S03 in stage $(s03)"

# a held row reaches findings, byte for byte
printf 'ROW-003\theld\tevidence missing\n' >> .vid/decide/state; sh "$C/decide.sh" queue > "$T/out" 2>&1 || fail 'decide.sh queue failed'
grep -q '^### ROW-003' .vid/decide/queue.md || fail 'the toy holds no held row'
save 'a held row'; jq -j .findings.md "$J" > "$T/fm"; cmp -s "$T/fm" .vid/decide/queue.md || fail 'findings.md is not queue.md byte for byte'
[ "$(q .findings.path)" = .vid/decide/queue.html ] || fail "the findings' path is not queue.html's from the project's folder: $(q .findings.path)"
# the held row is a card, ViD's (A), its why the row's; an owner's ruling on it another, the owner's (O)
[ "$(q '[.cards[] | select(.id == "ROW-003")] | map(.family + " " + .what + " | " + .why) | join(";")')" = 'A ROW-003 held | evidence missing' ] || fail "the held row is not a card: $(q '[.cards[].id]')"
printf '2026-12-01T11:00:00Z\tROW-003\taccepted-by-ruling\taccept it, its tests pass\towner\n' >> .vid/decide/rulings; save 'a ruling'
[ "$(q '[.cards[] | select(.id == "ROW-003 ruling 1")] | map(.family + " " + .who + " | " + .when) | join(";")')" = 'O the owner (a held row’s ruling) | 2026-12-01T11:00:00Z' ] || fail "the owner's ruling is not a card: $(q '[.cards[].id]')"

# a re-plan reaches replans, newest first, and its renamed step the board's stages
n0=$(q '.replans | length')
sed 's/^step S05 | name: synonym-aware search |/step S05 | name: synonym-aware search, renamed |/' .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md
sh "$C/plan.sh" change other 'a step renamed for the self-test' --trigger scope-change --evidence step:S05 --expect 'the step reads as renamed' > "$T/out" 2>&1 || fail 'plan.sh change refused the toy'"'"'s re-plan'
save 'a re-plan'
[ "$(q '.replans | length')" = $((n0 + 1)) ] && [ "$(q '.replans[0].what')" = other ] && [ "$(q '.replans[0].why')" = 'a step renamed for the self-test' ] && [ -n "$(q '.replans[0].at')" ] || fail "the re-plan is not the newest of replans: $(q .replans)"
[ "$(q '[.board.stages[].waves[].steps[] | select(.id == "S05") | .name][0]')" = 'synonym-aware search, renamed' ] || fail "the renamed step is not on the board's stages"
# the re-plan is a card too, of the build family (the nearest: the console has no plan family), its why from its decision record
[ "$(q '[.cards[] | select(.what == "a step renamed for the self-test")] | map(.family + " " + .who + " | " + .why) | join(";")')" = 'B ViD (a re-plan: other) | trigger scope-change; evidence step:S05; expect the step reads as renamed' ] || fail "the re-plan is not a card: $(jq -c '[.cards[] | select(.family == "B")]' "$J")"

# a summary reaches stages from its newest candidate, newest stage first, byte for byte
for c in 1 2; do mkdir -p ".vid/decide/stage/1/$c"; printf 'issue\t9\n' > ".vid/decide/stage/1/$c/ask"; printf '# Stage 1, candidate %s\n\n- one item\n  - nested\n\nno newline at the end' "$c" > ".vid/decide/stage/1/$c/summary.md"; done
mkdir -p .vid/decide/stage/0/1; printf 'issue\t8\n' > .vid/decide/stage/0/1/ask; printf '# Stage 0\n\nThe skeleton.\n' > .vid/decide/stage/0/1/summary.md
save 'two summaries'
[ "$(q '[.stages[].n] | map(tostring) | join(",")')" = 1,0 ] || fail "stages are not newest first: $(q '[.stages[].n]')"
[ "$(q '.stages[0].candidate')" = 2 ] || fail "stage 1's summary is not its newest candidate's"
jq -j '.stages[0].md' "$J" > "$T/sm"; cmp -s "$T/sm" .vid/decide/stage/1/2/summary.md || fail "stage 1's md is not its summary byte for byte"
jq -j '.stages[1].md' "$J" > "$T/sm"; cmp -s "$T/sm" .vid/decide/stage/0/1/summary.md || fail "stage 0's md is not its summary byte for byte"
[ "$(q '.stages[0].path')" = .vid/decide/stage/1/2/summary.md ] || fail "stage 1's path is not its summary's from the project's folder: $(q '.stages[0].path')"

# the board equals watch.sh's parse of the same body, but for the title and the as-of
sh "$NP" board > "$T/body" 2> "$T/out" || fail 'next-page.sh board failed'
OT=$T; ( . "$CHECKS/selftest/fixtures/watch-project.sh"; T=$OT/wt; mkdir -p "$T/home"; HOME=$T/home; export HOME; wp_build > "$OT/wout" 2>&1; cp "$OT/body" "$T/gh/issues/2/body"
  cd "$T/w" && FAKE_GH_LOGIN=$(sed -n 's/^login: //p' watch-note.txt) sh "$CHECKS/watch.sh" refresh >> "$OT/wout" 2>&1 ) || { cp "$T/wout" "$T/out" 2>/dev/null || :; fail 'watch.sh refresh on the same body failed'; }
jq -S '.board | del(.title, .asOf)' "$T/wt/w/.vid-watch/console.json" > "$T/wb"; jq -S '.board | del(.title, .asOf)' "$J" > "$T/vb"
cmp -s "$T/wb" "$T/vb" || { diff "$T/wb" "$T/vb" > "$T/out" || :; fail "the board is not watch.sh's parse of the same body"; }

# a re-plan after a round.sh next that saved nothing reaches the file at the wait's start, before its first tick
# (the re-plan is made while the run is active, as plan.sh's gate needs; the run is then stopped so that next publishes and saves nothing)
sed 's/^step S05 | name: synonym-aware search, renamed |/step S05 | name: synonym-aware search, renamed again |/' .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md
sh "$C/plan.sh" change other 'renamed once more' --trigger scope-change --evidence step:S05 --expect 'the step reads as renamed' > "$T/out" 2>&1 || fail 'plan.sh change refused the second re-plan'
grep -q '^plan-change .*why="renamed once more"' .vid/metrics-events || fail 'the second re-plan was not recorded: nothing is proved'
sed 's/^run:.*/run: stopped by the self-test/' .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md
cp "$J" "$T/j1"; sh "$C/round.sh" next > "$T/out" 2>&1 || :; cmp -s "$J" "$T/j1" || fail 'round.sh next wrote the console (it saves nothing here)'
wt; [ "$(q '.replans[0].why')" = 'renamed once more' ] || fail 'the wait did not write the re-plan into the file'
# CALL-COST part 8: a tick first probes (.vid/round/pb, each tick's) and reads only on a change, so the probe's file marks the first tick
[ -z "$(find "$J" -newer .vid/round/pb)" ] || fail 'the file was written after the wait'"'"'s first tick'
sed 's/^run:.*/run: active/' .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md

# a write that fails: the old file kept, the failure in one line, the save goes on, the wait says it once; the next good write clears it
cp "$J" "$T/j2"; chmod 555 .vid/face; printf -- '- one more line\n' >> .vid/decide/stage/0/1/summary.md
sh "$GS" state-save > "$T/out" 2>&1 || { chmod 755 .vid/face; fail 'a failed console write stopped the save'; }
cmp -s "$J" "$T/j2" || { chmod 755 .vid/face; fail 'a failed write changed the old file'; }
[ -s "$F" ] && [ "$(grep -c . "$F")" = 1 ] || { chmod 755 .vid/face; fail "a failed write left no one line in $F"; }
wt; chmod 755 .vid/face; [ "$(grep -c '^console failed — ' "$T/wo")" = 1 ] || { cp "$T/wo" "$T/out"; fail 'the wait did not say console failed once'; }
save 'after the failure'; [ ! -e "$F" ] || fail "the good write did not remove $F"
jq -j '.stages[1].md' "$J" > "$T/sm"; cmp -s "$T/sm" .vid/decide/stage/0/1/summary.md || fail 'the good write did not carry the change'

# the completion: met, then unmet where run: complete stands from before (end-watch's state)
mkdir -p .vid/round .vid/decide/stage/2/1 .vid/tw/out; : > .vid/round/read
X=$(git --git-dir="$T/code.git" rev-parse main); echo "$X" > .vid/decide/stage/2/1/commit; : > .vid/decide/stage/2/1/named; printf 'issue\t9\ncommit\t%s\nasked\t2026-11-10T10:00:00Z\n' "$X" > .vid/decide/stage/2/1/ask
printf 'issue\t10\ncommit\t%s\nasked\t2026-11-10T10:00:00Z\nreqs\tx\n' "$X" > .vid/decide/stage/2/1/s1ask; : > .vid/decide/stage/2/1/s1done; : > .vid/decide/stage/2/1/passed
sh "$C/planner.sh" rows 2>/dev/null | awk -F'\t' '$2 == "row" { print $1 }' > "$T/rows"; while read -r r; do tw_hand "row $r accepted"; done < "$T/rows"
sh "$C/prd.sh" --effective 2>/dev/null | awk -F'|' '{ k = $1; gsub(/[ \t]/, "", k); l = 0; for (i = 3; i <= NF; i++) if ($i ~ /phase:[ \t]*later/) l = 1 } k ~ /^REQ-[0-9]/ && !l { print k }' | sort -u > "$T/reqs"
while read -r r; do printf '%s\tpass\t1\n' "$r"; done < "$T/reqs" > .vid/decide/stage/2/s1
tw_hand "stage-closed 2 | stand-in: RM at $(printf %.12s "$X") candidate 1"; sed 's/^VID-QUESTION: /RESOLVED: /' PRD.md > "$T/p" && cp "$T/p" PRD.md
rm -f .vid/decide/state; sh "$C/decide.sh" queue > /dev/null 2>&1 || :
RC=0; sh "$C/end.sh" complete > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the met fixture is not complete ($RC)"
[ "$(cat .vid/decide/completion.outcome)" = met ] || fail "completion.outcome is not met: $(cat .vid/decide/completion.outcome 2>/dev/null)"
save 'complete'; [ "$(q .completion.outcome)" = met ] || fail "the file's outcome is not met: $(q .completion)"
jq -j .completion.md "$J" > "$T/cm"; cmp -s "$T/cm" .vid/decide/completion.md || fail 'completion.md is not the report byte for byte'
[ "$(q .completion.path)" = .vid/decide/completion.md ] || fail "the completion's path is not the report's from the project's folder: $(q .completion.path)"
# APP-SAYS-22, 2: beside `met`, where the last closed stage stands, queue.sh addresses' lines as they are: not known, a test site that stays up, one taken down, stage 1 live and stage 2 closed at another commit and declined, and a live copy
wh() { save "where: $1"; [ "$(q '.where // [] | join("|")')" = "$2" ] || fail "where, $1: $(q .where), not $2"; }; S2=.vid/decide/stage/2/1
wh 'nothing known' 'test site: not known yet'; [ "$(q 'keys_unsorted | (index("where") - index("completion"))')" = 1 ] || fail 'where is not beside the completion'
mkdir -p $S2/d1 $S2/cs $S2/d2; : > $S2/d1/passed; printf 'staging\thttp://127.0.0.1:4100/\nstays\tup\n' > $S2/d1/read; wh 'a test site that stays up' 'test site: http://127.0.0.1:4100/, up'
printf 'staging\thttp://127.0.0.1:4100/\n' > $S2/d1/read; : > $S2/cs/issue-closed; wh 'taken down' 'test site: http://127.0.0.1:4100/, taken down after its run'
cp .vid/tw/handed "$T/handed"; tw_hand 'production 1 | stand-in: PM at 0123456789ab'; printf '0123456789abcdef0123456789abcdef01234567\t1\t2026-11-09T10:00:00Z\n' > .vid/decide/production; wh 'an earlier stage is live' 'test site: http://127.0.0.1:4100/, taken down after its run'
printf '%s\t2\t2026-11-11T10:00:00Z\n' "$X" > .vid/decide/production; tw_hand "production 2 | stand-in: PM at $(printf %.12s "$X")"; printf 'production\thttps://pack.example/\n' > $S2/d2/read; wh 'a live copy' 'test site: http://127.0.0.1:4100/, taken down after its run|live copy: https://pack.example/'
cp "$T/handed" .vid/tw/handed; rm -f .vid/decide/production $S2/d1/* $S2/cs/issue-closed $S2/d2/read
# LIVE-PANELS §4: with all three records in it, no word of the file names the folder ViD runs in (the run's machine is not for GitHub)
! grep -qF "$P" "$J" && ! grep -qF "$T" "$J" || fail "the file names the run's own folder: $(grep -oF "$T" "$J" | head -n 1)"
r=$(head -n 1 "$T/rows"); tw_hand "row $r failing"; RC=0; sh "$C/end.sh" complete > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] || fail 'a failing row left the run complete'
grep -q '^run: complete$' .vid/RUN-STATE.md || fail 'run: complete did not stand from before'
n=$(sed -n 's/^unmet \([0-9]*\)$/\1/p' "$T/out"); [ -n "$n" ] && [ "$(cat .vid/decide/completion.outcome)" = "unmet $n" ] || fail "completion.outcome is not end.sh's unmet line: $(cat .vid/decide/completion.outcome 2>/dev/null)"
save 'unmet'; [ "$(q .completion.outcome)" = "unmet $n" ] || fail "the file's outcome does not follow the report: $(q .completion.outcome)"; [ "$(q 'has("where")')" = false ] || fail 'an unmet outcome says where the product is'
# a report with no outcome beside it (one written before this release) is drawn with outcome unknown, and the write succeeds
rm -f .vid/decide/completion.outcome; RC=0; sh "$NP" console > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "a report with no outcome stopped the write ($RC)"
[ "$(q .completion.outcome)" = unknown ] && [ ! -e "$F" ] || fail "a report with no outcome is not drawn unknown: $(q .completion.outcome)"
jq -j .completion.md "$J" > "$T/cm"; cmp -s "$T/cm" .vid/decide/completion.md || fail 'the report with no outcome is not drawn byte for byte'

# the planner's read fails (INVENTORY.md gone from the working tree, so the plan cache's key misses): the write still succeeds, the board
# null with its one line, and the findings, the summaries and the completion as they were (a summary's stage name is the board's, so
# it is left out)
jq -S '{findings, stages: [.stages[] | del(.name)], completion}' "$J" > "$T/k0"; mv INVENTORY.md "$T/inventory.md"
RC=0; sh "$NP" console > "$T/out" 2>&1 || RC=$?; mv "$T/inventory.md" INVENTORY.md
[ "$RC" = 0 ] && [ ! -e "$F" ] || fail "a planner read that failed stopped the write ($RC)"
[ "$(q .board)" = null ] && [ -n "$(q .boardWhy)" ] || fail "a planner read that failed did not give board null with its line: $(q .boardWhy)"
jq -S '{findings, stages: [.stages[] | del(.name)], completion}' "$J" > "$T/k1"; cmp -s "$T/k0" "$T/k1" || fail 'a planner read that failed changed the findings, the summaries or the completion'
sh "$NP" console > "$T/out" 2>&1 && [ "$(q '.board | type')" = object ] || fail 'the board did not come back with INVENTORY.md'

# a title with backslash sequences (\t, \n) reaches the file as it stands: the values reach awk through its environment, never -v
sed '1s/.*/# Job\\tDigest\\n desk — PRD/' PRD.md > "$T/prd" && cat "$T/prd" > PRD.md; head -n 1 PRD.md | grep -q 'Job\\tDigest\\n desk' || fail 'the toy'"'"'s PRD.md title was not set'
git -c core.hooksPath=/dev/null -c user.name=selftest -c user.email=selftest@example.invalid commit -qm 'a title with backslashes' PRD.md || fail 'the title could not be committed'
sh "$NP" console > "$T/out" 2>&1 || fail 'the write with a backslash title failed'
[ "$(q .title)" = 'Job\tDigest\n desk' ] || fail "the title's backslash sequences did not stay as they stand: $(jq .title "$J")"

# R12-a: a PRD.md with no title: fixed words, never the project folder's name, which the posted console would carry to GitHub
cp PRD.md "$T/prd0"; sed 1d "$T/prd0" > PRD.md; git -c core.hooksPath=/dev/null -c user.name=selftest -c user.email=selftest@example.invalid commit -qm 'no title' PRD.md || fail 'the untitled PRD.md could not be committed'
sh "$NP" console > "$T/out" 2>&1 || fail 'the write with no title failed'; [ "$(q .title)" = 'ViD project' ] || fail "with no title in PRD.md the console says '$(q .title)'"
cat "$T/prd0" > PRD.md; git -c core.hooksPath=/dev/null -c user.name=selftest -c user.email=selftest@example.invalid commit -qm 'the title again' PRD.md || fail 'the title could not be committed again'

# LIVE-PANELS §4: repo, the code repository's name: the settings' repo:, ARCHITECTURE.md's vid-code block before it, empty where neither
# names one (the file written all the same)
rp() { sh "$NP" console > "$T/out" 2>&1 || fail "the write with $1 failed"; [ "$(q .repo)" = "$2" ] || fail "repo with $1 is '$(q .repo)', not '$2'"; }
rp "the settings' repo:" owner/code; cp ARCHITECTURE.md "$T/arch"; cp .vid/tw/settings "$T/sett"
printf '\n```vid-code\nrepo: owner/other-code  \nlabels-prefix:\n```\n' >> ARCHITECTURE.md; rp "ARCHITECTURE.md's vid-code block" owner/other-code; cp "$T/arch" ARCHITECTURE.md
grep -v '^repo:' "$T/sett" > .vid/tw/settings; rp 'no code repository named' ''; cp "$T/sett" .vid/tw/settings

# an ask decided through decide.sh as the run decides one (the results reader's toy, fixtures/results-reports.sh: ticket #3, pull request
# #4, at a head whose reports pass every row): its decision is a card, ViD's (A), its what the ask at its head with the decision's ticket
# line, its why the decision's row lines, its time the decision's own in .vid/decide/log (decide.sh names the file and the log by the
# head's first 12 characters, and keeps the whole head in last-pr-4)
( T=$T/ask; mkdir -p "$T"; . "$CHECKS/selftest/fixtures/results-reports.sh"; rr_project; : > .vid/RUN-STATE.md; printf 'repo: owner/code\nlabels-prefix:\n' > .vid/tw/settings
  git init -q --bare "$T/code.git"; gh_fake; mv "$T/bin/gh" "$T/bin/gh-fake"
  cat > "$T/bin/gh" <<'G'
#!/bin/sh
case "$1 $2 ${7:-}" in 'pr view labels') echo; exit 0 ;; 'pr view body') printf 'ticket: #x\n\nDecisions: none\n'; exit 0 ;; esac
exec "$(dirname "$0")/gh-fake" "$@"
G
  chmod +x "$T/bin/gh"; mkdir -p "$T/gh/issues/3/comments" "$T/gh/prs/4/comments"; echo OPEN > "$T/gh/issues/3/state"
  rr_good; sh "$C/results.sh" read --ticket 3 --pr 4 --head "$RR_H" > "$T/out" 2>&1 || :
  sh "$C/decide.sh" decide --ticket 3 --pr 4 --head "$RR_H" > "$T/out" 2>&1 || fail 'decide.sh refused the toy'"'"'s ask'
  f=.vid/decide/pr-4-$RR_H12.txt; [ -f "$f" ] && [ "$(cat .vid/decide/last-pr-4)" = "$RR_H" ] || fail "decide.sh did not decide the ask: no $f, or last-pr-4 is not the whole head"
  mkdir -p .vid/plan; mode auto; sh "$NP" console > "$T/out" 2>&1 || fail 'the write after an ask decided failed'
  tl=$(sed -n '2s/^ticket: //p' "$f"); why=$(awk 'NR > 2 && $0 != "" { o = o (o == "" ? "" : "; ") $0 } END { print o }' "$f")
  at=$(awk -F'\t' -v h="$RR_H12" '$2 == 4 && $3 == h { t = $1 } END { print t }' .vid/decide/log)
  [ -n "$tl" ] && [ -n "$why" ] && [ -n "$at" ] || fail "the toy's decision has no ticket line, no row line or no time: nothing is proved"
  [ "$(jq -c '[.cards[] | select(.id == "ac#4") | [.family, .what, .why, .when]]' "$J")" = "$(jq -nc --arg w "#4 at $RR_H12: $tl" --arg y "$why" --arg t "$at" '[["A", $w, $y, $t]]')" ] ||
    fail "the ask's decision is not its card: $(jq -c '[.cards[] | select(.family == "A")]' "$J")" ) || exit 1

# BL2-1 D3.5: the DevAgents registered with the project, in the registry's order (lib.sh devagents), each with its view as ViD last read
# it from GitHub (next-page.sh devagents runs watch.sh views in .vid/face/devagents/: stubbed here by its outputs and files), posted (the
# view's notes.saved) and read (when ViD last read GitHub for the views). Before any read: no file, and why ViD has not read them; a read
# that failed: its line; a read that found one DevAgent's view: that view whole, and the other has posted nothing; a view's notes never
# saved: posted empty. A view of the engineer's watch folder, and one in the project's top, are never taken. A views unchanged moves read
# only once --every has passed since the last whole read (the key was read then).
printf 'devagent: t | token: t | engineer: ben-eng\ndevagent: s | token: s | engineer: ana-eng | stage\n' >> .vid/tw/settings
sh "$NP" console > "$T/out" 2>&1 || fail 'the write with two DevAgents registered failed'
[ "$(q '[.devagents[].name] | join(",")')" = t,s ] || fail "the DevAgents are not the registry's, in its order: $(jq -c .devagents "$J")"
NR="ViD has not read the DevAgents' views from GitHub yet"
[ "$(jq -c --arg w "$NR" '[.devagents[] | .file == null and .why == $w and .posted == "" and .read == ""] | unique' "$J")" = '[true]' ] || fail "before any read, a DevAgent is not without a view and why: $(jq -c .devagents "$J")"
jq -c '.about = "the view from GitHub"' "$T/wt/w/.vid-watch/console.json" > "$T/view.json"; PS=$(jq -r .notes.saved "$T/view.json")
[ -n "$PS" ] || fail 'the watch fixture'"'"'s view has no notes.saved: nothing is proved'
mkdir -p .vid-watch; cp "$T/wt/w/.vid-watch/console.json" .vid-watch/console.json
cat > "$C/watch.sh" <<EOF
#!/bin/sh
printf '%s|%s|%s\n' "\$(pwd -P)" "\$*" "\$(sed -n 's/^repo: //p' watch-note.txt)" >> "$T/vtrace"
case \$(cat "$T/vmode") in
  fail) echo 'views unread — gh: could not connect' > why; echo 'views unread — gh: could not connect'; exit 1 ;;
  ok) cp "$T/view.json" t.json; rm -f why; echo 'views 1 as of 2026-12-04T10:00:00Z' ;;
  cut) cp "$T/view.json" t.json; printf '{"format":1,"notes":{"saved":""}' > s.json; rm -f why; echo 'views 2 as of 2026-12-04T10:00:00Z' ;;
  same) echo 'views unchanged' ;;
esac
EOF
dv() { echo "$1" > "$T/vmode"; RC=0; sh "$NP" devagents > "$T/out" 2>&1 || RC=$?; sh "$NP" console >> "$T/out" 2>&1 || fail "the write after a views read ($1) failed"; }
dv fail; [ "$RC" = 1 ] && grep -qx 'views unread — gh: could not connect' "$T/out" || fail "a views read that failed did not end 1 with its line ($RC)"
[ "$(jq -c '[.devagents[] | .file == null and .why == "views unread — gh: could not connect" and .read == ""] | unique' "$J")" = '[true]' ] || fail "a failed read's line is not each DevAgent's why: $(jq -c .devagents "$J")"
[ "$(cat "$T/vtrace")" = "$(pwd -P)/.vid/face/devagents|views --every 300|owner/code" ] || fail "watch.sh views was not run in .vid/face/devagents with --every 300 and the code repository's note: $(cat "$T/vtrace")"
dv ok; [ "$RC" = 0 ] || fail "a views read that succeeded did not end 0 ($RC)"
jq -S '.devagents[0].file' "$J" > "$T/vf"; jq -S . "$T/view.json" > "$T/vw"; cmp -s "$T/vf" "$T/vw" || fail "DevAgent t's view is not the one read from GitHub, whole"
[ "$(jq -c '.devagents[0] | [.why, .posted, .read]' "$J")" = "$(jq -nc --arg p "$PS" '["", $p, "2026-12-04T10:00:00Z"]')" ] || fail "DevAgent t's posted and read are not its view's notes.saved and the read's time: $(jq -c '.devagents[0] | del(.file)' "$J")"
[ "$(jq -c '.devagents[1] | [.file, .why, .posted, .read]' "$J")" = '[null,"DevAgent has posted nothing to GitHub yet","","2026-12-04T10:00:00Z"]' ] || fail "DevAgent s, with no view, does not say it posted nothing: $(jq -c '.devagents[1]' "$J")"
# a read held by --every keeps read; one after --every had passed since the last whole read moves it (the key was read)
printf '%s\t2026-12-04T10:00:00Z\n' "$(date +%s)" > .vid/face/devagents/readat; dv same; [ "$(q '.devagents[0].read')" = 2026-12-04T10:00:00Z ] || fail "a views unchanged within --every moved read: $(q '.devagents[0].read')"
printf '%s\t2026-12-04T10:00:00Z\n' $(($(date +%s) - 400)) > .vid/face/devagents/readat; dv same
[ "$(q '.devagents[0].read')" != 2026-12-04T10:00:00Z ] && [ -n "$(q '.devagents[0].read')" ] && [ "$(q '.devagents[0].file.about')" = 'the view from GitHub' ] || fail "a views unchanged past --every did not move read, or lost the view: $(jq -c '.devagents[0] | del(.file)' "$J")"
# a view whose notes were never saved: posted empty
jq '.notes.saved = ""' "$T/view.json" > "$T/v2" && mv "$T/v2" "$T/view.json"; dv ok; [ "$(q '.devagents[0].posted')" = '' ] && [ "$(q '.devagents[0].file | type')" = object ] || fail "a view whose notes were never saved has a posted: $(q '.devagents[0].posted')"
# a view cut off before its end, though it ends in a nested }, is no view: the file still parses, that DevAgent's file null with its
# why, the other's unchanged
jq -c '.devagents[0]' "$J" > "$T/d0"; dv cut; jq -e . "$J" > /dev/null 2>&1 || fail "a cut-off view broke console.json: $(head -c 300 "$J")"
[ "$(jq -c '.devagents[1] | [.file, .why, .posted]' "$J")" = '[null,"DevAgent has posted nothing to GitHub yet",""]' ] || fail "a cut-off view was taken: $(jq -c '.devagents[1]' "$J")"
[ "$(jq -c '.devagents[0]' "$J")" = "$(cat "$T/d0")" ] || fail "a cut-off view of another DevAgent changed this one's: $(jq -c '.devagents[0] | del(.file)' "$J")"
rm -f .vid/face/devagents/s.json
# in GitHub manual nothing is read
mode manual; : > "$T/vtrace"; RC=0; sh "$NP" devagents > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] && [ ! -s "$T/vtrace" ] && grep -q refused "$T/out" || fail "next-page.sh devagents read in GitHub manual ($RC)"
mode auto; rm -rf .vid-watch

# PACE-TAB: `pace`, the history of the plan's accepted tests, after completion and before the DevAgents (fixtures/pace.sh, pf_field); no ticket
# published, no field and nothing kept; its last day the board's "Rows accepted" of the plan's tests
. "$CHECKS/selftest/fixtures/pace.sh"; pf_w() { PF_RC=0; sh "$NP" console > "$T/out" 2>&1 || PF_RC=$?; }; pf_off() { mv INVENTORY.md "$T/inventory.md"; }; pf_on() { mv "$T/inventory.md" INVENTORY.md; }
! grep -q '^published ' .vid/tw/log 2>/dev/null || fail 'the toy has a ticket published: nothing is proved'; pf_w; [ "$(q 'has("pace")')" = false ] && [ ! -e .vid/face/pace.cache ] || fail 'a history with no ticket published'
echo 'published 2 kind=step step=S02 rows=- at=2026-12-02T09:00:00Z' >> .vid/tw/log; pf_field auto "$J" "$C" "$r"
[ "$(q 'keys_unsorted | .[index("completion"):] | join(",")')" = completion,pace,devagents ] || fail "pace is not between completion and devagents: $(q 'keys_unsorted | join(",")')"
# the board counts the plan's tests alone, as the history does: the toy's record has an accepted test that is in no step of the plan
[ "$(awk '$1 == "row" { S[$2] = $3 } END { for (r in S) if (S[r] ~ /^(accepted|accepted-by-ruling|paid|known-limit)$/) n++; print n + 0 }' .vid/tw/handed)" -gt "$(pf_done)" ] || fail 'the record has no accepted test outside the plan: nothing is proved'
[ "$(q '.pace.days[-1][1]')" = "$(q .board.counts.rowsAccepted)" ] || fail "the history ends on $(q '.pace.days[-1][1]'), the board's rows accepted are $(q .board.counts.rowsAccepted)"
cp "$J" "$T/j3"; touch "$T/mark"; sleep 1; pf_w; cmp -s "$J" "$T/j3" && [ -z "$(find "$J" .vid/face/pace.cache -newer "$T/mark")" ] || fail 'a write with nothing changed wrote the file or the history again'

# the text: vid-run's skill names the ViD console once, and the owner answers in the chat
SK=$CHECKS/../skills/vid-run/SKILL.md
if [ -f "$SK" ]; then [ "$(grep -o 'ViD console' "$SK" | grep -c .)" = 1 ] || fail 'vid-run'"'"'s skill does not name the ViD console once'
  grep 'ViD console' "$SK" | grep -q 'answers in the chat' || fail 'vid-run'"'"'s skill does not say the owner answers in the chat'; fi
echo 'vid-console: ok'
