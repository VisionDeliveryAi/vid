#!/bin/sh
# Purpose: selftest case — NOTES.md at the door (testing strategy, G), on the writer's toy, the fake gh and the real land.sh. The
# author's notes are ViD's alone: the export's list does not name the file, and after an export neither the spec repository, a
# written ticket, an issue nor a body the fake gh holds carries it or its words. A draft carries its change beside the row it
# ends in and puts the tree back; the landing commits it with the PRD, never beside INVENTORY.md, whether PRD.md changes or
# not; a landing whose later commit is refused puts it back with its rows. architecture.sh and incorporate.sh hold it in their
# lists: kept with an architecture correction, kept and put back with incorporated work, in GitHub auto and GitHub manual. A
# project with no NOTES.md drafts and lands as before. Env: CHECKS.
# selftest-reads: the files checks/lib.sh, checks/architecture.sh — the two lists it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; : > "$T/out"; export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "notes-door: $*" >&2; tail -n 12 "$T/out" >&2; exit 1; }
! grep '^EXPORTP=' "$CHECKS/lib.sh" | grep -q 'NOTES' || fail "the export's list names NOTES.md"
grep "^SPEC='" "$CHECKS/architecture.sh" | grep -q '[ '"'"']NOTES\.md' || fail 'an architecture correction leaves NOTES.md behind'
tw_toy "$T/toy" > "$T/out" 2>&1 || fail 'the toy could not be made'; LS=$CHECKS/land.sh; printf 'none\n' > "$T/rv"
row() { awk -v r="$1" '/^ROW-020 \|/ { print; print r " | behavior | REQ-001 | (process) | n/a | A job read twice in a day keeps its first read time. Fails if a second read moves its time. | REQ-001 | owed: spec-only — ticket"; next } { print }' INVENTORY.md > "$T/i" && cp "$T/i" INVENTORY.md
  sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed '1d;$d' | sed "s/^\(step S02 .*rows: [^|]*RULE-005\) /\1 $1 /; s/^\(needs ROW-001 .*RULE-005\) /\1 $1 /" > "$T/plan"; grep -q "$1" "$T/plan" || fail "$1 is in no step"; }
ld() { RC=0; sh "$LS" "$@" > "$T/out" 2>&1 || RC=$?; }
MK='a feed read twice just before midnight'
tw_skel || fail "the skeleton round failed: $(cat "$T/werr" "$T/sk" 2> /dev/null | tail -n 3)"
# with no NOTES.md, as today: a draft made and dropped
row ROW-021; ld draft --review "$T/rv" --why 'ROW-021 added' --plan "$T/plan"; [ "$RC" = 0 ] || fail 'a project with no NOTES.md cannot draft'; [ ! -e NOTES.md ] || fail 'a draft makes a NOTES.md'
grep -rl 'NOTES' .vid/decide/drafts/1 > "$T/x" 2> /dev/null || :; [ ! -s "$T/x" ] || fail 'a draft of today names NOTES.md'; rm -rf .vid/decide/drafts/1
printf '# JobDigest — notes\n\nN-1 | REQ-001 | %s | end: owed\n' "$MK" > NOTES.md; g add NOTES.md; g commit -qm 'the notes'
# a draft carries it with its row, PRD.md untouched, and puts the tree back
row ROW-021; sed 's/end: owed/end: ROW-021/' NOTES.md > "$T/n"; cp "$T/n" NOTES.md; ld draft --review "$T/rv" --why 'ROW-021 added' --plan "$T/plan"; [ "$RC" = 0 ] || fail 'the draft was refused'
N=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); [ -z "$(git status --porcelain)" ] || { git status --porcelain > "$T/out"; fail 'the draft left the tree changed'; }; grep -q 'end: owed' NOTES.md || fail 'the draft did not put NOTES.md back'
sh "$CHECKS/queue.sh" control continue 'go on' > /dev/null 2>&1 || :
# a landing whose later commit is refused: put back with its rows
mkdir -p "$T/stub"; RG=$(command -v git); P0=$(pwd -P); B=$(git rev-parse HEAD)
printf '#!/bin/sh\nif [ "$(pwd -P)" = "%s" ]; then for a; do if [ "$a" = commit ]; then [ ! -e "%s/one" ] || exit 1; : > "%s/one"; fi; done; fi\nexec "%s" "$@"\n' "$P0" "$T" "$T" "$RG" > "$T/stub/git"; chmod +x "$T/stub/git"
RC=0; PATH="$T/stub:$PATH" sh "$LS" "$N" --words 'Yes, land it' > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] && [ -e "$T/one" ] || fail 'the landing whose second commit is refused went through'
[ "$(git rev-parse HEAD)" = "$B" ] && grep -q 'end: owed' NOTES.md && ! grep -q '^ROW-021' INVENTORY.md && [ -z "$(git status --porcelain -- NOTES.md INVENTORY.md)" ] || fail 'NOTES.md was not put back with its rows'
ld "$N" --words 'Yes, land it'; [ "$RC" = 0 ] || fail 'the landing was refused'; grep -qx "N-1 | REQ-001 | $MK | end: ROW-021" NOTES.md && grep -q '^ROW-021' INVENTORY.md || fail 'the landing lost the note or its row'
[ -z "$(git status --porcelain)" ] || fail 'the landing left the tree changed'
C=$(git log -1 --format=%H -- NOTES.md); git log --format=%H "$B..HEAD" | grep -qx "$C" || fail 'no commit of the landing holds NOTES.md'; ! git show --name-only --format= "$C" | grep -qx INVENTORY.md || fail 'NOTES.md is committed beside the law'
# with the PRD, in one commit
{ cat PRD.md; printf '\n### 2026-11-09 (the self-test)\n\n```vid-prd\n'; grep '^REQ-001 |' PRD.md | sed 's/^REQ-001 |/REQ-001 AMENDED |/; s/arrive in one day/arrive in one day, or one is sent before eight/'; printf '```\n'; } > "$T/p"; cp "$T/p" PRD.md; printf 'N-2 | REQ-001 | a digest sent before eight | end: ROW-021\n' >> NOTES.md
ld draft --review "$T/rv" --why 'seen: the old words ; right: REQ-001 amended ; stays: the rest'; [ "$RC" = 0 ] || fail 'the PRD draft was refused'; N=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); ld "$N" --words 'Yes, land it'; [ "$RC" = 0 ] || fail 'the PRD landing was refused'
git show --name-only --format= "$(git log -1 --format=%H -- NOTES.md)" | grep -qx PRD.md || fail 'the note is not committed with its PRD'
# no export, ticket or team text
sh "$CHECKS/github.sh" spec-export > "$T/out" 2>&1 || fail 'the export failed'; SR="$T/gh/repos/owner%code-spec/remote.git"; git -C "$SR" show refs/heads/main:PRD.md | grep -q 'before eight' || fail 'the export is not the landed spec'
! git -C "$SR" ls-tree -r --name-only refs/heads/main | grep -q 'NOTES' || fail 'NOTES.md is exported'; ! git -C "$SR" grep -q "$MK" refs/heads/main || fail 'a note is exported'
sh "$CHECKS/github.sh" tw-sync > "$T/out" 2>&1 || fail 'the sync failed'; tw_start S02 || { cp "$T/start" "$T/out"; fail 'S02 was refused'; }; tw_post step S02 || { cat "$T/werr" "$T/post" > "$T/out" 2>&1; fail 'S02 was not posted'; }
grep -rl "$MK\|NOTES\.md" "$T/gh/issues" "$TW_F" > "$T/x" 2> /dev/null || :; [ ! -s "$T/x" ] || { cp "$T/x" "$T/out"; fail 'a ticket carries the notes'; }
# incorporated work keeps it and puts it back, in both modes
mkdir -p records; printf '# Feed store\n\nOne shared table.\n' > records/a.md; g add -A; g commit -qm 'a record'; C1=$(sh "$CHECKS/incorporate.sh" cite records/a.md)
for M in auto manual; do [ "$M" = auto ] || printf 'setup-answered key=github-mode value="manual" words="by hand" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
  printf -- '- **D-004** every run writes one shared table | why: %s | enforced: convention\n' "$C1" >> DECISIONS.md; printf 'N-3 | - | two runs on one table at once | end: owed\n' >> NOTES.md; cp NOTES.md "$T/n"
  RC=0; sh "$CHECKS/incorporate.sh" work keep --record "$C1" --words 'take it' --reached map > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "$M: the work was not kept"; git checkout -q -- DECISIONS.md NOTES.md
  sh "$CHECKS/incorporate.sh" work back > "$T/out" 2>&1 || fail "$M: the work was not put back"; cmp -s NOTES.md "$T/n" || fail "$M: NOTES.md is not put back with the work"; sh "$CHECKS/incorporate.sh" work drop > /dev/null 2>&1 || :; git checkout -q -- .; done
# an architecture correction carries its note: the tree put back while the owner is asked, landed on the yes, in both modes
T0=$T/arch; mkdir "$T0"; . "$CHECKS/selftest/fixtures/arch.sh"
for M in auto manual; do ar_toy "$M"; printf 'N-1 | - | the mail provider answers late | end: owed\n' > NOTES.md; git add NOTES.md; git commit -qm 'the notes'; [ "$M" = auto ] || git rev-parse HEAD > .vid/tw/applied
  ar_merge 21 'the mail module keeps the saved searches | why: it changed'; ar_rec; X=$(sed -n 's/^decisions recorded pr=21 n=1 //p' "$T/out"); [ -n "$X" ] || fail "$M: no decision recorded"
  ar_move digest mail; printf 'N-2 | SEAM-001 | a late answer while a digest is sent | end: none: the mail module waits\n' >> NOTES.md; ar_ask "$X"; Q=$(sed -n 's/^asked \(Q[0-9]*\) own.*/\1/p' "$T/out"); [ -n "$Q" ] || fail "$M: the correction was not asked"
  ! grep -q '^N-2' NOTES.md && [ -z "$(git status --porcelain -- NOTES.md ARCHITECTURE.md)" ] || fail "$M: the question left the notes changed"
  ar q answer "$Q" yes 'fine, the mail has them'; [ "$RC" = 0 ] && [ "$(ar_doc)" = mail ] || fail "$M: the correction did not land"; git show HEAD:NOTES.md | grep -q '^N-2 ' || fail "$M: the correction landed without its note"; done
exit 0
