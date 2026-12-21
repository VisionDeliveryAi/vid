#!/bin/sh
# Purpose: selftest case — the read's check, once a form (CALL-COST §5.1, the owner's answer to §13 Q3 (c)). On GitHub manual's toy
# and the fake gh, six published tickets with a sub-issue each and nine issues assigned to the owner (21 items). With no
# .vid/tw/read-form, github.sh round-read --bodies reads batched, today's way, then batched again, and prints today's lines; all three
# equal, it records `gql1 same 1 <time>` and the next read is batched (no view, no sub-issue GET). A batched read that gives a
# ticket's body otherwise records `differs`, says `read check: the new GitHub read differed from the old one on 1 items; ViD keeps
# the old read — every difference in .vid/tw/read-check` with the item under it (stderr and .vid/tw/read-said, which the /vid next
# call after the read, next-move.sh call, prints once and removes), holds the item's old and new lines in .vid/tw/read-check, and the
# next read is today's. An item GitHub changes between the two batched reads is left out, and so is one today's read could not
# read (a ticket's sub-issue GET failing), with every node under it: the rest compared, `same`. A batched read that gets no
# answer, or a round read that fails, leaves the check not settled (`unsettled 1`, `2`, then `3` and
# `read check: not settled in 3 tries (a read failed: …); ViD keeps the old read`, said once), then today's read with no query. A
# query GitHub refuses makes its tickets unread in the batched reads alone: `differs`. A record of another form checks again. A
# read with the tickets and none published records nothing; one without them (GitHub auto's) records `gql1p`, the pull requests
# alone compared, which stands for such a read and not for one with the tickets. Env: CHECKS.
# selftest-reads: its fixture alone — it runs the scripts and reads only what they write and the fake gh logs
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_READ_TICKETS 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "read-batch-check: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
mn_project "$T/p"; printf 'mode: tickets\nplan: required\nrun: waiting\n' > .vid/RUN-STATE.md
printf 'setup-answered key=github-mode value="manual" words="the toy" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
mk() { d=$FAKEGH/issues/$1; mkdir -p "$d/comments"; printf '%s' "$2" > "$d/title"; printf 'The work of %s.\n\n- ROW-00%s\n' "$2" "$1" > "$d/body"; echo OPEN > "$d/state"
  echo toy > "$d/author"; echo 2026-12-01T09:00:00Z > "$d/updated"; [ -z "${3:-}" ] || printf '%s' "$3" > "$d/parent"; echo "$1" > "$FAKEGH/next"; }
: > .vid/tw/log; for n in 1 2 3 4 5 6; do mk "$n" "Ticket $n"; printf 'published %s kind=step step=S0%s rows=ROW-001 at=2026-11-01T09:00:00Z\n' "$n" "$n" >> .vid/tw/log; done
for n in 1 2 3 4 5 6; do mk $((n + 10)) "Child of $n" "$n"; done; for n in 20 21 22 23 24 25 26 27 28; do mk "$n" "A question for the owner $n"; echo toy > "$FAKEGH/issues/$n/assignees"; done
# rd: the read, its calls in $T/L.log; form: the record's first three words; batched / today: the read's way, from its calls
rd() { : > "$FAKEGH/log"; RC=0; sh "$CHECKS/github.sh" round-read --bodies > "$T/L" 2> "$T/E" || RC=$?; cp "$FAKEGH/log" "$T/L.log"; [ "$RC" = 0 ] || { cp "$T/E" "$T/out"; fail "round-read --bodies exited $RC ($1)"; }; }
form() { awk '{ print $1, $2, $3 }' .vid/tw/read-form 2>/dev/null; }
views() { grep -cE '^gh issue view |/sub_issues' "$T/L.log" || true; }; queries() { grep '^gh api graphql ' "$T/L.log" | grep -vc 'k0\.totalCount' || true; }   # READ-DELTA: the counts query apart
fresh() { rm -f .vid/tw/read-form .vid/tw/read-check .vid/tw/read-said "$FAKEGH/gql-skew" "$FAKEGH/gql-hook" "$FAKEGH/read-gql-fail" "$FAKEGH/read-gql-refuse" "$FAKEGH/gql-count" "$FAKEGH/pr-list-fail"; }
nosaid() { ! grep -q '^read check' "$T/E" || { cp "$T/E" "$T/out"; fail "the check said something ($1)"; }; }
# today's read alone, for the lines the check must print
printf 'gql1 differs 1 2026-12-01T09:00:00Z\n' > .vid/tw/read-form; rd 'today'; cp "$T/L" "$T/today"
# all three equal: same, today's lines printed; the next read batched
fresh; rd 'the first check'; [ "$(form)" = 'gql1 same 1' ] || fail "the check recorded '$(form)', not same at its first try"
cmp -s "$T/L" "$T/today" || { diff "$T/today" "$T/L" > "$T/out" || :; fail "the check's read does not print today's lines"; }
[ "$(queries)" -ge 2 ] && [ "$(views)" -ge 12 ] || fail "the check did not read both ways ($(queries) queries, $(views) views)"; nosaid 'all equal'
[ ! -e .vid/tw/read-check ] && [ ! -e .vid/tw/read-said ] || fail 'a check that found nothing wrote a difference'
rd 'after same'; [ "$(views)" = 0 ] && [ "$(queries)" -ge 1 ] || fail "after same the read is not batched ($(views) views)"
grep -c . "$T/L.log" > "$T/n1"; rd 'after same, again'; [ "$(form)" = 'gql1 same 1' ] || fail 'a read after same checked again'
# the new read different: differs, every difference in the file, said once; the next read today's
fresh; echo 3 > "$FAKEGH/gql-skew"; rd 'a different batched read'
[ "$(form)" = 'gql1 differs 1' ] || fail "the check recorded '$(form)', not differs"
cmp -s "$T/L" "$T/today" || fail "the check's read is not today's lines"
grep -qxF 'read check: the new GitHub read differed from the old one on 1 items; ViD keeps the old read — every difference in .vid/tw/read-check' "$T/E" || { cp "$T/E" "$T/out"; fail 'the difference is not said'; }
grep -q '^    ticket #3: old ' "$T/E" || { cp "$T/E" "$T/out"; fail 'the differing item is not named under the line'; }
grep -qxF "ticket #3${TB}old${TB}body${TB}3${TB}- ROW-003" .vid/tw/read-check && grep -qxF "ticket #3${TB}new${TB}body${TB}3${TB}(skewed)" .vid/tw/read-check || { cp .vid/tw/read-check "$T/out"; fail 'the item'"'"'s old and new lines are not in .vid/tw/read-check'; }
! grep -v '^ticket #3	' .vid/tw/read-check > "$T/out" || fail 'an item that did not differ is in .vid/tw/read-check'
grep -q '^read check: the new GitHub read differed' .vid/tw/read-said && grep -q '^    ticket #3: old ' .vid/tw/read-said || fail 'the said lines are not kept for the call'
# the call's read, as the vid-read skill makes it, then the call: the lines printed once, by the call
CLAUDE_CODE_SESSION_ID=read-batch-check-case; export CLAUDE_CODE_SESSION_ID; sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || fail 'connect.sh start failed'
sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || fail 'round.sh read failed'
sh "$CHECKS/next-move.sh" call > "$T/out" 2>&1 || :; grep -q '^read check: the new GitHub read differed' "$T/out" && [ ! -e .vid/tw/read-said ] || fail 'the call did not print the said lines once'
sh "$CHECKS/next-move.sh" call > "$T/out" 2>&1 || :; ! grep -q '^read check' "$T/out" || fail 'the call printed the check twice'
unset CLAUDE_CODE_SESSION_ID
rd 'after differs'; [ "$(queries)" = 0 ] && [ "$(views)" -ge 12 ] || fail "after differs the read is not today's ($(queries) queries)"; nosaid 'after differs'
# an item GitHub changes between the two batched reads: left out, the rest same
fresh; printf '[ "$1" = 1 ] || exit 0; printf "A line the team added.\\n" >> "%s/issues/4/body"\n' "$FAKEGH" > "$FAKEGH/gql-hook"
cp "$FAKEGH/issues/4/body" "$T/b4"; rd 'a ticket changed during the check'; [ "$(form)" = 'gql1 same 1' ] || fail "an item changed during the check was not left out: '$(form)'"; nosaid 'a change during it'; cp "$T/b4" "$FAKEGH/issues/4/body"
# an item today's read could not read, a ticket's tree: left out with every node under it, the rest same, today's unread line printed
fresh; echo 'HTTP 502: Bad Gateway' > "$FAKEGH/issues/5/sub-fail"; rd 'a GET failing in today'"'"'s read'
[ "$(form)" = 'gql1 same 1' ] || fail "an item today's read could not read was not left out: '$(form)'"
grep -q "^unread${TB}sub${TB}5${TB}" "$T/L" || fail "today's read's unread line is not printed"; rm -f "$FAKEGH/issues/5/sub-fail"
# a batched read with no answer: not settled, three tries, said once at the third; then today's read, no query
fresh; touch "$FAKEGH/read-gql-fail"; rd 'no answer, try 1'; [ "$(form)" = 'gql1 unsettled 1' ] || fail "a failed read recorded '$(form)'"; nosaid 'try 1'
cmp -s "$T/L" "$T/today" || fail "a check not settled does not print today's lines"
rd 'no answer, try 2'; [ "$(form)" = 'gql1 unsettled 2' ] || fail "the second try recorded '$(form)'"; nosaid 'try 2'
rd 'no answer, try 3'; [ "$(form)" = 'gql1 unsettled 3' ] || fail "the third try recorded '$(form)'"
grep -q '^read check: not settled in 3 tries (a read failed: .*HTTP 502.*); ViD keeps the old read$' "$T/E" || { cp "$T/E" "$T/out"; fail 'the third try is not said'; }
rd 'after three'; [ "$(queries)" = 0 ] && [ "$(form)" = 'gql1 unsettled 3' ] || fail 'after three unsettled checks the read still checks'; nosaid 'after three'
# the round read failing during the check: not settled
fresh; echo 'HTTP 502: the lists are down' > "$FAKEGH/pr-list-fail"; rd 'the round read failing'
[ "$(form)" = 'gql1 unsettled 1' ] || fail "a check whose round read failed recorded '$(form)'"; grep -q "^unread${TB}round${TB}" "$T/L" || fail 'the failed round read is not said'; rm -f "$FAKEGH/pr-list-fail"
# a query GitHub refuses: its tickets unread in the batched reads alone, a difference
fresh; echo 'Something went wrong while executing your query.' > "$FAKEGH/read-gql-refuse"; rd 'a refused query'
[ "$(form)" = 'gql1 differs 1' ] || fail "a refused query recorded '$(form)', not differs"
grep -q "^ticket #1${TB}new${TB}unread${TB}ticket${TB}1${TB}.*Something went wrong" .vid/tw/read-check || { cp .vid/tw/read-check "$T/out"; fail "the refused query's unread lines are not the difference"; }
! grep -q '^unread' "$T/L" || fail "today's read printed the batched read's unread lines"
# a record of another form: checked again
fresh; printf 'gql0 same 1 2026-11-01T09:00:00Z\n' > .vid/tw/read-form; rd 'another form'
[ "$(form)" = 'gql1 same 1' ] && [ "$(views)" -ge 12 ] || fail "a record of another form was not checked again: '$(form)'"
# none published: nothing recorded
fresh; cp .vid/tw/log "$T/log"; : > .vid/tw/log; rd 'none published'; [ ! -e .vid/tw/read-form ] || fail "a read with no ticket recorded '$(form)'"; cp "$T/log" .vid/tw/log
# a read without the tickets, the owner's own pull request viewed: gql1p, which a read with the tickets does not take
d=$FAKEGH/prs/40; mkdir -p "$d/comments" "$d/cby" "$d/cat"; echo 'a change' > "$d/title"; echo 'ticket: none' > "$d/body"; echo br-40 > "$d/head"; echo main > "$d/base"; echo OPEN > "$d/state"
echo false > "$d/draft"; echo 0123456789abcdef0123456789abcdef01234567 > "$d/headoid"; echo toy > "$d/author"; echo 2026-12-01T09:00:00Z > "$d/updated"; echo 2026-11-20T08:00:00Z > "$d/commits"; echo 40 > "$FAKEGH/next"
fresh; sh "$CHECKS/github.sh" round-read > "$T/L" 2> "$T/out" || fail 'round-read failed'; [ "$(form)" = 'gql1p same 1' ] || fail "a read without the tickets recorded '$(form)', not gql1p same"
: > "$FAKEGH/log"; sh "$CHECKS/github.sh" round-read > "$T/L" 2> "$T/out" || fail 'round-read failed'; cp "$FAKEGH/log" "$T/L.log"
[ "$(form)" = 'gql1p same 1' ] && [ "$(queries)" = 1 ] && ! grep -q '^gh pr view ' "$T/L.log" || fail "gql1p same did not stand for a read without the tickets ($(queries) queries)"
rd 'after gql1p'; [ "$(form)" = 'gql1 same 1' ] && [ "$(views)" -ge 12 ] || fail "a read with the tickets took gql1p: '$(form)'"
echo 'read-batch-check: ok'
