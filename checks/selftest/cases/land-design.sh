#!/bin/sh
# Purpose: selftest case — the landing carries the design (BL-B3 R8), checks/land.sh on the writer's toy in GitHub auto and the fake
# gh, with the real pre-commit hook and the real lawfiles, its courts stood in for. The toy is given a ratified design (DESIGN-BRIEF.md's
# manifest, a per-screen pack whose canvas `S01 Save a search.dc.html` holds a space, its index.json). A merged design delta, made by
# hand in the tree (S01's saved state drawn again in that canvas, a new canvas `S02 New jobs.dc.html`, index.json listing it, the
# manifest's swapped and added rows, DESIGN-AMENDMENT-BRIEF.md, ROW-003 re-pinned, a new surface row ROW-022 placed in S03, a decision
# labelled with it) is drafted: the draft records <n>/design/ (each changed or new file at its path) and <n>/files/ (DESIGN-BRIEF.md,
# DESIGN-AMENDMENT-BRIEF.md), and puts design/ back as HEAD holds it (the new canvas gone, the replaced one as HEAD's). Its landing makes,
# oldest first, the PRD's commit (DESIGN-AMENDMENT-BRIEF.md), one law commit holding the design files, DESIGN-BRIEF.md and INVENTORY.md
# (the hook refuses design/ without VID_ROLE=fix, so its passing shows the role), and DECISIONS.md last. A draft deleting a design file
# is refused, nothing made. A second draft of design files alone: its landing refused by the dry run leaves design/ as HEAD holds it;
# refused at the live commit after the dry run passed, it is rolled back, design/ as HEAD holds it; then it lands as one law commit.
# The toy's design joins clean (C00's row and its components canvas, an amendment brief whose lines are landed), and the dry run runs the
# join: a draft drawing a screen the manifest does not hold is refused, nothing made. A full round's draft (`/vid design round: …`)
# changing S02 and index.json and deleting S03, with DESIGN-BRIEF.md and DESIGN-AMENDMENT-BRIEF.md and an amended REQ-001 (cited by
# S03's marker and by S01's and C00's, unchanged), records the deletion and puts S03 back, its notice naming S01/saved and C00/buttons and
# neither S03/done (deleted) nor S02/listed (drawn again); refused at its law commit it is rolled back with S03 restored; then it lands, S03 gone from HEAD and the tree. Last, a changed
# look counts: inventory.sh impact --tickets resets ROW-003 (S01/saved) for its section's text, by --design or the tree, ROW-022
# (S02/listed) for its canvas's head, and ROW-003 for a token its canvas uses; draft 1 counts ROW-003 once, draft 2 counts ROW-022; a style
# after the last section's root, changed, resets both S01 rows (ROW-003 and a ROW-024 on S01/form), once each. A canvas the after
# deletes counts nothing: with S02's canvas using the token S01's uses, S01's canvas deleted and the token changed reset ROW-022
# alone, given as an overlay with its --deleted list (other lines in it ignored), as a draft's count (land.sh count), and as the
# working tree with no --design. No other draft here prints a design-follows line: a design's own landing is not the spec moving under it.
# Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_ROLE 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "land-design: $*" >&2; sed 's/^/    /' "$T/out" >&2 2>/dev/null; exit 1; }
: > "$T/out"; LS=$CHECKS/land.sh; S1='design/screens/S01 Save a search.dc.html'; S2='design/screens/S02 New jobs.dc.html'; S3='design/screens/S03 Unsubscribe.dc.html'
tw_toy "$T/toy"; tw_skel || fail "the skeleton round failed: $(cat "$T/werr" "$T/sk" 2>/dev/null | tail -n 3)"
# the ratified design, committed before the hook is on
printf '# JobDigest — DESIGN BRIEF\ngrammar: 0.9.2\n\n```vid-design-manifest\nS01 | form | REQ-001 | pins: the search field, the save button\nS01 | saved | REQ-001 | pins: the saved search, its address, Check your inbox to confirm\nC00 | buttons | REQ-001 | pins: the save button\n```\n\nThe rest of the brief.\n' > DESIGN-BRIEF.md
mkdir -p design/screens
printf '<!doctype html>\n<html><head><link rel="stylesheet" href="tokens.css"><style>body { color: var(--ink); }</style></head><body>\n<!-- @screen S01 state=form reqs=REQ-001 -->\n<section data-element="search-form">the search field, the save button</section>\n<!-- @screen S01 state=saved reqs=REQ-001 -->\n<section data-element="saved-note">the saved search, its address</section>\n</body></html>\n' > "$S1"
printf '{\n  "layout": "per-screen",\n  "files": ["S01 Save a search.dc.html", "C00 Components.dc.html"],\n  "components": {}\n}\n' > design/screens/index.json
printf '<!doctype html>\n<html><head><link rel="stylesheet" href="tokens.css"></head><body>\n<!-- @screen C00 state=buttons reqs=REQ-001 -->\n<section data-element="buttons">the save button</section>\n</body></html>\n' > 'design/screens/C00 Components.dc.html'
printf ':root { --ink: #222; }\n' > design/screens/tokens.css
g add -A && g commit -qm 'the ratified design' || fail 'the design could not be committed'
# the real commit check and the real lawfiles, the courts stood in for; a court refuses while .vid/selftest-fail/<court> exists (the
# dry run's scratch copy takes .vid/), or with `live` in it, only outside the dry run's copy (its folder sc), and with `design` in it,
# only a commit staging a change under design/
mkdir -p checks/hooks .ran
for c in placement conformance imports seams inventory census design-cite prd harness; do
  printf '#!/bin/sh\n# Purpose: stub court %s\nmkdir -p .ran; : > .ran/%s\nf=.vid/selftest-fail/%s\nif [ -f "$f" ] && { ! grep -q live "$f" || [ "$(basename "$PWD")" != sc ]; } && { ! grep -q design "$f" || git diff --cached --name-only -- design/ | grep -q .; }; then echo "%s refuses" >&2; exit 1; fi\necho "%s ok"\n' "$c" "$c" "$c" "$c" "$c" > "checks/$c.sh"; done
cp "$CHECKS/hooks/pre-commit" checks/hooks/pre-commit; cp "$CHECKS/labels.sh" checks/labels.sh; cp "$CHECKS/lawfiles" checks/lawfiles
printf '.ran/\n' >> .gitignore; g add -A && g commit -qm 'the commit check and its stand-in courts' || fail 'the hook could not be committed'
git config core.hooksPath checks/hooks
# the merged delta, by hand: S01/saved drawn again (the canvas's head and its form state as they were), a new canvas, index.json, the manifest
cp "$S1" "$T/s1-head"; sed 's/the saved search, its address/the saved search, its address and the line Check your inbox to confirm/' "$T/s1-head" > "$S1"
printf '<!doctype html>\n<html><head><link rel="stylesheet" href="tokens.css"></head><body>\n<!-- @screen S02 state=listed reqs=REQ-001 -->\n<section data-element="new-jobs">the new jobs, newest first</section>\n</body></html>\n' > "$S2"
printf '{\n  "layout": "per-screen",\n  "files": ["S01 Save a search.dc.html", "S02 New jobs.dc.html", "C00 Components.dc.html"],\n  "components": {}\n}\n' > design/screens/index.json
awk '/^S01 \| saved \|/ { print "S01 | saved | REQ-001 | pins: the saved search, its address and the line Check your inbox to confirm"; next } /^```$/ && m { print "S02 | listed | REQ-001 | pins: the new jobs, newest first"; m = 0 } /^```vid-design-manifest/ { m = 1 } { print }' DESIGN-BRIEF.md > "$T/db" && cp "$T/db" DESIGN-BRIEF.md
printf '# Design amendment brief\n\n```vid-design-amendments\nAM-1 | S01/saved: the confirmation line drawn again | ruling: design wins | status: landed\n```\n' > DESIGN-AMENDMENT-BRIEF.md
awk '/^ROW-003 \|/ { sub(/to confirm\. \|/, "to confirm. (drawn again in design delta 2026-12-03-saved) |") } /^ROW-020 \|/ { print; print "ROW-022 | surface | S02 | anonymous | S02/listed | The S02/listed state, as drawn, shows the new jobs, newest first. | REQ-001, S02/listed | owed: spec-only — ticket | origin: design 2026-12-03 S02/listed"; next } { print }' INVENTORY.md > "$T/inv" && cp "$T/inv" INVENTORY.md
grep -q 'drawn again in design delta 2026-12-03-saved' INVENTORY.md || fail 'ROW-003 was not re-pinned in the toy'
printf -- '- **D-005** the new jobs are listed newest first | why: a reader looks for today | enforced: convention | applies-to: ROW-022\n' >> DECISIONS.md
sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed '1d;$d' | sed 's/^\(step S03 .*rows: [^|]*HOS-005\) /\1 ROW-022 /; s/^\(needs ROW-006 .*HOS-005\) /\1 ROW-022 /' > "$T/plan"
grep -q 'HOS-005 ROW-022 |' "$T/plan" || fail 'the plan block does not place ROW-022 in S03'
for f in "$S1" "$S2" design/screens/index.json DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md; do cp "$f" "$T/want-$(basename "$f")"; done
B=$(git rev-parse HEAD); printf 'none\n' > "$T/rv"
# the draft: design/ recorded, and put back as HEAD holds it
RC=0; sh "$LS" draft --review "$T/rv" --why '/vid design: S01 saved drawn again, S02 new' --plan "$T/plan" > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -qx 'draft 1' "$T/out" || fail "the draft was refused ($RC)"
! grep -q '^design-follows ' "$T/out" || fail 'draft 1 told of the screens it draws itself as if the spec had moved under them'
X=.vid/decide/drafts/1
grep -qx 'reset ROW-003' "$X/count" || { cat "$X/count" >> "$T/out"; fail 'draft 1 does not count ROW-003 reset, once'; }
for f in "$S1" "$S2" design/screens/index.json; do cmp -s "$X/$f" "$T/want-$(basename "$f")" || fail "the draft did not record its design file at $X/$f"; done
[ ! -e "$X/design/screens/tokens.css" ] || fail 'the draft recorded a design file it does not change'
for f in DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md; do cmp -s "$X/files/$f" "$T/want-$f" || fail "the draft did not record $f in its files/"; done
[ ! -e "$S2" ] || fail 'the draft left its new canvas in the tree'
[ "$(git hash-object "$S1")" = "$(git rev-parse "HEAD:$S1")" ] && [ "$(git hash-object DESIGN-BRIEF.md)" = "$(git rev-parse HEAD:DESIGN-BRIEF.md)" ] || fail 'the draft did not put the replaced canvas and DESIGN-BRIEF.md back as HEAD holds them'
[ ! -e DESIGN-AMENDMENT-BRIEF.md ] && [ -z "$(git status --porcelain)" ] || { git status --porcelain > "$T/out"; fail 'the draft left the tree changed'; }
[ "$(git rev-parse HEAD)" = "$B" ] || fail 'the draft committed'
# the landing: the PRD's commit, one law commit with the design, DECISIONS.md last; through the hooks
rm -rf .ran; RC=0; sh "$LS" 1 --words 'Yes, land the design' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -q '^landed 1 at ' "$T/out" || fail "the landing was refused ($RC)"
[ -f .ran/inventory ] || fail 'the real commits did not run the hook'
git log --reverse --format=%s "$B..HEAD" | sed -n 's/^Land draft 1, \([^:]*\):.*/\1/p' | paste -sd '|' - > "$T/order"
[ "$(cat "$T/order")" = 'the PRD|the law|the decisions' ] || { cp "$T/order" "$T/out"; fail "the landing's commits are not, oldest first, the PRD, the law, the decisions"; }
for c in $(git rev-list --reverse "$B..HEAD"); do git diff-tree -z --no-commit-id --name-only -r "$c" | tr '\0' '\n' | sort | paste -sd '+' -; done | paste -sd '|' - > "$T/files"
[ "$(cat "$T/files")" = "DESIGN-AMENDMENT-BRIEF.md|DESIGN-BRIEF.md+INVENTORY.md+$S1+$S2+design/screens/index.json|DECISIONS.md" ] || { cp "$T/files" "$T/out"; fail "the landing's commits do not carry the files the law asks, each in its group"; }
for f in "$S1" "$S2" design/screens/index.json DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md; do [ "$(git rev-parse "HEAD:$f")" = "$(git hash-object "$T/want-$(basename "$f")")" ] || fail "HEAD does not hold the draft's $f"; done
[ -z "$(git status --porcelain)" ] || { git status --porcelain > "$T/out"; fail 'the landing left the tree changed'; }
# a draft deleting a design file: refused, nothing made
H1=$(git rev-parse HEAD); rm "$S2"
RC=0; sh "$LS" draft --review "$T/rv" --why '/vid design: S02 removed' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] && grep -q 'a design file is removed only by a full design round' "$T/out" || fail "a draft deleting a design file was not refused ($RC)"
[ ! -d .vid/decide/drafts/2 ] && [ "$(git rev-parse HEAD)" = "$H1" ] || fail 'the refused deletion made a draft or a commit'
git checkout -q HEAD -- "$S2"
# a draft whose design the join refuses (a screen the manifest does not hold): refused at its dry run, nothing made, the tree kept
S4='design/screens/S04 Extra.dc.html'
printf '<!doctype html>\n<html><head></head><body>\n<!-- @screen S04 state=shown reqs=REQ-001 -->\n<section data-element="extra">an extra screen</section>\n</body></html>\n' > "$S4"
RC=0; sh "$LS" draft --review "$T/rv" --why '/vid design: S04 drawn' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] && grep -q 'the design join refuses' "$T/out" && grep -q 'S04/shown' "$T/out" || fail "a draft whose design the join refuses was not refused at its dry run, naming it ($RC)"
[ ! -d .vid/decide/drafts/2 ] && [ "$(git rev-parse HEAD)" = "$H1" ] && [ -f "$S4" ] || fail 'the draft the join refused made a draft or a commit, or did not keep the tree'
rm "$S4"
# a second draft, design files alone: S02 drawn again, a new canvas S03, DESIGN-BRIEF.md's added row
sed 's/newest first/newest first, each once/' "$S2" > "$T/s2" && cp "$T/s2" "$S2"
printf '<!doctype html>\n<html><head><link rel="stylesheet" href="tokens.css"></head><body>\n<!-- @screen S03 state=done reqs=REQ-001 -->\n<section data-element="unsubscribed">no more digests</section>\n</body></html>\n' > "$S3"
awk '/^```$/ && m { print "S03 | done | REQ-001 | pins: no more digests"; m = 0 } /^```vid-design-manifest/ { m = 1 } { print }' DESIGN-BRIEF.md > "$T/db" && cp "$T/db" DESIGN-BRIEF.md
for f in "$S2" "$S3" DESIGN-BRIEF.md; do cp "$f" "$T/w2-$(basename "$f")"; done
RC=0; sh "$LS" draft --review "$T/rv" --why '/vid design: S02 each once, S03 new' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -qx 'draft 2' "$T/out" || fail "the design-only draft was refused ($RC)"
! grep -q '^design-follows ' "$T/out" || fail 'draft 2 printed a design-follows line'
grep -qx 'reset ROW-022' "$T/out" || fail 'the design-only draft redrawing S02/listed does not count ROW-022 reset'
same() { [ ! -e "$S3" ] && [ "$(git hash-object "$S2")" = "$(git rev-parse "HEAD:$S2")" ] && [ "$(git hash-object DESIGN-BRIEF.md)" = "$(git rev-parse HEAD:DESIGN-BRIEF.md)" ] && [ -z "$(git status --porcelain)" ]; }
same || fail 'the design-only draft did not put design/ back as HEAD holds it'
# its landing refused by the dry run: design/ as HEAD holds it
mkdir -p .vid/selftest-fail; : > .vid/selftest-fail/inventory
RC=0; sh "$LS" 2 --words 'Yes, land S03' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] && grep -q 'dry run' "$T/out" || fail "a landing the dry run refuses was not refused by it ($RC)"
[ "$(git rev-parse HEAD)" = "$H1" ] && same || { git status --porcelain >> "$T/out"; fail 'a landing refused by its dry run left design/ changed, or committed'; }
# refused at the live commit, after the dry run passed: rolled back, design/ as HEAD holds it
echo live > .vid/selftest-fail/inventory
RC=0; sh "$LS" 2 --words 'Yes, land S03' > "$T/out" 2>&1 || RC=$?
[ "$RC" != 0 ] && grep -q 'rolled back to' "$T/out" || fail "a landing whose live commit is refused was not rolled back ($RC)"
[ "$(git rev-parse HEAD)" = "$H1" ] && same && [ ! -d .vid/landing ] || { git status --porcelain >> "$T/out"; fail 'the roll-back did not put design/ back as HEAD holds it'; }
# then it lands: one law commit of DESIGN-BRIEF.md and the design files
rm -f .vid/selftest-fail/inventory
RC=0; sh "$LS" 2 --words 'Yes, land S03' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -q '^landed 2 at ' "$T/out" || fail "the design-only draft did not land ($RC)"
[ "$(git rev-list --count "$H1..HEAD")" = 1 ] && git log -1 --format=%s | grep -q '^Land draft 2, the law: ' || { git log --oneline "$H1..HEAD" > "$T/out"; fail 'a draft of design files alone did not make one law commit'; }
[ "$(git diff-tree -z --no-commit-id --name-only -r HEAD | tr '\0' '\n' | sort | paste -sd '+' -)" = "DESIGN-BRIEF.md+$S2+$S3" ] || fail "the law commit's files: $(git diff-tree --no-commit-id --name-only -r HEAD | paste -sd '+' -)"
for f in "$S2" "$S3" DESIGN-BRIEF.md; do [ "$(git rev-parse "HEAD:$f")" = "$(git hash-object "$T/w2-$(basename "$f")")" ] || fail "HEAD does not hold the second draft's $f"; done
[ -z "$(git status --porcelain)" ] || { git status --porcelain > "$T/out"; fail 'the second landing left the tree changed'; }
# a full round's draft: S02 changed, index.json changed, S03 deleted (the canvas no longer has it), S03's manifest row gone, an amendment line
H2=$(git rev-parse HEAD)
sed 's/newest first, each once/newest first, each once, with its date/' "$S2" > "$T/s2r" && cp "$T/s2r" "$S2"; rm "$S3"
printf '{\n  "layout": "per-screen",\n  "note": "the round of S02",\n  "files": ["S01 Save a search.dc.html", "S02 New jobs.dc.html", "C00 Components.dc.html"],\n  "components": {}\n}\n' > design/screens/index.json
grep -v '^S03 |' DESIGN-BRIEF.md > "$T/db" && cp "$T/db" DESIGN-BRIEF.md
printf '# Design amendment brief\n\n```vid-design-amendments\nAM-1 | S01/saved: the confirmation line drawn again | ruling: design wins | status: landed\nAM-2 | S03/done: no longer drawn | ruling: design wins | status: landed\n```\n' > DESIGN-AMENDMENT-BRIEF.md
for f in "$S2" design/screens/index.json DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md; do cp "$f" "$T/w3-$(basename "$f")"; done
# and REQ-001 amended (its statement alone), the requirement S03's canvas, being deleted, cites, and S01's and C00's, unchanged, too
R1='REQ-001 AMENDED | functional | T1 | A subscriber receives one digest per saved search each morning, containing only new matches since the last digest. | fail-if: a digest repeats a job already delivered for that search, or two digests for one search arrive in one day | serves: trust in the alert channel — the reason a user hands over an email address | authority: authoritative | source: seed, A-001, A-031 | covers: DIM-notifications | derives: trigger-row | phase: pilot | feature: FEAT-01 | arms: 1 retained, 2 retained'
printf 'append "the digest goes out in the morning" "review: delta, round 1, 0 findings"\nrow %s\nrow %s\nend\n' "$R1" 'A-031 | human | 2026-12-02 | Q: when does the digest go out? | A: in the morning | settles: REQ-001' > "$T/e3"
sh "$CHECKS/prd-apply.sh" PRD.md "$T/e3" > "$T/out" 2>&1 || fail "the round's PRD append was refused"
RC=0; sh "$LS" draft --review "$T/rv" --why '/vid design round: S02 dated, S03 no longer drawn' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -qx 'draft 3' "$T/out" || fail "the full round's draft deleting a design file was refused ($RC)"
grep -q '^design-follows S01/saved | .*requirement REQ-001 amended' "$T/out" && grep -q '^design-follows C00/buttons | ' "$T/out" || fail "draft 3's notice does not name the unchanged canvases citing the amended REQ-001"
! grep -Eq '^design-follows (S03/done|S02/listed) ' "$T/out" || fail "draft 3's notice names a screen the round itself deletes or draws"
X=.vid/decide/drafts/3
grep -qxF "$S3" "$X/deleted" 2>/dev/null && [ ! -e "$X/$S3" ] || fail "the round's draft did not record its deletion in $X/deleted"
for f in "$S2" design/screens/index.json; do cmp -s "$X/$f" "$T/w3-$(basename "$f")" || fail "the round's draft did not record $f"; done
for f in DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md; do cmp -s "$X/files/$f" "$T/w3-$f" || fail "the round's draft did not record $f in its files/"; done
[ "$(git hash-object "$S3")" = "$(git rev-parse "HEAD:$S3")" ] && [ -z "$(git status --porcelain)" ] && [ "$(git rev-parse HEAD)" = "$H2" ] || { git status --porcelain > "$T/out"; fail 'the round'"'"'s draft did not put design/ back as HEAD holds it, the deleted canvas restored'; }
# refused at its law commit, after the dry run passed: rolled back, the deleted canvas restored
echo 'live design' > .vid/selftest-fail/inventory
RC=0; sh "$LS" 3 --words 'Yes, land the round' > "$T/out" 2>&1 || RC=$?
[ "$RC" != 0 ] && grep -q 'rolled back to' "$T/out" || fail "a round's landing refused at its law commit was not rolled back ($RC)"
[ "$(git rev-parse HEAD)" = "$H2" ] && [ "$(git hash-object "$S3")" = "$(git rev-parse "HEAD:$S3")" ] && [ -z "$(git status --porcelain)" ] && [ ! -d .vid/landing ] || { git status --porcelain >> "$T/out"; fail 'the roll-back did not restore the deleted canvas, design/ as HEAD holds it'; }
# then it lands: the deletion in the law commit, through the hook
rm -f .vid/selftest-fail/inventory
RC=0; sh "$LS" 3 --words 'Yes, land the round' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -q '^landed 3 at ' "$T/out" || fail "the full round's draft did not land ($RC)"
[ ! -e "$S3" ] && ! git cat-file -e "HEAD:$S3" 2>/dev/null || fail 'the landing left the deleted canvas in HEAD or the tree'
git log --format=%s "$H2..HEAD" | grep -q '^Land draft 3, the law: ' && git diff-tree -z --no-commit-id --name-status -r "$(git log --format='%H %s' "$H2..HEAD" | sed -n 's/^\([0-9a-f]*\) Land draft 3, the law: .*/\1/p')" | tr '\0' '\n' | paste - - | grep -qxF "D	$S3" || fail 'the law commit does not carry the deletion'
for f in "$S2" design/screens/index.json DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md; do [ "$(git rev-parse "HEAD:$f")" = "$(git hash-object "$T/w3-$(basename "$f")")" ] || fail "HEAD does not hold the round's $f"; done
[ -z "$(git status --porcelain)" ] || { git status --porcelain > "$T/out"; fail 'the round'"'"'s landing left the tree changed'; }
# a changed look counts: impact --tickets resets the rows whose marker's look changed
imp() { sh "$CHECKS/inventory.sh" impact --tickets "$@" > "$T/out" 2>&1 || fail "inventory.sh impact failed"; sed -n 's/^reset //p' "$T/out"; }
[ "$(imp)" = - ] || fail 'a clean tree counts rows reset'
sed 's/the saved search, its address and/the saved search and its address, and/' "$S1" > "$T/s1x" && cp "$T/s1x" "$S1"
[ "$(imp)" = ROW-003 ] || fail 'a look change in the S01/saved section does not reset ROW-003'
mkdir -p "$T/after/screens"; cp "$S1" "$T/after/screens/"; git checkout -q HEAD -- "$S1"
[ "$(imp --design "$T/after")" = ROW-003 ] || fail 'the same change given by --design does not reset ROW-003'
sed 's|<head>|<head><meta name="viewport" content="width=device-width">|' "$S2" > "$T/s2x" && cp "$T/s2x" "$S2"
[ "$(imp)" = ROW-022 ] || fail 'a change outside every section of S02'"'"'s canvas does not reset ROW-022 alone'
git checkout -q HEAD -- "$S2"; sed 's/#222/#333/' design/screens/tokens.css > "$T/tk" && cp "$T/tk" design/screens/tokens.css
[ "$(imp)" = ROW-003 ] || fail 'a token S01'"'"'s canvas uses, changed, does not reset ROW-003 alone'
git checkout -q HEAD -- design/screens/tokens.css
# shared text after the last section's root (a trailing style): every marker of the canvas counts, each row once. The base, a commit
# made apart (HEAD's tree with a row ROW-024 on S01/form and the style in S01's canvas), is never checked out
awk '/^ROW-003 \|/ { print; print "ROW-024 | surface | S01 | anonymous | S01/form | The S01/form state, as drawn, shows the search field and the save button. | REQ-001, S01/form | owed: spec-only — ticket | origin: design 2026-12-05 S01/form"; next } { print }' INVENTORY.md > "$T/inv24"
git show "HEAD:$S1" | awk '/^<\/body><\/html>$/ { print "<style>section { color: blue; }</style>" } { print }' > "$T/s1b"; grep -q 'color: blue' "$T/s1b" || fail 'the canvas has no trailing style to change'
mkdir -p "$T/after4/screens"; sed 's/color: blue/color: red/' "$T/s1b" > "$T/after4/screens/$(basename "$S1")"
GIT_INDEX_FILE=$T/ix git read-tree HEAD
GIT_INDEX_FILE=$T/ix git update-index --cacheinfo "100644,$(git hash-object -w "$T/s1b"),$S1"
GIT_INDEX_FILE=$T/ix git update-index --cacheinfo "100644,$(git hash-object -w "$T/inv24"),INVENTORY.md"
C4=$(git commit-tree -p HEAD -m 'a base with ROW-024 and a trailing style' "$(GIT_INDEX_FILE=$T/ix git write-tree)")
[ "$(imp --base "$C4" --inventory "$T/inv24" --design "$T/after4")" = ROW-003,ROW-024 ] && grep -q '^impact reset=2 ' "$T/out" || fail 'a trailing style changed after the last section does not reset both rows of the canvas, once each'
# a canvas the after deletes counts nothing, whatever it shares with a survivor: the base, a commit made apart (C4's tree with S02's
# canvas using --ink too), never checked out; the after deletes S01's canvas (S01/form, S01/saved) and changes --ink
git show "HEAD:$S2" | sed 's|<head>|<head><style>body { color: var(--ink); }</style>|' > "$T/s2b"; grep -q 'var(--ink)' "$T/s2b" || fail 'S02'"'"'s canvas could not be made to use --ink'
GIT_INDEX_FILE=$T/ix git read-tree "$C4"
GIT_INDEX_FILE=$T/ix git update-index --cacheinfo "100644,$(git hash-object -w "$T/s2b"),$S2"
C5=$(git commit-tree -p "$C4" -m 'a base whose two canvases use --ink' "$(GIT_INDEX_FILE=$T/ix git write-tree)")
mkdir -p "$T/after5/screens"; sed 's/#222/#333/' design/screens/tokens.css > "$T/after5/screens/tokens.css"; printf '%s\nSTAGES.md\n' "$S1" > "$T/del5"
X=.vid/decide/drafts/4; mkdir -p "$X/files" "$X/design/screens"; echo "$C5" > "$X/base"; cp "$T/inv24" "$X/files/INVENTORY.md"
cp "$T/after5/screens/tokens.css" "$X/design/screens/"; cp "$T/del5" "$X/deleted"
sh "$LS" count 4 > "$T/out" 2>&1 || fail 'land.sh count failed on a draft deleting a canvas'
grep -qx 'reset ROW-022' "$T/out" || fail 'a draft deleting S01'"'"'s canvas and changing a token both canvases use does not count ROW-022 alone'
rm -rf "$X"
cp "$T/s2b" "$S2"; rm "$S1"; cp "$T/after5/screens/tokens.css" design/screens/tokens.css
[ "$(imp --base "$C5" --inventory "$T/inv24")" = ROW-022 ] || fail 'the working tree deleting S01'"'"'s canvas and changing a token both canvases use does not reset ROW-022 alone'
git checkout -q HEAD -- design; [ -z "$(git status --porcelain)" ] || fail 'the tree could not be put back'
[ "$(imp --base "$C5" --inventory "$T/inv24" --design "$T/after5" --deleted "$T/del5")" = ROW-022 ] || fail 'an overlay deleting S01'"'"'s canvas and changing a token both canvases use does not reset ROW-022 alone'
exit 0
