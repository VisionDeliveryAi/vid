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
# refused at the live commit after the dry run passed, it is rolled back, design/ as HEAD holds it; then it lands as one law commit. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_ROLE 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "land-design: $*" >&2; sed 's/^/    /' "$T/out" >&2 2>/dev/null; exit 1; }
: > "$T/out"; LS=$CHECKS/land.sh; S1='design/screens/S01 Save a search.dc.html'; S2='design/screens/S02 New jobs.dc.html'; S3='design/screens/S03 Unsubscribe.dc.html'
tw_toy "$T/toy"; tw_skel || fail "the skeleton round failed: $(cat "$T/werr" "$T/sk" 2>/dev/null | tail -n 3)"
# the ratified design, committed before the hook is on
printf '# JobDigest — DESIGN BRIEF\ngrammar: 0.9.2\n\n```vid-design-manifest\nS01 | form | REQ-001 | pins: the search field, the save button\nS01 | saved | REQ-001 | pins: the saved search, its address, Check your inbox to confirm\n```\n\nThe rest of the brief.\n' > DESIGN-BRIEF.md
mkdir -p design/screens
printf '<!doctype html>\n<html><head><link rel="stylesheet" href="tokens.css"></head><body>\n<!-- @screen S01 state=form reqs=REQ-001 -->\n<section data-element="search-form">the search field, the save button</section>\n<!-- @screen S01 state=saved reqs=REQ-001 -->\n<section data-element="saved-note">the saved search, its address</section>\n</body></html>\n' > "$S1"
printf '{\n  "layout": "per-screen",\n  "files": ["S01 Save a search.dc.html"],\n  "components": {}\n}\n' > design/screens/index.json
printf ':root { --ink: #222; }\n' > design/screens/tokens.css
g add -A && g commit -qm 'the ratified design' || fail 'the design could not be committed'
# the real commit check and the real lawfiles, the courts stood in for; a court refuses while .vid/selftest-fail/<court> exists (the
# dry run's scratch copy takes .vid/), or with `live` in it, only outside the dry run's copy (its folder sc)
mkdir -p checks/hooks .ran
for c in placement conformance imports seams inventory census design-cite prd harness; do
  printf '#!/bin/sh\n# Purpose: stub court %s\nmkdir -p .ran; : > .ran/%s\nf=.vid/selftest-fail/%s\nif [ -f "$f" ] && { ! grep -q live "$f" || [ "$(basename "$PWD")" != sc ]; }; then echo "%s refuses" >&2; exit 1; fi\necho "%s ok"\n' "$c" "$c" "$c" "$c" "$c" > "checks/$c.sh"; done
cp "$CHECKS/hooks/pre-commit" checks/hooks/pre-commit; cp "$CHECKS/labels.sh" checks/labels.sh; cp "$CHECKS/lawfiles" checks/lawfiles
printf '.ran/\n' >> .gitignore; g add -A && g commit -qm 'the commit check and its stand-in courts' || fail 'the hook could not be committed'
git config core.hooksPath checks/hooks
# the merged delta, by hand: S01/saved drawn again (the canvas's head and its form state as they were), a new canvas, index.json, the manifest
cp "$S1" "$T/s1-head"; sed 's/the saved search, its address/the saved search, its address and the line Check your inbox to confirm/' "$T/s1-head" > "$S1"
printf '<!doctype html>\n<html><head><link rel="stylesheet" href="tokens.css"></head><body>\n<!-- @screen S02 state=listed reqs=REQ-001 -->\n<section data-element="new-jobs">the new jobs, newest first</section>\n</body></html>\n' > "$S2"
printf '{\n  "layout": "per-screen",\n  "files": ["S01 Save a search.dc.html", "S02 New jobs.dc.html"],\n  "components": {}\n}\n' > design/screens/index.json
awk '/^S01 \| saved \|/ { print "S01 | saved | REQ-001 | pins: the saved search, its address and the line Check your inbox to confirm"; next } /^```$/ && m { print "S02 | listed | REQ-001 | pins: the new jobs, newest first"; m = 0 } /^```vid-design-manifest/ { m = 1 } { print }' DESIGN-BRIEF.md > "$T/db" && cp "$T/db" DESIGN-BRIEF.md
printf '# Design amendment brief\n\nS01/saved: the confirmation line drawn again.\n' > DESIGN-AMENDMENT-BRIEF.md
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
X=.vid/decide/drafts/1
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
# a second draft, design files alone: S02 drawn again, a new canvas S03, DESIGN-BRIEF.md's added row
sed 's/newest first/newest first, each once/' "$S2" > "$T/s2" && cp "$T/s2" "$S2"
printf '<!doctype html>\n<html><head><link rel="stylesheet" href="tokens.css"></head><body>\n<!-- @screen S03 state=done reqs=REQ-002 -->\n<section data-element="unsubscribed">no more digests</section>\n</body></html>\n' > "$S3"
awk '/^```$/ && m { print "S03 | done | REQ-002 | pins: no more digests"; m = 0 } /^```vid-design-manifest/ { m = 1 } { print }' DESIGN-BRIEF.md > "$T/db" && cp "$T/db" DESIGN-BRIEF.md
for f in "$S2" "$S3" DESIGN-BRIEF.md; do cp "$f" "$T/w2-$(basename "$f")"; done
RC=0; sh "$LS" draft --review "$T/rv" --why '/vid design: S02 each once, S03 new' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -qx 'draft 2' "$T/out" || fail "the design-only draft was refused ($RC)"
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
exit 0
