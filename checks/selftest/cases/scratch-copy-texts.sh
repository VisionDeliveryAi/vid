#!/bin/sh
# Purpose: selftest case — where ViD's working files go, the texts (INIT-FIXES-6 part 1). Convicts unless a stage plan is tried, and a drawing's
# brief checked, under `.vid/tmp/`; init's own helper files go there, before any hook can say so; and a fresh agent started from Codex, or by a PRD
# made alone in a folder without `.vid/`, is told its folder and what it may delete; and unless no text sends a copy "outside the repository". The
# copy as vid-stage says it: in the project's `.vid/tmp/`, a repository of its own, each command in a subshell, the stages are the copy's, a text
# corrected and added again is read, and the project's own stages and its record are as they were. Env: CHECKS.
# selftest-reads: the files skills/vid-stage/SKILL.md, skills/vid-design/SKILL.md, skills/vid-init/SKILL.md, skills/vid-create-prd/SKILL.md, skills/CODEX.md — the texts it reads by name; checks/ copied into its scratch folder
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "scratch-copy-texts: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
S=$CHECKS/../skills
if [ -d "$S/vid-stage" ]; then
  says() { tr '\n' ' ' < "$S/$1" | tr -s ' ' | grep -qF -- "$2" || fail "$1 does not say: $2"; }
  says vid-stage/SKILL.md "Write it into a scratch copy, \`.vid/tmp/<rung>/\`, a git repository of its own (\`git init\`, and \`git add -A\` after each writing: else the checks read the project's saved plan)"
  says vid-stage/SKILL.md "Each command there runs in a subshell, \`( cd .vid/tmp/<rung> && … )\`, because ViD's scripts take the copy for the project."
  ! tr '\n' ' ' < "$S/vid-stage/SKILL.md" | tr -s ' ' | grep -qF 'scratch copy outside the repository' || fail 'vid-stage still sends the copy outside the repository'
  says vid-design/SKILL.md "with a copy of the request's brief in a folder of its own under \`.vid/tmp/\`"; says vid-design/SKILL.md 'into a folder named as the delta under `.vid/tmp/`'
  says vid-init/SKILL.md 'is written under `.vid/tmp/`, never in `/tmp`, as UTF-8'
  L='and nowhere else, unless your task gives you a folder of your own. Delete nothing outside the project or worktree you work in, that folder and one your task gave you."'
  says CODEX.md "$L"; says vid-create-prd/SKILL.md "make a new folder with \`mktemp -d\` for each reader you start, and say in its prompt: \"Your scratch files go in <that folder>/ $L"
fi
. "$CHECKS/selftest/fixtures/overview-toy.sh"; ov_toy "$T/toy"; P=$PWD; W=.vid/tmp/a
n() { ( cd "$W" && sh checks/stages.sh counts ) > "$T/out" 2>&1 || fail 'the copy gives no counts'; sed -n 's/^stage 1 .* | //p' "$T/out"; }
old=$(sh "$CHECKS/stages.sh" counts); git status --porcelain > "$T/before"
mkdir -p $W; cp PRD.md INVENTORY.md $W/; cp -R "$CHECKS" $W/checks; sed 's/^STAGE-1 | the basics/STAGE-1 | the small one/' STAGES.md > $W/STAGES.md
( cd $W && git init -q && git add -A && sh checks/stages.sh check ) > "$T/out" 2>&1 || fail 'the copy does not pass'
[ "$(n)" = 'the small one' ] || fail "the copy's stages are not read"
sed 's/^STAGE-1 | the small one/STAGE-1 | the smaller one/' $W/STAGES.md > "$T/x"; cp "$T/x" $W/STAGES.md; ( cd $W && git add -A ); [ "$(n)" = 'the smaller one' ] || fail 'a text written again is not read'
[ "$PWD" = "$P" ] && [ "$(sh "$CHECKS/stages.sh" counts)" = "$old" ] || fail "the project's own stages are not as they were"
git status --porcelain | cmp -s - "$T/before" || { git status --porcelain > "$T/out"; fail 'the copy stands in the record of the project'; }
exit 0
