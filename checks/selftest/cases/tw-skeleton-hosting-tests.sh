#!/bin/sh
# Purpose: selftest case — the ticket check never counts the testability section's quoted lines as the hosting (writer.sh check).
# On TW's toy, its ARCHITECTURE.md given a "What the tests need" section, the skeleton ticket written: (a) `writer.sh check` passes
# it whole; (b) a copy whose hosting part quotes nothing (its quoted lines replaced by `none`), the testability section's quoted
# lines kept after it, is refused, "the stack or the hosting is missing"; (c) a copy whose stack part quotes nothing is refused
# the same way. Env: CHECKS.
# selftest-reads: its fixture alone — TW's toy, built in a scratch folder
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "tw-skeleton-hosting-tests: $*" >&2; cat "$T/out" "$T/werr" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; W=$CHECKS/writer.sh; GS=$CHECKS/github.sh
printf '\n## What the tests need\n\n- Starting state: a saved search is made through the product'"'"'s own form, the clock set first.\n- Test-only door: the clock control, on by the test switch alone, never offered on production.\n' >> ARCHITECTURE.md
g add ARCHITECTURE.md; g commit -qm 'what the tests need'; tw_ratify 'Yes, publish it' || fail 'the plan was not ratified again'
sh "$GS" spec-setup > "$T/out" 2>&1 && sh "$GS" tw-sync >> "$T/out" 2>&1 && tw_start S01 || fail 'S01 could not be started'
F=$(sh "$W" write skeleton 2> "$T/werr") || fail 'the skeleton ticket was refused'
grep -q '^What the tests need from the design' "$F" || fail 'the skeleton ticket does not quote the section'
# (a) whole: passes
sh "$W" check "$F" > "$T/out" 2>&1 || fail '(a) writer.sh check refuses the whole skeleton ticket'
# blank <part> <copy>: the ticket with that part's quoted lines (the part from its lead line to the next lead line) replaced by none
blank() { awk -v p="$1" '/^## / { sec = substr($0, 4) } sec == "The stack and hosting" && /^(The stack|The hosting|What the tests need)/ { on = (index($0, p) == 1); if (on) { print; print ""; print "none"; print ""; next } }
    on && (/^>/ || /^[ \t]*$/ || $0 == "none") { next } { on = 0; print }' "$F" > "$2"; }
# (b) the hosting quotes nothing, the testability section's lines after it
blank 'The hosting' "$T/h.md"; awk '/^The hosting, decided at init:/ { h = 1; next } h && /^What the tests need/ { exit } h && /^>/ { q = 1 } END { exit q }' "$T/h.md" || fail '(b) the copy still quotes a hosting line'
grep -q '^> - Test-only door: the clock control' "$T/h.md" || fail '(b) the copy lost the testability section'
RC=0; sh "$W" check "$T/h.md" > "$T/out" 2>&1 || RC=$?
[ "$RC" != 0 ] && grep -q 'the stack or the hosting is missing' "$T/out" || fail "(b) a skeleton ticket with no hosting passes the check ($RC)"
# (c) the stack quotes nothing
blank 'The stack' "$T/s.md"; RC=0; sh "$W" check "$T/s.md" > "$T/out" 2>&1 || RC=$?
[ "$RC" != 0 ] && grep -q 'the stack or the hosting is missing' "$T/out" || fail "(c) a skeleton ticket with no stack passes the check ($RC)"
exit 0
