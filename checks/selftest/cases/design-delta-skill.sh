#!/bin/sh
# Purpose: selftest case — the design delta's text (BL-B3 R1–R6, §7 case 4). A text check, gated on ViD's own skills beside
# checks/ (a project keeps no copy of them). Convicts unless vid-design's section "6. A design delta" holds the two commands
# (`design-delta.sh check` and `merge` on the `.vid/design-delta/` folder), the return contract's rules 7 and 8, the
# vid-design-delta block's line forms (replaces with ids or none, widens), the re-pinned row's `(drawn again in design delta`
# ending, the placement answer a `row:` line needs, the ticket-mode draft (`--why "/vid design:`) and the tickets owed
# (`writer.sh due --why`, with `VID_WRITER_AT` in GitHub manual); unless vid-design's description names the delta; and unless
# vid-test-inventory's append mode names a design delta's new manifest rows as new surface rows, and its replaced and widened
# rows. Since the design round: convicts when the section still asks who draws or runs the old authoring section for a delta;
# when it lacks the delta as a round (the delta brief as the request, only the delta drawn, `design-delta.sh check` on a
# scratch copy named as the delta with each file under its design/ name before "done", a screen drawn before the canvas
# rules sent to a full round, the read-back into the delta's `pack/`, the import's redraws sent to the design conversation,
# the amendment brief kept in the delta's folder until every line is landed); the consistency pass over the whole merged
# result; or, in ticket mode, the work copy until the draft with `merge` at the draft step. Env: CHECKS.
# selftest-reads: the files skills/vid-design/SKILL.md, skills/vid-test-inventory/SKILL.md — the skill texts it reads by name
set -eu
D="$CHECKS/../skills/vid-design/SKILL.md"; I="$CHECKS/../skills/vid-test-inventory/SKILL.md"
[ -f "$D" ] && [ -f "$I" ] || { echo 'needs skills/vid-design/SKILL.md and skills/vid-test-inventory/SKILL.md'; exit 77; }
fail() { echo "design-delta-skill: $*" >&2; exit 1; }
sed -n '3p' "$D" | grep -q '^description: .*design delta' || fail 'the description does not name the design delta'
S=$(awk '/^## 6\. A design delta/ { on = 1 } on && /^## / && !/^## 6\./ { on = 0 } on' "$D" | tr '\n' ' ' | tr -s ' ')
[ -n "$S" ] || fail 'no section "## 6. A design delta"'
has() { printf '%s\n' "$S" | grep -qF -- "$1" || fail "the section lacks: $1"; }
has 'sh checks/design-delta.sh check .vid/design-delta/<name>'
has 'sh checks/design-delta.sh merge .vid/design-delta/<name>'
has '.vid/design-delta/<name>/DESIGN-DELTA-BRIEF.md'
has '**7. An existing screen is returned whole.**'
has '**8. What to return.**'
has '```vid-design-delta'
has 'replaces | <screen>/<state> | <ROW-id>[,<ROW-id>…]'
has 'replaces | <screen>/<state> | none'
has 'widens | <ROW-id> | <screen>/<state>[,<screen>/<state>…]'
has '(drawn again in design delta <name>)'
has 'Stages: A-NNN'
has "--why \"/vid design:"
has 'sh checks/writer.sh due --why'
not() { printf '%s\n' "$S" | grep -qF -- "$1" && fail "the section still says: $1"; :; }
not '§1b'; not '§2 runs as written'; not 'goes back to whoever draws'; not "over the delta's canvas sections"
has 'A delta is a round (§2)'
has 'its request names the delta brief'
has "draws the delta's screens and states only"
has 'sh checks/design-delta.sh check <scratch>/<name>'
has 'named as the delta'
has 'each under its design/ name'
has 'goes as a full round'
has "reads back from the canvas, byte for byte, each artboard that is new or differs from design/'s file, into \`.vid/design-delta/<name>/pack/\`"
has 'goes to the design conversation as a request'
has '`.vid/design-delta/<name>/DESIGN-AMENDMENT-BRIEF.md`'
has 'until every line of it is `landed`'
has 'over the whole merged result'
has 'kept in the work copy'
has 'sh "${CLAUDE_PLUGIN_ROOT}/checks/design-work.sh" draft --delta <name>'
has 'VID_WRITER_AT=<the landing'"'"'s last commit> sh checks/writer.sh due --why'
A=$(tr '\n' ' ' < "$I" | tr -s ' ' | awk '{ i = index($0, "- **append mode**"); if (!i) exit; s = substr($0, i); j = index(s, "**Under tickets**"); print (j ? substr(s, 1, j) : s) }')
[ -n "$A" ] || fail 'vid-test-inventory has no append mode'
for p in 'a design delta (vid-design §6)' 'its new manifest rows as new surface rows' 'each `replaces` line' 'each `widens` line' '(drawn again in design delta <name>)'; do
  printf '%s\n' "$A" | grep -qF -- "$p" || fail "vid-test-inventory's append mode lacks: $p"
done
exit 0
