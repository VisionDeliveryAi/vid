#!/bin/sh
# Purpose: selftest case — a flag stands while its cause does (FP-P4 §7 step 1), checks/round.sh's alarms on the ticket writer's toy and the
# fake gh, with checks/ copied and its queue.sh wrapped so that the queue's sync names a row unreleased. Two steps while it names the row:
# one `flag` event of answer-not-released and no `flag-cleared`; the next step that does not name it: one `flag-cleared`. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "round-flag-steady: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
cp -R "$CHECKS" "$T/ck"; printf '#!/bin/sh\nrc=0; sh "%s/queue.sh" "$@" || rc=$?\n[ "${1:-}" != sync ] || [ ! -f "%s/unrel" ] || cat "%s/unrel"\nexit $rc\n' "$CHECKS" "$T" "$T" > "$T/ck/queue.sh"
tw_toy "$T/toy"; GS=$CHECKS/github.sh
rd() { RC=0; sh "$T/ck/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $1 failed ($RC)"; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=33'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
rd next; rd step
n() { grep -c "^$1 word=answer-not-released on=ROW-003 " .vid/metrics-events || true; }
echo 'unreleased ROW-003' > "$T/unrel"; rd step; grep -q '^flag answer-not-released ROW-003' "$T/out" || fail 'not raised'; rd step
[ "$(n flag)" = 1 ] && [ "$(n flag-cleared)" = 0 ] || fail "two steps naming the row: $(n flag) flag and $(n flag-cleared) flag-cleared events, not 1 and 0"
grep -qx 'answer-not-released ROW-003' .vid/decide/flags || fail 'the flag does not stand'
rm -f "$T/unrel"; rd step; [ "$(n flag)" = 1 ] && [ "$(n flag-cleared)" = 1 ] || fail "the row no longer named: $(n flag) flag and $(n flag-cleared) flag-cleared events, not 1 and 1"
exit 0
