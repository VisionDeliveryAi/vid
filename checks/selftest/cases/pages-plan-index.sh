#!/bin/sh
# Purpose: selftest case — the plan's page joins the index (usability, B7), and the two skill sentences (B7, B11). On
# the pages' toy with a plan page as `planner.sh page` leaves it (.vid/plan/PLAN-PAGE.md rendered by page.sh, the
# stand-in here): `pages.sh plan` writes the plan's index line and prints its page line and the words on publishing;
# with the html removed, as after a restore, it renders the saved markdown again; with neither, one line and exit 0;
# .vid/plan/ is the same throughout. Where skills/ is there: vid-plan's sentence on the page sends publishing through
# `pages.sh plan`, the rest of the skill byte for byte as before; vid-view has the section "One document as a page",
# which runs `pages.sh` by the plugin's path and does what its lines say, the rest byte for byte as before (0.26.11.1.3 lane B:
# the pins moved three lines down, past R2's WSL notice in step 0; low-1 moved them again, R1's setup text and R5's review text; GM-4 J5 three lines down, the setup text offering layout one; GM-4 F12 four lines up, the review's spawn moved to vid-row-review). Env: CHECKS.
# selftest-reads: the files skills/vid-plan/SKILL.md, skills/vid-view/SKILL.md — the skill texts it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "pages-plan-index: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/pages-toy.sh"
S=$CHECKS/pages.sh
pg_toy "$T/toy"; H=$(pwd -P)
printf '# The plan: JobDigest\n\n## The plan\n\n- S01 the skeleton\n' > .vid/plan/PLAN-PAGE.md
sh "$CHECKS/page.sh" .vid/plan/PLAN-PAGE.md > /dev/null
plansum() { find .vid/plan -type f | LC_ALL=C sort | while IFS= read -r f; do printf '%s %s\n' "$(cksum < "$f")" "$f"; done; }
plansum > "$T/p0"
sh "$S" plan > "$T/out" 2>&1 || fail 'plan failed'
grep -qxF "page: The plan: JobDigest | $H/.vid/pages/PLAN-PAGE.html | -" "$T/out" || fail 'no page line for the plan'
grep -qF 'May ViD put this project' "$T/out" || fail 'the words on publishing are not printed'
grep -qxF "$(printf 'plan\tThe plan: JobDigest\t%s/.vid/pages/PLAN-PAGE.html\t-\t-' "$H")" .vid/pages/index || fail "the index does not name the plan's page"
# the html lost, as after a restore: rendered again from the saved markdown
rm .vid/pages/PLAN-PAGE.html
sh "$S" plan > "$T/out" 2>&1 || fail 'plan after a restore failed'
[ -f .vid/pages/PLAN-PAGE.html ] && grep -q '^plan	' .vid/pages/index || fail 'the plan page is not made again from its markdown'
grep -qF 'S01 the skeleton' .vid/pages/PLAN-PAGE.html || fail 'the page made again is not the plan'
plansum > "$T/p1"; cmp -s "$T/p0" "$T/p1" || fail '.vid/plan/ changed'
# neither: one line, exit 0, and the index no longer names it
rm .vid/pages/PLAN-PAGE.html; mv .vid/plan/PLAN-PAGE.md "$T/pp"
sh "$S" plan > "$T/out" 2>&1 || fail 'no plan page fails the call'
[ "$(grep -c . "$T/out")" = 1 ] || fail 'no plan page is not one line'
grep -q '^plan	' .vid/pages/index 2>/dev/null && fail 'the index names a plan page that is gone'
# the two skill sentences
K=$CHECKS/../skills; [ -d "$K/vid-plan" ] && [ -d "$K/vid-view" ] || { echo 'needs skills/'; exit 77; }
P=$K/vid-plan/SKILL.md
# FB-1 C1: vid-plan's mode question changed on purpose (team retired), so its sentence moved down two lines and the sums are new;
# FB-2 A1 and A2: its setup's repository sentence and its hand-back changed on purpose, so the sentence moved down one line more
# FB-3 B1 and B2: its setup's repository keys changed on purpose, so the sentence moved down three lines, its own words the same
# FB-4 A1 and A2: its placement paragraph and its review section changed on purpose, so the sentence moved down, its own words the same
# PD §2.1 and §9.1: its setup's DevAgent question and the lane alias added on purpose, so the sentence moved down sixteen lines, its own words the same
# ENGINEERS-WATCH EW-4.2: the engineers' setup answers added on purpose, so the sentence moved down four lines, its own words the same
# ECOSYSTEM EC-11: the pin rows' paragraph added on purpose, so the sentence moved down twelve lines, its own words the same
# FP-P1 F-38 and F-40, FP-P3 R8: the title-rule question, spec-path: with no default and the step size changed on purpose, so the
# sentence moved down three lines, its own words the same
# BL-B6 (B-21): the helper sentence's new words, twice, on the same lines, changed on purpose
# BL2-3: the title rule's item says the team's other rules are read by /vid mode manual, on the same line, changed on purpose
# CONTRACTS-1 E: the provider rows' paragraph added on purpose, and the pin rows' last sentence, so the sentence moved down
# thirteen lines, its own words the same
# The access step's question on a code repository that holds anything, added on purpose, so the sentence moved down four lines,
# its own words the same
# The later-stage listing (never-rows listed, a split among the answers), the placement paragraph's split clause and the strength
# pass in plan mode, changed and added on purpose, so the sentence moved down eighteen lines, its own words the same
# The skeleton step's line when the seed or an answer asks for no skeleton, added on purpose, so the sentence moved down two
# lines, its own words the same
# The spec-publish question's clause on a team with its own branch rule, stamp form or standing publish pull request, added on
# purpose, so the sentence moved down three lines, its own words the same
# RECORDS-REPO R1 and R3: the question on where ViD's own records go, and the early copy's push after the ratification, added on
# purpose, so the sentence moved down five lines, its own words the same
# TESTING-STRATEGY-2 I: the rows PL adds written by the vid-criteria skill, added on purpose, so the sentence moved down one line, its
# own words the same
# TESTING-STRATEGY-2 K and L: the known limit of one failure or case, the size and the ceiling with cases, the paragraph on where each row can be
# shown and on the early try, and the strength pass over what changed, added on purpose, so the sentence moved down fifteen lines; after it, what
# the owner must provide is told too
# SPEC-ON-GITHUB R1, R4 and TECH-DESIGN: a spec someone else wrote, who is in charge, where the spec lives, the look and the owner's word, added on
# purpose, so the sentence moved down twenty lines; it names the parts marked for a technical design too
# THREE-LAYERS step 1: the pointer to PLACING.md, added on purpose, so the sentence moved down one line, its own words the same
# PD-21: the setup's questions asked in the vid-answer skill's form, on the same line, changed on purpose
# SPEC-DETAIL R9: a limit on a serious case only by an answer of its own, added on purpose, so the sentence moved down one line, its own words
# the same
# SPEC-ON-CODEX R9: the one reading of a spec made on another tool, added on purpose, so the sentence moved down nine lines, its own words the same
# CODEX-TRY-FIXES R2: that reading comes before step 4, changed on purpose on the same lines
# INIT-PHASES R16: the overview's texts after the ratification's commits, added after it on purpose, the sentence where it was;
# for a team of people they wait for the switch's ratification
# DELIVERY-RUN E3: in ViD's app a person can write; REQUIRED-STEPS: the strength reading's reports are named and count by what they say was read;
# both on purpose, so the sentence moved down two lines, its own words the same
# FINISHED-22, 5: what the question of the switch says of the branch `vid-plan`, after the sentence, on purpose
[ "$(sed -n '1,406p' "$P" | cksum)" = '2923776044 41421' ] && [ "$(sed -n '412,$p' "$P" | cksum)" = '1619344795 2690' ] || fail "vid-plan changed outside its sentence on the page"
sed -n '405,409p' "$P" | tr '\n' ' ' > "$T/s"
grep -qF 'sh "${CLAUDE_PLUGIN_ROOT}/checks/pages.sh" plan' "$T/s" && grep -qF 'do what its lines say' "$T/s" || fail "vid-plan's sentence does not send the page through pages.sh plan"
grep -qiE 'publish it|private artifact' "$T/s" && fail 'vid-plan still tells the session to publish by itself'
V=$K/vid-view/SKILL.md
# PACE-TAB §7: the line on the panel's Progress tab, under `What to tell the owner`, added on purpose
# INIT-PHASES R18: the section on the overview, before that one, added on purpose
[ "$(awk '/^## One document as a page$/ { on = 1; next } on && /^## / { on = 0 } !on' "$V" | cksum)" = '1176246762 5029' ] || fail "vid-view changed outside its new section"
awk '/^## One document as a page$/ { on = 1; next } on && /^## / { exit } on' "$V" | tr '\n' ' ' > "$T/v"
[ -s "$T/v" ] || fail 'vid-view has no section "One document as a page"'
grep -qF 'sh "${CLAUDE_PLUGIN_ROOT}/checks/pages.sh"' "$T/v" && grep -qF 'do what its printed lines say' "$T/v" || fail 'the section does not run pages.sh and do what it says'
for w in prd foundation tests stages findings plan book all; do grep -qF "\`$w\`" "$T/v" || fail "the section does not name $w"; done
grep -qiE 'publish it|private artifact' "$T/v" && fail 'the section tells the session to publish by itself'
exit 0
