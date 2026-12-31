#!/bin/sh
# Purpose: selftest case — the deferral class for evidence a named person signs off outside the tests: `owed: sign-off — <who> ·
# <record> · <gate>`, the gate `stage <N>` or `/vid deploy gate <1|2|3>`, paid by ` · signed <date>` in the same field. (1) On a
# grammar 0.9.3 toy, an unsigned sign-off reads `OWED … sign-off …`, no unclassed deferral; the summary gains `sign-off=1` after
# `deploy-owed=`, outside the parenthetical, whose form is unchanged; the par holds (legitimate); the commit passes and --strict
# waits. A gate form is as legal. (2) One with a part missing, a gate of no form, a fourth part that is no `signed <date>`, or
# on a line that is no ROW row, is an unclassed deferral (a GAP). (3) Signed, it is not owed: no OWED line, owed=0,
# sign-off=0, the par holds and --strict passes. (4) On the ticket writer's toy, a sign-off row the plan holds in no step gives
# `planner.sh check` no flag; it is classed a record whose class text names the sign-off; in a step it is flagged; the plan page
# lists it beside the rows waiting on an open question, and not among the records; the tests page lists an unsigned one, and one
# out of form or on a line that is no ROW row, under "Look here first", not tested yet, and shows a signed one signed off. (5) metrics.sh's completion
# names the signed row apart and not unfinished, as an `owed: prerequisite` row and an unsigned one are (docs/specs/FINISHED-22-SPEC.md), and stages.sh keeps each in
# its stage. (6) Where ViD's own skills and templates sit beside checks/, the class table, vid-test-inventory, vid-deploy (its
# GitHub modes too) and vid-fix name it. Env: CHECKS.
# selftest-reads: the files templates/INVENTORY.md, skills/vid-test-inventory/SKILL.md, skills/vid-deploy/SKILL.md, skills/vid-fix/SKILL.md — the texts it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "inventory-sign-off: $*" >&2; cat "$T/out" >&2 2>/dev/null || true; exit 1; }
U='owed: sign-off — the records owner · signed release form · stage 1'
mkdir -p "$T/a/tests/invariants" "$T/a/app"; cd "$T/a"
printf '```vid-placement\napp/\n```\n' > CLAUDE.md
printf '# ledger — ROW-001\n' > tests/invariants/test_a.py
inv() { { printf '# toy\n```vid-inventory\ngrammar: 0.9.3\nROW-001 | behavior | REQ-001 | n/a | n/a | a promise | REQ-001 | tests/invariants/test_a.py\n'
  for l in "$@"; do printf '%s\n' "$l"; done; printf '```\n'; } > INVENTORY.md; }
row2() { printf 'ROW-002 | behavior | REQ-001 | n/a | n/a | the release form is signed | REQ-001 | %s | origin: REQ-001' "$1"; }
I="$CHECKS/inventory.sh"
# 1. unsigned: owed, classed, counted apart; the par holds; strict waits
inv "$(row2 "$U")"
sh "$I" --report > "$T/out" 2>&1 || fail '--report exited non-zero'
grep -qxF "OWED  ROW-002 (REQ-001) — $U" "$T/out" || fail 'the unsigned sign-off does not read as OWED with its field'
grep -q 'unclassed deferral' "$T/out" && fail 'the sign-off with its three parts is an unclassed deferral'
grep -qE '^inventory: rows=2 .* owed=1 \(legitimate=0: guard-first=0 census-armed=0 probe-capture=0 golden-set=0 fixture-source=0 prerequisite=0 spec-only=0 owner-decision=0 reverted=0; other=0; seam-probes=0\) deploy-owed=0 sign-off=1 orphans=0 ' "$T/out" || fail 'the summary is not owed=1 (…) in its form with sign-off=1 after deploy-owed='
grep -qxF 'par: rows=2 materialised=1 legitimate=1 deploy-owed=0 other=0 — holds' "$T/out" || fail 'the par does not hold with the sign-off legitimate'
sh "$I" > "$T/out" 2>&1 || fail 'the commit with an unsigned sign-off was refused'
if sh "$I" --strict > "$T/out" 2>&1; then fail '--strict passed with an unsigned sign-off'; fi
inv "$(row2 'owed: sign-off — the release manager · the signed go-live form · /vid deploy gate 2')"
sh "$I" > "$T/out" 2>&1 || fail 'a sign-off at a deploy gate was refused'
sh "$I" --report 2>&1 | grep -q ' sign-off=1 ' || fail 'a sign-off at a deploy gate is not counted'
# 2. out of form: a GAP
for f in 'owed: sign-off — the records owner · stage 1' 'owed: sign-off — the records owner · the form · whenever' \
  "$U · maybe later" "$U · signed yesterday" 'owed: sign-off — the records owner · the form · /vid deploy gate 4' 'owed: sign-off'; do
  inv "$(row2 "$f")"
  if sh "$I" > "$T/out" 2>&1; then fail "a sign-off out of form passed: $f"; fi
  sh "$I" --report 2>&1 | grep -q 'GAP  ROW-002 .*unclassed deferral' || fail "a sign-off out of form is not an unclassed deferral: $f"; done
inv "hostility | HOS-001 | sign off the form | protects: ROW-001 | disable: drop the check | $U"
sh "$I" --report 2>&1 | grep -q 'GAP  HOS-001 .*unclassed deferral' || fail 'a sign-off on a line that is no ROW row is not an unclassed deferral'
# 3. signed: paid
inv "$(row2 "$U · signed 2026-12-10")"
sh "$I" --report > "$T/out" 2>&1 || fail '--report exited non-zero on a signed row'
grep -q '^OWED  ROW-002' "$T/out" && fail 'the signed sign-off is still owed'
grep -qE '^inventory: rows=2 .* owed=0 \(legitimate=0: .*; other=0; seam-probes=0\) deploy-owed=0 sign-off=0 orphans=0 ' "$T/out" || fail 'the summary after the signature is not owed=0 … sign-off=0'
grep -qxF 'par: rows=2 materialised=1 legitimate=1 deploy-owed=0 other=0 — holds' "$T/out" || fail 'the par does not hold with the signed row'
sh "$I" --strict > "$T/out" 2>&1 || fail '--strict still waits for a signed sign-off'
# 4. the planner: in no step, no flag; a record; in a step, a flag; on the page beside the open questions
. "$CHECKS/selftest/fixtures/tw-toy.sh"
tw_toy "$T/toy" > /dev/null 2>&1
S2='owed: sign-off — the feed partner · the signed data agreement · stage 1'
sed "s#| owed: fixture-source — a 10,000-job snapshot from the first feed partner, expected with the partner's sandbox |#| $S2 |#" INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
grep -q "^ROW-012 .*| $S2 |" INVENTORY.md || fail 'the toy did not take the sign-off on ROW-012'
cp .vid/RUN-STATE.md "$T/rs"; sed '/^step S02 /s/ ROW-012//; /^needs /s/ ROW-012//' "$T/rs" > .vid/RUN-STATE.md
g commit -qam 'ROW-012 signed off by a person, in no step'
RC=0; sh "$CHECKS/planner.sh" check > "$T/out" 2>&1 || RC=$?
grep -q 'ROW-012' "$T/out" && fail 'planner.sh check flags the sign-off row in no step'
[ "$RC" = 0 ] || fail "planner.sh check exited $RC"
sh "$CHECKS/planner.sh" rows > "$T/rows" 2> "$T/out" || fail 'planner.sh rows failed'
awk -F'\t' '$1 == "ROW-012" && $2 == "record" && $6 == "record" && $10 ~ /sign-off/' "$T/rows" | grep -q . || { cp "$T/rows" "$T/out"; fail 'ROW-012 is not classed a record whose class text names the sign-off'; }
sh "$CHECKS/planner.sh" page > "$T/out" 2>&1 || fail 'planner.sh page failed'
awk '/^## The rows waiting on an open question/ { on = 1; next } on && /^## Stage / { exit } on' .vid/plan/PLAN-PAGE.md > "$T/near"
grep -q '^## .*sign' "$T/near" && grep -q '^| ROW-012 |' "$T/near" || { cp .vid/plan/PLAN-PAGE.md "$T/out"; fail 'the plan page does not list the sign-off row beside the rows waiting on an open question'; }
awk '/^### The records: what is deliberately not tested/ { on = 1; next } on && /^## / { exit } on' .vid/plan/PLAN-PAGE.md | grep -q '^| ROW-012 |' && fail 'the plan page lists the sign-off row among the records'
cp "$T/rs" .vid/RUN-STATE.md
if sh "$CHECKS/planner.sh" check > "$T/out" 2>&1; then fail 'a sign-off row in a step passed the check'; fi
grep -q 'ROW-012 .*a sign-off, in step S02' "$T/out" || fail 'the check does not name the sign-off row in step S02 as a sign-off'
# the tests page: unsigned, first and not tested yet; out of form, first as an unclassed one; signed, signed off
O="| owed: fixture-source — a 10,000-job snapshot from the first feed partner, expected with the partner's sandbox |"
for f in "$S2" 'owed: sign-off — the feed partner · stage 1 · signed 2026-12-10' "$S2 · signed 2026-12-10"; do
  git show HEAD~1:INVENTORY.md | sed "s#$O#| $f |#" > INVENTORY.md
  sh "$CHECKS/pages.sh" tests > "$T/out" 2>&1 || fail "pages.sh tests failed on $f"
  awk '/^## Look here first/ { on = 1; next } on && /^## / { exit } on' .vid/pages/TESTS.md | grep -qi 'row-012' && n=1 || n=0
  case "$f" in *'signed data agreement · stage 1 · signed '*) [ "$n" = 0 ] || fail 'the tests page lists a signed sign-off first'
      grep -qF "Signed off: ${f#owed: }" .vid/pages/TESTS.md || fail 'the tests page does not show the signed row signed off' ;;
    *) [ "$n" = 1 ] || fail "the tests page does not list ROW-012 first: $f"
      grep -qF "Not tested yet: ${f#owed: }" .vid/pages/TESTS.md || fail "the tests page does not show ROW-012 not tested yet: $f" ;; esac; done
git show HEAD~1:INVENTORY.md | awk -v l="hostility | HOS-091 | sign off the form | protects: ROW-012 | disable: drop the check | $S2 · signed 2026-12-10" '{ print } /^ROW-012 / { print l }' > INVENTORY.md
grep -q '^hostility | HOS-091 ' INVENTORY.md || fail 'the toy did not take the hostility line'
sh "$CHECKS/pages.sh" tests > "$T/out" 2>&1 || fail 'pages.sh tests failed on a hostility line'
awk '/^## Look here first/ { on = 1; next } on && /^## / { exit } on' .vid/pages/TESTS.md | grep -qi 'hos-091' || fail 'the tests page does not list first a sign-off on a hostility line'
grep -q 'Signed off: ' .vid/pages/TESTS.md && fail 'the tests page shows a sign-off on a hostility line signed off'
git checkout -q INVENTORY.md
# 5. the other readers: signed it is paid, unsigned it is owed
. "$CHECKS/selftest/fixtures/stages.sh"
st_close_repo "$T/st" > /dev/null 2>&1; cd "$T/st"; st_rcpt; st_keep ROW-001 ROW-002 ROW-003 ROW-004 ROW-005 ROW-006 RULE-001 HOS-001 HOS-002
cp INVENTORY.md "$T/st.inv"
for f in 'owed: prerequisite — a capture; paid at slice 2' 'owed: sign-off — the records owner · signed release form · stage 2 · signed 2026-12-10'; do
  sed "/^ROW-004 |/ s#| tests/invariants/test_d.py | proved-red: [0-9a-f]*#| $f#" "$T/st.inv" > INVENTORY.md
  grep -q "^ROW-004 .*| $f\$" INVENTORY.md || fail "the stage toy did not take $f"
  sh checks/metrics.sh completion 2>&1 | grep -E '^closure (unfinished-implementation|signed)' > "$T/c.$(printf %s "$f" | cut -c7-10)" || true
  sh checks/stages.sh scope --upto 2 > "$T/s" 2>&1 || fail "stages.sh scope failed on $f"; grep -qx 'ROW-004' "$T/s" || fail "stages.sh lost ROW-004 with $f"; done
grep -qx 'closure unfinished-implementation n=1 ROW-004' "$T/c.prer" || { cp "$T/c.prer" "$T/out"; fail 'the prerequisite row is not the one unfinished row'; }
printf 'closure unfinished-implementation n=0\nclosure signed n=1 ROW-004\n' | cmp -s - "$T/c.sign" || { cat "$T/c.sign" > "$T/out"; fail 'metrics.sh does not name the signed sign-off row apart, or calls it unfinished'; }
# 6. the texts
R="$CHECKS/.."
if [ -f "$R/templates/INVENTORY.md" ] && [ -d "$R/skills" ]; then
  grep -q '^  | `sign-off` |' "$R/templates/INVENTORY.md" || fail 'the class table has no sign-off row'
  tr '\n' ' ' < "$R/templates/INVENTORY.md" | tr -s ' ' | grep -qF '· signed <date>' || fail 'the template does not say the payment is · signed <date>'
  grep -qF '`sign-off`' "$R/skills/vid-test-inventory/SKILL.md" || fail 'vid-test-inventory does not name the sign-off class'
  tr '\n' ' ' < "$R/skills/vid-deploy/SKILL.md" | tr -s ' ' | grep -qiE 'unpaid sign-offs[^.]*and stop' || fail "vid-deploy does not list a gate's unpaid sign-offs and stop"
  awk '/^## In the GitHub modes/ { on = 1; next } on && /^## / { exit } on' "$R/skills/vid-deploy/SKILL.md" | tr '\n' ' ' | tr -s ' ' | grep -qiE 'unpaid sign-offs[^.]*and stop' || fail "vid-deploy's GitHub modes do not list the unpaid sign-offs and stop"
  grep -qiF 'a sign-off received' "$R/skills/vid-fix/SKILL.md" || fail 'vid-fix does not name a sign-off received as a correction'
fi
exit 0
