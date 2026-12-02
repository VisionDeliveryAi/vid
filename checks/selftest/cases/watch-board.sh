#!/bin/sh
# Purpose: selftest case — the watch board (ENGINEERS-WATCH EW-4.7). On the ticket writer's toy and the fake gh, GitHub auto: with no
# watcher: line no board and no watch label; with one, the step makes the board once, labelled watch, its body in the form line for line
# with a step: line for every plan step; a step with nothing changed edits nothing; past GitHub's body limit the oldest answered questions
# are left out first and the body stays under it. In GitHub manual the call's read makes it. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "watch-board: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; TB=$(printf '\t')
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $* failed: $RC"; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; rd step
boards() { for d in "$FAKEGH"/issues/*; do [ "$(head -n 1 "$d/body" 2>/dev/null)" = 'vid: watch board' ] && echo "${d##*/}"; done; return 0; }
[ -z "$(boards)" ] && [ ! -f "$FAKEGH/labels/watch" ] || fail 'a project with no watcher made a board or the watch label'
# the setup: each refusal writes nothing; a second one-line answer leaves exactly that line
cp .vid/tw/settings "$T/s0"; PS=$CHECKS/planner.sh
for a in 'bad_login! | devagent: alpha | modules: jobs' "$(printf 'eng | devagent: alpha | modules: jobs\neng | devagent: beta | modules: mail')" 'eng | modules: jobs' 'eng | devagent: alpha' 'eng | devagent: alpha | modules: jobs | colour: blue'; do
  ! sh "$PS" setup watcher "$a" --words 'try' > "$T/out" 2>&1 || fail "setup watcher took: $a"; cmp -s .vid/tw/settings "$T/s0" || fail "a refused watcher answer wrote: $a"; done
! sh "$PS" setup team-lead 'not a login' --words 'try' > "$T/out" 2>&1 || fail 'setup team-lead took a bad login'; cmp -s .vid/tw/settings "$T/s0" || fail 'a refused team-lead answer wrote'
sh "$PS" setup watcher "$(printf 'zed | devagent: beta | modules: mail\nyan | devagent: alpha | modules: jobs')" --words 'two' > "$T/out" 2>&1 || fail 'two watchers were refused'
sh "$PS" setup watcher 'zed | devagent: beta | modules: mail' --words 'one' > "$T/out" 2>&1 || fail 'one watcher was refused'
[ "$(grep '^watcher:' .vid/tw/settings)" = 'watcher: zed | devagent: beta | modules: mail' ] || fail "the second answer did not leave exactly its line: $(grep '^watcher:' .vid/tw/settings)"
sh "$CHECKS/planner.sh" setup watcher 'eng | devagent: alpha | modules: jobs' --words 'eng watches' > "$T/out" 2>&1 || fail 'setup watcher was refused'
rd step; grep -q '^board #[0-9]* made$' "$T/out" || fail 'the step made no board'; B=$(boards); [ "$(printf '%s\n' "$B" | grep -c .)" = 1 ] || fail "not one board: $B"
grep -qx watch "$FAKEGH/issues/$B/labels" || fail 'the board does not carry the watch label'
awk 'NR == 1 { print; next } NR <= 8 { sub(/:.*/, ":"); print }' "$FAKEGH/issues/$B/body" | paste -sd ' ' - > "$T/h"
[ "$(cat "$T/h")" = 'vid: watch board labels-prefix: mode: as-of: spec: watcher: run: counts:' ] || { cp "$FAKEGH/issues/$B/body" "$T/out"; fail "the board's head is not the form: $(cat "$T/h")"; }
grep -qx 'mode: auto' "$FAKEGH/issues/$B/body" && grep -qx 'watcher: eng | devagent: alpha | modules: jobs' "$FAKEGH/issues/$B/body" || fail 'the board lacks its mode or its watcher line'
for s in $(sh "$CHECKS/plan.sh" parse 2>/dev/null | awk -F'\t' '$1 == "step" { print $2 }'); do grep -q "^step: $s | stage [0-9]* | " "$FAKEGH/issues/$B/body" || { cp "$FAKEGH/issues/$B/body" "$T/out"; fail "the board has no step: line for $s"; }; done
grep -q '^stage: 0 | ' "$FAKEGH/issues/$B/body" && grep -q '^counts: stage ' "$FAKEGH/issues/$B/body" || fail 'the board has no stage: line or no counts'
# its records lost while the board stands: the step finds it by the watch read's GET, one board and no second made
rm -f .vid/round/board .vid/round/board-body; rd step; ! grep -q '^board #[0-9]* made$' "$T/out" || fail 'a second board was made'; [ "$(boards | grep -c .)" = 1 ] || fail "not one board after the records were lost: $(boards)"
# nothing changed: nothing edited
: > "$FAKEGH/writes"; rd step; ! grep -q '^board ' "$T/out" && ! grep -q "issue edit $B" "$FAKEGH/writes" || fail 'the board was edited with nothing changed'
# past the limit: the oldest answered questions go first
i=1; while [ "$i" -le 900 ]; do printf 'question:9:%s\tQ%s\t2026-11-01T09:00:00Z\n' "$i" $((i + 100)) >> .vid/decide/queue/ids; printf '2026-11-01T09:00:00Z\tquestion:9:%s\t-\tthe words\towner\tanswered on GitHub, question %s of the long list of the old team questions\n' "$i" "$i" >> .vid/decide/queue/answers; i=$((i + 1)); done
rd step; grep -q "^board #$B edited$" "$T/out" || fail 'the board was not edited for its new questions'
[ "$(wc -c < "$FAKEGH/issues/$B/body")" -le 65536 ] || fail "the board's body is past the limit: $(wc -c < "$FAKEGH/issues/$B/body")"
! grep -q '^question: Q101 | ' "$FAKEGH/issues/$B/body" || fail 'the oldest answered question was kept past the limit'
grep -q '^question: Q1000 | ' "$FAKEGH/issues/$B/body" || fail 'the newest answered question was left out'
! grep -q 'the words' "$FAKEGH/issues/$B/body" || fail "the board shows the owner's own words"
# GitHub manual: the call's read makes it
. "$CHECKS/selftest/fixtures/manual.sh"
mn_project "$T/m"; printf 'mode: tickets\nplan: required\nrun: waiting\n' > .vid/RUN-STATE.md
printf 'setup-answered key=github-mode value="manual" words="the toy, manual" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied
printf 'watcher: eng | devagent: the team | modules: jobs\n' >> .vid/tw/settings
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; grep -q '^board #[0-9]* made$' "$T/out" || fail 'in GitHub manual the call made no board'
B=$(boards | sort -n | tail -n 1); grep -qx 'mode: manual' "$FAKEGH/issues/$B/body" || fail 'the manual board does not say mode: manual'
# the watch read failing in GitHub manual: said, and kept out of the call's one read, so nothing reads it as a part unread
mv "$T/bin/gh" "$T/bin/gh-fake"; printf '#!/bin/sh\ncase "$*" in *"issues?labels="*) echo "HTTP 502" >&2; exit 1 ;; esac\nexec "%s" "$@"\n' "$T/bin/gh-fake" > "$T/bin/gh"; chmod +x "$T/bin/gh"
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed with the watch read failing'; grep -q '^watch unread — ' "$T/out" || fail 'a failed watch read is not said'
! grep -q "^unread${TB}watch" .vid/round/read || fail "a failed watch read is a line of the call's read"; mv "$T/bin/gh-fake" "$T/bin/gh"
exit 0
