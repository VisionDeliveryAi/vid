#!/bin/sh
# Purpose: selftest case — each question ViD asked keeps its title and says who answered it (DELIVERY-PAGES-SPEC D5), on the ticket writer's toy in GitHub auto. The first answer to an item the sort shows adds its title
# and ask to .vid/decide/queue/titles; one the sort does not show adds none; a titles file that cannot be written stops no answer. next-page.sh console writes .vid/face/asked.json beside console.json, an entry for each number:
# an owner's, a delegate's and a stand-in's answer with who gave it, one ViD gave by the spec, a ticket's findings answered one by one, one taken back (open again), one closed without an answer (nobody named), an old one whose words
# only the backlog or the question's own record holds, and one of which nothing is left; it is written again only when it differs, console.json gets no new field, and GitHub manual writes none. A production yes answered no stays open and has its answer
# (RUN-FIXES-22, 8): it is not counted as waiting, nor named first, beside another question that waits and alone, while the board's question stays open. The records restored in a second folder keep
# the titles. Needs jq (skips without it). Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/ into its scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
command -v jq > /dev/null 2>&1 || { echo 'delivery-asked: needs jq'; exit 77; }
T=$(mktemp -d); trap 'chmod -R u+w "$T" 2>/dev/null; rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/sort.sh"
fail() { echo "FAIL delivery-asked: $*" >&2; sed -n 1,20p "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; Q=.vid/decide/queue; SO=$Q/sorted; TB=$(printf '\t'); J=.vid/face/asked.json; B=$Q/backlog; QS=$CHECKS/queue.sh; GS=$CHECKS/github.sh
printf 'setup-answered key=github-mode value="auto" words="ViD builds it" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'
con() { sh "$CHECKS/next-page.sh" console > "$T/out" 2>&1 || fail 'the console was not written'; [ -f "$J" ] || fail 'no asked.json beside it'; }
is() { v=$(jq -r --arg q "$1" ".asked[] | select(.q == \$q) | $2" "$J"); [ "$v" = "$3" ] || fail "$1 $2: «$v», not «$3»"; }
own() { so_ok ask own "$1"; so_ok sync; so_id "$1"; }
A=$(own 'Which colour is the footer?'); B1=$(own 'Which shop is the first?'); C=$(own 'May a visitor pay later?'); D0=$(own 'How long is a link good?'); E0=$(own 'Who may close a shop?')
{ printf 'line todo %s\ntitle The colour of the footer\ndo Say which\nwhat The page is drawn with it.\nask Which colour do you want?\nchoice Green\nchoose 1 it fits\nthen It is drawn.\n\n' "$A"; so_todo "$B1" 'The first shop'; so_todo "$C" 'Paying later'; so_todo "$D0" 'How long a link lasts'; printf 'line later %s\nwhat Closing a shop\nwhen When it is asked for\n\n' "$E0"; } > "$T/s"; so_ok sort "$T/s"
so_ok answer "$A" Green; [ "$(cat $Q/titles 2>/dev/null)" = "$A${TB}The colour of the footer${TB}Which colour do you want?" ] || fail "the title is not kept: $(cat $Q/titles 2>&1)"
so_ok control auto on 'decide it for me'; so_ok answer "$B1" --by delegate 'the one in the north'; so_ok answer "$C" --by delegate 'not yet'
so_ok back "$(awk -F'\t' -v q="$C" '$2 == q { print $1 }' $Q/ids)" 'no, I want to say that'; so_ok control auto off 'ask me again'
N=$(own 'What is the shop called?'); so_ok answer "$N" 'The mill'; ! grep -q "^$N$TB" $Q/titles || fail 'an item the sort does not show got a title'
# a titles file that cannot be written: the answer stands
cp $Q/titles "$T/keep"; rm $Q/titles; mkdir $Q/titles; so_ok answer "$D0" 'one day'; grep -q "one day" $Q/answers || fail 'the answer was stopped by its title'; rmdir $Q/titles; cp "$T/keep" $Q/titles; so_ok sync
# records of an earlier version: a stand-in's, one by the spec, a group of findings, an old held test, a closed one, one with no words
S='2026-12-01T10:00:00Z'; add() { printf '%s\t%s\t%s\n' "$1" "$2" "$S" >> $Q/ids; }; a() { printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$S" "$@" >> $Q/answers; }
add question:7:1 Q91; printf '7:1\tx\tMay it be blue? | or red\tanswered\n' >> $Q/questions; a question:7:1 - 'blue' stand-in delegated
add question:7:2 Q92; printf '7:2\tx\tIs it \\n "quoted"?\tanswered\n' >> $Q/questions; a question:7:2 - 'the spec says so' RM delegated
add findings:8 Q93; a finding:8:one 'act' - owner act; a finding:8:two 'waits' 'no harm' delegate waits
add held:ROW-012 Q94; a held:ROW-012 a - owner accepted; printf 'Q94\theld:ROW-012\tdone\tyou\theld ROW-012 · #5 · a weak test. More.\t-\ta\t%s\t%s\n' "$S" "$S" >> $Q/backlog
add question:9:1 Q95; printf '9:1\tx\tIs the page wide?\tanswered\n' >> $Q/questions; add held:ROW-013 Q96
# a group of findings answered, then reported again and closed without an answer: nobody's (as the backlog has it)
add findings:9 Q97; a finding:9:one 'act' - owner act; printf 'Q97\tfindings:9\tdone\tyou\tNew report. More.\t-\tno longer there\t2026-12-02T10:00:00Z\t2026-12-02T11:00:00Z\n' >> $Q/backlog
con; is Q97 '[.open, .who, .answer, .words] | join("|")' 'false|||New report. More.'; is "$A" '[.open, .title, .ask, .answer, .who] | join("|")' 'false|The colour of the footer|Which colour do you want?|Green|You'
is "$B1" '[.open, .title, .answer, .who] | join("|")' 'false|The first shop|the one in the north|ViD, in your place'; is "$C" '[.open, .answer, .who, .when] | join("|")' 'true|||'
is "$N" '[.title, .who] | join("|")' '|You'; is "$N" '.words' "ViD's question: What is the shop called?"; is "$E0" '.open' true
is Q91 '[.who, .answer, .words] | join("|")' 'A stand-in|blue|May it be blue? | or red'; is Q92 '[.who, .words] | join("|")' 'ViD, by the spec|Is it \n "quoted"?'
is Q93 '[.who, .answer] | join("|")' 'You, and ViD, in your place|no harm'; is Q94 '[.who, .choice, .result, .words] | join("|")' 'You|a|accepted|held ROW-012 · #5 · a weak test. More.'
is Q95 '[.open, .who, .answer, .when, .words] | join("|")' 'false||||Is the page wide?'; is Q96 '[.key, .words, .who] | join("|")' 'held:ROW-013||'
[ "$(jq '.asked | length' "$J")" = "$(grep -c . $Q/ids)" ] || fail 'a number has no entry'; [ "$(jq -r '.asked[] | .q' "$J")" = "$(cut -f2 $Q/ids)" ] || fail 'the numbers are in another order'
jq -r 'keys[]' .vid/face/console.json | sort | tr '\n' ' ' > "$T/k"; ! grep -q 'asked\|titles' "$T/k" || fail 'console.json holds a new field'
touch -t 202001010000 "$J"; con; [ -z "$(find "$J" -newer $Q/ids)" ] || fail 'written again with nothing changed'; so_ok answer "$C" 'never'; so_ok sync; con; is "$C" '[.title, .who, .answer] | join("|")' 'Paying later|You|never'
is "$E0" .open true; so_ok answer "$E0" 'the owner alone'; so_ok sync; is "$E0" '[.open, .who] | join("|")' 'false|You'   # with no console between: written beside the list
# RUN-FIXES-22, 8: the production yes, declined: open on purpose, with its answer, and it waits for nobody
con; w0=$(jq -c '[.board.counts.waiting, .board.counts.waitingFirst, (.board.waitingWords | length)]' .vid/face/console.json); W=$(own 'Is there a sale in spring?'); X9=$(git --git-dir="$T/code.git" rev-parse main); y=.vid/decide/stage/1/1
mkdir -p "$y"; echo "$X9" > "$y/commit"; : > "$y/named"; printf 'issue\t9\n' > "$y/ask"; printf 'production:1:1:13\tDoes the first stage go live now?\n' > "$y/yes"; printf 'stage-closed 1 | stand-in: RM at %s candidate 1\n' "$(echo "$X9" | cut -c1-12)" >> .vid/tw/handed; so_ok sync; PQ=$(awk -F'\t' '$2 == "production:1:1:13" || $1 == "production:1:1:13" { print $2 }' $Q/ids); [ -n "$PQ" ] || fail 'the production yes reached no number: nothing is proved'
bc() { jq -r "$1" .vid/face/console.json; }; con; is "$PQ" '[.open, .answer, .who] | join("|")' 'true||'; a0=$(bc .board.counts.waiting); bc '.board.waitingWords[]' | grep -q "^$PQ " || fail 'asked and not answered, it does not wait: nothing is proved'
so_ok answer "$PQ" no 'Not now'; so_ok sync; con; is "$PQ" '[.open, .choice, .answer, .result, .who, (.when | length > 9)] | join("|")' 'true|no|Not now|declined|You|true'
[ "$(bc .board.counts.waiting)" = $((a0 - 1)) ] || fail "a declined question is counted as waiting: $(bc .board.counts.waiting) of $a0"; ! bc '.board.waitingWords[]' | grep -q "^$PQ " || fail 'a declined question is among the words of what waits'; bc '.board.waitingWords[]' | grep -q "^$W " || fail 'the question beside it waits no more'
[ "$(bc ".board.questions[] | select(.q == \"$PQ\") | [.open, .ruling] | join(\"|\")")" = 'true|waiting' ] || fail 'the board no longer has it open'
so_ok answer "$W" 'yes, in April'; so_ok sync; con; [ "$(bc '[.board.counts.waiting, .board.counts.waitingFirst, (.board.waitingWords | length)] | tojson')" = "$w0" ] || fail "alone, a declined question waits: $(bc '[.board.counts.waiting, .board.counts.waitingFirst, .board.waitingWords] | tojson'), not $w0"
# the records in a second folder
sh "$GS" state-save > "$T/out" 2>&1 || fail 'state-save failed'; cp $Q/titles "$T/keep"; mkdir "$T/new"; cd "$T/new"; sh "$GS" state-restore owner/code-spec > "$T/out" 2>&1 || fail 'state-restore failed'; cmp -s "$T/keep" $Q/titles || fail 'the titles did not come back'
cd "$T/toy"; rm "$J"; printf 'setup-answered key=github-mode value="manual" words="by hand" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup; ! sh "$CHECKS/next-page.sh" console > "$T/out" 2>&1 && [ ! -e "$J" ] || fail 'GitHub manual wrote it'
echo 'delivery-asked: ok'
