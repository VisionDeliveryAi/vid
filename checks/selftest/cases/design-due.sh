#!/bin/sh
# Purpose: selftest case — what is due for a technical design, `plan.sh designs due`, read from the proposal at HEAD and the newest settlement,
# never stored, on the planner's toy: `write` with no proposal, or one not committed; `check` with one that has no `Tests and decisions`; `ask` with it; nothing while
# the mark waits; `answer own:<id>`, `measured <key>` and `declined <n>` until the proposal's last line, `taken:`, names them; the marks in the plan's
# order. A session begun again in another folder, with the records, reads the same. In GitHub manual `go-owed <n>`: an open ticket stopped
# for a design, once no mark of its step, or with a test in it, is left to settle, until a go is sent; none for another message, a ticket withdrawn or decided, or in GitHub auto. Env: CHECKS.
# selftest-reads: its fixture alone — the planner's toy
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/planner-toy.sh"
fail() { echo "design-due: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
RF=.vid/plan/ready; P=$CHECKS/plan.sh; Q=.vid/decide/queue; DR=.vid/decide/drafts
pt_toy "$T/toy"; git init -q; printf '.vid/\n' > .gitignore
com() { git add -A; git -c user.name=t -c user.email=t@t commit -qm x; }; com
is() { sh "$P" designs due > "$T/out" 2>&1 || fail 'designs due failed'; [ "$(cat "$T/out")" = "$(printf "$1")" ] || fail "due is not: $1"; }
S() { sh "$P" ready "$@" > "$T/out" 2>&1 || fail "refused: $*"; }
mkdir -p $Q proposals .vid/tw/tasks; printf '1\tt\tROW-001\tHow?\n2\tt\tROW-001\tWhich?\n' > $Q/own
printf 'finding S05 1 design ROW-017 | size | "names" (REQ-003) | x | y | Fast?\nfinding S02 1 design ROW-001 | once | "one digest a day" (REQ-001) | x | y | How?\n' > $RF
is 'design-due S02 1 write\ndesign-due S05 1 write'; S S05 settle 1 none 'build it without'; is 'design-due S02 1 write'
printf '# How\n\n## The means\n\nTests and decisions follow\n' > proposals/S02-1.md; is 'design-due S02 1 write'; com; is 'design-due S02 1 check'
printf '\n## Tests and decisions\n\n- one\n' >> proposals/S02-1.md; com; is 'design-due S02 1 ask'
S S02 settle 1 question own:1 'asked'; is ''; printf 't\town:1\tanother way\towner\t-\n' > $Q/answers; is 'design-due S02 1 answer own:1'
rm -rf "$T/two"; cp -R . "$T/two"; ( cd "$T/two" && sh "$P" designs due ) > "$T/out" 2>&1 || fail 'the second folder failed'; [ "$(cat "$T/out")" = 'design-due S02 1 answer own:1' ] || fail 'a session in another folder reads another thing due'
printf '# How\n\n## The means\n\nanother\n\ntaken: own:1\n' > proposals/S02-1.md; com; is 'design-due S02 1 check'
echo x > .vid/tw/tasks/t1.md; S S02 settle 1 task t1 'the figure first'; is ''; rm .vid/tw/tasks/t1.md; is 'design-due S02 1 measured t1'
printf '# How\n\n## Tests and decisions\n\n- one\n\ntaken: own:1, task:t1\n' > proposals/S02-1.md; com; is 'design-due S02 1 ask'
mkdir -p $DR/3 $DR/4; echo x > $DR/3/base; echo x > $DR/4/base; S S02 settle 1 door 3 'shown by ROW-001 — so'; is ''; echo 4 > $DR/3/replaced; is ''; : > $DR/4/declined; is 'design-due S02 1 declined 4'
printf '# How\n\n## Tests and decisions\n\n- one\n\ntaken: own:1, task:t1, draft:4\n' > proposals/S02-1.md; com; is 'design-due S02 1 ask'
# the go owed, GitHub manual alone
mkdir -p .vid/tell .vid/tw; echo 'published 7 kind=step step=S02 rows=ROW-001 at=t' > .vid/tw/log; printf 'published 8 kind=step step=S03 rows=ROW-006 at=t\n' >> .vid/tw/log
printf 'vid: tell 1 — do\nStop the work on this ticket and keep what you have. The owner wants the way the digest is\nbuilt worked out on paper first. We tell you here when it may go on.\nby: RM\n' > .vid/tell/1.md; printf 'vid: tell 2 — do\nAdd the label.\nby: RM\n' > .vid/tell/2.md
printf 'told 1 #7 do mode=manual at=t url=u\ntold 2 #8 do mode=manual at=t url=u\n' > .vid/tell/log
S S02 settle 1 none 'build it without'; is ''; printf 'setup-answered key=github-mode value="manual" words="by hand" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup; mkdir -p .vid/tw; git rev-parse HEAD > .vid/tw/applied
is 'go-owed 7'; echo 'finding S03 1 design ROW-001 | once | "one digest a day" (REQ-001) | x | y | Again?' >> $RF; is 'design-due S03 1 write'; S S03 settle 1 none 'no'; is 'go-owed 7'
cp .vid/tw/log "$T/log"; echo 'withdrawn 7 decision=x at=t' >> .vid/tw/log; is ''; cp "$T/log" .vid/tw/log; printf '5\t7\ta\tb\n' > .vid/decide/merges; is ''; rm .vid/decide/merges
echo 'told 3 #7 go mode=manual at=t url=u' >> .vid/tell/log; is ''; echo 'told 4 #7 note mode=manual at=t url=u' >> .vid/tell/log; is ''
sed 's/tell 1/tell 5/' .vid/tell/1.md > .vid/tell/5.md; echo 'told 5 #7 do mode=manual at=t url=u' >> .vid/tell/log; is 'go-owed 7'
echo 'told 4 #7 go mode=manual at=t url=u' >> .vid/tell/log; is 'go-owed 7'   # an older go, read back late, answers no newer stop
printf '6\t7\tgo\t-\tt\tmode=manual\n' > .vid/tell/pending; is ''
exit 0
