#!/bin/sh
# Purpose: selftest case — ViD's hooks leave the design conversation alone. Needs the plugin's hooks/ beside checks/.
# In the reread fixture's live run (RUN-STATE says `run: active`), a session whose id .vid/design/conversation lists
# (`session <id>`, the line `checks/design-work.sh conversation` writes) gets, compacted or resumed, no re-entry page,
# no re-read debt and no shown marker; a debt already standing for it refuses none of its tools; while another
# session (S1, and D10, whose id only starts the same) still gets the page and the debt, and is still refused until
# it has read. Env: CHECKS.
set -eu
[ -f "$CHECKS/../hooks/stop-failure.sh" ] || { echo 'needs hooks/stop-failure.sh'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cd "$T"; CASE=design-hooks
. "$CHECKS/selftest/fixtures/reread-lib.sh"
mkdir -p "$H/.vid/design"; printf 'session D1\n' > "$H/.vid/design/conversation"
for s in compact resume; do
  page "$s" D1; [ ! -s "$T/page.out" ] || fail "the design conversation, $s, got the re-entry page"
done
[ ! -f "$H/.vid/reread-owed.D1" ] || fail 'the design conversation, compacted, owes a re-read'
[ ! -f "$H/.vid/reentry-shown.D1" ] || fail 'the design conversation, resumed, got a shown marker'
# a debt standing for it (armed before its line was written) refuses nothing
printf 'since 2026-12-05T10:00:00Z\nfile %s\n' "$DV" > "$H/.vid/reread-owed.D1"
pre Bash D1; allowed 'the design conversation with a debt standing'
pre Write D1; allowed 'the design conversation with a debt standing, a Write'
# another session: the page, the debt and the refusal, as before
page compact S1; grep -q '^ViD re-entry' "$T/page.out" || fail 'another session, compacted, got no page'
[ -f "$H/.vid/reread-owed.S1" ] || fail 'another session, compacted, owes no re-read'
pre Bash S1; denied 'another session with its debt'
page resume S2; grep -q '^ViD re-entry' "$T/page.out" || fail 'another session, resumed, got no page'
page compact D10; grep -q '^ViD re-entry' "$T/page.out" && [ -f "$H/.vid/reread-owed.D10" ] || fail 'a session whose id only starts as the listed one was left alone'
pre Bash D10; denied 'a session whose id only starts as the listed one'
exit 0
