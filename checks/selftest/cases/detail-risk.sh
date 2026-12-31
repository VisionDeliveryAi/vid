#!/bin/sh
# Purpose: selftest case — a serious risk is accepted by the owner alone, one at a time (docs/specs/SPEC-DETAIL-SPEC.md, R9 to R11). Under PRD.md's `detail:`
# `inventory.sh notes` lets a serious line go without a test with `risk accepted A-NNN (test | protection | both)`, and names it when the answer is a draft, was
# given under a delegation, does not name the line in its Q: or names another too, serves two lines, or withdraws two failures; a known limit (the row's
# own field, or PLAN.md's class line, for the row or that failure or case) is no test of a serious line, and one superseded needs the owner's own answer. `notes --risks` and
# prd.sh --pause show each one, with the counts of what has no words and what is left out, and the answers given under a delegation. Without detail: nothing
# of it is read. The texts, each asked for by name: how the question is put, what is no answer, the law, the last pass's four things, the final review. Env: CHECKS.
# selftest-reads: the files checks/selftest/fixtures/prd-094-good.md, skills/vid-criteria/SKILL.md, skills/vid-create-prd/SKILL.md, skills/vid-create-prd/passes/final-review.md, skills/vid-test-inventory/SKILL.md, skills/vid-fix/SKILL.md, skills/vid-add/SKILL.md, skills/vid-develop/SKILL.md — the fixture and the texts it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; export HOME="$T/home"; mkdir -p "$HOME" "$T/p"; cd "$T/p"; git init -q .
fail() { echo "detail-risk: $*" >&2; grep -E '^(GAP|NOTE)|risk' "$T/out" >&2 2> /dev/null | head -n 5; exit 1; }
# prd <detail line> <the fields of A-031 after its date> [<arms of an amendment>]
prd() { printf '# PRD\ngrammar: 0.26.11.1.2\n%s\n## Items\n\n```vid-prd\nREQ-012 | functional | T1 | mail | fail-if: (1) sent twice; (2) lost\n%s```\n\n```vid-prd-answers\nA-031 | %s\n```\n' "$1" "${3:-}" "$2" > PRD.md; }
printf '# Inventory\n\n```vid-inventory\nROW-012 | behavior | send | user | n/a | one mail. Fails if (1) it goes twice; (2) it is lost | REQ-012 | tests/test_a.py | cases: [1] at once; [2] after a stop\n```\n' > INVENTORY.md
nt() { RC=0; sh "$CHECKS/inventory.sh" notes "$@" > "$T/out" 2>&1 || RC=$?; }
L='N-1 | REQ-012 | the machine stops while sending -> one mail | score: serious/annoying, 2 a year | end: REQ-012'
D='detail: normal
'; OK='human | 2026-12-25 | Q: may a mail go twice when the machine stops, untested (N-1)? | A: yes, we live with it'
good() { nt; [ "$RC" = 0 ] || fail "refused: $1"; }
bad() { nt; [ "$RC" = 1 ] && grep -qF "GAP  N-1 (REQ-012) — $1" "$T/out" || fail "passes: $1"; }
prd "$D" "$OK"; echo "$L" > NOTES.md; bad 'no end is a test, and its mode asks for one: it is serious'
echo "$L, risk accepted A-031 (test)" > NOTES.md; good "a risk the owner accepted alone"
echo "${L% end: *} end: none: left out, the owner lives with it, risk accepted A-031 (both)" > NOTES.md; good 'the same beside none: left out'
echo "$L, risk accepted A-031 (protection)" > NOTES.md; bad 'no end is a test'
echo "$L, risk accepted A-031" > NOTES.md; bad 'risk accepted: risk accepted A-<n> (test | protection | both)'
echo "$L, risk accepted A-032 (test)" > NOTES.md; bad 'risk accepted A-032: it is no answer of PRD.md'
echo "$L, risk accepted A-031 (test)" > NOTES.md
prd "$D" "$OK | delegated: yes"; bad 'risk accepted A-031: it was given under a delegation'
prd "$D" "$(echo "$OK" | sed 's/^human/model_proposed/')"; bad "risk accepted A-031: it is model_proposed, not the owner's"
prd "$D" "$(echo "$OK" | sed 's/ (N-1)//')"; bad 'risk accepted A-031: its Q: does not name N-1'
prd "$D" "$(echo "$OK" | sed 's/(N-1)/(N-1, N-2)/')"; bad 'risk accepted A-031: its Q: names another line too'
prd "$D" "$OK" 'REQ-012 AMENDED | functional | T1 | mail | fail-if: (1) late | arms: 1 withdrawn A-031, 2 withdrawn A-031
'; bad 'risk accepted A-031: the same answer withdraws 2 failures'
prd "$D" "$OK"; echo "$L, risk accepted A-031 (test)" | sed 'p; s/N-1/N-2/' > NOTES.md; nt; [ "$RC" = 1 ] && grep -qF 'GAP  N-2 (REQ-012) — risk accepted A-031: another line rests on the same answer' "$T/out" || fail 'one answer accepts two risks'
echo "$L, risk accepted A-031 (test)" | sed 's/serious/small/' > NOTES.md; nt; grep -q 'NOTE  N-1 (REQ-012) — it is not serious' "$T/out" || fail 'an acceptance of what is not serious goes unnamed'
# a known limit, and a decision replaced
echo "$L, ROW-012 [2]" > NOTES.md; good 'a test'
for x in A-031 'A-031 [2]'; do printf 'ROW-012 | limit: %s\n' "$x" > PLAN.md; bad 'its row is a known limit'; done
printf 'ROW-012 | limit: A-031 [1]\n' > PLAN.md; good 'a limit on another case'; rm PLAN.md
sed -i.b 's/after a stop$/after a stop | limit: A-031/' INVENTORY.md; bad 'its row is a known limit'; echo "$L, ROW-012 [2], risk accepted A-031 (test)" > NOTES.md; good 'a limit with its acceptance'
echo "$L, ROW-012 [2]" | sed 's/serious/small/' > NOTES.md; good 'a limit on a case that is not serious'; mv INVENTORY.md.b INVENTORY.md
echo "${L% end: *} end: none: superseded by A-031" > NOTES.md; good 'a line the owner replaced'; prd "$D" "$OK | delegated: yes"; bad 'none: superseded by A-031, which was given under a delegation'
for x in 'moved: STAGE-2 A-003 | limit: A-031 [2]' 'limit: A-031 [2]'; do printf 'ROW-012 | %s\n' "$x" > PLAN.md; prd "$D" "$OK"; for e in 'ROW-012 [2]' 'ROW-012 (1) [2]'; do echo "$L, $e" > NOTES.md; bad 'its row is a known limit'; done; done
printf 'ROW-012 | limit: A-031 (1)\n' > PLAN.md; bad 'its row is a known limit'; printf 'ROW-012 | limit: A-031 [2]\n' > PLAN.md
for e in 'ROW-012 [2], ROW-012 [1]' 'ROW-012 [1], ROW-012 [2]'; do echo "$L, $e" > NOTES.md; good "a limit beside a real test: $e"; done; rm PLAN.md
# one answer that withdraws two failures, or accepts one risk, replaces no other serious line; one that withdraws one is shown among the risks
W2='REQ-012 AMENDED | functional | T1 | mail | fail-if: (1) late | arms: 1 withdrawn A-031, 2 withdrawn A-031
'; prd "$D" "$OK" "$W2"; echo "${L% end: *} end: none: superseded by A-031" > NOTES.md; bad 'none: superseded by A-031, which withdraws a failure'; echo "${L% end: *} end: none: superseded by A-031, risk accepted A-031 (both)" > NOTES.md; bad 'risk accepted A-031: the same answer withdraws 2 failures'
prd "$D" "$OK" "$(echo "$W2" | sed 's/2 withdrawn A-031/2 retained/')
"; good 'one failure withdrawn by its own answer'; nt --risks; grep -q '| A-031 (both)$' "$T/out" || fail 'a serious failure withdrawn is not among the risks'
echo "$L" | sed 's/N-1/N-2/; s/ end: .*/ end: none: superseded by A-031/' >> NOTES.md; nt; [ "$RC" = 1 ] && grep -qF 'GAP  N-2 (REQ-012) — none: superseded by A-031' "$T/out" || fail 'one withdrawing answer settles two serious lines'
prd "$D" "$OK"; { echo "$L, risk accepted A-031 (test)"; echo "${L% end: *} end: none: superseded by A-031" | sed 's/N-1/N-2/'; } > NOTES.md; nt; [ "$RC" = 1 ] && grep -q 'one answer never settles two risks' "$T/out" || fail 'one answer accepts a risk and replaces another serious line'
sed '1!G;h;$!d' NOTES.md > x; mv x NOTES.md; nt; [ "$RC" = 1 ] && grep -q 'one answer never settles two risks' "$T/out" || fail 'the same, the other line first'
# an answer outside the ledger is none; an accepted risk is not what the spec leaves out; a requirement with no row at all, once the inventory is finished
echo "$L, risk accepted A-031 (test)" > NOTES.md; sed 's/^A-031 | /A-030 | /' PRD.md > x; printf '<!--\nA-031 | %s\n-->\n' "$OK" >> x; mv x PRD.md; bad 'risk accepted A-031: it is no answer of PRD.md'
prd "$D" "$OK"; echo "${L% end: *} end: none: left out, the owner lives with it, risk accepted A-031 (test)" > NOTES.md; nt --left-out; [ ! -s "$T/out" ] || fail 'an accepted risk is handed to a grader as left out'
echo "$L" | sed 's/REQ-012/REQ-013/g' > NOTES.md; sed 's/^REQ-012 .*/&\
REQ-013 | functional | T1 | feed | fail-if: (1) empty/' PRD.md > x; mv x PRD.md; nt; [ "$RC" = 0 ] || fail 'a requirement whose tests are still to be written is asked for them'
nt --whole; [ "$RC" = 1 ] && grep -qF 'GAP  N-1 (REQ-013) — no end is a test' "$T/out" || fail 'a requirement with no test at all passes the last pass'; sed 's/end: .*/end: owed/' NOTES.md > x; nt; [ "$RC" = 0 ] || fail 'an owed line before the inventory'; mv NOTES.md y; mv x NOTES.md; nt --whole; [ "$RC" = 1 ] || fail 'an owed line passes the last pass'; mv y NOTES.md
sed '/^REQ-013/s/$/ | phase: later/' PRD.md > x; mv x PRD.md; nt --whole; [ "$RC" = 0 ] || fail 'a later requirement is asked for its tests'
# without detail: none of it is read
prd '' "$OK | delegated: yes"; echo "${L% end: *} end: ROW-012 [2]" > NOTES.md; good 'an old project'; nt --risks; [ ! -s "$T/out" ] || fail 'an old project has accepted risks'
prd "$D" "$OK"; echo "$L, risk accepted A-031 (test)" > NOTES.md; nt --risks; [ "$(cat "$T/out")" = 'N-1 | REQ-012 | the machine stops while sending -> one mail | A-031 (test)' ] || fail 'the reading of the risks'
# the pause
mkdir "$T/q"; cd "$T/q"; git init -q .; awk '/^A-[0-9]+ \| human/ && !d { print $0 " | delegated: yes"; d = 1; next } { print }' "$CHECKS/selftest/fixtures/prd-094-good.md" > PRD.md
q() { sh "$CHECKS/prd.sh" PRD.md --pause > "$T/out" 2>&1 || :; }
printf '%s, risk accepted A-031 (test)\nN-2 | REQ-002 | a rare thing -> nothing | score: small/small | end: none: left out, rare\n' "$L" | sed 's/REQ-012/REQ-001/g' > NOTES.md
q; ! grep -q '^the list:\|^serious risks\|^answers under' "$T/out" || fail 'without detail: the pause counts a list'
awk 'NR <= 3 && /^grammar: / { print; print "detail: normal"; next } { print }' PRD.md > x; mv x PRD.md; q
grep -qx 'the list: 2 lines, 1 cases without words, 1 left out' "$T/out" || fail 'the pause does not count the list'; grep -qx 'serious risks the owner accepted: 1' "$T/out" && grep -q '^  N-1 | REQ-001 | the machine stops' "$T/out" || fail 'the pause does not show the risk accepted'
grep -qx "answers under the owner's delegation: 1" "$T/out" && grep -q '^  A-[0-9]* | A: ' "$T/out" || fail 'the pause does not show the delegated answer'
# consolidation keeps the question of an accepted risk, as every other
A=$(sed -n 's/^\(A-[0-9]*\) | human .*| *Q: .*/\1/p' PRD.md | sed -n 2p); [ -n "$A" ] || fail 'the fixture has no second answer with its question'; sed "/^$A |/s/Q: /Q: (N-1) /" PRD.md > x; mv x PRD.md; sed -i.b "s/A-031/$A/" NOTES.md
cp "$CHECKS/prd-consolidate.sh" ./c.sh; sh "$CHECKS/prd-consolidate.sh" PRD.md > "$T/out" 2>&1 || fail 'the consolidation fails'; [ "$(grep -c '^A-[0-9]* | .*| Q: ' PRD.md)" = "$(grep -c '^A-[0-9]* | ' PRD.md)" ] && grep -q "^$A | .*Q: (N-1) " PRD.md || fail 'the question of the accepted risk is gone, or another'
sh "$CHECKS/prd-consolidate.sh" PRD.md > "$T/out" 2>&1 || fail 'the second consolidation fails'; grep -q 'history=none' "$T/out" || fail 'a kept question is archived again'
# the pause's page: the risk, the delegated answer and the counts, at pause 2 and at pause 3
mkdir "$T/f"; cd "$T/f"; . "$CHECKS/selftest/fixtures/face.sh"; awk '/^grammar: / && !g { print; print "detail: normal"; g = 1; next } /^A-[0-9]+ \| human/ && d < 2 { print $0 " | delegated: yes"; d++; next } { print }' PRD.md > x; mv x PRD.md
printf '%s, risk accepted A-031 (test)\nN-3 | REQ-001 | another -> one mail | score: serious/serious | end: REQ-001, risk accepted A-032 (test)\nN-2 | REQ-002 | a rare thing -> nothing | score: small/small | end: none: left out, rare\n' "$L" | sed 's/REQ-012/REQ-001/g' > NOTES.md
for p in 'pause-2 sensitive' 'pause-3 decisions'; do s=${p#* }; p=${p% *}; rm -f .vid/face/sitting.json; fc_run write "$p" "lines.$p"; [ "$RC" = 0 ] || fail "$p is refused: $OUT"
  v=$(fc_json "' '.join(i['id'] for x in d['sections'] if x['id'] in ('$s', 'scorecard') for i in x['items'])"); case " $v " in *' N-1 N-3 A-'*' A-'*' no-words left-out '*) ;; *) fail "$p does not show both risks, both delegated answers and the counts: $v" ;; esac; done
# the texts
R=$(cd "$CHECKS/.." && pwd); [ -d "$R/skills/vid-create-prd" ] || { echo 'needs skills/'; exit 77; }
cat > want <<'W'
vid-create-prd/SKILL.md	what can happen, to whom, how often, and what the protection or the test would cost
vid-create-prd/SKILL.md	A delegation, a default, silence, or a yes to all recommendations is no answer to it: without one the case keeps its test.
vid-create-prd/SKILL.md	ViD says that it gives no legal advice, and never recommends accepting the risk.
vid-create-prd/SKILL.md	no question that groups several of these, here, at the inventory's sitting or at a door, may hold a serious case
vid-create-prd/SKILL.md	on what the product may do unasked, spend, send, delete or touch; then the counts of `--pause`
vid-create-prd/SKILL.md	1. a case without words that the text gets wrong: the case reader
vid-create-prd/SKILL.md	2. a rule with two homes: 7b's review
vid-create-prd/SKILL.md	3. a decision without a test: `sh "${CLAUDE_PLUGIN_ROOT}/checks/inventory.sh" notes --whole`, which ends clean
vid-create-prd/SKILL.md	4. a text and a test that disagree: at init the final review (vid-init); at a later consolidation its lens "Across documents" alone
vid-create-prd/SKILL.md	after the final ratification is the owner's question, never a repair
vid-create-prd/passes/final-review.md	a decision on it, not a yes to everything recommended?
vid-criteria/SKILL.md	Lines a later review adds go to a second reader started anew, once, those lines alone.
vid-criteria/SKILL.md	only by the owner's own answer to a question about this one risk
W
for p in vid-test-inventory vid-fix vid-add vid-develop; do printf '%s/SKILL.md\tnever a serious case: that is a question of its own\n' "$p"; done >> want
n=0; while IFS='	' read -r f w; do n=$((n + 1)); tr '\n' ' ' < "$R/skills/$f" | tr -s ' ' > flat; grep -qF -- "$w" flat || fail "$f lacks: $w"; done < want; [ "$n" = 17 ] || fail 'the list of texts was cut'
echo 'detail-risk: ok'
