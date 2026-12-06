#!/bin/sh
# Purpose: selftest case — the landing's three design guards (BL-B3 R8), checks/land.sh on land-design's toy (the writer's toy in GitHub
# auto and the fake gh, a ratified design of two canvases `S01 Save a search.dc.html` and `S02 New jobs.dc.html`, the real pre-commit
# hook and lawfiles with the courts stood in for; C00's row and its components canvas, so the design joins clean). A `/vid fix: …` draft
# deleting a canvas is refused, nothing made (a design file is removed only by a full design round). (c) A draft of one canvas alone (no spec file changed) is made, and design/ put back as
# HEAD holds it. (a) Its landing is refused while design/ holds a change the draft does not carry — a changed tracked canvas, then
# separately an untracked file: exit 1, the refusal naming the file, HEAD unchanged, no .vid/landing, the extra change still in the tree;
# with design/ clean again it lands as one law commit holding that canvas alone. (b) A draft replacing S02 and adding a canvas S03, its
# landing stopped with KILL while its law commit's hook waits (a stand-in hook, the live repository alone): `land.sh recover` says
# `land recovered:`, HEAD is the base, S03 is gone, S02 is as the base holds it, the status is clean and no .vid/landing is left.
# VID_LAND_QUIET=1 (the recovery's quiet wait, in seconds). Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_ROLE VID_SAVE_AT 2>/dev/null || true
T=$(mktemp -d); trap 'rm -f "$T/hold"; rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
VID_LAND_QUIET=1; export VID_LAND_QUIET
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "land-design-guards: $*" >&2; sed 's/^/    /' "$T/out" >&2 2>/dev/null; exit 1; }
: > "$T/out"; LS=$CHECKS/land.sh; S1='design/screens/S01 Save a search.dc.html'; S2='design/screens/S02 New jobs.dc.html'; S3='design/screens/S03 Unsubscribe.dc.html'
tw_toy "$T/toy"; tw_skel || fail "the skeleton round failed: $(cat "$T/werr" "$T/sk" 2>/dev/null | tail -n 3)"
LIVE=$(pwd -P)
# the ratified design, committed before the hook is on
printf '# JobDigest — DESIGN BRIEF\ngrammar: 0.9.2\n\n```vid-design-manifest\nS01 | form | REQ-001 | pins: the search field, the save button\nS02 | listed | REQ-001 | pins: the new jobs, newest first\nC00 | buttons | REQ-001 | pins: the save button\n```\n\nThe rest of the brief.\n' > DESIGN-BRIEF.md
mkdir -p design/screens
printf '<!doctype html>\n<html><head><link rel="stylesheet" href="tokens.css"></head><body>\n<!-- @screen S01 state=form reqs=REQ-001 -->\n<section data-element="search-form">the search field, the save button</section>\n</body></html>\n' > "$S1"
printf '<!doctype html>\n<html><head><link rel="stylesheet" href="tokens.css"></head><body>\n<!-- @screen S02 state=listed reqs=REQ-001 -->\n<section data-element="new-jobs">the new jobs, newest first</section>\n</body></html>\n' > "$S2"
printf '{\n  "layout": "per-screen",\n  "files": ["S01 Save a search.dc.html", "S02 New jobs.dc.html", "C00 Components.dc.html"],\n  "components": {}\n}\n' > design/screens/index.json
printf '<!doctype html>\n<html><head><link rel="stylesheet" href="tokens.css"></head><body>\n<!-- @screen C00 state=buttons reqs=REQ-001 -->\n<section data-element="buttons">the save button</section>\n</body></html>\n' > 'design/screens/C00 Components.dc.html'
printf ':root { --ink: #222; }\n' > design/screens/tokens.css
g add -A && g commit -qm 'the ratified design' || fail 'the design could not be committed'
# the real commit check and the real lawfiles, the courts stood in for
mkdir -p checks/hooks .ran
for c in placement conformance imports seams inventory census design-cite prd harness; do
  printf '#!/bin/sh\n# Purpose: stub court %s\nmkdir -p .ran; : > .ran/%s\necho "%s ok"\n' "$c" "$c" "$c" > "checks/$c.sh"; done
cp "$CHECKS/hooks/pre-commit" checks/hooks/pre-commit; cp "$CHECKS/labels.sh" checks/labels.sh; cp "$CHECKS/lawfiles" checks/lawfiles
printf '.ran/\n' >> .gitignore; g add -A && g commit -qm 'the commit check and its stand-in courts' || fail 'the hook could not be committed'
git config core.hooksPath checks/hooks
printf 'none\n' > "$T/rv"
# a /vid fix draft deleting a canvas: refused, nothing made
B=$(git rev-parse HEAD); rm "$S2"
RC=0; sh "$LS" draft --review "$T/rv" --why '/vid fix: S02 removed' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] && grep -q 'a design file is removed only by a full design round' "$T/out" || fail "a /vid fix draft deleting a design file was not refused ($RC)"
[ ! -d .vid/decide/drafts/1 ] && [ "$(git rev-parse HEAD)" = "$B" ] || fail 'the refused deletion made a draft or a commit'
git checkout -q HEAD -- "$S2"
# (c) a draft of one canvas alone: made, design/ put back as HEAD holds it
B=$(git rev-parse HEAD); sed 's/the search field, the save button/the search field and its hint, the save button/' "$S1" > "$T/s1" && cp "$T/s1" "$S1"
RC=0; sh "$LS" draft --review "$T/rv" --why '/vid fix: S01 form drawn again' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -qx 'draft 1' "$T/out" || fail "a draft of one canvas alone was refused ($RC)"
cmp -s ".vid/decide/drafts/1/$S1" "$T/s1" || fail 'the draft did not record its canvas'
[ "$(git hash-object "$S1")" = "$(git rev-parse "HEAD:$S1")" ] && [ -z "$(git status --porcelain)" ] || { git status --porcelain > "$T/out"; fail 'the draft of one canvas did not put design/ back as HEAD holds it'; }
[ "$(git rev-parse HEAD)" = "$B" ] || fail 'the draft committed'
# (a) its landing refused while design/ holds a change the draft does not carry: a changed tracked canvas, then an untracked file
refused() { # <the file> <what>: refused, exit 1, naming it; HEAD the base, no .vid/landing
  RC=0; sh "$LS" 1 --words 'Yes, land S01' > "$T/out" 2>&1 || RC=$?
  [ "$RC" = 1 ] && grep -qF "$1" "$T/out" || fail "a landing while design/ holds $2 was not refused naming it ($RC)"
  [ "$(git rev-parse HEAD)" = "$B" ] && [ ! -e .vid/landing ] || fail "a landing refused for $2 committed, or left .vid/landing"; }
sed 's/newest first/newest first, each once/' "$S2" > "$T/s2x" && cp "$T/s2x" "$S2"
refused "$S2" 'a changed canvas it does not carry'
[ "$(git hash-object "$S2")" = "$(git hash-object "$T/s2x")" ] && [ "$(git status --porcelain -- design/)" = " M \"$S2\"" ] || { git status --porcelain > "$T/out"; fail 'the refused landing did not leave the changed canvas in the tree as it was'; }
git checkout -q HEAD -- "$S2"
printf 'a note\n' > design/screens/notes.txt
refused design/screens/notes.txt 'an untracked file'
[ "$(cat design/screens/notes.txt)" = 'a note' ] && [ "$(git status --porcelain -- design/)" = '?? design/screens/notes.txt' ] || { git status --porcelain > "$T/out"; fail 'the refused landing did not leave the untracked file in the tree'; }
rm design/screens/notes.txt
# (c) design/ clean again: it lands as one law commit holding that canvas alone
RC=0; sh "$LS" 1 --words 'Yes, land S01' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -q '^landed 1 at ' "$T/out" || fail "the draft of one canvas did not land ($RC)"
[ "$(git rev-list --count "$B..HEAD")" = 1 ] && git log -1 --format=%s | grep -q '^Land draft 1, the law: ' || { git log --oneline "$B..HEAD" > "$T/out"; fail 'a draft of one canvas alone did not make one law commit'; }
[ "$(git diff-tree -z --no-commit-id --name-only -r HEAD | tr '\0' '\n' | grep .)" = "$S1" ] || { git diff-tree --no-commit-id --name-only -r HEAD > "$T/out"; fail 'the law commit does not hold that canvas alone'; }
[ "$(git rev-parse "HEAD:$S1")" = "$(git hash-object "$T/s1")" ] && [ -z "$(git status --porcelain)" ] || fail 'the landing did not leave HEAD holding the canvas, the tree clean'
# (b) recover after a landing stopped at its law commit, the draft replacing S02 and adding S03
sed 's/newest first/newest first, each once/' "$S2" > "$T/s2" && cp "$T/s2" "$S2"
printf '<!doctype html>\n<html><head><link rel="stylesheet" href="tokens.css"></head><body>\n<!-- @screen S03 state=done reqs=REQ-002 -->\n<section data-element="unsubscribed">no more digests</section>\n</body></html>\n' > "$S3"
awk '/^```$/ && m { print "S03 | done | REQ-002 | pins: no more digests"; m = 0 } /^```vid-design-manifest/ { m = 1 } { print }' DESIGN-BRIEF.md > "$T/db" && cp "$T/db" DESIGN-BRIEF.md
RC=0; sh "$LS" draft --review "$T/rv" --why '/vid fix: S02 each once, S03 new' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -qx 'draft 2' "$T/out" || fail "the draft of S02 and S03 was refused ($RC)"
B2=$(git rev-parse HEAD)
# the stand-in hook: in the live repository alone, a commit waits while $T/hold exists
mkdir -p "$T/hooks"; cat > "$T/hooks/pre-commit" <<EOF
#!/bin/sh
[ "\$(cd "\$(git rev-parse --show-toplevel)" && pwd -P)" = "$LIVE" ] || exit 0
[ -f "$T/hold" ] || exit 0
echo \$\$ > "$T/waiting"; while [ -f "$T/hold" ]; do sleep 0.2; done
EOF
chmod +x "$T/hooks/pre-commit"; git config core.hooksPath "$T/hooks"
kids() { ps -Ao pid=,ppid= | awk -v r="$1" '{ P[$1] = $2 } END { K[r] = 1; do { c = 0; for (p in P) if (!(p in K) && (P[p] in K)) { K[p] = 1; c = 1 } } while (c); for (p in K) print p }'; }
touch "$T/hold"; ( sh "$LS" 2 --words 'Yes, land S02 and S03' > "$T/land2" 2>&1 ) & J=$!
w=0; until [ -f "$T/waiting" ]; do kill -0 "$J" 2>/dev/null && [ "$w" -lt 1200 ] || { for p in $(kids "$J"); do kill -KILL "$p" 2>/dev/null || :; done; cp "$T/land2" "$T/out"; fail 'the landing did not reach its law commit'; }; w=$((w + 1)); sleep 0.2; done
lp=$(cut -d' ' -f1 .vid/landing/h 2>/dev/null || true); [ -n "$lp" ] || { for p in $(kids "$J"); do kill -KILL "$p" 2>/dev/null || :; done; fail 'the landing wrote no .vid/landing/h before its law commit'; }
kill -STOP "$lp" 2>/dev/null || :; for p in $(kids "$lp"); do kill -KILL "$p" 2>/dev/null || :; done; wait "$J" 2>/dev/null || :; rm -f "$T/hold"
[ "$(git rev-parse HEAD)" = "$B2" ] && [ -f .vid/landing/ready ] && [ -f "$S3" ] || fail 'the kill did not stop the landing at its law commit, its design files in place'
RC=0; sh "$LS" recover > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -q "^land recovered: the landing of draft 2 stopped before it ended; rolled back to $(printf %.12s "$B2")" "$T/out" || fail "the stopped landing carrying design files was not recovered ($RC)"
[ "$(git rev-parse HEAD)" = "$B2" ] || fail 'after the recovery HEAD is not the base'
[ ! -e "$S3" ] || fail 'after the recovery the new canvas is left in the tree'
[ "$(git hash-object "$S2")" = "$(git rev-parse "$B2:$S2")" ] || fail 'after the recovery the replaced canvas is not as the base holds it'
[ -z "$(git status --porcelain)" ] && [ ! -e .vid/landing ] || { git status --porcelain > "$T/out"; fail 'after the recovery the tree is not clean, or .vid/landing is left'; }
exit 0
