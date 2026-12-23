#!/bin/sh
# Purpose: selftest case — the questions put to the owner are counted (the testing strategy, part O): `checks/queue.sh cost` gives them by stage,
# and those asked twice on the same row or item, on TW's toy from records made by hand, in GitHub auto and in GitHub manual, whose lines differ
# in no word. Two items on one row, a held row and a question that names it, are one asked twice, and so are two questions that name it; one answered and open again is asked twice
# too; a row's stage is its own, a ticket's question and a pull request's finding that of its ticket's step, a stage's item the one it names;
# ViD's own question is of no stage. A trigger and a move are none, nor one ViD answered itself, nor one whose answer is a duty's of the dev
# side. `cost <step>` says none of it; with no question, as before anything was asked, the output is as it was. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "questions-counted: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy" > /dev/null 2>&1 || fail 'the toy could not be made'; QS=$CHECKS/queue.sh; Q=.vid/decide/queue; mkdir -p $Q .vid/round .vid/results
printf 'published 1 kind=step step=S02 rows=ROW-001 at=2026-11-09T09:00:00Z\npublished 2 kind=step step=S05 rows=ROW-006 at=2026-11-09T09:00:00Z\n' > .vid/tw/log
cost() { sh "$QS" cost ${1:+"$1"} > "$T/out" 2>&1 || fail 'cost failed'; grep '^questions to the owner' "$T/out" > "$T/q" || : > "$T/q"; }
# nothing asked: not a line of it, the last line the rounds
cost; [ ! -s "$T/q" ] && [ "$(tail -n 1 "$T/out")" = 'ViD · rounds 0' ] || fail 'a project that asked nothing reads otherwise'
k=0; for x in held:ROW-004-T1 question:1:1 held:ROW-001 question:1:2 finding:30:1 stage:1:5:lows own:ab trigger:t:1 move:m:1 question:1:3 devagent-unknown:a finding:30:2 unmet:ROW-017 question:1:4; do k=$((k + 1)); printf '%s\tQ%s\t2026-11-09T10:00:00Z\n' "$x" $k >> $Q/ids; done
printf '1:1\t2026-11-09T10:00:00Z\tQuestion: criterion — ROW-004 — it refuses a right product\tasked\n1:2\t2026-11-09T10:00:00Z\tQuestion: XX-1 says nothing: which words for ROW-002?\tasked\n1:4\t2026-11-10T10:00:00Z\tQuestion: ROW-002 again, which words?\tasked\n' > $Q/questions
a() { printf '2026-11-09T11:00:00Z\t%s\t%s\twords\t%s\tdone\n' "$1" "$2" "$3" >> $Q/answers; }
a held:ROW-004-T1 b owner; a held:ROW-001 b owner; a question:1:2 words delegate; a question:1:3 words RM; a finding:30:2 row RM; a own:ab words owner; a trigger:t:1 decline owner
printf 'held:ROW-001\tROW-001\tagain\nquestion:1:1\t#1\tx\nfinding:30:1\t#2\tx\nstage:1:5:lows\tstage 1\tx\nunmet:ROW-017\tstage 2\tx\n' > $Q/items; printf 'open\t30\t2\tabc\n' > .vid/round/read
say() { printf '%s\n' 'questions to the owner · stage 0: 2, asked twice on the same row or item 1 (ROW-004)' \
  'questions to the owner · stage 1: 5, asked twice on the same row or item 2 (ROW-001, ROW-002)' 'questions to the owner · stage 2: 2, asked twice on the same row or item 0' \
  'questions to the owner · of no stage: 1, asked twice on the same row or item 0'; }
cost; say | cmp -s - "$T/q" || fail 'the questions are not counted by stage, with those asked twice'
[ "$(tail -n 1 "$T/out")" = 'ViD · rounds 0' ] && [ "$(grep -c '^ViD' "$T/out")" = 1 ] || fail 'the last line is not the rounds'
cost S02; [ ! -s "$T/q" ] || fail "a step's cost says the questions"
# GitHub manual: the same
git rev-parse HEAD > .vid/tw/applied; echo 'setup-answered key=github-mode value="manual" at=2026-11-09T12:00:00Z' >> .vid/plan/setup; (. "$CHECKS/lib.sh"; manual) || fail 'the toy is not in GitHub manual'; cost; say | cmp -s - "$T/q" || fail 'GitHub manual counts them otherwise'
echo 'questions-counted: ok'
