#!/bin/sh
# Purpose: selftest case — a landing that fails after its dry run, on a folder that refuses every folder rename (as a synced folder
# does while a file in it is open), on the writer's toy and the fake gh. Stubs early on the path: `mv` refuses every rename of a
# folder in the project, `git` refuses the landing's own commit there (the dry run's, in its scratch copy, goes through). The draft
# adds a row (ROW-021 in S02) and amends a requirement in PRD.md; beside it the caller has a staged change and an untracked file of
# its own. The roll-back puts git back to the base (HEAD, PRD.md and INVENTORY.md as the base holds them and not staged) and
# restores each record folder file by file once its rename is refused: .vid/decide, .vid/plans and .vid/plan as before the
# landing, .vid/decide/landed (absent before) not there, so a file the backup lacks is removed, the mark removed, `rolled back` said, the caller's staged change and
# untracked file kept. Then every rename refused once the commit is, files too: git is still put back first, the message says the
# records were not, the mark is kept, and land.sh recover puts the records back. Then git refused alone, and git and the records
# both: the message names which failed, the mark is kept, recover puts all back. Last, the copy not renamed in, the old folder not
# renamed back and the file-by-file restore refused: the partial folder is removed, the old one left for the next start, which
# renames it back before recover. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "land-rollback-files: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
RMV=$(command -v mv); RG=$(command -v git); mkdir -p "$T/stub" "$T/tmp"
# the stubs, in the project alone (PJ its path): MVMODE=dirs, no folder is renamed (each refusal counted); MVMODE=in, nothing under
# .vid/decide/ is renamed, nor a copy or an old folder into it; NOALL, once the commit is refused, no rename at all; no commit is made,
# and NORESET refuses git reset
cat > "$T/stub/mv" <<STUB
#!/bin/sh
[ "\${1:-}" != -f ] || shift
if [ -n "\${PJ:-}" ] && [ "\$(pwd -P)" = "\$PJ" ]; then
  case \${MVMODE:-} in dirs) if [ -d "\${1:-}" ]; then echo x >> "$T/nmv"; exit 1; fi ;; in) case \${1:-} in *.vid/decide/*|*.put.*.decide|*.old.*.decide) exit 1 ;; esac ;; esac
  [ -z "\${NOALL:-}" ] || [ ! -e "\$NOALL" ] || exit 1
fi
exec "$RMV" "\$@"
STUB
cat > "$T/stub/git" <<STUB
#!/bin/sh
if [ -n "\${PJ:-}" ] && [ "\$(pwd -P)" = "\$PJ" ]; then for a; do
  if [ "\$a" = commit ]; then [ -z "\${NOALL:-}" ] || : > "\$NOALL"; exit 1; fi
  if [ "\$a" = reset ] && [ -n "\${NORESET:-}" ]; then exit 1; fi; done; fi
exec "$RG" "\$@"
STUB
chmod +x "$T/stub/mv" "$T/stub/git"
sum() { [ -d "$1" ] || { echo absent; return 0; }; (cd "$1" && find . -type f | LC_ALL=C sort | while IFS= read -r f; do printf '%s %s\n' "$f" "$(cksum < "$f")"; done); }
tw_toy "$T/toy"; P0=$(pwd -P); tw_skel || fail "the skeleton round failed: $(cat "$T/werr" "$T/sk" 2>/dev/null | tail -n 3)"
tw_start S02 || fail "S02 was refused: $(cat "$T/start")"; tw_post step S02 || fail "S02's ticket: $(cat "$T/werr")"
LS=$CHECKS/land.sh; B=$(git rev-parse HEAD)
# the draft: REQ-001 amended in PRD.md, ROW-021 added to INVENTORY.md and placed in S02
{ cat PRD.md; printf '\n### 2026-11-09 (the self-test)\n\n```vid-prd\n'; grep '^REQ-001 |' PRD.md | sed 's/^REQ-001 |/REQ-001 AMENDED |/; s/arrive in one day/arrive in one day, or one is sent before eight/'; printf '```\n'; } > "$T/p" && cp "$T/p" PRD.md
awk '/^ROW-020 \|/ { print; print "ROW-021 | behavior | REQ-001 | (process) | n/a | A job read twice in a day is listed once with its first read time. Fails if a second read moves its time. | REQ-001 | owed: spec-only — ticket"; next } { print }' INVENTORY.md > "$T/i" && cp "$T/i" INVENTORY.md
sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed '1d;$d' | sed 's/^\(step S02 .*rows: [^|]*RULE-005\) /\1 ROW-021 /; s/^\(needs ROW-001 .*RULE-005\) /\1 ROW-021 /' > "$T/plan"
grep -q 'RULE-005 ROW-021 |' "$T/plan" || fail "the plan block was not drafted: $(grep 'step S02' "$T/plan")"
printf 'none\n' > "$T/rv"; RC=0; sh "$LS" draft --review "$T/rv" --why 'seen: the old words ; right: REQ-001 amended, and ROW-021 added to S02 ; stays: the rest' --plan "$T/plan" > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] || fail "the draft failed ($RC)"; N=$(sed -n 's/^draft \([0-9][0-9]*\)$/\1/p' "$T/out"); [ -n "$N" ] || fail 'no draft number'
grep -q '^added ROW-021$' "$T/out" || fail 'the draft adds no row'
sh "$CHECKS/queue.sh" control continue 'go on' > /dev/null 2>&1 || true
# the caller's own changes: one staged, one untracked
mkdir -p notes; printf 'kept\n' > notes/staged.txt; git add notes/staged.txt; printf 'mine\n' > notes/untracked.txt
for f in counts limits halted record state rulings; do touch ".vid/decide/$f"; done; rm -f .vid/decide/landed   # landed, which the landing writes, absent
sum .vid/decide > "$T/d0"; sum .vid/plans > "$T/s0"; sum .vid/plan > "$T/l0"
RC=0; PATH="$T/stub:$PATH" PJ=$P0 MVMODE=dirs TMPDIR="$T/tmp" sh "$LS" "$N" --words 'Yes, land it' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 2 ] || fail "the failed landing gave $RC, not 2"
[ -s "$T/nmv" ] || fail 'no folder rename was refused: the stub did not bite'
grep -q 'a commit was refused after the dry run passed' "$T/out" || fail 'the landing did not fail at its commit'
grep -q 'rolled back' "$T/out" || fail 'the landing whose folder renames were refused was not rolled back'
# git: HEAD and the draft's spec files as the base holds them, none staged; the caller's staged change and untracked file kept
[ "$(git rev-parse HEAD)" = "$B" ] || fail "HEAD is not the base: $(git log -1 --format=%s)"
for f in PRD.md INVENTORY.md; do git diff --quiet "$B" -- "$f" || fail "$f differs from the base"; git diff --cached --quiet -- "$f" || fail "$f is staged"; done
git diff --cached --name-only | grep -qx 'notes/staged.txt' || fail "the caller's staged change was lost"
[ "$(cat notes/untracked.txt 2>/dev/null)" = mine ] || fail "the caller's untracked file was lost"
# the records: as before the landing, file by file; the mark removed
sum .vid/decide > "$T/d1"; cmp -s "$T/d0" "$T/d1" || { diff "$T/d0" "$T/d1" >&2 || :; fail '.vid/decide is not as before the landing'; }
sum .vid/plans > "$T/s1"; cmp -s "$T/s0" "$T/s1" || fail '.vid/plans is not as before the landing'
sum .vid/plan > "$T/l1"; cmp -s "$T/l0" "$T/l1" || fail '.vid/plan is not as before the landing'
[ ! -e .vid/decide/landed ] || fail ".vid/decide/landed, absent before, is there: $(cat .vid/decide/landed)"
[ ! -e .vid/landing ] || fail 'the mark was kept after a roll-back that put everything back'
[ -z "$(ls -d .vid/.old.* .vid/.put.* .vid/decide/.put.* 2>/dev/null)" ] || fail "the roll-back left a rename's leftovers: $(ls -d .vid/.old.* .vid/.put.* .vid/decide/.put.* 2>/dev/null)"
# git put back even when the records cannot be: once the commit is refused every rename in the project is (NOALL), files too
RC=0; PATH="$T/stub:$PATH" PJ=$P0 MVMODE=dirs NOALL="$T/rbon" TMPDIR="$T/tmp" sh "$LS" "$N" --words 'Yes, land it' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 2 ] && [ -e "$T/rbon" ] || fail "the landing whose records could not be restored gave $RC, or did not fail at its commit"
grep -q "git is put back to $(printf %.12s "$B")" "$T/out" && grep -q 'could not restore' "$T/out" || fail 'the message does not say git is put back and the records are not'
[ "$(git rev-parse HEAD)" = "$B" ] || fail "with the records not restored, HEAD is not the base: $(git log -1 --format=%s)"
for f in PRD.md INVENTORY.md; do git diff --quiet "$B" -- "$f" || fail "with the records not restored, $f differs from the base"; git diff --cached --quiet -- "$f" || fail "with the records not restored, $f is staged"; done
git diff --cached --name-only | grep -qx 'notes/staged.txt' || fail "with the records not restored, the caller's staged change was lost"
[ -d .vid/landing ] || fail 'a roll-back whose records were not restored removed its mark'
# the mark kept: recover, with nothing refused, puts the records back as before the landing
RC=0; VID_LAND_QUIET=1 sh "$LS" recover > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && [ ! -e .vid/landing ] || fail "the recovery after it failed ($RC)"
sum .vid/decide > "$T/d2"; cmp -s "$T/d0" "$T/d2" || fail 'after the recovery .vid/decide is not as before the landing'
[ ! -e .vid/decide/landed ] || fail 'after the recovery .vid/decide/landed, absent before, is there'
# git refused, the records restored: the message says so, the mark is kept, and recover puts git back
# lnd <label> <VAR=value>…: the landing with the stubs and those settings
lnd() { _l=$1; shift; RC=0; env PATH="$T/stub:$PATH" PJ="$P0" TMPDIR="$T/tmp" "$@" sh "$LS" "$N" --words 'Yes, land it' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 2 ] || fail "the landing ($_l) gave $RC, not 2"; }
rcv() { RC=0; VID_LAND_QUIET=1 sh "$LS" recover > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && [ ! -e .vid/landing ] || fail "the recovery after $1 failed ($RC)"
  [ "$(git rev-parse HEAD)" = "$B" ] || fail "after the recovery ($1) HEAD is not the base"
  for f in PRD.md INVENTORY.md; do git diff --quiet "$B" -- "$f" && git diff --cached --quiet -- "$f" || fail "after the recovery ($1) $f is not the base's, unstaged"; done
  sum .vid/decide > "$T/d3"; cmp -s "$T/d0" "$T/d3" || fail "after the recovery ($1) .vid/decide is not as before the landing"
  [ -z "$(ls -d .vid/.old.* 2>/dev/null)" ] || fail "after the recovery ($1) an old folder is left"; }
lnd 'git refused' NORESET=1; grep -q 'the records are put back, but git could not be put back' "$T/out" || fail 'git refused: the message does not say which failed'
[ -d .vid/landing ] || fail 'git refused: the mark was removed'; sum .vid/decide > "$T/d3"; cmp -s "$T/d0" "$T/d3" || fail 'git refused: the records were not put back'
rcv 'git refused'
# git refused and the records too: the message names both
rm -f "$T/rbon"; lnd 'both refused' NORESET=1 MVMODE=dirs NOALL="$T/rbon"; grep -q 'could put back neither git' "$T/out" && grep -q '\.vid/decide' "$T/out" || fail 'both refused: the message does not name both'
[ -d .vid/landing ] || fail 'both refused: the mark was removed'; rcv 'both refused'
# the copy not renamed in, the old folder not renamed back, the file-by-file restore refused: the partial folder goes, the old one
# stays beside it, and the next start renames it back, as it was left, before recover
lnd 'the restore refused' MVMODE=in; grep -q 'could not restore .vid/decide' "$T/out" || fail 'the restore refused: the message does not name .vid/decide'
[ ! -e .vid/decide ] || fail 'the restore refused: a partial .vid/decide is left in place of the old one'
set -- .vid/.old.*.decide; [ $# = 1 ] && [ -d "$1" ] || fail "the restore refused: not one old folder: $*"
[ -f "$1/counts" ] && [ -f "$1/state" ] || fail 'the restore refused: the old folder does not hold the records'; sum "$1" > "$T/d4"
sh "$LS" > /dev/null 2>&1 || :; [ -z "$(ls -d .vid/.old.* 2>/dev/null)" ] && [ -d .vid/decide ] || fail "the next start did not rename the old folder back"
sum .vid/decide > "$T/d5"; cmp -s "$T/d4" "$T/d5" || fail 'the old folder renamed back is not as it was left'
rcv 'the restore refused'
exit 0
