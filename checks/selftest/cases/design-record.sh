#!/bin/sh
# Purpose: selftest case — the marks of parts that need a technical design, `plan.sh designs read` and `designs plan`, on the planner's toy.
# Each refusal names its line and word and records nothing: another form, an unknown kind, a step or a test the plan does not give, no test,
# a quote with no id or with one the spec lacks, an owner's line left out, no last line. The last line may name the steps judged. Before the first ratification an id of the working
# tree's PRD.md counts, after it no more. A reader's lines are recorded in one write with the looked line, one left out settled none with
# its reason. Read again: said, not added, open or left; the same test with a larger promise is added, after a line left out and after `build it
# without`. By hand: refused beside one open, taken beside one dropped. The owner's own needs no promise and is taken beside a dropped
# mark, an open and a waiting one, which it ends, among a reader's lines too, whose line on the same test is not added; two of the
# owner's stand on one test. BASELINE.md's line is printed until a mark quotes it. Outside ticket mode: refused. Env: CHECKS.
# selftest-reads: its fixture alone — the planner's toy
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/planner-toy.sh"
fail() { echo "design-record: $*" >&2; cat "$T/out" "$RF" >&2 2>/dev/null; exit 1; }
RF=.vid/plan/ready; P=$CHECKS/plan.sh
pt_toy "$T/toy"; git init -q; printf '.vid/\n' > .gitignore; printf '# BASELINE\n' > BASELINE.md; git add -A; git -c user.name=t -c user.email=t@t commit -qm toy
D() { RC=0; sh "$P" designs "$@" > "$T/out" 2>&1 || RC=$?; }
rd() { f=$T/l; printf '%s\n' "$@" > "$f"; D read ${HAND:+--hand} "$f"; }
ok() { rd "$@"; [ "$RC" = 0 ] || fail "refused ($RC): $1"; }
has() { grep -qF -- "$1" "$T/out" || fail "does not say: $1"; }
no() { w=$1; shift; cp "$RF" "$T/rf0" 2>/dev/null || : > "$T/rf0"; rd "$@"; [ "$RC" = 1 ] || fail "not refused ($RC): $1"; has "$w"; if [ -f "$RF" ]; then cmp -s "$RF" "$T/rf0"; else [ ! -s "$T/rf0" ]; fi || fail "a refusal recorded something: $1"; }
st() { D; grep -qxF "design $1 $2 $3 | $4" "$T/out" || fail "$1:$2 is not $3"; }
E='steps=5 designs=1'
A='design S02 | once | tests: ROW-001 | quote: "one digest a day" (REQ-001) | looked for: ARCHITECTURE.md | reaches: S04 | question: What marks a digest as sent?'
# nothing marked: nothing printed; the whole plan to judge
D; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail 'with no mark `designs` prints something'
D due; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail 'with no mark `designs due` prints something'
D plan; [ "$RC" = 0 ] || fail 'designs plan failed'; has 'step S03 | name: '; [ "$(tail -n 1 "$T/out")" = 'judge: S01 S02 S03 S04 S05' ] || fail 'the steps to judge are not the last line'
# the refusals
no 'line 1: a line is `design <step>' 'here are the designs' "$E"
no 'line 1: an unknown kind (size, once, same, ability) — speed' "$(echo "$A" | sed 's/once/speed/')" "$E"
no 'line 1: no step of the recorded plan — S09' "$(echo "$A" | sed 's/S02/S09/')" "$E"
no 'line 2: no test of step S02 in the recorded plan — ROW-017' "$A" "$(echo "$A" | sed 's/ROW-001/ROW-005, ROW-017/')" "$E"
no 'line 1: names no test' "$(echo "$A" | sed 's/ROW-001/none/')" "$E"
no 'line 1: the quote is "<the promise>" (<its id>)' "$(echo "$A" | sed 's/ (REQ-001)//')" "$E"
no 'line 1: the spec has no such id — REQ-999' "$(echo "$A" | sed 's/REQ-001/REQ-999/')" "$E"
no 'line 1: the form misses `reaches:`' "$(echo "$A" | sed 's/reaches/gets to/')" "$E"
no 'line 1: `question:` says nothing' "$(echo "$A" | sed 's/question: .*/question:/')" "$E"
no 'line 1: what the owner asked for is not left out' "$(echo "$A" | sed 's/once/owner/; s/REQ-001/owner/') | left: no" "$E"
no 'no last line, `steps=<n> designs=<n>`' "$A"
no 'line 2: a line after the last one' "$E" "$A"
# before the first ratification the working tree's PRD.md counts too
sed 's/^\(REQ-001 .*\)$/\1\
REQ-777 | functional | T1 | a new promise/' PRD.md > "$T/p"; cat "$T/p" > PRD.md; N7=$(echo "$A" | sed 's/REQ-001/REQ-777/')
echo 'ratified hash=a plan=b at=c words=yes' > .vid/plan/ratified; no 'the spec has no such id — REQ-777' "$N7" "$E"; rm .vid/plan/ratified
ok "$N7" "$E"; rm "$RF"; echo 'ratified hash=a plan=b at=c words=yes' > .vid/plan/ratified
# a reader may name the steps it judged instead of counting them: counted here; a name the plan lacks is refused
no 'line 2: no step of the recorded plan — S09' "$A" 'steps=S01 S09 designs=1'
ok "$A" 'steps=S01, S02 S03 S02 S04 S05 designs=1'; grep -q '^looked steps=5 designs=1 at=' "$RF" || fail 'the steps named are not counted'; rm "$RF"
# a read: one left out with its reason, the looked line last
B='design S05 | ability | tests: ROW-017 | quote: "found under other names" (REQ-003) | looked for: D-001 | reaches: the search index | question: How are names matched?'
ok "$A" "$B | left: DIF-001 says it" 'steps=5 designs=2'
cut -d' ' -f1-3 "$RF" | paste -sd, - | grep -qx 'finding S02 1,finding S05 1,settled S05 1,looked steps=5 designs=2' || fail 'the record is not the two marks, the one settled and the look'
grep -qxF 'finding S02 1 design ROW-001 | once | "one digest a day" (REQ-001) | ARCHITECTURE.md | S04 | What marks a digest as sent?' "$RF" || fail 'the mark is not in its form'
grep -qE '^settled S05 1 none - at=[^ ]+Z \| DIF-001 says it$' "$RF" || fail 'the line left out is not settled none with its reason'
st S02 1 open 'What marks a digest as sent?'; st S05 1 dropped 'How are names matched?'
# read again: said, not added; a larger promise is added after a line left out
ok "$A" "$B" 'steps=5 designs=2'; has 'line 1 not added: S02:1 has it, open'; has 'line 2 not added: S05:1 has it, dropped'; [ "$(grep -c '^finding' "$RF")" = 2 ] || fail 'a mark the step has was added again'
ok "$(echo "$B" | sed 's/other names/other names, in ten languages/')" "$E"; st S05 2 open 'How are names matched?'
# by hand: refused beside one open; after `build it without` a look leaves the same promise, takes a larger one, and a hand passes
HAND=1; no 'line 1: the step has this design already — S02:1, open' "$A"; HAND=
sh "$P" ready S02 settle 1 none 'build it without' > "$T/out" 2>&1 || fail 'the mark was not settled none'
ok "$A" "$E"; has 'not added: S02:1 has it, dropped'; ok "$(echo "$A" | sed 's/a day/a day, for a million people/')" "$E"; st S02 2 open 'What marks a digest as sent?'
sh "$P" ready S02 settle 2 none 'build it without' > /dev/null; HAND=1; ok "$A"; HAND=; st S02 3 open 'What marks a digest as sent?'; case $(tail -n 1 "$RF") in looked*) fail 'a line by hand wrote a look' ;; esac
# the owner's own: beside a dropped one, an open one, a waiting one; no promise asked for
printf '\n## Owner hints\n\n- Needs a technical design: "the digest worries me | a lot"\n- Needs a technical design: "the search too"\n' >> BASELINE.md
D plan; has 'owner: the digest worries me / a lot'; has 'owner: the search too'
W='design S02 | owner | tests: ROW-001 | quote: "the digest worries me | a lot" (owner) | looked for: none | reaches: S04 | question: How is it sent once?'
HAND=1; ok "$W"; HAND=; has 'design S02:3 settled — in S02:4'; st S02 3 dropped 'What marks a digest as sent?'; st S02 4 open 'How is it sent once?'; grep -qE '^settled S02 3 none - at=[^ ]+Z \| in S02:4$' "$RF" || fail 'the mark it takes the place of is not settled in it'
D plan; ! grep -q 'owner: the digest' "$T/out" || fail 'a line of BASELINE.md is printed though a mark quotes it'; has 'owner: the search too'
HAND=1; ok "$W"; has 'not added: S02:4 has it, open'; ok "$(echo "$W" | sed 's/worries me/must be fast/')"; HAND=; st S02 4 open 'How is it sent once?'; st S02 5 open 'How is it sent once?'
ok "$(echo "$A" | sed 's/a day/a day, for all/')" "$E"; has 'not added: S02:4 has it, open'   # a reader's line after the owner's: one part, one design
# among a reader's lines, ending one that waits
mkdir -p .vid/decide/queue; printf '1\tt\tROW-017\tWhich?\n' > .vid/decide/queue/own; sh "$P" ready S05 settle 2 question own:1 'asked' > "$T/out" 2>&1 || fail 'not asked'
ok "$(echo "$B" | sed 's/other names/more names/')" 'design S05 | owner | tests: ROW-017 | quote: "the search too" (owner) | looked for: none | reaches: S02 | question: How is it searched?' 'steps=1 designs=1'
has 'design S05:2 settled — in S05:3; it was waiting own:1'; has 'line 1 not added: S05:3 has it, open'; [ "$(grep -c '^finding S05' "$RF")" = 3 ] || fail "the reader's line on the owner's test was added"
# the owner's alone with `steps=0`, no reader having run: taken, its own count said, and no look recorded; the reason of a refusal stands last
n0=$(grep -c '^looked' "$RF"); no 'line 2: no step of the recorded plan — S09' 'design S03 | owner | tests: ROW-006 | quote: "the pages" (owner) | looked for: none | reaches: S04 | question: How are pages kept?' "$(echo "$A" | sed 's/S02/S09/')" 'steps=0 designs=2'
tail -n 1 "$T/out" | grep -q '^line 2: no ' || fail 'the last line of a refusal is no reason'; ok 'design S03 | owner | tests: ROW-006 | quote: "the pages" (owner) | looked for: none | reaches: S04 | question: How are pages kept?' 'steps=0 designs=1'
st S03 1 open 'How are pages kept?'; [ "$(grep -c '^looked' "$RF")" = "$n0" ] || fail 'a look is recorded, and no reader ran'
# another step's findings are not touched, and the numbers go on from the step's last; outside ticket mode, refused
printf 'finding S04 7 number ROW-002 | technical | ten\n' >> "$RF"; ok 'design S04 | size | tests: ROW-002 | quote: "ten" (REQ-006) | looked for: x | reaches: y | question: z?' "$E"; st S04 8 open 'z?'
pt_rs 's/^mode: tickets/mode: local/'; D; [ "$RC" = 1 ] || fail 'not refused outside ticket mode'; has 'GitHub modes'
exit 0
