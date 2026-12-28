#!/bin/sh
# Purpose: selftest case — what the page says is what the spec says (INIT-PHASES R3, R15): every requirement in force, its rule, its failure and its table, equals `prd.sh --effective`,
# signs that a browser reads as markup included; the numbers of the stages and the tests equal `stages.sh counts` and `table`, the views the design brief, the open questions
# `prd.sh --report`; an answer passed on for the person is never `you`. After the init the page shows HEAD, not the folder; in a running init the folder. Nothing
# outside .vid/pages/overview/ changes. A name, a number or a letter planted wrong is caught by the same comparison. Env: CHECKS.
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "overview-facts: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/overview-toy.sh"
ov_toy "$T/toy"; snap() { find . -type f ! -path './.vid/pages/overview/*' ! -name index | LC_ALL=C sort | while IFS= read -r f; do printf '%s %s\n' "$(cksum < "$f")" "$f"; done; }; snap > "$T/s0"
ov page; [ "$RC" = 0 ] && [ ! -s "$T/err" ] || fail "the page (exit $RC)"; snap | cmp -s - "$T/s0" || fail 'the call changed another file'; ov_flat || fail 'the data'
# same: the words of each requirement, as prd.sh --effective has them
same() { sh "$CHECKS/prd.sh" --effective PRD.md | awk -F' [|] ' '/^(REQ|INV)-/ { id = $1; sub(/ AMENDED/, "", id); print id "\trule\t" $4; for (i = 5; i <= NF; i++) { if ($i ~ /^fail-if: /) print id "\tfail\t" substr($i, 10); if ($i ~ /^table: /) print id "\ttable\t" substr($i, 8) } }' | sort > "$T/want"
  awk '/^parts\.0\.req\./ { l = substr($0, 13); x = index(l, "."); id = substr(l, 1, x - 1); l = substr(l, x + 1); x = index(l, "="); k = substr(l, 1, x - 1); if (k != "plain") print id "\t" k "\t" substr(l, x + 1) }' "$T/flat" | sort > "$T/got"; cmp -s "$T/want" "$T/got"; }
same && [ "$(wc -l < "$T/want")" -ge 12 ] || { diff "$T/want" "$T/got" >&2 || :; fail 'the words differ'; }
cp "$T/flat" "$T/keep"; sed 's/up to three tags/up to four tags/' "$T/keep" > "$T/flat"; ! same || fail 'a planted word is not seen'; cp "$T/keep" "$T/flat"
( cp -R . "$T/count"; cd "$T/count"; rm -rf .git; sh "$CHECKS/stages.sh" counts | grep "^stage " > "$T/c" ); n=0; t=0; while read -r _s k a _r c b _x; do i=$n; n=$((n + 1)); t=$((t + ${b#*=})); [ "$(ov_get parts.0.stages.$i.n) $(ov_get parts.0.stages.$i.requirements) $(ov_get parts.0.stages.$i.tests) $(ov_get parts.0.stages.$i.journeys)" = "$k ${a#*=} ${b#*=} ${c#*=}" ] || fail "stage $k's numbers"; done < "$T/c"
[ "$n" = 2 ] && [ "$(ov_get parts.0.tests.total)" = "$t" ] && [ "$t" = "$(grep -cE '^(ROW-|rule|hostility)' INVENTORY.md | awk '{ print $1 - 1 }')" ] || fail "the tests: $(ov_get parts.0.tests.total), not $t (REQ-005's row is later)"
[ "$(ov_get parts.0.screens)" = 2 ] || fail 'the views'
[ "$(ov_get parts.0.stages.0.can)" = 'You write and find your notes.' ] || fail 'the stage card'
# whose answer: A-001 the person's, A-003 passed on for them
[ "$(ov_get parts.0.decisions.0.answers.0.by) $(ov_get parts.0.decisions.1.answers.0.by)" = 'you for' ] || fail 'a delegated answer is the person'"'"'s'
awk -F= '/^parts\.0\.(decisions|versions)\..*\.id=A-003$/ { sub(/\.id$/, "", $1); print $1 }' "$T/flat" | while read -r p; do [ "$(ov_get "$p.by")" = for ] || exit 1; done || fail 'A-003 stands as the person'"'"'s somewhere'
# after the init: HEAD; while it runs: the folder
sed 's/for good/for ever/' PRD.md > "$T/n"; cp "$T/n" PRD.md; ov page; ov_flat || fail 'the data'; [ "$(ov_get made.from) $(ov_get parts.0.req.REQ-006.rule)" = 'HEAD a person deletes a note for good' ] || fail 'the page shows what was not approved'
printf 'stage name=init state=start at=2026-04-01T00:00:00Z\n' > .vid/metrics-events; ov page; ov_flat || fail 'the data'; [ "$(ov_get made.from) $(ov_get parts.0.req.REQ-006.rule)" = 'working tree a person deletes a note for ever' ] || fail 'a running init does not show the folder'
printf 'stage name=init state=end at=2026-04-02T00:00:00Z\n' >> .vid/metrics-events; ov page; ov_flat || fail 'the data'; [ "$(ov_get made.from)" = HEAD ] || fail 'an ended init shows the folder'
# the stages' texts as the page draws them (INIT-LOOK-FIXES L9, L12, L13): what stage 0's card says, a capital at the start, no brackets that hold only ViD's own ids
ov_toy "$T/said"; at() { ov_draw "$1"; grep -qF "$2" "$T/html" || fail "$1: the page does not say: $2"; }; not() { ! grep -qF "$1" "$T/html" || fail "$2"; }
sed -e 's/^STAGE-1 | the basics/STAGE-0 | The trial | technical\nrow: ROW-001 -> STAGE-0\n&/' STAGES.md | awk '{ gsub(/\\n/, "\n"); print }' > "$T/n"; cat "$T/n" > STAGES.md
printf '\n## Stage 0 — The trial (technical)\n\n- **The thin journey:** somebody signs in and\n  reads a note back.\n- **Setting staging up still needs from you:** two accounts.\n- **Effort (an estimate):** M\n' >> STAGES.md; g commit -qam 'a stage 0'; ov page; ov_flat || fail 'the data'
if [ -n "$JS" ]; then at stages/before 'omebody signs in and reads a note back.'; at stages/before 'wo accounts.'; at stages/0 'You write and find your notes.'; not 'omebody signs in' "stage 0's words stand in stage 1"
  sed 's/^- \*\*Outcome:\*\* You write/- **Outcome:** you write/; s/^- \*\*Demo:.*/&\\n- **Out:** sharing.\\n- **Why this order:** nothing may be lost. It is tried in stage 2 (D-048), with the rest (REQ-004, A-015; OQ-2). Nobody is ill (COVID-19). The list stays (as D-048 has it).\\n- **Prerequisites:** an account./' STAGES.md | awk '{ gsub(/\\n/, "\n"); print }' > "$T/n"; cat "$T/n" > STAGES.md; g commit -qam 'small letters'; ov page
  at stages/before 'Somebody signs in'; at stages/before 'Two accounts.'; at stages 'You write and find your notes.'; at stages/0 'You write and find your notes.'; at stages/0 'Sharing.'; at stages/0 'An account.'
  at stages/0 'Nothing may be lost. It is tried in stage 2, with the rest. Nobody is ill (COVID-19). The list stays (as D-048 has it).'; fi
# the last full reading (INIT-LOOK-FIXES L2). The toy's PRD.md is a tidied one, its first appends in the earlier file; the versions 2 to 5 end with the two fixes of 12 March (the first described nowhere)
ov_toy "$T/read"
rd() { ov page; ov_flat || fail 'the data'; echo "$(ov_get parts.0.sure.read.date) $(ov_get parts.0.sure.read.found) $(ov_get parts.0.sure.read.after) $(ov_get parts.0.sure.read.day)"; }
told() { [ -z "$JS" ] || { ov_draw summary/state; grep -qF "$2" "$T/html" || fail "$1: the page does not say: $2"; [ -z "${3:-}" ] || ! grep -qF "$3" "$T/html" || fail "$1: the page says: $3"; }; }
note() { awk -v n="$1" '/^## Ratifications/ { while ((getline l < n) > 0) print l; print "" } { print }' PRD.md > "$T/n"; cat "$T/n" > PRD.md; }
printf '\n## Findings\n\n### 2026-03-12 — final review\n\nreview: final, round 2, 6 findings, read: PRD.md\n' > "$T/f1"; note "$T/f1"
printf '\n### 2026-03-12 (the final review)\n\nreview: final, round 2, 0 findings, see 2026-03-12 — final review\n' >> PRD.md; g commit -qam r1
R1=$(rd); [ "$R1" = '2026-03-12 6 4 ' ] || fail "a reading that an append names: $R1"; told 'named by an append' '12 March, at version 4. It had 6 findings.' 'on that day or since'
printf '\n### 2026-03-12 — final review after the cut\n\nreview: final, round 1, 3 findings, read: PRD.md STAGES.md\n' > "$T/f2"; note "$T/f2"; g commit -qam r2
R2=$(rd); [ "$R2" = '2026-03-12 3 2 1' ] || fail "a later reading on the same day, named by no append, is passed over, or covers more than the days before: $R2"
told 'a day is all that is known' '2 requirements changed on that day or since' 'changed after that reading'; [ -z "$JS" ] || { ov_draw summary; grep -qF 'Read in full on 12 March. Two requirements changed on that day or since.' "$T/html" || fail 'the summary does not say what the day alone tells'; }
printf '\n### 2026-03-14 — promise against mechanism, run 1\n\nreview: final, round 1, 0 findings, read: PRD.md\n' > "$T/f3"; note "$T/f3"; g commit -qam r3; [ "$(rd)" = "$R2" ] || fail "a door's run with one question is taken for the full reading: $(rd)"
# none so named: the last that an append names, as before
sed 's/— final review/— whole review/' PRD.md > "$T/n"; cat "$T/n" > PRD.md; g commit -qam r4; [ "$(rd)" = "$R1" ] || fail "without a final review: $(rd)"
# stages that do not fit the requirements: no number at all, and it is said, never `one stage`
ov_toy "$T/un"; sed 's/^FEAT-03 | G2 | sharing$/&\nFEAT-04 | G2 | printing/' PRD.md | awk '{ gsub(/\\n/, "\n"); print }' > "$T/n"; cp "$T/n" PRD.md; printf '\n### 2026-04-03 (x)\n\n```vid-prd\nREQ-010 | functional | T1 | a person prints | fail-if: x | plain: You print. | serves: notes | phase: pilot | feature: FEAT-04\n```\n' >> PRD.md; g commit -qam x; ov page; ov_flat || fail 'the data'
[ "$(ov_get parts.0.unread) $(ov_get parts.0.stages)" = '1 []' ] && [ -z "$(ov_get parts.0.tests.total)" ] || fail 'stages that cannot be counted are shown as counted'
# the open questions, on a PRD of the full form: as many as prd.sh --report counts, and those by their words
mkdir -p "$T/full/.vid"; cd "$T/full"; git init -q; ov_files; cp "$CHECKS/selftest/fixtures/prd-094-good.md" PRD.md; printf '# x\n\n## product\nname: Jobs\nline: One mail a day.\n' > OVERVIEW.md; g add PRD.md OVERVIEW.md; g commit -qm full
ov page; ov_flat || fail 'the data'; n=$(sh "$CHECKS/prd.sh" --report PRD.md 2>/dev/null | sed -n 's/.* open-OQs=\([0-9]*\).*/\1/p' | head -n 1)
[ "$n" = 2 ] && [ "$(grep -c '^parts\.0\.sure\.open\.' "$T/flat")" = 2 ] && [ "$(ov_get parts.0.sure.open.1)" = "May a feed source or any third party ever receive a subscriber's address?" ] || fail "the open questions: $n"
exit 0
