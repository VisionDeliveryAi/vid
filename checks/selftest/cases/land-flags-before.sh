#!/bin/sh
# Purpose: selftest case — a landing is refused only on a flag its draft adds (SC-10b), never on one planner.sh check already raised
# on the recorded plan. A copy of checks/ stands for a refresh that brings a new court: its planner.sh flags every ROW row. On TW's
# toy in GitHub auto, ratified before that court, a draft that rewords ROW-005 is made, says the plan was `flagged before`, and
# lands in the owner's words, its ratification recorded; a draft that adds ROW-021 is refused on ROW-021's flag alone, none landed.
# `planner.sh reratify` without --had still refuses on any open flag. In GitHub manual (fixtures/manual.sh), where a landing checks
# no plan before the apply, the rewording drafts and lands under the same court. Env: CHECKS.
# selftest-reads: the whole tree — a copy of every script of checks/, with one court added
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "land-flags-before: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
mkdir "$T/ck"; cp "$CHECKS"/*.sh "$T/ck/"; for d in lib hooks; do [ ! -d "$CHECKS/$d" ] || cp -R "$CHECKS/$d" "$T/ck/"; done; for f in records-version lawfiles; do [ ! -f "$CHECKS/$f" ] || cp "$CHECKS/$f" "$T/ck/"; done
awk '{ print } index($0, "mv \"$T/fl0\" \"$T/flags\"") { n++; print "  awk -F\"\\t\" \047$1 ~ /^ROW-[0-9]+$/ { print \"newcourt \" $1 \" — the new court flags every row\" }\047 \"$T/rows\" >> \"$T/flags\"" } END { exit n != 1 }' "$CHECKS/planner.sh" > "$T/ck/planner.sh" || fail 'planner.sh holds no one place for the new court'
LS=$T/ck/land.sh; printf 'none\n' > "$T/rv"; ld() { RC=0; sh "$LS" "$@" > "$T/out" 2>&1 || RC=$?; }
# reword <row> <from> <to>: the row's obligation, in the working tree
reword() { sed "/^$1 /s/$2/$3/" INVENTORY.md > "$T/i"; ! cmp -s "$T/i" INVENTORY.md || fail "$1 was not reworded"; cat "$T/i" > INVENTORY.md; }
# GitHub auto
tw_toy "$T/toy" > "$T/out" 2>&1 || fail 'the toy could not be made'
sh "$CHECKS/planner.sh" check > "$T/out" 2>&1 || fail 'the toy is flagged before the new court'
! sh "$T/ck/planner.sh" check > "$T/out" 2>&1 && grep -q '^newcourt ROW-005 ' "$T/out" || fail 'the new court flags nothing'; NF=$(grep -c . "$T/out")
B=$(git rev-parse HEAD); reword ROW-005 'the job stored once' 'the job stored once and dated'
ld draft --review "$T/rv" --why 'seen: no date ; right: ROW-005 says dated ; stays: the rest'; [ "$RC" = 0 ] && grep -qx 'draft 1' "$T/out" || fail "a draft adding no flag was refused ($RC)"
grep -q "^flagged before: planner.sh check flagged the plan $NF time(s) before this draft, which refuses nothing here: newcourt " "$T/out" || fail 'the flags the plan had are not said at the draft'
ld 1 --words 'Yes, land it'; [ "$RC" = 0 ] && grep -q '^landed 1 at ' "$T/out" || fail "a landing adding no flag was refused ($RC)"
grep -q '^flagged before: ' "$T/out" || fail 'the flags the plan had are not said at the landing'
tail -n 1 .vid/plan/ratified | grep -q "base=$(printf %.12s "$B") to=$(git rev-parse --short=12 HEAD) words=Yes, land it\$" || fail "no re-ratification: $(tail -n 1 .vid/plan/ratified)"
H1=$(git rev-parse HEAD); awk '/^ROW-020 \|/ { print; print "ROW-021 | behavior | REQ-001 | (process) | n/a | A job read twice in a day is listed once with its first read time. Fails if a second read moves its time. | REQ-001 | owed: spec-only — ticket"; next } { print }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed '1d;$d' | sed 's/^\(step S02 .*rows: [^|]*RULE-005\) /\1 ROW-021 /; s/^\(needs ROW-001 .*RULE-005\) /\1 ROW-021 /' > "$T/plan"
ld draft --review "$T/rv" --why 'ROW-021 added to S02' --plan "$T/plan"; [ "$RC" = 1 ] || fail "a draft adding a flag was made ($RC)"
grep -q 'newcourt ROW-021 ' "$T/out" && ! grep -q 'newcourt ROW-0[01][0-9] ' "$T/out" || fail "the refusal does not name ROW-021's flag alone"
[ "$(git rev-parse HEAD)" = "$H1" ] && [ ! -d .vid/decide/drafts/2 ] || fail 'a refused draft was made, or landed something'; git checkout -q -- INVENTORY.md
printf '\n' >> GRADING-CHECKLIST.md; g add GRADING-CHECKLIST.md; g commit -qm 'by hand'; RC=0; sh "$T/ck/planner.sh" reratify --words 'Yes' --base "$H1" --to "$(git rev-parse HEAD)" --held GRADING-CHECKLIST.md > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] && grep -q 'reratify refused — a check flag is open: newcourt' "$T/out" || fail "reratify on its own passed with a flag open ($RC)"
# GitHub manual
T0=$T; T=$T0/m; mkdir "$T"; cp "$T0/rv" "$T/rv"; mn_project "$T/p"
N1=$(gh_issue 'Skeleton'); mn_ticket "$N1" S01 skeleton ROW-003 ROW-004 > "$T/t1"; gh_writing "$N1" "$T/t1" body 2; printf '%s S01\n' "$N1" > "$T/register"
mn_switch --applied "$AP" --words 'yes, ratify'; [ "$MN_RC" = 0 ] || { cp "$T/mo" "$T/out"; fail "the switch exited $MN_RC"; }
printf 'stage name=replan state=start session=call records=29 at=%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/metrics-events
reword ROW-007 'opens the unsubscribe page with no sign-in' 'opens the unsubscribe page at once, with no sign-in'
ld draft --review "$T/rv" --why 'seen: late ; right: ROW-007 says at once ; stays: the rest'; [ "$RC" = 0 ] || fail "GitHub manual: the draft was refused ($RC)"
ld 1 --words 'Yes, land it'; [ "$RC" = 0 ] && grep -q '^landed 1 at ' "$T/out" || fail "GitHub manual: the landing was refused ($RC)"
T=$T0; exit 0
