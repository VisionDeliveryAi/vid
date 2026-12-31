#!/bin/sh
# Purpose: selftest case — the look, the vid-tech-design skill's text. The reader's brief is the text that was tried, byte for byte (its
# hash), and its words stand nowhere else in skills/. The skill names both GitHub modes, its four parts, the owner's two commands, one
# fresh reader in the foreground with that brief, the plan's block, the steps to judge and nothing of the session's, the owner's kept lines
# first, the judging by `left:` alone, the record by `designs read`, a candidate's lines kept in .vid/next/designs, when it looks and by
# whom, and the four moments of a mark by hand. vid-plan and vid-replan (GitHub manual: the candidate, and before the apply's own
# proposal) invoke it, hold none of its work, and vid-replan's GitHub auto does not. Reads skills/: skipped in a project's layout. Env: CHECKS.
# selftest-reads: the whole tree — every skill's text
set -eu
S=$CHECKS/../skills; [ -d "$S/vid-plan" ] || { echo 'design-look-text: no skills/ beside checks/ (a project layout)'; exit 77; }
fail() { echo "design-look-text: $*" >&2; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
one() { tr '\n' ' ' < "$1" | tr -s ' '; }
K=$S/vid-tech-design; V=$K/SKILL.md; R=$K/passes/reader.md
[ -f "$V" ] && [ -f "$R" ] || fail 'there is no vid-tech-design skill, or no passes/reader.md'
H=$(if command -v shasum > /dev/null 2>&1; then shasum -a 256; else sha256sum; fi < "$R" | cut -d' ' -f1)
[ "$H" = 3f80018a9f696afbc66241df27ab932610a6c71339ff5af0bea43c3e464bd2b4 ] || fail "the reader's brief is not the text that was tried ($H)"
for p in 'A promise that ordinary code does not keep' 'The means is not said' 'A wrong guess reaches past the step'; do
  for f in $(find "$S" -name '*.md' ! -path "$R"); do ! one "$f" | grep -qF "$p" || fail "${f#"$S/"} holds a second copy of the rule: $p"; done; done
awk 'NR == 1 && /^---$/ { on = 1; next } on && /^---$/ { exit } on' "$V" > "$T/fm"; one "$T/fm" > "$T/f1"
for p in 'name: vid-tech-design' 'in ticket mode, in both GitHub modes' '/vid:vid-tech-design <step>' '/vid:vid-tech-design plan' 'Use when the owner says, in any words, that a part needs a technical design, is to be worked out before it is built, or is not working out, or takes one back'; do
  grep -qF -- "$p" "$T/f1" || fail "the front matter lacks: $p"; done
# part <heading>: the skill's part, joined
part() { awk -v h="## $1" '$0 == h { on = 1; next } on && /^## / { exit } on' "$V" > "$T/pt"; [ "$1" = 'Working one out' ] || [ "$1" = 'The answer' ] || grep -q . "$T/pt" || fail "the skill has no part $1"; one "$T/pt" > "$T/p"; }
in_() { n=$1; shift; for p; do grep -qF -- "$p" "$T/p" || fail "$n lacks: $p"; done; }
for h in 'The look' 'When it looks' 'A mark by hand' "The owner's word" 'Working one out' 'The answer'; do [ "$(grep -cxF "## $h" "$V")" = 1 ] || fail "the skill does not hold one heading $h"; done
part 'The look'
in_ 'the look' 'designs plan' 'designs plan --block' 'passes/reader.md' 'fresh agent' 'no model override' 'run_in_background: false' 'lock-renew' 'nothing else' 'unchanged' '| left: <why>' 'sh checks/plan.sh designs read <file>' '.vid/next/designs' 'never before' '`owner:` line' 'no reader runs' 'spawn the reader again' 'refuses no ratification'
part 'When it looks'
in_ 'when it looks' 'The first plan, both modes' 'A plan ratified again in vid-plan' 'A landing, GitHub auto' 'A re-plan, GitHub manual' 'implement-replan' '/vid:vid-tech-design plan' 'a reworded one among them' 'An ordinary fix'
part 'A mark by hand'
in_ 'a mark by hand' 'designs read --hand' 'the analysis of a stopped step' 'held after its fixes, or passes only below the promised size' 'changes the means of a promise that other steps rest on' '`not-held`' '`d`, amend'
# the callers
C='the `vid-tech-design` skill'"'"'s look'
awk '/^## The review/ { on = 1; next } /^## / { on = 0 } on' "$S/vid-plan/SKILL.md" > "$T/x"; one "$T/x" > "$T/p"; in_ "vid-plan's review" "$C" 'in parallel with the placement review' 'refuses no ratification'
awk '/^## The page/ { on = 1; next } /^## / { on = 0 } on' "$S/vid-plan/SKILL.md" > "$T/x"; one "$T/x" > "$T/p"; in_ "vid-plan's page" 'the parts marked for a technical design'
awk '/^## GitHub manual/ { on = 1; next } /^## / { on = 0 } on' "$S/vid-replan/SKILL.md" > "$T/x"; one "$T/x" > "$T/p"
in_ "vid-replan's GitHub manual" "$C on the candidate" 'remove an older `.vid/next/designs` first' 'prints an `owner:` line' 'name the parts marked for a technical design' 'the look of step 3 on the plan as recorded' 'Named again, it applies what was shown: no look'
awk '/^## GitHub auto/ { on = 1; next } /^## / { on = 0 } on' "$S/vid-replan/SKILL.md" > "$T/x"; ! grep -q 'vid-tech-design' "$T/x" || fail 'vid-replan looks in GitHub auto, where the landing does'
for k in vid-plan vid-replan; do ! grep -qE 'vid-tech-design/passes|designs read' "$S/$k/SKILL.md" || fail "$k holds the look's own work"; done
# LAST-FIXES-22, 5: vid-design has the page's drawings written before the first sitting that asks about them, and before each later one what is
# new since; a question about a drawing names it by its link. 8: the sitting's two labels, each with the ruling it stands for. 11: vid-init's last words in the app
awk '/^## 3\. / { on = 1; next } /^## / { on = 0 } on' "$S/vid-design/SKILL.md" > "$T/s3"; one "$T/s3" > "$T/s31"; P=$(grep -n '^\*\*The page first,\*\*' "$T/s3" | cut -d: -f1); Q=$(grep -n '^1\. write it: `sh' "$T/s3" | cut -d: -f1)
[ -n "$P" ] && [ -n "$Q" ] && [ "$P" -lt "$Q" ] && [ "$(grep -c '^\*\*The page first,\*\*' "$S/vid-design/SKILL.md")" = 1 ] || fail "vid-design's page is not written before its sittings"
for w in 'before the first of these sittings, and before each later one what `overview.sh owed` names again, and each screen or state drawn since, write its `walk` entries' 'do this with the texts after the approval' 'A question about a drawing names it by its link, `[<name>](<design/screens/<file>>)`' 'As drawn, `design wins`; As the requirement says, `PRD wins`; Both change'; do grep -qF -- "$w" "$T/s31" || one "$S/vid-design/SKILL.md" | grep -qF -- "$w" || fail "vid-design does not say: $w"; done
one "$S/vid-init/SKILL.md" | grep -qF 'In ViD'"'"'s app (`VID_APP` is `1`), in place of these two: "To have it built, open [Delivery](<.vid/pages/overview/index.html#delivery>) and choose how."' || fail "vid-init does not lead to Delivery in ViD's app"
echo 'design-look-text: ok'
