#!/bin/sh
# Purpose: selftest case — a text whose source changed is never shown (INIT-PHASES R1, R3). `overview.sh owed` says nothing of a file that fits but the append no version names;
# after a requirement changed, a new one and one gone it names each, with the `of:` line for the writer; the page then carries that requirement's own words under
# `again` and none of the old text; spaces, the phase and the tidying change nothing. The same for an answer, a row of the architecture and a decision. Env: CHECKS.
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "overview-owed: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/overview-toy.sh"
ov_toy "$T/toy"; U='owed version — no version names the append: 2026-03-12 (a fix) #1'
owed() { ov owed; [ "$RC" = 0 ] || fail 'owed failed'; grep -vxF "$U" "$T/out" > "$T/o" || :; }
owed; [ ! -s "$T/o" ] && grep -qxF "$U" "$T/out" || fail 'a file that fits owes something'
# every module in a box (INIT-TRY-FIXES T8): one that no box and no `outside:` names is owed, an `of:` line alone is not enough; a row of another table is not; the numbered table is read too
cp ARCHITECTURE.md "$T/arch"; mo() { owed; grep '^owed system' "$T/o" | sed 's/ | of: .*//' | paste -sd / -; }
sed 's/^| `app\/store` .*/&\
| `app\/clock` | what time it is |/' "$T/arch" > ARCHITECTURE.md; printf '\n## Kept data\n\n| Data | Kept |\n|---|---|\n| letters | a year |\n' >> ARCHITECTURE.md; g add -A; g commit -qm clock
[ "$(mo)" = 'owed system — the module app/clock stands in no box' ] || fail "a module in no box: $(mo)"
cp OVERVIEW.md "$T/ov"; h=$(sed -n 's/^owed system .* | of: \(app\/clock [0-9a-f]*\)$/\1/p' "$T/o"); [ -n "$h" ] || fail 'the source of the module is not given'
awk -v h="$h" '{ print } /^of: app\/store / { print "of: " h }' "$T/ov" > OVERVIEW.md; [ "$(mo)" = 'owed system — the module app/clock stands in no box' ] || fail 'an of: line alone puts a module in a box'
sed 's/rows: app\/rules$/rows: app\/rules; app\/clock/' OVERVIEW.md > "$T/n"; cp "$T/n" OVERVIEW.md; [ -z "$(mo)" ] || fail "in a box, and still owed: $(mo)"
awk '/^\| Module/ { print "| No " $0; n = 0; m = 1; next } m && /^\|--/ { print "|---" $0; next } m && /^\|/ { print "| " ++n " " $0; next } { m = 0; print }' ARCHITECTURE.md > "$T/n"; cp "$T/n" ARCHITECTURE.md; cp "$T/ov" OVERVIEW.md; g commit -qam numbers
mo > "$T/m"; grep -q 'the module app/clock stands in no box' "$T/m" && ! grep -q 'has no row\|is no longer there\|letters\|the module app/store' "$T/m" || fail "the numbered table: $(cat "$T/m")"
cp "$T/arch" ARCHITECTURE.md; g commit -qam 'as it was'; owed; [ ! -s "$T/o" ] || fail 'the toy is not back'
cp PRD.md "$T/prd"
# only spaces and the phase: nothing owed
sed 's/| fail-if: a tag is lost |/|  fail-if:  a tag is   lost |/; s/a person gives a note up to three tags/a person gives  a note up to three tags/' "$T/prd" > PRD.md; ! cmp -s PRD.md "$T/prd" || fail 'nothing planted'; g commit -qam spaces; owed; [ ! -s "$T/o" ] || fail 'spaces make a text old'
# one changed, one new, one gone (later)
cat >> PRD.md <<'M'

### 2026-04-01 (more)

```vid-prd
REQ-003 AMENDED | functional | T1 | a person gives a note up to nine tags | fail-if: a tag is lost | plain: You tag a note. | serves: notes | phase: pilot | feature: FEAT-02
REQ-007 | functional | T1 | a person finds a note | fail-if: a note is not found | plain: You find a note. | serves: notes | phase: pilot | feature: FEAT-02
REQ-002 AMENDED | functional | T1 | a person writes a note, and the older text stays | fail-if: a saved note is lost | plain: Your notes stay. | serves: notes | phase: later | feature: FEAT-02
```
M
g commit -qam more; owed; grep -q '^owed choice REQ-003 — the requirement changed | of: REQ-003 [0-9a-f]\{12\}$' "$T/o" && grep -q '^owed choice REQ-003 #2 — the requirement changed' "$T/o" || fail 'the changed one is not owed'
grep -q '^owed choice REQ-007 — none yet | of: REQ-007 [0-9a-f]\{12\}$' "$T/o" || fail 'the new one is not owed'; grep -q '^owed choice REQ-002 — the requirement is not in force' "$T/o" || fail 'the one gone is not owed'
grep -qx 'owed version — no version names the append: 2026-04-01 (more) #1' "$T/o" || fail 'the new append is not owed'
ov page; ov_flat || fail 'the data'
grep -q '^parts\.0\.features\.1\.again\.[0-9]*=REQ-003$' "$T/flat" && grep -q '^parts\.0\.features\.1\.again\.[0-9]*=REQ-007$' "$T/flat" || fail 'not shown as being described again'
! grep -q 'How many tags\|You sort by hand\|May a tag be renamed' .vid/pages/overview/data.js || fail 'the old text is on the page'
[ "$(ov_get parts.0.req.REQ-003.rule)" = 'a person gives a note up to nine tags' ] || fail 'the requirement stands in old words'
# written again: shown
ov_fill; sed 's/^## choice REQ-002$/## choice REQ-007/; s/^of: REQ-002.*/of: REQ-007/' OVERVIEW.md > "$T/n"; cp "$T/n" OVERVIEW.md; ov_fill; owed; ! grep -v 'owed version' "$T/o" || fail 'still owed after the writing'; g commit -qam texts; ov page; grep -q 'How many tags' .vid/pages/overview/data.js || fail 'the new text is not shown'
# an answer, an architecture row, a decision, a FEAT row
sed 's/A: with a password, and nothing else/A: with a password, or a key/; s/^FEAT-01 | G1 | signing in/FEAT-01 | G1 | coming in/' PRD.md > "$T/n"; cp "$T/n" PRD.md; sed 's/who may/who may read/' ARCHITECTURE.md > "$T/n"; cp "$T/n" ARCHITECTURE.md; sed 's/made on the server/made in the browser/' DECISIONS.md > "$T/n"; cp "$T/n" DECISIONS.md
g commit -qam 'the rest'; owed; for x in 'decision D1 — A-001 changed' 'system — app/rules changed' 'technical T1 — D-001 changed' 'feature F1 — FEAT-01 changed'; do grep -qF "owed $x" "$T/o" || fail "not owed: $x"; done; ov page; ov_flat || fail 'the data'
[ -z "$(ov_get parts.0.features.0.note)" ] || fail 'the note of a feature that changed is shown'
[ "$(ov_get parts.0.decisions.0.again)$(ov_get parts.0.technical.0.again)$(ov_get parts.0.system.layers.1.boxes.0.again)$(ov_get parts.0.features.0.stale)" = 1111 ] || fail 'one of the four is shown as current'
! grep -q 'One password for each person\|Who may read\|It opens faster\|nobody else does' .vid/pages/overview/data.js || fail 'an old text is on the page'
# the same answer to another question
ov_toy "$T/two"; sed 's/^A-001 .* | A: with/A-001 | human | 2026-02-20 | Q: how do people sign OUT? | A: with/' PRD.md > "$T/n"; cp "$T/n" PRD.md; g commit -qam q; owed; grep -q '^owed decision D1 — A-001 changed' "$T/o" || fail 'an answer whose question changed is not owed'
# a tidying takes the question out of the PRD: the hash stays
ov_toy "$T/three"; cp PRD.md "$T/now"; cp PRD-HISTORY-2026-03-10.md PRD.md; git rm -q --cached PRD-HISTORY-2026-03-10.md; rm PRD-HISTORY-2026-03-10.md; git add PRD.md; g commit -qm before; owed; ! grep -q 'A-00[1-5] changed' "$T/o" || fail 'the answers of the time before the tidying have other hashes'
exit 0
