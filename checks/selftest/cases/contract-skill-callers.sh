#!/bin/sh
# Purpose: selftest case — where the contract-writing skill is named, and where it is not (CONTRACT-SKILL-SPEC §5, §8). It works in GitHub
# auto and GitHub manual alone, so the text a local develop project reads never reaches it: the skill is named (`/vid:vid-contract`, the
# `vid-contract` skill, a path under vid-contract/; the bare word is the block's) in vid-ecosystem inside its section headed for the two
# GitHub modes alone, in vid-incorporate inside "### GitHub auto" alone, which GitHub manual's section still takes over, in
# vid-triggers and in vid-help's row, and in no other skill, no script of checks/ and no hook. Its parts are there: the four briefs, the
# checklist's seven families, the conventions' fifteen entries. vid-incorporate's §4 sends a pin's row and a provider's to the door, which has
# them (P9-1) in the draft in GitHub auto, by the planner's PLACING.md, with the row's step in the plan block, also when what the row quotes
# changes, and by the next planning-analysis in GitHub manual; never "the planner adds it", which a draft of GitHub auto is refused for. Reads skills/: skipped in a project's layout. Env: CHECKS.
# selftest-reads: the whole tree — every skill's text, checks/'s scripts and hooks/
set -eu
R=$CHECKS/..; S=$R/skills; [ -d "$S" ] || { echo 'contract-skill-callers: no skills/ beside checks/ (a project layout)'; exit 77; }
fail() { echo "contract-skill-callers: $*" >&2; exit 1; }
K=$S/vid-contract; N='/vid:vid-contract|`vid-contract` skill|vid-contract/[A-Za-z]'
[ -f "$K/SKILL.md" ] || fail 'there is no skills/vid-contract/SKILL.md'
# part <file> <its heading, whole>: from that heading to the next of its level or above; rest: the file without that part
part() { awk -v h="$2" -v want="${3:-1}" '/^```/ { c = !c } !c && /^#+ / { match($0, /^#+/); if ($0 == h) { on = 1; lv = RLENGTH } else if (on && RLENGTH <= lv) on = 0 } (on + 0) == want' "$1"; }
rest() { part "$1" "$2" 0; }
named() { tr '\n' ' ' | tr -s ' ' | grep -qE "$N"; }
E=$S/vid-ecosystem/SKILL.md; EH="## The contract's writing — GitHub auto and GitHub manual alone"
part "$E" "$EH" | named || fail 'vid-ecosystem does not hand the writing to the skill in its part for the GitHub modes'
part "$E" "$EH" | grep -qF '`mode: tickets`' || fail 'vid-ecosystem'"'"'s part does not say how the mode is told'
! rest "$E" "$EH" | named || fail 'vid-ecosystem names the skill outside its part for the GitHub modes'
I=$S/vid-incorporate/SKILL.md
part "$I" '### GitHub auto' | named || fail 'vid-incorporate does not name the command in GitHub auto'
! rest "$I" '### GitHub auto' | named || fail 'vid-incorporate names the skill outside GitHub auto'
part "$I" '### GitHub auto' | tr '\n' ' ' | tr -s ' ' | grep -qF 'in GitHub auto and GitHub manual, says that once the yes has landed it' || fail 'vid-incorporate does not say it for both GitHub modes'
part "$I" '### GitHub manual' | grep -qF "a draft as GitHub auto's above" || fail "vid-incorporate's GitHub manual no longer takes GitHub auto's draft over"
R4=$(part "$I" '## 4. The rows' | tr '\n' ' ' | tr -s ' ')
! printf '%s' "$R4" | grep -qF 'the planner adds it' || fail 'vid-incorporate §4 still says the planner adds the row'
printf '%s' "$R4" | grep -qF "In GitHub auto and GitHub manual neither of the two rows above is written by this section: the door, the vid-fix skill's ticket-mode branch, says whose they are." || fail 'vid-incorporate §4 does not send the two rows to the door'
one() { tr '\n' ' ' < "$1" | tr -s ' '; }; PL=$(one "$S/vid-plan/PLACING.md")
for w in 'form ("Pin rows"), with its step in the block, also when its lowest release moves' "form (\"Provider rows\"), with its step in the block, also when a block's examples change"; do
  printf '%s' "$PL" | grep -qF "this draft carries its row, in vid-plan's $w" || fail "PLACING.md does not carry the row in GitHub auto's draft: $w"; done
one "$S/vid-fix/SKILL.md" | grep -qF "placing the rows, and adding a pin's or a provider's, is \`/vid next planning-analysis\`'s" || fail "the door does not say whose the two rows are in GitHub manual"
named < "$S/vid-triggers/SKILL.md" || fail 'vid-triggers does not name the command with the line'
grep -q '^| \*\*/vid:vid-contract\*\* | The GitHub modes' "$S/vid-help/SKILL.md" || fail "vid-help's table has no row for it"
find "$S" -type f -name '*.md' ! -path "$K/*" ! -path "$E" ! -path "$I" ! -path "$S/vid-triggers/SKILL.md" ! -path "$S/vid-help/SKILL.md" | while IFS= read -r f; do ! named < "$f" || fail "${f#"$R/"} names the skill"; done
for f in "$CHECKS"/*.sh "$CHECKS"/hooks/* "$R"/hooks/*; do [ ! -f "$f" ] || ! named < "$f" || fail "${f#"$R/"} names the skill"; done
for f in questions writer reviewer merge; do [ -f "$K/passes/$f.md" ] || fail "there is no brief passes/$f.md"; done
[ "$(sed -n 's/^## \([0-9]*\)\. .*/\1/p' "$K/INTERFACE-CHECKLIST.md" | tr '\n' ' ')" = '1 2 3 4 5 6 7 ' ] || fail 'the checklist does not hold its seven families'
[ "$(sed -n 's/^\([0-9]*\)\. \*\*.*/\1/p' "$K/CONVENTIONS.md" | tr '\n' ' ')" = '1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 ' ] || fail 'the conventions do not hold their fifteen entries'
echo 'contract-skill-callers: ok'
