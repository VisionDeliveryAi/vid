#!/bin/sh
# Purpose: selftest case — the publish carries the test list and the stages, and the folder is read against ViD's own publish
# (FP-P1 F-43). On the form fixture's toy (fixtures/form.sh), GitHub manual with `layout: one` and `spec-path: upstream/vid`, the
# code repository's main holding the team's older copies of INVENTORY.md and STAGES.md in the folder; ViD's applied commit changing
# both, STAGES.md with a profane word: the export holds INVENTORY.md and STAGES.md, INVENTORY.md the applied commit's blob, STAGES.md
# blanked. Published, its pull request open in the read: lib.sh foldersay says `differs`, `pull request #<p> (export <E12>) is not
# merged yet`, and offers no --applied. Merged: the folder holds the applied version (`holds`), never another commit's. Then the team
# changes PRD.md there: `differs`, naming PRD.md, `changed since ViD's publish of export <E12>`, no --applied; with STAGES.md deleted
# alone (every other file as published): `differs`, naming STAGES.md, never `holds`. A newer `by=hand` line for the folder: said as
# today (no `ViD's publish` words). The applied commit also holds design/café.md, a name git quotes by default. Convicts an export
# without the two files, an --applied offered after ViD's own publish, and an unchanged file with such a name read as changed. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"
fail() { echo "folder-is-own-publish: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
GS=$CHECKS/github.sh; TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the manual toy could not be made'
grep -v '^layout:' .vid/tw/settings > "$T/s"; printf 'layout: one\nspec-path: upstream/vid\n' >> "$T/s"; cat "$T/s" > .vid/tw/settings
C=$T/code.git; V=$(pwd -P)
# dv <message>: the team's clone ($T/dev) committed and pushed to the code repository's main
dv() { ( cd "$T/dev" && git add -A && g commit -qm "$1" && git push -q origin main 2>/dev/null ) || fail "the team's commit '$1' could not be pushed"; }
# the team's older copies in the folder
mkdir -p "$T/dev/upstream/vid"; cp INVENTORY.md STAGES.md "$T/dev/upstream/vid/"; dv 'our copies of the test list and the stages'
# ViD's applied commit: both changed, STAGES.md with a profane word
printf '\nThe test list, kept current.\n' >> INVENTORY.md; printf '\nA damn fine stage card.\n' >> STAGES.md
mkdir -p design; printf 'A note of the design.\n' > design/café.md; g add design; g commit -qam 'the lists changed'; git rev-parse HEAD > .vid/tw/applied; A=$(git rev-parse HEAD)
sh "$GS" spec-export > "$T/out" 2>&1 || fail 'the export failed'; E=$(awk '$1 == "export" { v = $2 } END { print v }' .vid/tw/log); E12=$(printf %.12s "$E"); SG=.vid/spec.git
[ "$(git --git-dir="$SG" rev-parse -q --verify "$E:INVENTORY.md")" = "$(git rev-parse "$A:INVENTORY.md")" ] || fail "the export does not hold the applied commit's INVENTORY.md"
git --git-dir="$SG" cat-file -e "$E:STAGES.md" 2>/dev/null || fail 'the export does not hold STAGES.md'
git --git-dir="$SG" show "$E:STAGES.md" | grep -q 'A (a word) fine stage card' && ! git --git-dir="$SG" show "$E:STAGES.md" | grep -qi 'damn' || fail 'the exported STAGES.md is not blanked'
# fs: the read, the folder's read and foldersay's line, into $T/out
fs() { sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || fail "the read failed ($1)"; sh "$GS" spec-folder > "$T/out" 2>&1 || fail "the folder's read failed ($1)"
  sh -c '. "$1/lib.sh"; foldersay' x "$CHECKS" > "$T/out" 2>&1 || fail "foldersay failed ($1)"; }
# published, its pull request open: not merged yet, no --applied
sh "$GS" spec-publish > "$T/out" 2>&1 || fail 'the publish failed'; P=$(sed -n 's/^spec-published pr=\([0-9]*\) .*/\1/p' .vid/tw/log | tail -n 1)
fs 'the pull request open'; grep -q "^differs${TB}.*pull request #$P (export $E12) is not merged yet" "$T/out" && ! grep -q -- '--applied' "$T/out" || fail "with ViD's pull request open the line is not its own: $(cat "$T/out")"
# merged: the folder holds the applied version
git --git-dir="$C" update-ref refs/heads/main "$(git --git-dir="$C" rev-parse "refs/heads/vid-spec/$E12")"; echo MERGED > "$FAKEGH/prs/$P/state"
( cd "$T/dev" && git pull -q origin main 2>/dev/null ) || fail "the team's clone could not take main"
fs 'merged'; grep -q "^holds${TB}upstream/vid " "$T/out" || fail "after ViD's merged publish the folder is not said to hold the applied version: $(cat "$T/out")"
# the team changes PRD.md: named, no --applied
printf 'A line of the team.\n' >> "$T/dev/upstream/vid/PRD.md"; dv 'our line'
fs 'PRD.md changed'; grep -q "^differs${TB}.*PRD.md.*: changed since ViD's publish of export $E12" "$T/out" && ! grep -q -- '--applied' "$T/out" || fail "a changed file after ViD's publish is not named, or --applied is offered: $(cat "$T/out")"
# STAGES.md deleted alone: never holds, named
( cd "$T/dev" && git checkout -q HEAD~1 -- upstream/vid/PRD.md && git rm -q upstream/vid/STAGES.md ) || fail 'the scene could not be made'; dv 'our folder without the stages'
fs 'STAGES.md deleted'; grep -q "^differs${TB}.*STAGES.md: changed since ViD's publish of export $E12" "$T/out" || fail "a folder missing an exported file is not named: $(cat "$T/out")"
# a newer hand publish: said as today
printf 'spec-published pr=- export=%s path=upstream/vid stamp=- at=2099-01-01T00:00:00Z by=hand\n' "$E12" >> .vid/tw/log
fs 'a hand publish'; ! grep -q "ViD's publish\|not merged yet" "$T/out" || fail "after a hand publish the line is not today's: $(cat "$T/out")"
exit 0
