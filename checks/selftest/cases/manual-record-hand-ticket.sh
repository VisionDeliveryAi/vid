#!/bin/sh
# Purpose: selftest case — a ticket the owner posted by hand is recorded by one entry, `github.sh tw-hand record <n> <step> --words`,
# GitHub manual alone, posting nothing. On the form fixture's toy (fixtures/form.sh), the fake gh holding #N with a free-text body
# and no ticket label: the record logs `published N … step=S02 … taken-over=comments writing=… words=…`, writes the writing ViD
# would post (.vid/tw/out/issue-N.md) and the body's row ids (.vid/tw/body/issue-N, ids alone), posts nothing to the code repository,
# and next.sh changes then prints no `unread writing N` and no added or dropped row for #N. A second record of #N is refused; with S02
# on record as #N, a record of #K for S02 (no reset and no reached row) is refused, the writer holding no row for it; a closed issue, an issue
# ViD holds as an ask, a step the plan does not hold and GitHub auto are refused, nothing written. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"
fail() { echo "manual-record-hand-ticket: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
GS=$CHECKS/github.sh; R=owner/code
fm_toy "$T/toy" || fail 'the toy could not be made'
HOME=$T/home; export HOME; mkdir -p "$HOME"
stg() { printf 'stage name=replan state=%s session=hand%s at=%s\n' "$1" "$2" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/metrics-events; }
rec() { stg start ' records=29'; RC=0; sh "$GS" tw-hand record "$@" > "$T/out" 2>&1 || RC=$?; stg end ''; }
mk() { gh issue create -R $R --title "$1" --body "$2" | sed 's/.*\///'; }
quiet() { ! grep -E "^$R (issue|comment|pr )" "$FAKEGH/writes" > "$T/w" || { cp "$T/w" "$T/out"; fail "$1 posted to the code repository"; }; }
same() { cmp -s "$T/log0" .vid/tw/log || fail "$1 wrote to the log"; }
N=$(mk 'New jobs, by hand' 'The team posted this one by hand: the new jobs, each listed once.')
K=$(mk 'New jobs again' 'Another hand-posted ticket for the same step.')
C=$(mk 'A closed one' 'Closed before it was recorded.'); gh issue close "$C" -R $R > /dev/null
# the record
gh_wclear; rec "$N" S02 --words 'Yes, record that ticket as S02'
[ "$RC" = 0 ] || fail "tw-hand record $N S02 exited $RC"
quiet 'the record'
grep -qE "^published $N .*step=S02 .*taken-over=comments .*writing=[0-9a-f]+ .*words=" .vid/tw/log || { grep "^published $N " .vid/tw/log > "$T/out" || :; fail "no published line for #$N taken over from comments"; }
[ -s ".vid/tw/out/issue-$N.md" ] && grep -q '^- step: S02$' ".vid/tw/out/issue-$N.md" || fail "the writing of #$N is not recorded"
[ -f ".vid/tw/body/issue-$N" ] || fail "no kept body ids for #$N"
! grep -qv '^[A-Z][A-Z0-9]*-[0-9][0-9A-Z-]*$' ".vid/tw/body/issue-$N" || { cp ".vid/tw/body/issue-$N" "$T/out"; fail "the kept body of #$N holds more than ids"; }
sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || fail 'the round read failed'
sh "$CHECKS/next.sh" changes > "$T/out" 2>&1 || fail 'next.sh changes failed'
! grep -qE "unread.*writing.*(^|[^0-9])$N([^0-9]|\$)" "$T/out" || fail "#$N reads as unread writing"
! awk -F'\t' -v n="$N" '($1 == "added" || $1 == "dropped") && $2 == n' "$T/out" | grep -q . || fail "next.sh changes names an added or dropped row on #$N"
# refusals, nothing written
cp .vid/tw/log "$T/log0"
gh_wclear; rec "$N" S02 --words 'Yes, record it again'; [ "$RC" != 0 ] || fail 'an issue already on record was recorded twice'; quiet 'the second record'; same 'the second record'
# (refused by the writer, after the call's own export and sync lines: no published line, no writing)
gh_wclear; rec "$K" S02 --words 'Yes, record that one too'; [ "$RC" != 0 ] || fail 'a second ticket of S02 holding no row was recorded'; quiet "#$K's record"
! grep -q "^published $K " .vid/tw/log || fail "the refused record of #$K logged a published line"; cp .vid/tw/log "$T/log0"
[ ! -f ".vid/tw/out/issue-$K.md" ] || fail "the refused record of #$K wrote its writing"
rec "$C" S03 --words 'Yes, record the closed one'; [ "$RC" != 0 ] || fail 'a closed issue was recorded'; same 'the closed issue'
A=$(mk 'Run the close' 'An ask of ViD.'); printf 'asked %s close step=S01 at=2026-11-19T09:00:00Z\n' "$A" >> .vid/tw/log; cp .vid/tw/log "$T/log0"
rec "$A" S03 --words 'Yes, record the ask'; [ "$RC" != 0 ] || fail 'an issue ViD holds as an ask was recorded'; same 'the ask'; grep -q "on ViD's record already" "$T/out" || fail 'the ask is not refused as on record'
rec "$K" S99 --words 'Yes, record it'; [ "$RC" != 0 ] || fail 'a step the plan does not hold was recorded'; same 'a step not in the plan'
printf 'setup-answered key=github-mode value="auto" words="back to auto" at=2026-11-19T10:00:00Z\n' >> .vid/plan/setup
rec "$K" S03 --words 'Yes, record it'; [ "$RC" != 0 ] || fail 'a record was taken in GitHub auto'; same 'GitHub auto'
exit 0
