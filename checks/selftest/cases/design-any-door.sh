#!/bin/sh
# Purpose: selftest case — a design from anywhere goes in by one door, the vid-incorporate skill (TECH-DESIGN section 6). Outside ticket mode,
# under the real pre-commit hook and the real placement court (the others stubs): a design from outside the repository, copied to
# proposals/ and committed alone, is taken, and `incorporate.sh cite` cites it; another new folder off the map is still refused. Before
# init's spec commit the file and BASELINE.md's line go with that commit. With init ended and no plan, `plan.sh skeleton` says not
# started, which is how the skill knows not to start a build. During vid-plan (ticket mode) the line goes with INVENTORY.md's rows in one commit,
# the file in one of its own after it. The skill's text, where it is beside checks/: each of those moments, no mark needed, no form
# needed, no build started with no code and no plan, a mark it answers settled though not named; vid-init hands a design over at hint 2 and takes it in at 7b; no
# other skill copies a file into proposals/. Env: CHECKS.
# selftest-reads: the whole tree — every skill's text
set -eu
unset VID_ROLE CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "design-any-door: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
S=$CHECKS/../skills
if [ -d "$S/vid-plan" ]; then
  has() { f=$1; J=$(tr '\n' ' ' < "$S/$1/SKILL.md" | tr -s ' '); shift; for w; do printf '%s' "$J" | grep -qF -- "$w" || fail "$f lacks: $w"; done; }
  has vid-incorporate 'whoever made it, and needs no form' "An init that has not copied \`checks/\` yet needs none of them: §0's intake is a copy and a line" '**A file from elsewhere:** a file the owner names or gives, wherever it is on this machine, is copied to `proposals/<name>.md`' 'their naming it is the word' \
    '- Has a technical design: proposals/<name>.md' '**vid-init at work, before the spec commit:**' 'both go with the spec commit' '**vid-plan at work, before the first ratification:**' 'taken in by an ordinary draft, before vid-plan hands back' \
    'It starts no build' '**With no code and no plan yet**' 'never starts the build, rows or none' '`/vid develop` and `/vid plan`' 'whichever comes takes the rows as any' \
    '**A mark it answers.** Where a record was taken in without its mark being named' 'the owner'"'"'s kept line in BASELINE.md'"'"'s Owner hints that asked for it is taken out in the same change' \
    'A design worked out without a mark, and one the owner or the team brings, is asked as any incorporation'
  has vid-init 'The owner hands a design over: the vid-incorporate skill' 'The owner says that a part needs a technical design: the `vid-tech-design` skill, "The owner'"'"'s word".' 'is taken in first, by the vid-incorporate skill, which hands back here and starts no build'
  # with code or a plan there, the hand-over stands as it was
  has vid-incorporate 'then invoke the vid-develop skill (the Skill tool) and go on from its "Before any work"'
  for f in "$S"/*/SKILL.md; do case $f in */vid-incorporate/*|*/vid-tech-design/*) continue ;; esac; ! tr '\n' ' ' < "$f" | grep -qiE 'cop(y|ied) [^.]*to `?proposals/' || fail "${f#"$S/"} takes a design in by itself"; done
fi
printf '# How the import is kept whole\n\nOne journal.\n' > "$T/the import.md"   # the owner's file, outside the repository
mkdir "$T/p"; cd "$T/p"; . "$CHECKS/selftest/fixtures/stub-courts.sh"
printf '# Law\n\n```vid-placement\napp/\n```\n' > CLAUDE.md; g add -A; g commit -qm law --no-verify
cp "$CHECKS/placement.sh" checks/placement.sh; g add -A; g commit -qm 'the real court' --no-verify; git config core.hooksPath checks/hooks
ci() { RC=0; g commit -qm "$1" > "$T/out" 2>&1 || RC=$?; }
mkdir proposals; cp "$T/the import.md" proposals/the-import.md; g add proposals; ci 'a design handed over'; [ "$RC" = 0 ] || fail "the design's own commit was refused ($RC)"
[ "$(git show --format= --name-only HEAD)" = proposals/the-import.md ] || fail 'the design was not committed alone'
RC=0; C=$(sh "$CHECKS/incorporate.sh" cite proposals/the-import.md 2> "$T/out") || RC=$?; [ "$RC" = 0 ] && [ "$C" = "proposals/the-import.md@$(git rev-parse HEAD | cut -c1-12)" ] || fail "its cite: $C"
mkdir rogue; echo x > rogue/x.md; g add rogue; ci 'off the map'; [ "$RC" != 0 ] && grep -q "'rogue/x.md' is outside the placement map" "$T/out" || fail 'a file off the map was taken'
g rm -rqf --cached rogue; rm -rf rogue
# before init's spec commit: HEAD holds no checks/; the file, the line and the spec go in one
mkdir "$T/i"; cd "$T/i"; git init -q; printf '.vid/\n.ran/\n.fail/\n' > .gitignore; printf '# PRD\n' > PRD.md; g add -A; g commit -qm prd
cp -R "$T/p/checks" checks; mkdir .ran .fail proposals; cp "$T/p/CLAUDE.md" .; printf '# DECISIONS\n' > DECISIONS.md; cp "$T/the import.md" proposals/the-import.md
printf '# Baseline\n\n## Owner hints (verbatim)\n\n- Has a technical design: proposals/the-import.md\n' > BASELINE.md; printf '# Inventory\n\n```vid-inventory\ngrammar: 0.9.3\n```\n' > INVENTORY.md
g add -A; git config core.hooksPath checks/hooks; RC=0; VID_ROLE=fix git -c user.email=vid@selftest -c user.name=vid commit -qm spec > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the spec commit holding the design was refused ($RC)"
git show --format= --name-only HEAD | grep -qx proposals/the-import.md || fail 'the spec commit does not hold the design'
# then: no code and no plan, which is what the skill asks before a hand-over
mkdir -p .vid; printf 'stage name=init state=start session=S at=2026-11-01T00:00:00Z\nstage name=init state=end made=spec session=S at=2026-11-01T01:00:00Z\nstage name=incorporate state=start session=S records=34 at=2026-11-02T00:00:00Z\n' > .vid/metrics-events
case "$(sh "$CHECKS/plan.sh" skeleton 2> "$T/out")" in 'not started '*) ;; *) fail 'plan.sh skeleton does not say not started before any code' ;; esac
printf 'skeleton state=start at=2026-11-03T00:00:00Z\nskeleton state=end at=2026-11-03T01:00:00Z\n' >> .vid/metrics-events; [ "$(sh "$CHECKS/plan.sh" skeleton)" = done ] || fail 'with the code there, plan.sh skeleton still says not started'
# during vid-plan: the line with the plan's rows in one commit, the file in its own after it
printf 'mode: tickets\n' > .vid/RUN-STATE.md; printf '# lawfiles\nBASELINE.md vid-forbidden\nINVENTORY.md vid-inventory\n' > checks/lawfiles; g add checks; g commit -qm lawfiles --no-verify
awk '{ print } /^grammar:/ { print "ROW-001 | behavior | a | (process) | n/a | b | REQ-001 | owed: spec-only — ticket | origin: plan x" }' INVENTORY.md > "$T/iv"; cat "$T/iv" > INVENTORY.md
echo '- Has a technical design: proposals/second.md' >> BASELINE.md; cp "$T/the import.md" proposals/second.md
g add proposals; ci 'the file first'; [ "$RC" != 0 ] && grep -q 'law files are edited but not staged' "$T/out" || fail 'the file went in beside an uncommitted inventory'; g reset -q
g add INVENTORY.md BASELINE.md; ci "the plan's rows"; [ "$RC" = 0 ] || fail "the rows and the line were refused in one commit ($RC)"
g add proposals; ci 'the design'; [ "$RC" = 0 ] && [ "$(git show --format= --name-only HEAD)" = proposals/second.md ] || fail "the file was refused after them ($RC)"
echo 'design-any-door: ok'
