#!/bin/sh
# Purpose: selftest case — what ViD's `vid: note` says reaches the plain ticket of every job DevAgent starts after it (the testing strategy, parts K
# and M), in GitHub auto, where notes are; GitHub manual posts none, its amendment is in the body. On a ticket of the real writer (fixtures/life.sh)
# noted once it is out: the dev manager's, the test manager's and each reader's file say the notes stand in the plain ticket; with the
# note at its end, as the dev manager's file says, the test author's `later:` for the case it adds under *Not shown here* is an end, and
# is none again once a second note takes the item away; with no note, the check reads as before. Env: CHECKS.
# selftest-reads: the files devagent/agents/*.md, devagent/test-manager/SKILL.md and devagent/test-manager/cases.sh
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
D=$CHECKS/../devagent; [ -d "$D" ] || { echo 'note-plain-ticket: no devagent/ beside checks/' >&2; exit 77; }
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"; M=auto; T=$T0; : > "$T/out"
. "$CHECKS/selftest/fixtures/life.sh"
fail() { echo "note-plain-ticket: $*" >&2; cat "$T/out" "$T/werr" "$T/post" 2> /dev/null | tail -n 20 >&2; exit 1; }
tr '\n' ' ' < "$D/agents/dev-manager.md" | grep -q 'each comment that begins `vid: note\.` and stands after its last `vid: amended` comment, whole, oldest first, under a line `## What ViD said since`' || fail "the dev manager is not told to put ViD's notes in the plain ticket"
for f in builder test-author test-analyst; do tr '\n' ' ' < "$D/agents/$f.md" | grep -q "its body, part comments and ViD's notes joined" || fail "$f.md: the ticket it reads has no note"; done
grep -q "the plain ticket (its body, parts and ViD's notes, no other comment;" "$D/test-manager/SKILL.md" || fail "the test manager's grader is given no note"
lf_toy "$T0/t"; lf_ticket S02
note() { { sh "$CHECKS/github.sh" spec-export && sh "$CHECKS/github.sh" tw-sync; } > /dev/null 2>&1 || fail 'no export'; sh "$CHECKS/github.sh" tw-act note "$N" > "$T/out" 2>&1 || fail 'no note'; }
# plain: the ticket as the dev manager joins it: the body, then the notes
plain() { cat "$T/gh/issues/$N/body"; printf '\n## What ViD said since\n'; for c in $(ls "$T/gh/issues/$N/comments" | sort -n); do ! head -n 1 "$T/gh/issues/$N/comments/$c" | grep -q '^vid: note\.' || { echo; cat "$T/gh/issues/$N/comments/$c"; }; done; }
ends() { sh "$D/test-manager/cases.sh" "$1" "$T/cases.txt" > "$T/out" 2>&1 || :; grep '^ROW-001' "$T/out" || :; }
printf 'ROW-001 (1) | fails: t1\nROW-001 (2) | fails: t2\nROW-001 [1] | tried: t1\nROW-001 [2] | tried: t2\nROW-001 [3] | later: S04\n' > "$T/cases.txt"
W='ROW-001 [3]: later S04, which the ticket does not list under Not shown here'; cat "$T/gh/issues/$N/body" > "$T/p0"; [ "$(ends "$T/p0")" = "$W" ] || fail 'with no note the check reads otherwise than before'
sh "$CHECKS/plan.sh" later 'ROW-001:[3]' S04 'only the failure log sees it' > "$T/out" 2>&1 || fail 'the item was refused'; note; plain > "$T/p1"
grep -q '^- Not shown here, added: ROW-001 \[3\]' "$T/p1" || fail 'the note does not tell the item'; [ -z "$(ends "$T/p1")" ] || fail 'the part the note adds under Not shown here has no end'
rm .vid/plan/later; note; plain > "$T/p2"; grep -q '^- Not shown here, no longer there: ROW-001 \[3\]' "$T/p2" || fail 'the second note does not tell it'; [ "$(ends "$T/p2")" = "$W" ] || fail 'a part a note takes back is still one not shown here'
echo 'note-plain-ticket: ok'
