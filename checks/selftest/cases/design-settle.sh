#!/bin/sh
# Purpose: selftest case — how a mark for a technical design is settled, `plan.sh ready <step> settle`, on the planner's toy: by the owner's
# question, a task, a draft, or none. Refused, nothing recorded: another way, a question or a task that is not there, a draft that is not or
# was declined or replaced, one with no `shown by` row or a row no inventory holds; anything but none or a draft while a task is out,
# anything but none while a draft waits, anything at all while the question waits, and once dropped or landed. `none` ends the wait for a task and for a
# draft. A task waits while it is held back with no number, published, and ends by its lines decided, its withdrawal, its merge with no
# decision or after a `not yet`, its drop unsent, or its file gone unsent. A draft waits, its replacement followed, opens the mark when declined, and landed
# reads not shown, held or not held by the rows it is shown by, an owed one and one with a part still to be shown not shown. Env: CHECKS.
# selftest-reads: its fixture alone — the planner's toy
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/planner-toy.sh"
fail() { echo "design-settle: $*" >&2; cat "$T/out" >&2 2>/dev/null; tail -n 4 "$RF" >&2; exit 1; }
RF=.vid/plan/ready; P=$CHECKS/plan.sh; Q=.vid/decide/queue; DR=.vid/decide/drafts; TB=$(printf '\t')
pt_toy "$T/toy"; git init -q; printf '.vid/\n' > .gitignore; git add -A; git -c user.name=t -c user.email=t@t commit -qm toy
mkdir -p $Q .vid/tw/tasks .vid/tw/out .vid/plan; printf '1\tt\tROW-001\tHow?\n2\tt\tROW-001\tHow now?\n' > $Q/own; : > $Q/answers; : > .vid/tw/log; : > .vid/tw/handed; : > .vid/decide/state
i=0; m() { i=$((i + 1)); printf 'finding S02 %s design ROW-001 | once | "one digest a day" (REQ-001) | x | y | How?\n' $i >> "$RF"; }
S() { RC=0; sh "$P" ready S02 settle $i "$@" > "$T/out" 2>&1 || RC=$?; }
ok() { S "$@"; [ "$RC" = 0 ] || fail "$i: refused ($RC): $*"; }
no() { cp "$RF" "$T/rf0"; S "$@"; [ "$RC" = 1 ] && cmp -s "$RF" "$T/rf0" || fail "$i: not refused, or recorded ($RC): $*"; }
st() { sh "$P" designs > "$T/out" 2>&1 || fail 'designs failed'; grep -qxF "design S02 $i $1 | How?" "$T/out" || fail "$i is not $1"; }
ans() { printf 't\town:%s\tyes\towner\t-\n' "$1" >> $Q/answers; }
draft() { mkdir -p $DR/$1/files; echo x > $DR/$1/base; }
task() { printf 'task: measure\n' > .vid/tw/tasks/$1.md; }
sent() { printf 'published %s kind=task key=%s serves=none to=- at=t\n' "$2" "$1" >> .vid/tw/log; printf '> TASK-%s-1 | the figure\n> TASK-%s-2 | the report\n' "${1#t}" "${1#t}" > .vid/tw/out/issue-$2.md; }
V='shown by ROW-001, ROW-005 — as the design says'
# open: each way refused when its check fails
m; no decision D-001 'chosen'; no plan x 'changed'; no question own:9 'asked'; no question Q1 'asked'; no task t9 'measure'; no task ../t 'measure'; no door 7 "$V"; no none ''
draft 1; no door 1 'in the draft'; no door 1 'shown by ROW-001'; no door 1 'shown by ROW-901 — so'
# a question: nothing while it waits; answered, open, and asked again
ok question own:1 'asked'; st 'waiting own:1'; no none 'build it without'; no door 1 "$V"; no task t1 x; no question own:2 x; ans 1; st open; ok question own:2 'asked again'; st 'waiting own:2'; ans 2; st open; ok none 'build it without'; st dropped; no none again; no question own:1 x
# a task: none and a draft of the owner's own while it is out, nothing else
m; task t1; ok task t1 'the figure first'; st 'waiting task:t1'; no question own:1 x; no task t1 x; ok none 'build it without'; st dropped
m; ok task t1 'the figure first'; ok door 1 "$V"; st 'waiting door:1'
# a draft: none alone while it waits; its replacement followed; declined, open; a new row of its own inventory
no door 1 "$V"; no question own:1 x; draft 2; echo 2 > $DR/1/replaced; st 'waiting door:2'; m; no door 1 "$V"; i=$((i - 1)); : > $DR/2/declined; st open; no door 2 "$V"
draft 3; printf '```vid-inventory\nROW-901 | behavior | REQ-001 | x\n```\n' > $DR/3/files/INVENTORY.md; ok door 3 'shown by ROW-901 ROW-001 — a new test'; st 'waiting door:3'; ok none 'build it without'; st dropped
# landed: by its rows
i=$((i + 1)); draft 4; ok door 4 "$V"; : > $DR/4/landed; st not-shown; no none x; no door 3 "$V"
h() { : > .vid/tw/handed; for r; do printf 'row %s | stand-in: t\n' "$r" >> .vid/tw/handed; done; }
h 'ROW-001 accepted' 'ROW-005 owed'; st not-shown; h 'ROW-001 accepted' 'ROW-005 accepted-by-ruling'; st held; h 'ROW-001 paid' 'ROW-005 accepted'; st held; h 'ROW-001 accepted' 'ROW-005 held'; st not-held; h 'ROW-001 known-limit'; st not-held
h 'ROW-001 accepted' 'ROW-005 accepted'; printf 'ROW-005%s(1)%sS04%s%s%swhy%s-\n' "$TB" "$TB" "$TB" open "$TB" "$TB" > .vid/plan/later; st not-shown; sed 's/open/carried/' .vid/plan/later > "$T/x"; cp "$T/x" .vid/plan/later; st not-shown; sed 's/carried/shown/' "$T/x" > .vid/plan/later; st held; rm .vid/plan/later
# a landing by its event alone
m; printf 'land-landed draft=9 at=2026-12-01T00:00:00Z\n' >> .vid/metrics-events; ok door 9 "$V"; st held
# a task's end: held back with no number it waits; its lines decided; withdrawn; merged with no decision, or after a not yet; dropped; gone
w() { m; task $1; ok task $1 'the figure first'; st "waiting task:$1"; }
w t2; sent t2 20; st 'waiting task:t2'; printf 'TASK-2-1\taccepted\nTASK-2-2\tfailing\n' > .vid/decide/state; st 'waiting task:t2'; printf 'TASK-2-1\taccepted by ruling\nTASK-2-2\tknown limit\n' > .vid/decide/state; st open; no plan x y; ok none 'build it without'
w t3; sent t3 30; echo 'withdrawn 30 decision=none at=t' >> .vid/tw/log; st open
w t4; sent t4 40; printf '5\t40\tabc\tdef\n' > .vid/decide/merges; st open
w t5; sent t5 50; printf 'TASK-5-1\tfailing\n' > .vid/decide/state; st 'waiting task:t5'; printf '6\t50\tabc\tdef\n' >> .vid/decide/merges; st open
w t6; echo 'task-dropped t6 words="no" at=t' >> .vid/tw/log; st open; sent t6 60; st 'waiting task:t6'
w t7; rm .vid/tw/tasks/t7.md; st open; sent t7 70; st 'waiting task:t7'
exit 0
