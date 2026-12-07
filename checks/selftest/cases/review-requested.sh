#!/bin/sh
# Purpose: selftest case — reviews asked of the owner reach the owner's list (FP-P1 F-44; its case review-requested). On GitHub
# manual's toy (fixtures/manual.sh) and the fake gh: three open pull requests, #41 asking the owner's review, #42 asking it again
# after the owner asked for changes, #43 asking nothing. The call's read (next.sh read) holds `review 41 alice - <title>` and
# `review 42 bob CHANGES_REQUESTED <title>`, no line for #43, read by one gh call on the code repository; the list then holds
# review:41 and review:42, the owner's, to do, `#<p> <title>: <author> asks your review` (#42's ending `; you last changes
# requested`), next `look at #<p> on GitHub`. #41's request ends: a read whose review call fails, and one at its limit, each print
# `unread review` and close nothing; a whole read closes review:41, `no longer asks your review`. The owner ends review:42 while it
# is still asked: a whole read does not add it again; once a whole read lacked it, a new request adds it again. GitHub auto's read
# (round-read, no --bodies) makes no review call. The vid-sort skill puts a review: item in My to do (skipped with checks/ alone).
# Convicts: no review line or item; an item kept after a whole read without it, or closed on a read not whole; another repository
# read; the owner's last state missing; GitHub auto's read changed; the sort's rule elsewhere. Env: CHECKS.
# selftest-reads: the files skills/vid-sort/SKILL.md — the skill text it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_REVIEW_LIMIT 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "review-requested: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t'); B=.vid/decide/queue/backlog
mn_project "$T/p"; printf 'mode: tickets\nplan: required\nrun: waiting\n' > .vid/RUN-STATE.md
printf 'setup-answered key=github-mode value="manual" words="the toy, manual" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
git rev-parse HEAD > .vid/tw/applied
P=$FAKEGH/prs
mkpr() { mkdir -p "$P/$1/comments"; echo OPEN > "$P/$1/state"; printf '%s' "$2" > "$P/$1/title"; echo "$3" > "$P/$1/author"; printf 'The team'"'"'s change.\n' > "$P/$1/body"; echo false > "$P/$1/draft"; echo "work-$1" > "$P/$1/head"; }
mkpr 41 'The digest, in one mail' alice; : > "$P/41/requested"
mkpr 42 'Search by synonyms' bob; : > "$P/42/requested"; printf 'toy\tCHANGES_REQUESTED\t2026-11-20T09:00:00Z\tplease split it\nbob\tCOMMENTED\t2026-11-20T10:00:00Z\tsplit\n' > "$P/42/reviews"
mkpr 43 'Nothing asked of the owner' carol
rd() { sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; }
ls_() { sh "$CHECKS/queue.sh" list > "$T/ql" 2> "$T/out" || fail 'queue.sh list failed'; }
item() { awk -F'\t' -v k="$1" '$2 == k' "$B"; }
: > "$FAKEGH/log"; rd
grep -qx "review${TB}41${TB}alice${TB}-${TB}The digest, in one mail" .vid/round/read && grep -qx "review${TB}42${TB}bob${TB}CHANGES_REQUESTED${TB}Search by synonyms" .vid/round/read || { grep '^review' .vid/round/read > "$T/out" || :; fail 'the read holds no review line for #41 and #42 as asked'; }
! grep -q "^review${TB}43${TB}" .vid/round/read || fail 'the read holds a review line for #43, which asks nothing'
[ "$(grep -c 'review-requested' "$FAKEGH/log")" = 1 ] && grep -q '^gh pr list -R owner/code --state open --search review-requested:@me ' "$FAKEGH/log" || { grep 'review' "$FAKEGH/log" > "$T/out" || :; fail 'the review read is not one call on the code repository'; }
ls_
[ "$(item review:41 | cut -f3,4,5,6)" = "to do${TB}you${TB}#41 The digest, in one mail: alice asks your review${TB}look at #41 on GitHub" ] || { item review:41 > "$T/out"; fail 'review:41 is not the owner'"'"'s item, to do, in its words'; }
[ "$(item review:42 | cut -f5)" = '#42 Search by synonyms: bob asks your review; you last changes requested' ] || { item review:42 > "$T/out"; fail "review:42's words do not say the owner's last state"; }
[ -z "$(item review:43)" ] || fail 'an item was made for #43'
# #41's request ends: a failed review read and one at its limit close nothing
rm -f "$P/41/requested"
printf '#!/bin/sh\ncase "$*" in *review-requested*) echo "HTTP 502: the search failed" >&2; exit 1 ;; esac\nexec "%s/bin/gh" "$@"\n' "$T" > "$T/gh2"; mkdir -p "$T/shim"; mv "$T/gh2" "$T/shim/gh"; chmod +x "$T/shim/gh"
PATH="$T/shim:$PATH" sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed with the review call failing'
grep -q "^unread${TB}review${TB}" .vid/round/read || fail 'a failed review read prints no unread review line'
ls_; [ "$(item review:41 | cut -f3)" = 'to do' ] || fail 'review:41 was closed on a read whose review call failed'
VID_REVIEW_LIMIT=1 sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed at the limit'
grep -q "^unread${TB}review${TB}" .vid/round/read || fail 'a review read at its limit prints no unread review line'
ls_; [ "$(item review:41 | cut -f3)" = 'to do' ] || fail 'review:41 was closed on a read at its limit'
rd; ls_
[ -z "$(item review:41)" ] && [ "$(item review-over:41 | cut -f3,7)" = "done${TB}no longer asks your review" ] || { grep 'review' "$B" > "$T/out" || :; fail 'a whole read without #41 did not close review:41'; }
# the owner ends review:42 while it is still asked: not added again until a whole read lacked it
I42=$(item review:42 | cut -f1); sh "$CHECKS/queue.sh" backlog set "$I42" --state done > "$T/out" 2>&1 || fail 'the owner could not end review:42'
rd; ls_; [ "$(awk -F'\t' '$2 ~ /^review(-over)?:42$/' "$B" | grep -c .)" = 1 ] && [ "$(item review:42 | cut -f3)" = done ] || { grep 'review' "$B" > "$T/out" || :; fail 'review:42, ended by the owner, was added again while still asked'; }
rm -f "$P/42/requested"; rd; ls_; [ -n "$(item review-over:42)" ] || fail 'a whole read without #42 did not mark its ended item over'
: > "$P/42/requested"; rd; ls_; [ "$(item review:42 | cut -f3)" = 'to do' ] || { grep 'review' "$B" > "$T/out" || :; fail 'a new request for #42 did not add it again'; }
# GitHub auto's read makes no review call
: > "$FAKEGH/log"; sh "$CHECKS/github.sh" round-read > "$T/out" 2>&1 || fail 'the read without --bodies failed'
! grep -q 'review-requested' "$FAKEGH/log" || fail 'the read without --bodies, GitHub auto'"'"'s, made the review call'
# the sort's rule
S=$CHECKS/../skills/vid-sort/SKILL.md
if [ -f "$S" ]; then grep -q '`review:<p>`.*\*\*My to do\*\* (`todo`)' "$S" || fail 'the vid-sort skill does not put a review: item in My to do'; fi
exit 0
