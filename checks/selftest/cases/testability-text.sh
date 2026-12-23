#!/bin/sh
# Purpose: selftest case — what the tests need from the design, in words. templates/ARCHITECTURE.md holds `## What the tests
# need` before `## Where it runs`, its eight openers in order (Starting state:, Observed at:, Faults planted in:, Time and
# outside services:, Test-only door:, Service:, Old data:, Kept by:), and no line in it beginning `|`; the comment just above the heading says it is written
# at init's architecture step, that no door is built but those listed, DevAgent's temporary set-up door apart, that starting
# state is never a design door, that the product reads the time and reaches each outside service only through the clock
# and its module, no `|` line, never a credential, and changed in the same commit as the design. vid-init's
# ARCHITECTURE.md bullet says the architecture step writes the section. DevAgent's door table holds the design door row, word
# for word, between the set-up door and the proposed production interface; vid-test-writing's ### Setup ends with the
# sentence on the doors the harness contract offers (the section's, where there is one; never a door built into the
# product); vid-skeleton's harness client bullet builds the section's doors, on by the test configuration alone, offered in
# the harness client's public surface. Env: CHECKS.
# selftest-reads: the files devagent/test-manager/SKILL.md, skills/vid-init/SKILL.md, skills/vid-skeleton/SKILL.md, skills/vid-test-writing/SKILL.md, templates/ARCHITECTURE.md — the texts it reads by name
set -eu
R=$(cd "$CHECKS/.." && pwd -P); [ -d "$R/skills" ] && [ -d "$R/devagent" ] && [ -d "$R/templates" ] || exit 77
fail() { echo "testability-text: $*" >&2; exit 1; }
TA=$R/templates/ARCHITECTURE.md; SI=$R/skills/vid-init/SKILL.md; SK=$R/skills/vid-skeleton/SKILL.md
TWS=$R/skills/vid-test-writing/SKILL.md; TM=$R/devagent/test-manager/SKILL.md
has() { printf '%s' "$2" | grep -qF -- "$3" || fail "$1 lacks: $3"; }
# TB-1: the section, before Where it runs, its openers in order, no | line
H='## What the tests need'
awk -v h="$H" '$0 == h { s = NR } $0 == "## Where it runs" { w = NR } END { exit !(s && w && s < w) }' "$TA" || fail "the template has no '$H' before '## Where it runs'"
SEC=$(awk -v h="$H" '$0 == h { on = 1; next } on && /^## / { exit } on' "$TA")
! printf '%s\n' "$SEC" | grep -q '^[[:space:]]*|' || fail "a line of the section begins with |: $(printf '%s\n' "$SEC" | grep '^[[:space:]]*|' | head -n 1)"
[ "$(printf '%s\n' "$SEC" | sed -n 's/^- \([A-Z][a-z -]*\): .*/\1/p' | paste -sd '|' -)" = 'Starting state|Observed at|Faults planted in|Time and outside services|Test-only door|Service|Old data|Kept by' ] \
  || fail "the section's openers are not the eight in order: $(printf '%s\n' "$SEC" | sed -n 's/^- \([^:]*\):.*/\1/p' | paste -sd '|' -)"
# the comment just above the heading, its lines joined
C=$(awk -v h="$H" '/^<!--/ { c = ""; on = 1 } on { c = c " " $0 } /-->/ { on = 0; last = c; e = NR } $0 == h { if (e && NR - e <= 2) print last; exit }' "$TA" | tr -s ' ')
[ -n "$C" ] || fail "no comment just above '$H'"
has comment "$C" "written at init's architecture step"
has comment "$C" "Every test-only door the tests use is listed here, and no other is built into the product, DevAgent's temporary set-up door apart"
has comment "$C" 'Starting state is never a design door'
has comment "$C" 'reads the time only through the one test clock and reaches each outside service only through its module'
has comment "$C" 'No `|` line in this section'
has comment "$C" 'NEVER a credential'
has comment "$C" 'in the same commit as the change of design it follows'
# vid-init's ARCHITECTURE.md bullet
B=$(awk '/^- \*\*ARCHITECTURE\.md\*\*/ { on = 1 } on && /^- \*\*/ && !/^- \*\*ARCHITECTURE\.md\*\*/ { exit } on' "$SI" | tr '\n' ' ' | tr -s ' ')
has 'vid-init bullet' "$B" 'The architecture step also writes `## What the tests need`'
has 'vid-init bullet' "$B" 'from the template'"'"'s five openers'
has 'vid-init bullet' "$B" 'a gap the design cannot yet close is said in words'
has 'vid-init bullet' "$B" 'develop and both GitHub modes run the same init'
# TB-3: the door table's design door, between the set-up door and the proposed production interface
DR='| Design door | A test-only door ARCHITECTURE.md'"'"'s "What the tests need" names: the test clock'"'"'s control, the setting that puts a fake in a service'"'"'s place | The spec: that section, quoted in the skeleton ticket | Built by the skeleton ticket, or, for a door added later, by the step that holds its control row; under the test switch alone; never offered on production, which its deploy-owed row proves |'
[ "$(grep -c '^| \(Measuring tool\|Set-up door\|Design door\|Proposed production interface\) |' "$TM")" = 4 ] || fail 'the door table does not hold its four rows'
[ "$(grep '^| \(Set-up door\|Design door\|Proposed production interface\) |' "$TM" | cut -d'|' -f2 | paste -sd '|' -)" = ' Set-up door | Design door | Proposed production interface ' ] || fail 'the design door is not between the set-up door and the proposed production interface'
grep -qxF -- "$DR" "$TM" || fail "the door table's design door row is not the spec's, word for word"
# vid-test-writing's ### Setup, its last sentences
ST=$(awk '/^### Setup/ { on = 1; next } on && /^#/ { exit } on' "$TWS" | tr '\n' ' ' | tr -s ' ')
has 'Setup' "$ST" 'A test moves its time and puts fakes in the place of outside services only through the doors its harness contract offers (in a project whose ARCHITECTURE.md has `## What the tests need`, the doors that section names)'
has 'Setup' "$ST" 'a test that needs a control the harness does not offer asks for it, by the route its role already has (a request to the test manager, or a question), and never builds a door into the product itself'
has 'Setup' "$ST" 'Starting state stays the fixture law'"'"'s.'
printf '%s' "$ST" | grep -qF 'One test clock drives dates, timers, queued delays and expiry alike' || fail "### Setup lost phase 4's clock sentence"
printf '%s' "$ST" | sed 's/.*One test clock drives//' | grep -qF 'only through the doors its harness contract offers' || fail "the sentence does not come after phase 4's"
# vid-skeleton's harness client bullet
HC=$(awk '/^  - \*\*the harness client\*\*/ { on = 1; print; next } on && /^  - \*\*/ { exit } on' "$SK" | tr '\n' ' ' | tr -s ' ')
[ -n "$HC" ] || fail "vid-skeleton has no harness client bullet"
has 'harness client' "$HC" 'every test-only door ARCHITECTURE.md'"'"'s `## What the tests need` names'
has 'harness client' "$HC" 'by the step that holds its control row'
has 'harness client' "$HC" 'each on by the test configuration alone'
has 'harness client' "$HC" 'offers each in the harness client'"'"'s public surface'
exit 0
