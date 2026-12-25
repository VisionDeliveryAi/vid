#!/bin/sh
# Purpose: selftest case — the people's names stay private. A toy project whose .vid/next/people (the owner's list of the
# people) and .vid/next/slack-names (the chat name list) hold a made-up name, and a restore's backup copy of both under
# .vid/replaced/<time>/next/. Convicts unless: `share.sh build` succeeds and no file of the bundle holds the name, both files
# and both copies listed as left out, with why, as are the folders of people's own words, .vid/round/said, look and decide; `export.sh` writes a run export holding neither file and no file holding the
# name, in ticket mode too;
# on the ticket writer's toy, `github.sh state-save` (fake gh) saves both, so a restore keeps the list; and, where ViD's own
# skills sit beside checks/, vid-sort reads the list by its path, `.vid/next/people`, and vid-slack takes a mention's handle
# from it and never looks a person up. Env: CHECKS.
# selftest-reads: the files skills/vid-sort/SKILL.md, skills/vid-slack/SKILL.md — the skill texts it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "people-private: $*" >&2; cat "$T/out" >&2 2>/dev/null || true; exit 1; }
NM='Quillon Vantreck'
export CLAUDE_CONFIG_DIR="$T/claude"; mkdir -p "$CLAUDE_CONFIG_DIR/projects"
P=$T/proj; mkdir -p "$P/checks" "$P/.vid/next" "$P/.vid/replaced/20261201T000000Z/next"; cd "$P"; git init -q
for c in share.sh export.sh plan.sh event.sh; do cp "$CHECKS/$c" checks/; done
printf '.vid/\n' > .gitignore; printf 'v1\n' > a.txt
git -c user.email=vid@selftest -c user.name=vid add -A; git -c user.email=vid@selftest -c user.name=vid commit -qm root
printf 'run: active\nsession: S1\n' > .vid/RUN-STATE.md
printf 'stage name=develop state=start session=S1 records=33 at=2026-12-01T09:00:00Z\n' > .vid/metrics-events
people() { printf '%s\tqvantreck\tquillon.v\tthe feeds and the mail provider\t-\n' "$NM" > "$1/people"; printf 'quillon.v\tU0QV7\t%s\n' "$NM" > "$1/slack-names"; }
mkdir -p .vid/round/said .vid/round/look .vid/round/decide/Q1; echo "$NM: who shows them round?" | tee .vid/round/said/1.md .vid/round/decide/Q1/question > .vid/round/look/chat   # people's own words, and the answers made from them
people .vid/next; people .vid/replaced/20261201T000000Z/next
printf 'a note that names nobody\n' > .vid/next/notes
# 1. the share bundle
sh checks/share.sh build --run 2026-12-people > "$T/out" 2>&1 || fail 'the share build failed'
B=.vid/shares/2026-12-people; [ -d "$B" ] || fail 'no bundle'
[ -f "$B/records/.vid/next/notes" ] || fail 'the bundle lost the next folder'"'"'s other records'
grep -rlF "$NM" "$B" > "$T/hits" 2>/dev/null || true
[ -s "$T/hits" ] && { cp "$T/hits" "$T/out"; fail 'the name is in the share bundle'; }
for f in next/people next/slack-names replaced/20261201T000000Z/next/people replaced/20261201T000000Z/next/slack-names; do
  [ ! -e "$B/records/.vid/$f" ] || fail "the bundle holds .vid/$f"
  grep -rqF "$f: the people list or the chat name list: names, never shared" "$B" || fail "the bundle does not list .vid/$f as left out, with why"; done
for f in round/said round/look round/decide; do [ ! -e "$B/records/.vid/$f" ] && grep -rqF ".vid/$f: people's own words" "$B" || fail "the bundle holds .vid/$f, or does not list it as left out, with why"; done
# 2. the run export
sh checks/export.sh > "$T/out" 2>&1 || fail 'the export failed'
E=$(ls -d .vid/exports/*/ 2>/dev/null | head -n 1); [ -n "$E" ] || fail 'no export'
grep -rlF "$NM" "$E" > "$T/hits" 2>/dev/null || true
[ -s "$T/hits" ] && { cp "$T/hits" "$T/out"; fail 'the name is in the run export'; }
find "$E" \( -name people -o -name slack-names \) -print > "$T/hits"
[ -s "$T/hits" ] && { cp "$T/hits" "$T/out"; fail 'the run export holds the people list or the chat name list'; }
[ -f "$E/vid/home/next/notes" ] || { find "$E" -name notes > "$T/out"; fail 'the export lost the next folder'"'"'s other records'; }
# in ticket mode too
rm -rf .vid/exports; printf 'mode: tickets\n' >> .vid/RUN-STATE.md
sh checks/export.sh > "$T/out" 2>&1 || fail 'the export in ticket mode failed'
E=$(ls -d .vid/exports/*/ 2>/dev/null | head -n 1); [ -n "$E" ] || fail 'no export in ticket mode'
find "$E" \( -name people -o -name slack-names \) -print > "$T/hits"
[ -s "$T/hits" ] && { cp "$T/hits" "$T/out"; fail 'the run export in ticket mode holds the people list or the chat name list'; }
[ -f "$E/vid/home/next/notes" ] || fail 'the export in ticket mode lost the next folder'"'"'s other records'
# 3. the records saved: both kept
. "$CHECKS/selftest/fixtures/tw-toy.sh"
tw_toy "$T/toy" > /dev/null 2>&1; GS=$CHECKS/github.sh
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$GS" state-restore > "$T/out" 2>&1 || fail 'a first session was refused'
mkdir -p .vid/next .vid/round/decide/Q1; people .vid/next; echo "$NM asks" > .vid/round/decide/Q1/question
sh "$GS" state-save > "$T/out" 2>&1 || fail 'state-save failed'
SR=$T/gh/repos/owner%code-spec/remote.git; ! git -C "$SR" ls-tree -r --name-only refs/heads/vid-state/records | grep -q 'decide/Q1' || fail 'state-save saved the folder of a decision'
for f in next/people next/slack-names; do
  git -C "$SR" show "refs/heads/vid-state/records:$f" 2>/dev/null | grep -qF "$NM" || fail "state-save did not save $f"; done
# 4. the skills
R="$CHECKS/../skills"
if [ -d "$R" ]; then
  grep -qF '.vid/next/people' "$R/vid-sort/SKILL.md" || fail 'vid-sort does not read the people list'
  grep -qF '.vid/next/people' "$R/vid-slack/SKILL.md" || fail "vid-slack does not take a mention's handle from the people list"
  grep -qF 'look the person up' "$R/vid-slack/SKILL.md" && fail 'vid-slack still looks a person up'
  grep -qF 'never look a person up' "$R/vid-slack/SKILL.md" || fail 'vid-slack does not say it never looks a person up'
fi
exit 0
