#!/bin/sh
# Purpose: selftest case — the gate stays open on the flags a ratification let through (P9-4). A copy of checks/ stands for a refresh that
# brings a new court: its planner.sh flags ten rows, and one more once a file says so. On TW's toy in GitHub auto, ratified before that
# court, a rewording drafted and landed under a yes: `planner.sh ratified` passes, its first line as before, its second naming
# the flags `flagged before`, kept in .vid/plan/ratified-flags; the writer's gate opens. A flag added after the ratification shuts the
# gate, the refusal naming that flag and no old one. `planner.sh ratify` on its own still refuses every flag. The next landing with no
# flag on the plan removes the record. With no such record (a ratification of the release before) every flag shuts the gate, as before. Env: CHECKS.
# selftest-reads: the whole tree — a copy of every script of checks/, with one court added
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "ratified-flags-before: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
mkdir "$T/ck"; cp "$CHECKS"/*.sh "$T/ck/"; for d in lib hooks; do [ ! -d "$CHECKS/$d" ] || cp -R "$CHECKS/$d" "$T/ck/"; done; for f in records-version lawfiles; do [ ! -f "$CHECKS/$f" ] || cp "$CHECKS/$f" "$T/ck/"; done
awk '{ print } index($0, "mv \"$T/fl0\" \"$T/flags\"") { n++; print "  awk -F\"\\t\" \047$1 ~ /^ROW-00[0-9]+$/ { print \"newcourt \" $1 \" — the new court flags ten rows\" }\047 \"$T/rows\" >> \"$T/flags\"; [ ! -f .vid/late ] || echo \"latecourt ROW-011 — a flag of after the ratification\" >> \"$T/flags\"" } END { exit n != 1 }' "$CHECKS/planner.sh" > "$T/ck/planner.sh" || fail 'planner.sh holds no one place for the new court'
CK=$T/ck; printf 'none\n' > "$T/rv"; R=.vid/plan/ratified-flags
run() { RC=0; sh "$@" > "$T/out" 2>&1 || RC=$?; }
reword() { sed "/^ROW-005 /s/$1/$2/" INVENTORY.md > "$T/i"; ! cmp -s "$T/i" INVENTORY.md || fail 'ROW-005 was not reworded'; cat "$T/i" > INVENTORY.md; }
land() { run "$1/land.sh" draft --review "$T/rv" --why "seen: the old words ; right: $3 ; stays: the rest"; [ "$RC" = 0 ] || fail "draft $2 was refused ($RC)"; run "$1/land.sh" "$2" --words 'Yes, land it'; [ "$RC" = 0 ] || fail "landing $2 was refused ($RC)"; }
tw_toy "$T/toy" > "$T/out" 2>&1 || fail 'the toy could not be made'
run "$CK/planner.sh" check; [ "$RC" = 1 ] || fail 'the new court flags nothing'; NF=$(grep -c '^newcourt ' "$T/out"); [ "$NF" -gt 3 ] && [ "$NF" = "$(grep -c . "$T/out")" ] || fail 'the toy is flagged by more than the new court'
run "$CK/planner.sh" ratified; [ "$RC" = 1 ] && grep -q 'newcourt ROW-00' "$T/out" || fail "with nothing let through yet, the gate is not shut on the new court's flags ($RC)"
reword 'the job stored once' 'the job stored once and dated'; land "$CK" 1 'ROW-005 says dated'
run "$CK/planner.sh" ratified; [ "$RC" = 0 ] || fail "after the landing that let the old flags through, the gate is shut ($RC)"
sed -n 1p "$T/out" | grep -q '^planner: ratified, hash [0-9a-f]*, plan [0-9a-f]*$' || fail "the gate's first line changed"
sed -n 2p "$T/out" | grep -q "^flagged before: $NF flag(s) the ratification let through: newcourt ROW-00.* · newcourt " || fail 'the gate does not say the flags let through'
[ "$(grep -c '^newcourt ' $R)" = "$NF" ] && [ "$(grep -c . $R)" = "$NF" ] || fail 'the record is not the flags let through'
run "$CK/writer.sh" gate; [ "$RC" = 0 ] || fail "the writer's gate is shut ($RC)"
# a flag added after the ratification
: > .vid/late; run "$CK/planner.sh" ratified; [ "$RC" = 1 ] && grep -q 'latecourt ROW-011' "$T/out" && ! grep -q newcourt "$T/out" || fail "a flag added after the ratification does not shut the gate, or is not the one named ($RC)"; rm .vid/late
# ratify on its own
run "$CK/planner.sh" ratify --words 'Yes'; [ "$RC" = 1 ] && [ "$(grep -c 'a check flag is open: newcourt' "$T/out")" = "$NF" ] || fail "ratify on its own let a flag through ($RC)"
# the record gone: as a ratification of the release before
mv $R "$T/r"; run "$CK/planner.sh" ratified; [ "$RC" = 1 ] && grep -q 'newcourt ROW-00' "$T/out" || fail "with no record of flags let through the gate is open ($RC)"; mv "$T/r" $R
# a landing with no flag on the plan
reword 'and dated' 'and stamped'; land "$CHECKS" 2 'ROW-005 says stamped'; [ ! -f $R ] || fail 'a ratification with no flag left the record of the one before'
run "$CHECKS/planner.sh" ratified; [ "$RC" = 0 ] && [ "$(grep -c . "$T/out")" = 1 ] || fail "with no flag, the gate says more than its one line ($RC)"
exit 0
