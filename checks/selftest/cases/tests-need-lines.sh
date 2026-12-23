#!/bin/sh
# Purpose: selftest case — the three lines more of "What the tests need" (testing strategy, H). templates/ARCHITECTURE.md's
# section holds `Service:`, `Old data:` and `Kept by:` after its five openers, word for word, no `|` line; its comment says when each
# is written, that the fake gives every answer named and how a test lets something happen in between; vid-init names them, asks
# that no project name goes into a search and that each has a note; vid-fix lets a correction change NOTES.md; the lens's question 7
# asks both new questions and leaves a project without the lines as it was. On the writer's toy the skeleton's ticket quotes the
# three lines with the section, and with a section of the five alone it is, but for them, the same ticket, in GitHub auto and
# GitHub manual. The text half is skipped where skills/ is absent. Env: CHECKS.
# selftest-reads: the files templates/ARCHITECTURE.md, skills/vid-init/SKILL.md, skills/vid-fix/SKILL.md, skills/vid-test-inventory/passes/counterexample-lens.md — the texts it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0; export HOME="$T/home"; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "tests-need-lines: $*" >&2; cat "$T/werr" "$T/sk" 2> /dev/null | tail -n 5 >&2; exit 1; }
S1="- Service: SEAM-001 — asked, and reports by itself: a bounce ; answers: yes, no, late, odd, none: each seen ; may be missing in an answer: the message's id ; who else can write it: the operator ; waits on: nothing ; from: the provider's page"
S2='- Old data: the saved-search file — missing: its day ; damaged: a torn last line ; doubled or numbered differently: two ids ; from: a copy looked at'
S3='- Kept by: INV-001 — one key a job ; in between: a second read while the first is stored'
R=$(cd "$CHECKS/.." && pwd -P)
if [ -d "$R/skills" ] && [ -d "$R/templates" ]; then
  has() { printf '%s' "$2" | grep -qF -- "$3" || fail "$1 lacks: $3"; }; flat() { tr '\n' ' ' | tr -s ' '; }
  TA=$R/templates/ARCHITECTURE.md; SEC=$(awk '$0 == "## What the tests need" { on = 1; next } on && /^## / { exit } on' "$TA")
  for l in '- Service: <its seam row'"'"'s id> — asked, or reports by itself: … ; answers: yes, no, late, odd, none: … ; may be missing in an answer: … ; who else can write it: … ; waits on: … ; from: <the provider'"'"'s page>' \
    '- Old data: <the file or system> — missing: … ; damaged: … ; doubled or numbered differently: … ; from: <what was looked at>' '- Kept by: <T0 id> — <what in the design keeps it> ; in between: <what if something else happens between two of its steps>'; do
    printf '%s\n' "$SEC" | grep -qxF -- "$l" || fail "the template's section lacks: $l"; done
  ! printf '%s\n' "$SEC" | grep -q '^[[:space:]]*|' || fail 'a line of the section begins with |'
  C=$(awk '/^<!--/ { c = ""; on = 1 } on { c = c " " $0 } /-->/ { on = 0; last = c } $0 == "## What the tests need" { print last; exit }' "$TA" | tr -s ' ')
  for k in 'the fake can give every answer its "Service:" line names' 'how a test lets something happen in between and brings a lasting state about' 'one "Service:" line for each outside service' 'one "Old data:" line for each old system or file the product takes over' 'one "Kept by:" line for each must-never-break item' 'is said in words, as a gap'; do has 'the comment' "$C" "$k"; done
  B=$(awk '/^- \*\*ARCHITECTURE\.md\*\*/ { on = 1 } on && /^- \*\*/ && !/^- \*\*ARCHITECTURE\.md\*\*/ { exit } on' "$R/skills/vid-init/SKILL.md" | flat)
  for k in '`Service:`' '`Old data:`' '`Kept by:`' "the provider's own public description" 'no project name goes into a search' '`quirks:`' 'a note in NOTES.md'; do has 'vid-init' "$B" "$k"; done
  F=$(grep -A14 'A correction of the architecture' "$R/skills/vid-fix/SKILL.md" | flat); has "vid-fix's correction" "$F" 'NOTES.md'
  Q=$(awk '/^7\. \*\*What the design gives it\.\*\*/ { on = 1 } on && /^Then ask: / { exit } on' "$R/skills/vid-test-inventory/passes/counterexample-lens.md" | flat)
  has 'question 7' "$Q" 'each answer a `Service:` line names can be given by the fake'; has 'question 7' "$Q" 'each T0 item has its `Kept by:`'; has 'question 7' "$Q" 'With neither kind of line in the section these two are not asked'
fi
# the skeleton's ticket, the section as it was and then with the three lines
for M in auto manual; do T=$T0/$M; mkdir "$T"; tw_toy "$T/toy" > "$T/sk" 2>&1 || fail "$M: no toy"
  [ "$M" = auto ] || printf 'setup-answered key=github-mode value="manual" words="by hand" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
  cp ARCHITECTURE.md "$T/a0"
  for w in five eight; do { cat "$T/a0"; printf '\n## What the tests need\n\n- Starting state: through the pages\n- Observed at: the pages\n- Faults planted in: ingest, digest\n- Time and outside services: one clock; the mail fake\n- Test-only door: the clock\n'; [ "$w" = five ] || printf '%s\n%s\n%s\n' "$S1" "$S2" "$S3"; printf '\n## Where it ends\n\nnothing\n'; } > ARCHITECTURE.md; g commit -qam "$w"; [ "$M" = auto ] || git rev-parse HEAD > .vid/tw/applied; tw_ratify 'Yes, publish it' || fail "$M: the plan was not ratified again"
    if [ "$w" = five ]; then sh "$CHECKS/github.sh" spec-setup > "$T/sk" 2>&1 && sh "$CHECKS/github.sh" tw-sync >> "$T/sk" 2>&1 && tw_start S01 || fail "$M: S01 was not admitted"
    else sh "$CHECKS/github.sh" spec-export > "$T/sk" 2>&1 && sh "$CHECKS/github.sh" tw-sync >> "$T/sk" 2>&1 || fail "$M: no second export"; fi
    F=$(sh "$CHECKS/writer.sh" write skeleton 2> "$T/werr") || fail "$M: the skeleton's ticket was not written ($w)"; cp "$F" "$T/$w"; done
  for l in "$S1" "$S2" "$S3"; do grep -qxF -- "> $l" "$T/eight" || fail "$M: the ticket does not quote: $l"; done
  ! grep -q 'Service: \|Old data: \|Kept by: ' "$T/five" || fail "$M: a section without the lines names them"
  [ "$(sed '/^> - Service: /d; /^> - Old data: /d; /^> - Kept by: /d; /[0-9a-f]\{7\}/d; /^qhash:/d' "$T/five")" = "$(sed '/^> - Service: /d; /^> - Old data: /d; /^> - Kept by: /d; /[0-9a-f]\{7\}/d; /^qhash:/d' "$T/eight")" ] || fail "$M: the lines change more of the ticket than themselves"
  cd "$T0"; done
exit 0
