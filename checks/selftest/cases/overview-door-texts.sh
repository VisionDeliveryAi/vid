#!/bin/sh
# Purpose: selftest case — the doors that keep the overview right after init (INIT-PHASES R16). Each skill that changes a spec, or says a landing, has the one sentence, the same words, once: after the
# approval's last commit, or a landing's `landed`, vid-view's TEXTS.md, which alone holds what to do; none of them says it itself. Done as that text says, after a requirement that changed: `owed` names
# its text and its version, the lines it gives are copied, the file is committed alone, nothing is owed, and the page shows the change as described. A big decision that a later answer turned
# round, which `owed` cannot see, is written anew by the same text. In a project with no OVERVIEW.md owed, check and
# page say nothing and make nothing. Env: CHECKS.
# selftest-reads: the files skills/vid-create-prd/SKILL.md, skills/vid-design/SKILL.md, skills/vid-stage/SKILL.md, skills/vid-add/SKILL.md, skills/vid-fix/SKILL.md, skills/vid-incorporate/SKILL.md, skills/vid-plan/SKILL.md, skills/vid-develop/SKILL.md, skills/vid-answer/SKILL.md, skills/vid-run/SKILL.md, skills/vid-next/SKILL.md, skills/vid-view/TEXTS.md, skills/vid-init/SKILL.md, templates/STAGES.md — the skill texts it reads by name
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "overview-door-texts: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
K=$CHECKS/../skills
if [ -d "$K/vid-view" ]; then
  S='**The overview'"'"'s texts.** After the approval'"'"'s last commit, or once the landing has reported `landed`, where the project has an OVERVIEW.md and this is no spec folder: `${CLAUDE_PLUGIN_ROOT}/skills/vid-view/TEXTS.md`.'
  for k in create-prd design stage add fix incorporate plan develop answer run next; do tr '\n' ' ' < "$K/vid-$k/SKILL.md" | tr -s ' ' > "$T/k"
    n=$(awk -v FS='\001' -v s="$S" '{ x = $0; while (i = index(x, s)) { n++; x = substr(x, i + length(s)) } } END { print n + 0 }' "$T/k")
    [ "$n" = 1 ] || fail "vid-$k has the sentence $n times"; [ $k = create-prd ] || ! grep -q 'overview\.sh owed`; write\|commit OVERVIEW.md alone' "$T/k" || fail "vid-$k says by itself what TEXTS.md says"; done
  tr '\n' ' ' < "$K/vid-view/TEXTS.md" | tr -s ' ' > "$T/k"
  for w in 'no OVERVIEW.md, or `.vid/spec-folder` is there, do nothing and say nothing' 'Nothing waits for these texts' 'as `owed` gives it, never make one up' '`steps: planned`' 'Start no second reader, with one exception' 'Commit OVERVIEW.md alone, with no other file, its message ending `Decisions: none — texts for people`' 'published again at its link' 'a cut of the stages is being asked, and its texts are in the file: write and commit nothing' 'left undescribed gets an entry of its own' 'a text that something new overtook while its own source stands word for word: each big decision, technical trade-off and gap, the system picture and the walk. What this change made untrue or incomplete is written anew; the rest stays' 'gets its new text, `was:`, `was-by:` and `of:` the new answer' 'Where this session did not ask it, tell the person in one line that a choice of the stages was left open, and ask whether to take it up again (`/vid:vid-stage`) or drop it' 'With nobody there, record that line for the owner' 'the final wording, which is version 1 and has none' 'may stand until the first plan is ratified' 'lie in `.vid/decide/drafts/<n>/OVERVIEW.md`'; do grep -qF "$w" "$T/k" || fail "TEXTS.md does not say: $w"; done
  # INIT-TRY-FIXES: has <file> <words> <what is wrong without them>: a sentence of the shipped texts, whatever its line breaks
  has() { tr '\n' ' ' < "$K/../$1" | tr -s ' ' | grep -qF -- "$2" || fail "$3"; }
  has skills/vid-stage/SKILL.md 'named by what makes it different from the others, never by "now", "current" or "recommended"' 'vid-stage does not say how an order is named'
  has skills/vid-view/TEXTS.md "Where a drawing stays as it was and lacks what the change brings, the walk step's \`text:\` and the feature's \`note:\` say what it does not show yet" 'a drawing that lacks a later change says nothing'
  awk '/^## 6c\. /{ o = 1; next } o && /^## / { exit } o' "$K/vid-init/SKILL.md" > "$T/6c"; grep -q 'vid-view/TEXTS\.md`, step 2' "$T/6c" || fail 'the page of the whole product does not point to that step'
  tr '\n' ' ' < "$T/6c" | tr -s ' ' > "$T/6d"   # INIT-LOOK-FIXES L4: a change and the yes in one sentence
  for w in "Where the person's words hold both the change and the yes, and nothing but that change was made, make the page again, record the yes without a second question, and say in the message what was changed" "brings anything else, it comes back"; do grep -qF "$w" "$T/6d" || fail "the whole product, without: $w"; done
  has skills/vid-stage/SKILL.md "its cards are written into the scratch copy's before \`pages.sh cuts\` is called" "the recommended stages are not described before the pick"
  has skills/vid-stage/SKILL.md "a card that stage 0's answer, an adjusted plan or another pick touches is written again" 'a card that is no longer true may stay after the pick'
  has skills/vid-stage/SKILL.md 'each with its source in plain words, no id and no file name' 'a stage card may show an id'; has templates/STAGES.md 'EACH_WITH_ITS_SOURCE_IN_PLAIN_WORDS_NO_ID_NO_FILE_NAME' 'the card of the template asks for a bare source'
  has skills/vid-init/SKILL.md "Each module of its table stands in a box, a small helper in the one it serves, and the box's sentence says what each does for the person" 'a module of the architecture may be left out unsaid'
  has skills/vid-init/SKILL.md 'repair until both print nothing, before the sitting is written' 'the architecture is asked with texts owed'
  # a re-cut asked as a draft leaves nothing in OVERVIEW.md while its question waits; for a team of people the first plan's texts wait for its ratification
  tr '\n' ' ' < "$K/vid-stage/SKILL.md" | tr -s ' ' | grep -qF '`.vid/decide/drafts/<n>/OVERVIEW.md`, and put the project'"'"'s back as HEAD holds it' || fail 'vid-stage leaves the texts of a cut nobody approved'
  tr '\n' ' ' < "$K/vid-plan/SKILL.md" | tr -s ' ' | grep -qF 'texts wait for that ratification' || fail 'vid-plan writes the version before the ratification'; fi
. "$CHECKS/selftest/fixtures/overview-toy.sh"; ov_toy "$T/toy"
sed 's/^## version 4$/## version 5/' OVERVIEW.md | awk '/^## version 5$/ { print "## version 4\ndate: 2026-03-12\nname: Longer passwords\nsays: A password has twelve signs.\nyes: you\nappends: 2026-03-12 (a fix) #1\n" } { print }' > "$T/n"; cat "$T/n" > OVERVIEW.md; ov owed; [ ! -s "$T/out" ] || fail 'the toy owes something'; g commit -qam 'texts for people'; ov page
printf '\n### 2026-04-01 (more tags)\n\n```vid-prd\nREQ-003 AMENDED | functional | T1 | a person gives a note up to nine tags | fail-if: a tag is lost | plain: You tag a note. | serves: notes | phase: pilot | feature: FEAT-02\n```\n' >> PRD.md; g commit -qam 'the approval'
ov page; ov_flat || fail 'the data'; [ "$(ov_get parts.0.versions.4.undescribed)" = '2026-04-01 (more tags) #1' ] || fail 'the change is not shown as not described yet'
ov owed; [ "$(grep -c '^owed choice REQ-003' "$T/out")" = 2 ] && grep -q '^owed version — no version names the append: 2026-04-01 (more tags) #1$' "$T/out" || fail 'owed does not name what changed'
r=$(sed -n 's/^owed version — no version names the append: //p' "$T/out")
sed 's/^planned: A few\.$/planned: Nine at most./' OVERVIEW.md > "$T/n"; cat "$T/n" > OVERVIEW.md; ov_fill; printf '\n## version 6\ndate: 2026-04-01\nname: More tags\nsays: A note has up to nine tags.\nyes: for you\nappends: %s\n' "$r" >> OVERVIEW.md
ov owed; [ ! -s "$T/out" ] || fail 'still owed'; ov check; [ "$RC" = 0 ] || fail 'the form'; [ "$(git status --porcelain)" = ' M OVERVIEW.md' ] || fail 'more than the one file changed'
g commit -qam 'texts for people' ; ov page; ov_flat || fail 'the data'; [ "$(ov_get parts.0.versions.4.name)" = 'More tags' ] && grep -q 'Nine at most' .vid/pages/overview/data.js && ! grep -q '^parts\.0\.features\.[0-9]*\.again\.' "$T/flat" || fail 'the change is not shown as described'
# a later answer turns a big decision round: owed cannot see it, the decision's own answer stands word for word; written as the text says, the page shows what it was
printf '\n### 2026-04-02 (sign-in)\n\n```vid-prd-answers\nA-006 | human | 2026-04-02 | Q: how do people sign in? | A: by a link in a mail | settles: REQ-001\n```\n' >> PRD.md; g commit -qam 'the answer'; ov owed; ! grep -q '^owed decision' "$T/out" || fail 'owed sees the decision by itself: TEXTS.md says that it cannot'
sed 's/^planned: One password for each person\.$/planned: A link by mail, no password.\nwas: One password for each person.\nwas-by: A-006/; s/^of: A-001 .*/of: A-006/' OVERVIEW.md > "$T/n"; cat "$T/n" > OVERVIEW.md
ov owed; grep -q '^owed decision D1 .* | of: A-006 [0-9a-f]\{12\}$' "$T/out" || fail 'an of: line without its hash is not answered with it'; ov_fill; ov owed; [ ! -s "$T/out" ] || fail 'the decision is still owed'; ov check; [ "$RC" = 0 ] || fail 'the form of the decision'
g commit -qam 'texts for people'; ov page; ov_flat || fail 'the data'; [ "$(ov_get parts.0.decisions.0.now) $(ov_get parts.0.decisions.0.was.text)" = 'A link by mail, no password. One password for each person.' ] || fail 'the page does not show the decision turned round'
# a project without the file
rm -rf .vid/pages; g rm -q OVERVIEW.md; g commit -qm 'as a project from before'; for c in owed check page 'page --if-changed'; do ov $c; [ "$RC" = 0 ] && [ ! -s "$T/out" ] && [ ! -s "$T/err" ] || fail "without the file, $c says something"; done
[ ! -e .vid/pages ] && [ -z "$(git status --porcelain)" ] || fail 'without the file, something was made'
exit 0
