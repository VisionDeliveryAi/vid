#!/bin/sh
# Purpose: selftest case — the spec moves, the design is told (checks/design-follows.sh), on the toy with a ratified design
# (fixtures/design-work.sh: S01 form and saved cite REQ-001; C00 cites REQ-012). With nothing changed it prints nothing. A PRD
# given by --prd that amends REQ-001's statement alone, its fail-if unchanged, gives S01/form and S01/saved their lines. Then, in
# the tree: REQ-001 amended by a PRD append, a behaviour row ROW-024 added on S01/saved, and a surface row ROW-025 added for S05,
# which no marker draws. Each yields its line naming the screen or state and its rows: S01/form and S01/saved for the requirement
# (S01/saved naming ROW-003, its surface row, and ROW-024), S05/default for the unmarked surface row; C00 gets none. The door's
# draft of that change prints the same lines (its dry run passed), and neither run writes anything: the tree, design/ included, is
# the same before and after. Text half, gated on ViD's skills beside checks/: vid-fix and vid-add name design-follows.sh. Env: CHECKS.
# selftest-reads: the files skills/vid-fix/SKILL.md, skills/vid-add/SKILL.md — the skill texts it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_ROLE 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/design-work.sh"
fail() { echo "design-follows-spec: $*" >&2; sed 's/^/    /' "$T/out" >&2 2>/dev/null; exit 1; }
: > "$T/out"
[ -f "$CHECKS/design-follows.sh" ] || fail 'checks/design-follows.sh is missing: a spec change says nothing of the screens it moves under'
DF=$CHECKS/design-follows.sh
dw_toy "$T/toy" > "$T/out" 2>&1 || fail 'the toy could not be built'
snap() { find . -name .git -prune -o -type f ! -path './.vid/*' -exec cksum {} + | sort; }
sh "$DF" > "$T/out" 2>&1 || fail 'design-follows.sh failed on an unchanged spec'
[ ! -s "$T/out" ] || fail 'design-follows.sh printed a line for an unchanged spec'
# a statement-only amendment of the cited requirement (its fail-if unchanged), in a PRD given by --prd
A1='A-031 | human | 2026-12-02 | Q: when does the digest go out? | A: in the morning | settles: REQ-001'
R1='REQ-001 AMENDED | functional | T1 | A subscriber receives one digest per saved search each morning, containing only new matches since the last digest. | fail-if: a digest repeats a job already delivered for that search, or two digests for one search arrive in one day | serves: trust in the alert channel — the reason a user hands over an email address | authority: authoritative | source: seed, A-001, A-031 | covers: DIM-notifications | derives: trigger-row | phase: pilot | feature: FEAT-01 | arms: 1 retained, 2 retained'
cp PRD.md "$T/prd-s"; printf 'append "the owner'"'"'s correction: the digest goes out in the morning" "review: delta, round 1, 0 findings"\nrow %s\nrow %s\nend\n' "$R1" "$A1" > "$T/es"
sh "$CHECKS/prd-apply.sh" "$T/prd-s" "$T/es" > "$T/out" 2>&1 || fail 'the statement-only PRD append was refused'
[ "$(sh "$CHECKS/prd.sh" --failifs "$T/prd-s" | grep '^REQ-001')" = "$(sh "$CHECKS/prd.sh" --failifs PRD.md | grep '^REQ-001')" ] || fail "the statement-only amendment changed REQ-001's fail-if"
sh "$DF" --prd "$T/prd-s" > "$T/out" 2>&1 || fail 'design-follows.sh failed on a statement-only amendment'
grep -qx 'design-follows S01/form | rows - | requirement REQ-001 amended' "$T/out" && grep -qx 'design-follows S01/saved | rows ROW-003 | requirement REQ-001 amended' "$T/out" || fail 'a statement-only amendment of the requirement S01 cites gave no line'
# the three moves, in the tree
A='A-030 | human | 2026-12-01 | Q: may a subscriber pause the digest? | A: yes — a pause stops every digest until it is lifted | settles: REQ-001'
R='REQ-001 AMENDED | functional | T1 | A subscriber receives one digest per saved search per day, containing only new matches since the last digest, unless the search is paused. | fail-if: a digest repeats a job already delivered for that search, two digests for one search arrive in one day, or a paused search gets a digest | serves: trust in the alert channel — the reason a user hands over an email address | authority: authoritative | source: seed, A-001, A-030 | covers: DIM-notifications | derives: trigger-row | phase: pilot | feature: FEAT-01 | arms: 1 strengthened, 2 retained'
printf 'append "the owner'"'"'s correction: pause a search" "review: delta, round 1, 0 findings"\nrow %s\nrow %s\nend\n' "$R" "$A" > "$T/e"
sh "$CHECKS/prd-apply.sh" PRD.md "$T/e" > "$T/out" 2>&1 || fail 'the PRD append was refused'
awk '/^ROW-020 \|/ { print; print "ROW-024 | behavior | S01 | anonymous | S01/saved | A paused search shows as paused on its saved state. Fails if a paused search shows as active. | REQ-001 | owed: spec-only — ticket | origin: REQ-001"; print "ROW-025 | surface | S05 | anonymous | S05/default | The S05/default state shows the paused searches. | REQ-001, S05/default | owed: spec-only — ticket | origin: REQ-001"; next } { print }' INVENTORY.md > "$T/i" && cp "$T/i" INVENTORY.md
snap > "$T/before"
sh "$DF" > "$T/got" 2>&1 || { cp "$T/got" "$T/out"; fail 'design-follows.sh failed'; }
cp "$T/got" "$T/out"
grep -qx 'design-follows S01/form | rows - | requirement REQ-001 amended' "$T/got" || fail 'the amended requirement S01/form cites gave no line'
grep -q '^design-follows S01/saved | rows ROW-003,ROW-024 | ' "$T/got" && grep '^design-follows S01/saved ' "$T/got" | grep -q 'row ROW-024 added' && grep '^design-follows S01/saved ' "$T/got" | grep -q 'requirement REQ-001 amended' || fail 'S01/saved: no line naming the amended requirement, the row added on it, and its rows'
grep -qx 'design-follows S05/default | rows ROW-025 | surface row ROW-025 added, no marker draws it' "$T/got" || fail 'the surface row with no marker gave no line'
! grep -q '^design-follows C00' "$T/got" || fail 'a marker whose requirement did not move got a line'
[ "$(grep -c . "$T/got")" = 3 ] || fail 'not one line per screen or state moved'
snap > "$T/after"; cmp -s "$T/before" "$T/after" || fail 'design-follows.sh wrote in the project'
# the door's dry run prints them
dw_plan ROW-024 ROW-025; printf 'none\n' > "$T/rv"; RC=0
sh "$CHECKS/land.sh" draft --review "$T/rv" --why "/vid fix: seen: no pause ; right: a search can be paused ; stays: the rest (the owner's words)" --plan "$T/plan" > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -qx 'draft 1' "$T/out" || fail "the door's draft was refused ($RC)"
grep '^design-follows ' "$T/out" > "$T/door" || :
cmp -s "$T/door" "$T/got" || fail "the door's dry run did not print the design-follows lines"
[ -z "$(git status --porcelain -- design DESIGN-BRIEF.md)" ] && [ "$(git ls-files --others --exclude-standard -- design | grep -c . || true)" = 0 ] || fail 'the door wrote under design/'
# text half: vid-fix and vid-add say it at once
F="$CHECKS/../skills/vid-fix/SKILL.md"; D="$CHECKS/../skills/vid-add/SKILL.md"
if [ -f "$F" ] && [ -f "$D" ]; then
  grep -q 'design-follows\.sh' "$F" || fail 'vid-fix does not run design-follows.sh where the spec'"'"'s rows change'
  grep -q 'design-follows\.sh' "$D" || fail 'vid-add does not run design-follows.sh where the spec'"'"'s rows change'
fi
exit 0
