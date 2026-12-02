#!/bin/sh
# Purpose: selftest case — every comment read (FP-P3 R4). A list read gives each item's first 100 comments alone; for an item whose
# list holds 100, the round's read fetches all of its comments, every page, and takes from all of them the first lines it joins and
# the newest decision. On the fake gh: an issue with 107 comments, the 104th a question; an open pull request with 104, a
# `vid: decision <head>` the 3rd and again the 103rd; a merged pull request with 101; an issue assigned to the owner with 102
# (GitHub manual's --bodies read); an issue with 99, which makes no page read. The issue line holds all 107 first lines, the
# open line's decision is the 103rd, the merged line holds 101, the assigned line 102, and the 99 are read from the list alone.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "round-read-pages: $*" >&2; cat "$T/err" >&2 2>/dev/null; exit 1; }
mn_project "$T/p"; printf 'mode: tickets\nplan: required\nrun: waiting\n' > .vid/RUN-STATE.md
# many <dir> <count>: comments 1..count, each `note <k>` on its first line, then a second line
many() { mkdir -p "$1/comments"; _k=1; while [ "$_k" -le "$2" ]; do printf 'note %s\nmore of note %s\n' "$_k" "$_k" > "$1/comments/$_k"; _k=$((_k + 1)); done; }
# cnt <field>: how many first lines a \001-joined field holds
cnt() { printf '%s' "$1" | awk -F'\001' '{ print NF }'; }
I=$(gh_issue 'An issue with 107 comments'); many "$FAKEGH/issues/$I" 107; printf 'Question: the hundred and fourth?\n' > "$FAKEGH/issues/$I/comments/104"
J=$(gh_issue 'An issue with 99 comments'); many "$FAKEGH/issues/$J" 99
A=$(gh_issue 'A choice for the owner'); gh_attr "$A" assignees toy; many "$FAKEGH/issues/$A" 102; printf 'Question: the hundred and second?\n' > "$FAKEGH/issues/$A/comments/102"
H=1111111111111111111111111111111111111111
P=$FAKEGH/prs/60; mkdir -p "$P"; printf 'An open pull request' > "$P/title"; printf 'ticket: #%s\n' "$I" > "$P/body"; echo feature > "$P/head"; echo OPEN > "$P/state"; echo false > "$P/draft"; echo "$H" > "$P/headoid"
many "$P" 104; printf 'vid: decision %s\nnot yet\n' "$H" > "$P/comments/3"; printf 'vid: decision %s\naccepted\n' "$H" > "$P/comments/103"
M=$FAKEGH/prs/61; mkdir -p "$M"; printf 'A merged pull request' > "$M/title"; printf 'ticket: #%s\n' "$J" > "$M/body"; echo done > "$M/head"; echo MERGED > "$M/state"; echo false > "$M/draft"
echo 2222222222222222222222222222222222222222 > "$M/headoid"; echo 3333333333333333333333333333333333333333 > "$M/merge"; many "$M" 101
: > "$FAKEGH/log"; gh_wclear
sh "$CHECKS/github.sh" round-read > "$T/out" 2> "$T/err" || fail 'round-read failed'
L=$(awk -F'\t' -v n="$I" '$1 == "issue" && $2 == n { print $4 }' "$T/out")
[ "$(cnt "$L")" = 107 ] || fail "the issue with 107 comments holds $(cnt "$L") first lines in the read, not all 107"
printf '%s' "$L" | tr '\001' '\n' | sed -n 104p | grep -qx 'Question: the hundred and fourth?' || fail 'the 104th comment, a question, is not the 104th first line'
L=$(awk -F'\t' '$1 == "open" && $2 == 60 { print $8 }' "$T/out")
[ "$L" = 103 ] || fail "the open pull request's newest decision is at comment ${L:-none}, not the 103rd"
L=$(awk -F'\t' '$1 == "open" && $2 == 60 { print $10 }' "$T/out"); [ "$(cnt "$L")" = 104 ] || fail "the open pull request holds $(cnt "$L") first lines, not 104"
L=$(awk -F'\t' '$1 == "merged" && $2 == 61 { print $6 }' "$T/out"); [ "$(cnt "$L")" = 101 ] || fail "the merged pull request holds $(cnt "$L") first lines, not 101"
L=$(awk -F'\t' -v n="$J" '$1 == "issue" && $2 == n { print $4 }' "$T/out"); [ "$(cnt "$L")" = 99 ] || fail "the issue with 99 comments holds $(cnt "$L") first lines"
! grep -q "api repos/owner/code/issues/$J/comments" "$FAKEGH/log" || fail 'the issue with 99 comments made a page read'
grep -q "api repos/owner/code/issues/$I/comments.*--paginate" "$FAKEGH/log" || fail 'the issue with 107 comments was not read with every page'
[ ! -s "$FAKEGH/writes" ] || { cat "$FAKEGH/writes" >&2; fail 'the read wrote to GitHub'; }
# GitHub manual's one read: the assigned issue with 102 comments is paged too
sh "$CHECKS/github.sh" round-read --bodies > "$T/out" 2> "$T/err" || fail 'round-read --bodies failed'
! grep -q '^unread' "$T/out" || fail "a read failed: $(grep '^unread' "$T/out" | head -n 1)"
L=$(awk -F'\t' -v n="$A" '$1 == "assigned" && $2 == n { print $4 }' "$T/out")
[ "$(cnt "$L")" = 102 ] || fail "the assigned issue with 102 comments holds $(cnt "$L") first lines, not 102"
printf '%s' "$L" | tr '\001' '\n' | tail -n 1 | grep -qx 'Question: the hundred and second?' || fail "the assigned issue's 102nd comment is not its last first line"
L=$(awk -F'\t' -v n="$I" '$1 == "issue" && $2 == n { print $4 }' "$T/out"); [ "$(cnt "$L")" = 107 ] || fail 'the --bodies read lost the issue with 107 comments'
# a page read that fails fails the read, as a list read failing does
printf '#!/bin/sh\ncase "$*" in *"/comments"*--paginate*) echo "HTTP 502: a blip" >&2; exit 1 ;; esac\nexec "%s" "$@"\n' "$T/bin/gh.real" > "$T/bin/gh.wrap"
mv "$T/bin/gh" "$T/bin/gh.real"; mv "$T/bin/gh.wrap" "$T/bin/gh"; chmod +x "$T/bin/gh"
if sh "$CHECKS/github.sh" round-read > "$T/out" 2> "$T/err"; then fail 'a page read that failed did not fail the read'; fi
echo 'round-read-pages: ok'
