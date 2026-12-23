#!/bin/sh
# Purpose: selftest case — the design round's work copy in ticket mode (checks/design-work.sh), on the toy with a ratified design
# (fixtures/design-work.sh), the real commit check on. (1) A full round alone: `start` copies HEAD's design/ and brief into
# .vid/design/work/; the round's redrawn S01 (a name with spaces), its new S02, its brief and amendment brief and its new surface
# row (an `edits` line) are written there, and the tree stays clean, so another draft (ROW-019's text) lands meanwhile; then `draft`
# copies the files in and applies the row to HEAD's INVENTORY.md, keeping ROW-019's landed text: one draft holding both, the tree
# put back, the work copy kept with its draft's number; it lands. (2) Inside an add: the add's own PRD append and behaviour row are
# in the tree, uncommitted, as the add writes them; the round's canvas S03, its brief row and its surface row stay in the work copy,
# design/ and the brief clean in the tree. A step refused by a bad edits line puts the tree back with the add's own edits kept;
# then `draft --why "/vid add: …"` applies the round's row over the add's tree: the add's one draft holds all of it. (3) As a delta:
# the delta's re-pinned row stays in the work copy; `draft --delta <name>` merges the delta first, then applies the row: one draft
# holding the merged canvas and brief and the re-pinned row. (4) An edits line out of form refuses the step: every path put back,
# no draft, the work copy kept. (5) Another landing changes design/ on HEAD after the round began: `draft` stops (exit 3) with
# nothing written, no draft, HEAD and the tree as they were. (6) An untracked DESIGN-BRIEF.md in the tree, HEAD holding none: the
# step is refused before it writes, the brief's bytes kept. None of the round's own drafts tells of a screen it draws itself as moved
# under (no design-follows line); the add's draft tells of S01, whose requirement it amends and which its round does not draw. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_ROLE 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/design-work.sh"
fail() { echo "design-work-copy: $*" >&2; sed 's/^/    /' "$T/out" >&2 2>/dev/null; exit 1; }
: > "$T/out"
[ -f "$CHECKS/design-work.sh" ] || fail 'checks/design-work.sh is missing: a round in ticket mode has no work copy'
DW=$CHECKS/design-work.sh; K=.vid/design/work; S2='design/screens/S02 New jobs.dc.html'; S3='design/screens/S03 Unsubscribe.dc.html'
dw_toy "$T/toy" > "$T/out" 2>&1 || fail 'the toy could not be built'
printf 'none\n' > "$T/rv"
clean() { [ -z "$(git status --porcelain)" ] || { git status --porcelain > "$T/out"; fail "$1"; }; }
brow() { awk -v r="$2" '/^```$/ && m { print r; m = 0 } /^```vid-design-manifest/ { m = 1 } { print }' "$1" > "$T/db" && cp "$T/db" "$1"; }
# (1) a full round alone
sh "$DW" start > "$T/out" 2>&1 || fail 'start was refused'
[ "$(cat "$K/base" 2>/dev/null)" = "$(git rev-parse HEAD)" ] && cmp -s "$K/$DW_S1" "$DW_S1" && cmp -s "$K/DESIGN-BRIEF.md" DESIGN-BRIEF.md || fail "start did not copy HEAD's design/ and brief with its commit"
dw_s01 'the saved search, its address and the line Check your inbox to confirm' > "$K/$DW_S1"
dw_canvas S02 listed REQ-001 'the new jobs, newest first' > "$K/$S2"
brow "$K/DESIGN-BRIEF.md" 'S02 | listed | REQ-001 | pins: the new jobs, newest first'
printf '# Design amendment brief\n\n```vid-design-amendments\nD-01 | S01/saved | REQ-001 | canvas says: a confirmation line | row says: the saved search | ruling: design wins | status: ruled\n```\n' > "$K/DESIGN-AMENDMENT-BRIEF.md"
printf 'row INVENTORY.md | %s\n' "$(dw_row ROW-022 S02 S02/listed)" > "$K/edits"
sh "$CHECKS/design-join.sh" "$K/DESIGN-BRIEF.md" "$K/design/screens" > "$T/out" 2>&1 || fail 'the work copy does not join clean as a pack'
clean 'the round in the work copy changed the working tree'
sed 's/^\(ROW-019 | .*\)Fails if a digest/\1It reaches a person within a day. Fails if a digest/' INVENTORY.md > "$T/i" && cp "$T/i" INVENTORY.md
dw_land '/vid fix: seen: ROW-019 said nothing of how soon ; right: it reaches a person within a day ; stays: the rest of ROW-019' 'Yes, land it' || { cp "$T/dl" "$T/out"; fail 'another draft could not land while the round was open'; }
grep -q '^landed 1 at ' "$T/dl" || { cp "$T/dl" "$T/out"; fail 'the other draft did not land'; }
dw_plan ROW-022
for f in "$DW_S1" "$S2" DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md; do cp "$K/$f" "$T/want-$(basename "$f")"; done
H=$(git rev-parse HEAD); RC=0; sh "$DW" draft --why '/vid design round: S01 saved drawn again, S02 new' --review "$T/rv" --plan "$T/plan" > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -qx 'draft 2' "$T/out" || fail "the round's draft was refused ($RC)"
! grep -q '^design-follows ' "$T/out" || fail "the round's draft told of the screens it draws itself as if the spec had moved under them"
X=.vid/decide/drafts/2
for f in "$DW_S1" "$S2"; do cmp -s "$X/$f" "$T/want-$(basename "$f")" || fail "the draft does not hold the round's $f"; done
for f in DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md; do cmp -s "$X/files/$f" "$T/want-$f" || fail "the draft does not hold the round's $f"; done
grep -q '^ROW-022 | surface | S02 ' "$X/files/INVENTORY.md" && grep -q '^ROW-019 | .*It reaches a person within a day' "$X/files/INVENTORY.md" || fail "the round's row was not applied to HEAD's INVENTORY.md, keeping the other landing's change"
[ ! -e "$X/design/screens/C00-shell.dc.html" ] || fail 'the draft carries a design file the round did not change'
clean 'the draft left the tree changed'; [ "$(git rev-parse HEAD)" = "$H" ] || fail 'the draft committed'
[ "$(cat "$K/drafted" 2>/dev/null)" = 2 ] && [ -f "$K/base" ] || fail 'the work copy was not kept with its draft number'
RC=0; sh "$CHECKS/land.sh" 2 --words 'Yes, land the round' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -q '^landed 2 at ' "$T/out" || fail "the round's draft did not land ($RC)"
[ "$(git rev-parse "HEAD:$S2")" = "$(git hash-object "$T/want-S02 New jobs.dc.html")" ] || fail 'HEAD does not hold the round'"'"'s new canvas'
# (2) inside an add: the add's own edits in the tree, the round's in the work copy; one draft holds both
sh "$DW" start > "$T/out" 2>&1 && [ "$(cat "$K/base")" = "$(git rev-parse HEAD)" ] && [ ! -f "$K/drafted" ] || fail 'start after a landed round did not open a new work copy at HEAD'
A='A-030 | human | 2026-12-01 | Q: may a subscriber pause the digest? | A: yes — a pause stops every digest until it is lifted | settles: REQ-001'
R='REQ-001 AMENDED | functional | T1 | A subscriber receives one digest per saved search per day, containing only new matches since the last digest, unless the search is paused. | fail-if: a digest repeats a job already delivered for that search, two digests for one search arrive in one day, or a paused search gets a digest | serves: trust in the alert channel — the reason a user hands over an email address | authority: authoritative | source: seed, A-001, A-030 | covers: DIM-notifications | derives: trigger-row | phase: pilot | feature: FEAT-01 | arms: 1 strengthened, 2 retained'
printf 'append "/vid add: pause a search" "review: delta, round 1, 0 findings"\nrow %s\nrow %s\nend\n' "$R" "$A" > "$T/add.edits"
sh "$CHECKS/prd-apply.sh" PRD.md "$T/add.edits" > "$T/out" 2>&1 || fail "the add's PRD append was refused"
awk '/^ROW-020 \|/ { print; print "ROW-026 | behavior | REQ-001 | anonymous | n/a | A paused search gets no digest. Fails if a paused search gets a digest. | REQ-001 | owed: spec-only — ticket | origin: REQ-001"; next } { print }' INVENTORY.md > "$T/i" && cp "$T/i" INVENTORY.md
cp PRD.md "$T/add-prd"; cp INVENTORY.md "$T/add-inv"
dw_canvas S03 paused REQ-001 'the search is paused' > "$K/$S3"
brow "$K/DESIGN-BRIEF.md" 'S03 | paused | REQ-001 | pins: the search is paused'
printf 'row INVENTORY.md | %s\nrow PLAN.md | a row the round may not write\n' "$(dw_row ROW-023 S03 S03/paused)" > "$K/edits"
[ -z "$(git status --porcelain -- design DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md)" ] || fail "the add's round in the work copy changed design/ or a brief in the tree"
dw_plan ROW-023 ROW-026; H=$(git rev-parse HEAD); RC=0
sh "$DW" draft --why '/vid add: pause a search' --review "$T/rv" --plan "$T/plan" > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] && [ ! -d .vid/decide/drafts/3 ] || fail "a step with a bad edits line was not refused ($RC)"
cmp -s PRD.md "$T/add-prd" && cmp -s INVENTORY.md "$T/add-inv" && [ ! -e "$S3" ] && [ -z "$(git status --porcelain -- design DESIGN-BRIEF.md)" ] || fail "the refused step did not put the tree back with the add's own edits kept"
printf 'row INVENTORY.md | %s\n' "$(dw_row ROW-023 S03 S03/paused)" > "$K/edits"; RC=0
sh "$DW" draft --why '/vid add: pause a search' --review "$T/rv" --plan "$T/plan" > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -qx 'draft 3' "$T/out" || fail "the add's draft was refused ($RC)"
grep -q '^design-follows S01/form | .*requirement REQ-001 amended' "$T/out" || fail "the add's draft did not tell of S01/form, whose requirement it amends and which its round does not draw"
! grep -q '^design-follows S03' "$T/out" || fail "the add's draft told of S03/paused, which its own round draws"
X=.vid/decide/drafts/3
grep -q '^REQ-001 AMENDED .*unless the search is paused' "$X/files/PRD.md" && grep -q '^ROW-026 | behavior ' "$X/files/INVENTORY.md" && grep -q '^ROW-023 | surface | S03 ' "$X/files/INVENTORY.md" && cmp -s "$X/$S3" "$K/$S3" || fail "the add's one draft does not hold the add's PRD append and row, and the round's row and canvas"
[ "$(head -n 1 "$X/why")" = '/vid add: pause a search' ] || fail "the add's draft does not carry the add's why"
clean 'the add'"'"'s draft left the tree changed'; [ "$(git rev-parse HEAD)" = "$H" ] || fail 'the add'"'"'s draft committed'
# (3) as a delta: merged first, then its re-pinned row applied
N=2026-12-05-saved; DD=.vid/design-delta/$N; rm -rf "$K"; mkdir -p "$DD/pack"
sh "$DW" start > "$T/out" 2>&1 || fail 'start was refused'
printf '# JobDigest — design delta brief\n\ngrammar: 0.9.2\n\n```vid-design-manifest\nS01 | saved | REQ-001 | pins: the saved search, its address, and a link to edit it\n```\n\n```vid-design-delta\nreplaces | S01/saved | ROW-003\n```\n' > "$DD/DESIGN-DELTA-BRIEF.md"
git show "HEAD:$DW_S1" | sed 's|Check your inbox to confirm</section>|Check your inbox to confirm, and a link to edit it</section>|' > "$DD/pack/S01 Save a search.dc.html"
sed -n 's/^\(ROW-003 | .*to confirm\.\) |/\1 (drawn again in design delta '"$N"') |/p' INVENTORY.md > "$T/r3"; [ -s "$T/r3" ] || fail 'the toy has no ROW-003 to re-pin'
printf 'row INVENTORY.md | %s\n' "$(cat "$T/r3")" > "$K/edits"
clean 'the delta in the work copy changed the working tree'
H=$(git rev-parse HEAD); RC=0; sh "$DW" draft --why "/vid design: S01 saved drawn again ($N)" --review "$T/rv" --delta "$N" > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -qx 'draft 4' "$T/out" && grep -q '^merged: 1 files, 1 rows replaced, 0 rows added' "$T/out" || fail "the delta's draft was refused, or merged nothing ($RC)"
! grep -q '^design-follows ' "$T/out" || fail "the delta's draft told of the state it draws again itself"
X=.vid/decide/drafts/4
cmp -s "$X/$DW_S1" "$DD/pack/S01 Save a search.dc.html" && grep -qx 'S01 | saved | REQ-001 | pins: the saved search, its address, and a link to edit it' "$X/files/DESIGN-BRIEF.md" || fail "the delta's draft does not hold the merged canvas and brief"
grep -q "^ROW-003 | .*(drawn again in design delta $N) |" "$X/files/INVENTORY.md" || fail "the delta's re-pinned row was not applied after the merge"
clean 'the delta'"'"'s draft left the tree changed'; [ "$(git rev-parse HEAD)" = "$H" ] || fail 'the delta'"'"'s draft committed'
# (4) an edits line out of form: every path put back, no draft, the work copy kept
rm -rf "$K"; sh "$DW" start > "$T/out" 2>&1 || fail 'start was refused'
dw_canvas S04 default REQ-002 'the help page' > "$K/design/screens/S04 Help.dc.html"
printf 'line PLAN.md | a line the round may not write\n' > "$K/edits"
RC=0; sh "$DW" draft --why '/vid design round: S04 new' --review "$T/rv" > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] && [ ! -d .vid/decide/drafts/5 ] && [ -f "$K/design/screens/S04 Help.dc.html" ] || fail "a refused step made a draft, or did not keep the work copy ($RC)"
clean 'a refused step left a path written'
# (5) design/ changed on HEAD since the round began: stopped, nothing written
rm -f "$K/edits"; dw_s01 'the saved search, kept' > "$DW_S1"
dw_land '/vid design: S01 saved, kept' 'Yes, land it' && grep -q '^landed 5 at ' "$T/dl" || { cp "$T/dl" "$T/out"; fail 'the landing that changes design/ did not land'; }
H=$(git rev-parse HEAD); RC=0; sh "$DW" draft --why '/vid design round: S04 new' --review "$T/rv" > "$T/out" 2>&1 || RC=$?
[ "$RC" = 3 ] && grep -q 'changed on HEAD since the round began' "$T/out" || fail "a draft over a design changed on HEAD was not stopped ($RC)"
[ ! -d .vid/decide/drafts/6 ] && [ "$(git rev-parse HEAD)" = "$H" ] && [ -f "$K/design/screens/S04 Help.dc.html" ] || fail 'the stopped draft made a draft or a commit, or lost the work copy'
clean 'the stopped draft wrote in the tree'
# (6) an untracked DESIGN-BRIEF.md in the tree, HEAD holding none: the step is refused before it writes, the brief's bytes kept
mkdir "$T/plain"; cd "$T/plain"; git init -q; printf 'a project\n' > README.md; git add -A; git commit -qm 'a project'
sh "$DW" start > "$T/out" 2>&1 || fail 'start was refused in a project with no design'
printf '# DESIGN BRIEF\nthe round'"'"'s brief\n' > "$K/DESIGN-BRIEF.md"; printf 'line PLAN.md | a line the round may not write\n' > "$K/edits"
printf '# DESIGN BRIEF\na brief never committed\n' > DESIGN-BRIEF.md; cp DESIGN-BRIEF.md "$T/own"
RC=0; sh "$DW" draft --why '/vid design round: S01 new' --review "$T/rv" > "$T/out" 2>&1 || RC=$?
cmp -s DESIGN-BRIEF.md "$T/own" || fail "a refused step lost or overwrote the tree's untracked DESIGN-BRIEF.md ($RC)"
[ "$RC" = 1 ] && grep -q 'DESIGN-BRIEF.md' "$T/out" || fail "a step over an untracked DESIGN-BRIEF.md was not refused naming it ($RC)"
exit 0
