#!/bin/sh
# Purpose: selftest case — the design delta's text (BL-B3 R1–R6, §7 case 4). A text check, gated on ViD's own skills beside
# checks/ (a project keeps no copy of them). Convicts unless vid-design's section "6. A design delta" holds the two commands
# (`design-delta.sh check` and `merge` on the `.vid/design-delta/` folder), the return contract's rules 7 and 8, the
# vid-design-delta block's line forms (replaces with ids or none, widens), the re-pinned row's `(drawn again in design delta`
# ending, the placement answer a `row:` line needs, the ticket-mode draft (`--why "/vid design:`) and the tickets owed
# (`writer.sh due --why`, with `VID_WRITER_AT` in GitHub manual); unless vid-design's description names the delta; and unless
# vid-test-inventory's append mode names a design delta's new manifest rows as new surface rows, and its replaced and widened
# rows. Env: CHECKS.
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
has 'VID_WRITER_AT=<the landing'"'"'s last commit> sh checks/writer.sh due --why'
A=$(tr '\n' ' ' < "$I" | tr -s ' ' | awk '{ i = index($0, "- **append mode**"); if (!i) exit; s = substr($0, i); j = index(s, "**Under tickets**"); print (j ? substr(s, 1, j) : s) }')
[ -n "$A" ] || fail 'vid-test-inventory has no append mode'
for p in 'a design delta (vid-design §6)' 'its new manifest rows as new surface rows' 'each `replaces` line' 'each `widens` line' '(drawn again in design delta <name>)'; do
  printf '%s\n' "$A" | grep -qF -- "$p" || fail "vid-test-inventory's append mode lacks: $p"
done
exit 0
