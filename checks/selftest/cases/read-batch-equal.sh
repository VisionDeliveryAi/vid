#!/bin/sh
# Purpose: selftest case — the batched read gives the read's lines today's read gives, line for line and in order (CALL-COST §5.1,
# part 2). On GitHub manual's toy and the fake gh: a ticket with a tree five deep, a ticket with 105 sub-issues (one with two of its
# own), a ticket closed as completed and not accepted with 105 comments, one closed as not planned, one withdrawn, one published that
# GitHub does not hold (inside the batch), one with two assignees and labels, two issues assigned to the owner (one with 101
# comments), and the owner's own pull request with 102 comments and three reviews. github.sh round-read --bodies in today's form
# (.vid/tw/read-form `differs`) and in the batched form (`same`) give the same lines but for the words of the unread ones, the
# missing ticket's own unread lines in both; the batched read writes nothing, makes no view and no sub-issue GET, and its GitHub
# calls do not grow with tickets or tree nodes: eight more tickets and 40 more nodes at the same depths leave its count as it was,
# while today's grows. The allow-list lets the read's query file through and refuses one with a mutation, one that is no query, one
# of another repository and the same call outside the read. Env: CHECKS.
# selftest-reads: the files checks/github.sh — the script it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_READ_TICKETS 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "read-batch-equal: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t'); CR=$(printf '\r')
mn_project "$T/p"; printf 'mode: tickets\nplan: required\nrun: waiting\n' > .vid/RUN-STATE.md
printf 'setup-answered key=github-mode value="manual" words="the toy" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
H=0123456789abcdef0123456789abcdef01234567
# mk <n> <title> [<parent>]: an issue made in the fake's folder, open, its time fixed; com <dir> <k>: k comments; asg <n> <logins…>
mk() { d=$FAKEGH/issues/$1; mkdir -p "$d/comments"; printf '%s' "$2" > "$d/title"; printf 'The work of %s.\n' "$2" > "$d/body"; echo OPEN > "$d/state"; echo toy > "$d/author"
  echo 2026-12-01T09:00:00Z > "$d/updated"; [ -z "${3:-}" ] || printf '%s' "$3" > "$d/parent"; echo "$1" > "$FAKEGH/next"; }
com() { i=1; while [ "$i" -le "$2" ]; do printf 'Comment %s of %s\nits second line\n' "$i" "$2" > "$1/comments/$i"; i=$((i + 1)); done; }
asg() { n=$1; shift; printf '%s\n' "$@" > "$FAKEGH/issues/$n/assignees"; }
pub() { for n; do printf 'published %s kind=step step=S%s rows=ROW-001 at=2026-11-01T09:00:00Z\n' "$n" "$n" >> .vid/tw/log; done; }
: > .vid/tw/log
mk 1 'Ticket A'; printf 'First line\nA line ending in a return%s\n\n- ROW-001\n\n\n' "$CR" > "$FAKEGH/issues/1/body"
mk 2 'A level 1' 1; mk 3 'A level 2' 2; mk 4 'A level 3' 3; mk 5 'A level 4' 4; mk 6 'A closed child' 1; echo CLOSED > "$FAKEGH/issues/6/state"; asg 6 bo
mk 7 'Ticket B'; i=8; while [ "$i" -le 112 ]; do mk "$i" "B child $i" 7; i=$((i + 1)); done; mk 113 'B grandchild 1' 8; mk 114 'B grandchild 2' 8
mk 115 'Ticket C'; echo CLOSED > "$FAKEGH/issues/115/state"; com "$FAKEGH/issues/115" 105; printf 'vid:step\nvid:waiting\n' > "$FAKEGH/issues/115/labels"
mk 116 'Ticket D'; echo CLOSED > "$FAKEGH/issues/116/state"; echo NOT_PLANNED > "$FAKEGH/issues/116/reason"; com "$FAKEGH/issues/116" 2
mk 117 'Ticket E'; mk 118 'Ticket F'; asg 118 ana bo; printf 'vid:step\n' > "$FAKEGH/issues/118/labels"
mk 119 'A question for the owner'; asg 119 toy; printf 'Which address?\n\nThe footer.\n' > "$FAKEGH/issues/119/body"
mk 120 'A choice for the owner'; asg 120 toy; com "$FAKEGH/issues/120" 101
d=$FAKEGH/prs/121; mkdir -p "$d/comments" "$d/cby" "$d/cat"; echo 'a change' > "$d/title"; echo 'ticket: none' > "$d/body"; echo br-121 > "$d/head"; echo main > "$d/base"
echo OPEN > "$d/state"; echo false > "$d/draft"; echo "$H" > "$d/headoid"; echo toy > "$d/author"; echo 2026-12-01T09:00:00Z > "$d/updated"; printf '2026-11-20T08:00:00Z\n2026-11-22T08:00:00Z\n' > "$d/commits"
i=1; while [ "$i" -le 102 ]; do printf 'Said %s\n' "$i" > "$d/comments/$i"; if [ $((i % 2)) = 0 ]; then echo cy > "$d/cby/$i"; else echo toy > "$d/cby/$i"; fi; printf '2026-11-2%sT09:%02d:00Z\n' $((i % 3 + 1)) $((i % 60)) > "$d/cat/$i"; i=$((i + 1)); done
printf 'ana\tCHANGES_REQUESTED\t2026-11-21T09:00:00Z\tPlease drop it\nbo\tAPPROVED\t2026-11-23T09:00:00Z\tGood\ncy\tCOMMENTED\t2026-11-24T09:00:00Z\tA thought\n' > "$d/reviews"; echo 121 > "$FAKEGH/next"
pub 1 7 115 116 117 999 118; printf 'withdrawn 117 decision=none at=2026-11-02T09:00:00Z\n' >> .vid/tw/log
# rd <form> <out>: the read in that form, its calls in <out>.log
rd() { printf 'gql2 %s 1 2026-12-01T09:00:00Z\n' "$1" > .vid/tw/read-form; : > "$FAKEGH/log"; gh_wclear
  sh "$CHECKS/github.sh" round-read --bodies > "$2" 2> "$T/err" || { cp "$T/err" "$T/out"; fail "round-read --bodies exited $? in the $1 form"; }; cp "$FAKEGH/log" "$2.log"; }
# mask <file>: each unread line's words set aside (gh's own words differ between a view and a query)
mask() { awk -F'\t' -v OFS='\t' '$1 == "unread" { $4 = "-" } { print }' "$1"; }
rd differs "$T/old"; rd same "$T/new"
# LAST-FIXES-22, 9: with every awk a ticket's first comment is number 1 (one awk made the entry before it asked whether it was there)
awk -F'\t' '$1 == "issue" && $2 == 115 { split($4, c, "\001"); print c[1] }' "$T/new" | grep -qx 'Comment 1 of 105' || fail "the closed ticket's first comment is not number 1"
mask "$T/old" > "$T/o"; mask "$T/new" > "$T/n"
cmp -s "$T/o" "$T/n" || { diff "$T/o" "$T/n" > "$T/out" || :; fail 'the batched read gives other lines than today'"'"'s'; }
# the fixture's own parts are in it, so an empty read does not pass
for l in "ticket${TB}1${TB}OPEN${TB}-${TB}2026-11-01T09:00:00Z" "body${TB}1${TB}A line ending in a return" "sub${TB}1${TB}4${TB}5${TB}OPEN${TB}-${TB}A level 4" \
  "sub${TB}7${TB}7${TB}112${TB}OPEN${TB}-${TB}B child 112" "sub${TB}7${TB}8${TB}114${TB}OPEN${TB}-${TB}B grandchild 2" "sub${TB}1${TB}1${TB}6${TB}CLOSED${TB}bo${TB}A closed child" \
  "ticket${TB}118${TB}OPEN${TB}ana,bo${TB}2026-11-01T09:00:00Z" "abody${TB}119${TB}The footer." "publish${TB}121${TB}push${TB}toy${TB}2026-11-22T08:00:00Z" \
  "publish${TB}121${TB}state${TB}bo${TB}APPROVED${TB}2026-11-23T09:00:00Z${TB}before"; do grep -qxF "$l" "$T/new" || fail "no line: $(printf '%s' "$l" | tr '\t' ' ')"; done
awk -F'\t' '$1 == "issue" && $2 == 115 { n = split($4, c, "\001"); print n }' "$T/new" | grep -qx 105 || fail "the closed ticket's issue line does not hold its 105 comments"
awk -F'\t' '$1 == "assigned" && $2 == 120 { n = split($4, c, "\001"); print n }' "$T/new" | grep -qx 101 || fail "the assigned issue's line does not hold its 101 comments"
grep -q "^unread${TB}ticket${TB}999${TB}" "$T/new" && grep -q "^unread${TB}sub${TB}999${TB}" "$T/new" || fail 'the ticket GitHub does not hold is not its own unread lines'
! grep -q "^ticket${TB}117${TB}\|^body${TB}117${TB}" "$T/new" || fail 'the withdrawn ticket is read'
! grep -q "^issue${TB}116${TB}" "$T/new" || fail 'the ticket closed as not planned has an issue line'
grep -qxF "publish${TB}121${TB}said${TB}cy${TB}2026-11-24T09:00:00Z${TB}A thought" "$T/new" || fail "the comment review after the push is not said"
# the batched read: no write, no view, no sub-issue GET; its count in queries
[ ! -s "$FAKEGH/writes" ] || { cp "$FAKEGH/writes" "$T/out"; fail 'the batched read wrote to GitHub'; }
! grep -qE '^gh (issue|pr) view |/sub_issues' "$T/new.log" || { grep -E '^gh (issue|pr) view |/sub_issues' "$T/new.log" | head -n 5 > "$T/out"; fail 'the batched read still views or GETs one by one'; }
# READ-DELTA: the counts query apart
GN=$(grep -vc 'k0\.totalCount' "$T/new.log"); GO=$(grep -vc 'k0\.totalCount' "$T/old.log"); QN=$(grep -c '^gh api graphql ' "$T/new.log")
[ "$GN" -lt 20 ] && [ "$GO" -gt 100 ] || fail "the batched read made $GN calls and today's $GO (a few against hundreds)"
# eight tickets more, and 40 nodes more at the depths there are: the batched read's calls as they were, today's more
i=200; while [ "$i" -le 207 ]; do mk "$i" "Ticket $i"; pub "$i"; mk $((i + 100)) "Child of $i" "$i"; i=$((i + 1)); done
i=400; while [ "$i" -le 431 ]; do mk "$i" "More of A $i" 3; i=$((i + 1)); done
rd differs "$T/old2"; rm -rf .vid/round/kept; rd same "$T/new2"   # READ-DELTA: both whole, no read before kept
mask "$T/old2" > "$T/o"; mask "$T/new2" > "$T/n"; cmp -s "$T/o" "$T/n" || { diff "$T/o" "$T/n" > "$T/out" || :; fail 'with more tickets, the batched read gives other lines'; }
[ "$(grep -vc 'k0\.totalCount' "$T/new2.log")" = "$GN" ] && [ "$(grep -c '^gh api graphql ' "$T/new2.log")" = "$QN" ] || fail "the batched read's calls grew with tickets and nodes: $GN before, $(grep -c . "$T/new2.log") after"
[ "$(grep -c . "$T/old2.log")" -gt "$GO" ] || fail "today's read did not grow with the tickets (the fixture proves nothing)"
# the allow-list: github.sh's own ghc, run alone, under the read's switch and outside it
{ sed -n '/^gref() {/p' "$CHECKS/github.sh"; sed -n '/^ghc() {/,/^}/p' "$CHECKS/github.sh"; } > "$T/ghc.sh"
Q='{ repository(owner: %s, name: "code") { t1: issue(number: 1) { number } } }'
printf "query $Q\\n" '"owner"' > "$T/q.ok"; printf "mutation $Q\\n" '"owner"' > "$T/q.mut"
printf "query $Q mutation { x }\\n" '"owner"' > "$T/q.mut2"; printf "query $Q\\n" '"other"' > "$T/q.other"
gq() { ( REPO=owner/code; SHARE=''; GQREAD=$1; RESREAD=''; . "$T/ghc.sh"; ghc api graphql -F "query=@$2" --jq '.data' ) > "$T/out" 2>&1; }
gq yes "$T/q.ok" || fail "the allow-list refused the read's query file"
for f in q.mut q.mut2 q.other; do if gq yes "$T/$f"; then fail "the allow-list let $f through"; fi; grep -q refused "$T/out" || fail "$f failed but was not refused by the allow-list"; done
if gq '' "$T/q.ok"; then fail 'the allow-list let the query file through outside the read'; fi
echo 'read-batch-equal: ok'
