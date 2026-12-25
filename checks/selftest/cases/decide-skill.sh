#!/bin/sh
# Purpose: selftest case — a question that needs a judgement (skills/vid-decide): two fresh agents answer apart, a third writes the one answer.
# What is laid out is run from the skill's own block on a planted project: the plan and the owner's own answers, whole, and nothing ViD said or
# would choose (its recommendation, its own answers, its questions), the owner's answers also when the skill is started with words, and an empty
# file told where the queue holds some; an answer of ViD's that the owner took back is nowhere in it, their words are; a result of before is gone; no records at all stop nothing. The skill says
# what each agent is given and not given, the result's labelled lines; what the owner sees when the two
# differ; what a call costs; and that it posts nothing. vid-sort and vid-answer call it, and the help card, the README and the layers name it. Env: CHECKS.
# selftest-reads: the files skills/vid-decide/SKILL.md, skills/vid-sort/SKILL.md, skills/vid-answer/SKILL.md, skills/vid-help/SKILL.md, README.md, skills/LAYERS.md, agents/adviser.md — the texts it reads by name
set -eu
S=$CHECKS/../skills; [ -d "$S/vid-help" ] || { echo 'decide-skill: no skills/ beside checks/ (a project layout)'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "decide-skill: $*" >&2; exit 1; }
K=$S/vid-decide/SKILL.md; [ -f "$K" ] || fail 'there is no vid-decide skill'
one() { tr '\n' ' ' < "$1" | tr -s ' '; }
one "$K" > "$T/k"; says() { grep -qF -- "$1" "$T/k" || fail "vid-decide does not say: $1"; }
# 1. what is laid out, by the skill's own block
awk '/^ *```sh$/ { on = 1; next } on && /^ *```$/ { exit } on' "$K" > "$T/b"; grep -qF 'D=.vid/round/decide/<item>' "$T/b" || fail 'the skill has no block that makes the folder'
sed 's/<item>/Q7/' "$T/b" > "$T/block"; mkdir -p "$T/p/.vid/decide/queue" "$T/p/.vid/round/decide/Q7"; cd "$T/p"; echo 'an answer of before' > .vid/round/decide/Q7/result
cat > .vid/RUN-STATE.md <<'R'
mode: tickets
## Open product questions
- Q7 · asked 2026-01-01T00:00:00Z · gates nothing · Which way? · ViD recommends: the BLUE way
## The plan
```vid-plan
step S1 | name: the first screen | rows: ROW-001
```
## Notes
the session thinks BLUE
R
printf '2026-01-01T00:00:00Z\tquestion:4:1\t-\tnever on a Sunday\towner\tposted\n2026-01-01T00:00:00Z\tquestion:4:2\t-\tthe BLUE way\tRM\tposted\n2026-01-01T00:00:00Z\tquestion:4:3\t-\tthe BLUE way\tdelegate\tposted\n' > .vid/decide/queue/answers
mkdir -p design .vid/round/said; echo 'REQ-001' > PRD.md; echo brief > design/BRIEF.md; mkdir design/screens; echo '<p>the list</p>' > design/screens/list.html; echo 'asked in chat' > .vid/round/said/1.md; echo 'N-1 | - | prefer the BLUE way' > NOTES.md   # ViD's own working notes
printf 'held:ROW-001\ta\tthe BLUE way\n' > .vid/decide/queue/recommend
sh "$T/block" > "$T/out" 2>&1 || fail "the block failed: $(cat "$T/out")"
D=.vid/round/decide/Q7; R=$D/record; grep -q '^step S1 ' "$R/plan" || fail 'the plan is not laid out'; grep -q 'REQ-001' "$R/PRD.md" && [ -f "$R/design/BRIEF.md" ] && [ -f "$R/design/screens/list.html" ] && grep -q 'asked in chat' "$R/said/1.md" || fail 'the spec, the design or what people wrote is not laid out'; grep -q 'never on a Sunday' "$R/owner" || fail "the owner's own answer is not laid out"
cp "$T/out" "$T/said"; ! grep -rl BLUE "$D" > "$T/out" || fail "ViD's own view is laid out: $(cat "$T/out")"; [ ! -e "$D/result" ] || fail 'an answer of before stays in the folder'
[ ! -s "$T/said" ] || fail "the block speaks with nothing amiss: $(cat "$T/said")"
# the same when the skill is started with words, which the host puts in place of a dollar sign followed by a digit
sed 's/\$[0-9]/word/g' "$T/block" > "$T/worded"; sh "$T/worded" > "$T/out" 2>&1 || :; [ "$(cut -f 4,5 "$R/owner")" = "$(printf 'never on a Sunday\towner')" ] || fail "started with words, the skill does not lay out the owner's own answer: $(cat "$R/owner" "$T/out")"
# a queue that holds the owner's answers and an empty `owner` is told, and goes with what could not be read
sed "s/^\( *awk -F'.t' '\).*== \"owner\"/\10/" "$T/block" > "$T/broken"; ! cmp -s "$T/block" "$T/broken" || fail 'nothing was broken'; sh "$T/broken" > "$T/out" 2>&1 || :; [ ! -s "$R/owner" ] && grep -q "^could not be read: the owner's earlier answers" "$T/out" || fail "an empty owner beside a queue with the owner's answers is silent: $(cat "$T/out")"
# an answer of ViD's the owner took back, and one corrected, stand under the owner's name: neither is laid out, the owner's words are
A=.vid/decide/queue/answers; cp "$A" "$T/a0"; printf '2026-01-02T00:00:00Z\tback:finding:7:2\tknown\tthe BLUE way\towner\truled\n2026-01-02T00:00:00Z\tquestion:4:3\tBLUE\tno, the green way\towner\ttaken back: a correction\n' >> "$A"
printf '2026-01-03T00:00:00Z\tfinding:7:2\tundone\tthat test matters\t2026-01-02T00:00:00Z\tfinding:7:2\tknown\tthe BLUE way\tdelegate\truled\n2026-01-03T00:00:00Z\tquestion:4:3\tcorrection\tno, the green way\t2026-01-02T00:00:00Z\tquestion:4:3\tBLUE\tthe BLUE way\tdelegate\tposted\n' > .vid/decide/queue/answers-back
sh "$T/block" > "$T/out" 2>&1 || fail 'the block failed with an answer taken back'; ! grep -n BLUE "$R/owner" > "$T/b1" || fail "ViD's own answer, taken back, stands as the owner's: $(cat "$T/b1")"
printf '2026-01-01T00:00:00Z\tquestion:4:1\t-\tnever on a Sunday\towner\tposted\n2026-01-03T00:00:00Z\tfinding:7:2\t-\tthat test matters\towner\ttook back what was answered in their place\n2026-01-03T00:00:00Z\tquestion:4:3\t-\tno, the green way\towner\ttook back what was answered in their place\n' | cmp -s - "$R/owner" || fail "the owner's words on what they took back are not laid out: $(cat "$R/owner")"
sh "$T/worded" > /dev/null 2>&1 || :; grep -q 'that test matters' "$R/owner" && ! grep -q BLUE "$R/owner" || fail "started with words, what was taken back is laid out otherwise: $(cat "$R/owner")"
sed -n '/\tback:/p' "$A" > "$T/a1"; cat "$T/a1" > "$A"; rm .vid/decide/queue/answers-back; sh "$T/block" > "$T/out" 2>&1; [ ! -s "$T/out" ] || fail "a queue that holds only what was taken back is said to be unreadable: $(cat "$T/out")"; cat "$T/a0" > "$A"
mkdir "$T/n"; cd "$T/n"; sh "$T/block" > "$T/out" 2>&1 || fail 'the block stops where there are no records yet'; [ ! -s "$T/out" ] || fail "with no records the block speaks: $(cat "$T/out")"
# 2. what each agent gets, and what it does not
for x in 'Two fresh agents answer, apart,' 'neither knowing of the other' 'advise the owner as their best adviser would' 'this release is all that is being built' 'A third fresh agent writes the one answer,' 'the record tells who is right, not the middle' 'has to earn its place' \
  '`vid:adviser`' 'search nowhere else' 'not that there is another' 'less any answer of ViD' 'each ticket or pull request the question links to' 'asked nowhere' 'an empty `plan` or `owner`' 'the end of `question`' 'only where the text named above says it' 'an inference is somebody' 'at most five short lines' 'what could not be read' 'word for word' 'gh issue view <n> --comments'; do says "$x"; done
says 'what these commands print'; w='of the owner that reach you beside the question and the record are no answer and no hint; judge from the record'; says "ords $w"; one "$S/../agents/adviser.md" | grep -qF "ords $w" || fail "the adviser is not told that the owner's stray words are no hint"
# 3. the result, by its labels
F=$(awk '/^ *```sh$/ { sh = 1; next } /^ *```$/ { if (sh) { sh = 0; next } if (on) exit; on = 1; next } on' "$K" | sed 's/^ *//'); for l in agreed first second answer reason 'rests on' whose changes 'not read' words 'also noticed'; do printf '%s\n' "$F" | grep -q "^$l:" || fail "the result has no line $l:"; done
[ "$(printf '%s\n' "$F" | grep -E '^[a-z ]+:' | tail -n 1 | cut -d: -f 1)" = 'also noticed' ] || fail 'what else was noticed is not last'
# 4. what the owner sees, what it does not do, what it costs
for x in 'both answers, one line each, and which one ViD recommends' '"The form of a question"' 'posts nothing' 'never in the words to send' 'starts no agent' 'minutes' 'side by side' 'a second look' 'takes the place of any standing note of the owner' 'no note is deleted or rewritten'; do says "$x"; done
# 5. its callers, and the lists that name it
one "$S/vid-sort/SKILL.md" | grep -qF 'that no line of the record answers goes to the `vid-decide` skill first' || fail 'vid-sort does not call it'
grep '^| `waiting-question ' "$S/vid-answer/SKILL.md" | grep -qF '`vid-decide`' || fail 'vid-answer does not call it for a question that waits'
one "$S/vid-answer/SKILL.md" | grep -qF 'a second look at an answer' || fail 'vid-answer has no second look'
grep -q '^| \*\*/vid:vid-decide\*\* |' "$S/vid-help/SKILL.md" || fail 'the help card does not name it'
grep -qF '(`/vid:vid-decide`)' "$CHECKS/../README.md" || fail 'the README does not name it'; grep -q '^| Planner |.*vid-decide' "$S/LAYERS.md" || fail 'it has no layer'
echo 'decide-skill: ok'
