#!/bin/sh
# Purpose: selftest case — ViD's reads leave the watch issues out (ENGINEERS-WATCH EW-0, ViD's side). On the ticket writer's toy and the
# fake gh, one open ticket and 1,100 newer open watch issues (the label `watch`), each with a `Question:` comment, a note and a
# `vid: claimed` line: the round read still holds the ticket's `issue` line and no watch issue's; `round.sh step` raises no question,
# note or sign from one; tw-sync finds the ticket open, also when the search leaves it out (its index behind) and after its label is
# removed; the filter names `-label:watch` with the empty prefix and `-label:"vid:watch"` with `vid:`. In GitHub manual the issues
# assigned to the owner leave the watch issues out the same way. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "watch-lane: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; TB=$(printf '\t')
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=33'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
sh "$CHECKS/round.sh" next > "$T/out" 2>&1 || fail 'next failed'; grep -q '^published 1$' "$T/out" || fail 'the ticket was not published'
# watch <from> <to> <label>: open watch issues, each with a question, a note and a claim (made in the fake's own form, as fast as it reads them)
watch() { i=$1; while [ "$i" -le "$2" ]; do d=$FAKEGH/issues/$i; mkdir -p "$d/comments"; printf 'a finding\n' > "$d/title"; printf 'vid: watch finding\nkind: question\n' > "$d/body"
    echo OPEN > "$d/state"; echo "$3" > "$d/labels"; echo eng > "$d/author"; printf 'Question: is this a watch question %s?\n' "$i" > "$d/comments/1"; printf 'XX: a note on watch %s\n' "$i" > "$d/comments/2"; printf 'vid: claimed\nby: DM\n' > "$d/comments/3"; i=$((i + 1)); done
  echo "$2" > "$FAKEGH/next"; }
watch 2 1101 watch
# the round read: the ticket's issue line, and no watch issue's
sh "$GS" round-read > "$T/rr" 2> "$T/out" || fail 'round-read failed'
grep -q "^issue${TB}1${TB}" "$T/rr" || { cp "$T/rr" "$T/out"; fail 'the round read lost the ticket: 1,100 watch issues filled its limit'; }
! awk -F'\t' '$1 == "issue" && $2 + 0 >= 2 { f = 1 } END { exit !f }' "$T/rr" || fail 'the round read holds a watch issue'
grep -q 'issue list .*--search -label:watch' "$FAKEGH/log" || fail 'the round read does not filter by -label:watch'
# the step: no question, note or sign from a watch issue
sh "$CHECKS/round.sh" step > "$T/out" 2>&1 || fail 'the step failed'
! grep -qE '^(question|note #)([0-9]+ |)([2-9]|[1-9][0-9]+)' "$T/out" || fail 'the step raised a question or a note from a watch issue'
! awk -F'\t' '$2 + 0 >= 2 { f = 1 } END { exit !f }' .vid/decide/queue/questions 2>/dev/null || fail 'a watch issue question was recorded'
! grep -qE '^said ([2-9]|[1-9][0-9]+)	' .vid/round/dev 2>/dev/null || fail 'a watch issue counts as a sign of the dev side'
# tw-sync: the ticket open with 1,100 watch issues, when the search lags, and with its label removed
sh "$GS" tw-sync > "$T/out" 2>&1 || fail 'tw-sync failed'; grep -q 'open tickets 1$' "$T/out" || fail 'tw-sync lost the open ticket behind the watch issues'
FAKE_GH_SEARCH_LAG=1 sh "$GS" tw-sync > "$T/out" 2>&1 || fail 'tw-sync failed with the search behind'; grep -q 'open tickets 1$' "$T/out" || fail 'tw-sync lost the ticket the search left out'
: > "$FAKEGH/issues/1/labels"; sh "$GS" tw-sync > "$T/out" 2>&1 || fail 'tw-sync failed with the label removed'; grep -q 'open tickets 1$' "$T/out" || fail 'tw-sync lost the ticket whose label was removed'
# a published ticket GitHub has no issue of is not open; a view failing another way refuses the sync
printf 'published 9999 kind=step step=S02 rows=ROW-001 at=2026-11-20T09:00:00Z\n' >> .vid/tw/log; sh "$GS" tw-sync > "$T/out" 2>&1 || fail 'tw-sync refused for a deleted ticket'; grep -q 'open tickets 1$' "$T/out" || fail 'a deleted ticket counts as open'
mv "$T/bin/gh" "$T/bin/gh-fake"; printf '#!/bin/sh\ncase "$1 $2 $3" in "issue view 1") echo "HTTP 502: Bad Gateway" >&2; exit 1 ;; esac\nexec "%s" "$@"\n' "$T/bin/gh-fake" > "$T/bin/gh"; chmod +x "$T/bin/gh"
! sh "$GS" tw-sync > "$T/out" 2>&1 || fail "tw-sync went on past a ticket's failed view"; mv "$T/bin/gh-fake" "$T/bin/gh"; grep -v '^published 9999 ' .vid/tw/log > "$T/lg"; cat "$T/lg" > .vid/tw/log
! grep 'issue list' "$FAKEGH/log" | grep -v -- '--search -label:' | grep -v -- '--label ticket' | grep -q -- '--state open' || fail 'tw-sync still lists every open issue'
# the prefix vid: quotes the label
sed 's/^labels-prefix:.*/labels-prefix: vid:/' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; : > "$FAKEGH/log"
sh "$GS" round-read > /dev/null 2>&1 || :; grep -q 'issue list .*--search -label:"vid:watch"' "$FAKEGH/log" || { cp "$FAKEGH/log" "$T/out"; fail 'with the prefix vid: the filter is not -label:"vid:watch"'; }
# GitHub manual: the issues assigned to the owner leave the watch issues out
. "$CHECKS/selftest/fixtures/manual.sh"
mn_project "$T/m"; printf 'mode: tickets\nplan: required\nrun: waiting\n' > .vid/RUN-STATE.md
printf 'setup-answered key=github-mode value="manual" words="the toy, manual" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied
A=$(gh_issue 'A question for the owner'); gh_attr "$A" assignees toy; printf 'Question: may it wait?\n' > "$T/c"; gh issue comment "$A" -R owner/code --body-file "$T/c" > /dev/null
B=$(gh_issue 'a finding'); gh_attr "$B" assignees toy; echo 'vid:watch' > "$FAKEGH/issues/$B/labels"; gh issue comment "$B" -R owner/code --body-file "$T/c" > /dev/null
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'
grep -q "^assigned${TB}$A${TB}" .vid/round/read || fail 'the assigned read lost the owner'"'"'s issue'
! grep -q "^assigned${TB}$B${TB}" .vid/round/read || fail 'the assigned read holds a watch issue'
exit 0
