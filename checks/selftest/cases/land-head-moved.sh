#!/bin/sh
# Purpose: selftest case — a commit that changes no spec file leaves a waiting draft's yes standing (SC-11), in both GitHub modes.
# A draft is made, then HEAD moves by a refresh of checks/ alone. The landing goes ahead on the real HEAD: one whose own commit is
# refused after its dry run is rolled back to the refresh commit, never past it, the refresh's file in HEAD and in the tree, the
# spec files and the records as they were; with git's put-back refused too, the mark it keeps names the refresh commit as its base
# and `land.sh recover` ends there. Then the owner's yes lands it on top of the refresh commit. A draft whose base a spec file has
# changed since, its own file or another, is still stale: exit 4, nothing landed, the refusal naming the file and the commit that
# changed it, not the refresh after it; in GitHub auto, answered through the owner's list, whose line names them too. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "land-head-moved: ${MD:+$MD: }$*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
LS=$CHECKS/land.sh; RG=$(command -v git); T0=$T; printf 'none\n' > "$T0/rv"; mkdir "$T0/stub"
# the stub: in the project alone (PJ), no commit is made, and with NORESET no reset either
cat > "$T0/stub/git" <<STUB
#!/bin/sh
if [ "\$(pwd -P)" = "\${PJ:-}" ]; then for a; do [ "\$a" != commit ] || exit 1; [ "\$a" != reset ] || [ -z "\${NORESET:-}" ] || exit 1; done; fi
exec "$RG" "\$@"
STUB
chmod +x "$T0/stub/git"
ld() { RC=0; sh "$LS" "$@" > "$T/out" 2>&1 || RC=$?; }
bad() { RC=0; env PATH="$T0/stub:$PATH" PJ="$(pwd -P)" "$@" sh "$LS" 1 --words 'Yes, land it' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 2 ] || fail "a landing whose commit is refused gave $RC, not 2"; }
sum() { find .vid/decide .vid/plans .vid/plan .vid/tw/handed .vid/RUN-STATE.md -type f | LC_ALL=C sort | while IFS= read -r f; do printf '%s %s\n' "$f" "$(cksum < "$f")"; done; }
refresh() { mkdir -p checks; printf '# a court the refresh brought, %s\n' "$1" > checks/new-court.sh; g add checks; g commit -qm "Refresh checks/ to VID $1"; }
reword() { sed "/^$1 /s/$2/$3/" INVENTORY.md > "$T/i"; ! cmp -s "$T/i" INVENTORY.md || fail "$1 was not reworded"; cat "$T/i" > INVENTORY.md; }
draft() { ld draft --review "$T0/rv" --why "seen: the old words ; right: $2 ; stays: the rest"; [ "$RC" = 0 ] && grep -qx "draft $1" "$T/out" || fail "draft $1 was not made ($RC)"; }
# stands <row> <from> <to>: draft 1, a refresh, a failed landing, a failed put-back recovered, then the landing
stands() {
  B=$(git rev-parse HEAD); reword "$1" "$2" "$3"; draft 1 "$1 reworded"; refresh 9.1; R1=$(git rev-parse HEAD); [ "$R1" != "$B" ] || fail 'HEAD did not move'
  mkdir -p .vid/decide; touch .vid/tw/handed; for f in counts limits halted record state rulings landed; do touch ".vid/decide/$f"; done; sum > "$T/s0"
  bad; grep -q "rolled back to $(printf %.12s "$R1"), nothing landed" "$T/out" || fail 'the failed landing is not rolled back to the refresh commit'
  same_() { [ "$(git rev-parse HEAD)" = "$R1" ] || fail "$1: HEAD is not the refresh commit: $(git log -1 --format=%s)"; git diff --quiet HEAD && git diff --cached --quiet && [ -f checks/new-court.sh ] || fail "$1: the files are not the refresh commit's"
    sum > "$T/s1"; cmp -s "$T/s0" "$T/s1" || { diff "$T/s0" "$T/s1" > "$T/out" || :; fail "$1: the records are not as before"; }; [ ! -e .vid/landing ] || fail "$1: the mark is left"; }
  same_ 'a failed landing'
  bad NORESET=1; [ "$(cat .vid/landing/base 2>/dev/null)" = "$R1" ] || fail 'the mark kept does not name the refresh commit'
  RC=0; VID_LAND_QUIET=1 sh "$LS" recover > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the recovery failed ($RC)"; same_ 'the recovery'; }
landed_() { [ "$RC" = 0 ] && grep -q '^landed 1 at ' "$T/out" || fail "the draft did not land after the refresh ($RC)"
  git merge-base --is-ancestor "$R1" HEAD && [ "$(git rev-list --count "$R1..HEAD")" = 1 ] && [ -f checks/new-court.sh ] || fail 'the landing is not on top of the refresh commit'; }
# stale_ <draft> <file> <commit>
stale_() { [ "$RC" = 4 ] || fail "draft $1, its base's $2 changed since, gave $RC, not 4"
  grep -q "HEAD moved since draft $1 was drafted on .*: $2 changed in $(printf %.12s "$3") (.*it is stale" "$T/out" || fail "the refusal does not name $2 and the commit that changed it"; [ "$(git rev-parse HEAD)" = "$H" ] || fail 'a stale draft landed something'; }
MD='GitHub auto'; T=$T0/a; mkdir "$T"; tw_toy "$T/toy" > "$T/out" 2>&1 || fail 'the toy could not be made'; QS=$CHECKS/queue.sh
stands ROW-005 'the job stored once' 'the job stored once and dated'
qs() { RC=0; sh "$QS" "$@" > "$T/out" 2>&1 || RC=$?; }; ask() { qs ask draft "$1"; Q=$(sed -n "s/^asked \(Q[0-9]*\) draft $1\$/\1/p" "$T/out"); [ -n "$Q" ] || fail "draft $1 was not asked"; }
ask 1; qs answer "$Q" yes 'Yes, land it'; landed_; ! grep -q "^- $Q " .vid/RUN-STATE.md || fail 'the landed draft stays on the list'
tail -n 1 .vid/plan/ratified | grep -q " base=$(printf %.12s "$R1") to=$(git rev-parse --short=12 HEAD) " || fail "the re-ratification is not from the refresh commit: $(tail -n 1 .vid/plan/ratified)"
sh "$CHECKS/planner.sh" ratified > "$T/out" 2>&1 && sh "$CHECKS/writer.sh" gate > "$T/out" 2>&1 || fail 'the gate is shut after the landing'
# another spec file moved, then a refresh: stale, the spec commit named
reword ROW-005 'stored once and dated' 'stored once, dated'; draft 2 'ROW-005 again'; ask 2
printf -- '- **D-005** digests go out in the morning | why: habit | enforced: convention\n' >> DECISIONS.md; g commit -qam 'a decision by hand'; C=$(git rev-parse HEAD); refresh 9.2; H=$(git rev-parse HEAD)
qs answer "$Q" yes 'Yes, land it'; stale_ 2 DECISIONS.md "$C"
grep "^- $Q " .vid/RUN-STATE.md | grep -q "stale: HEAD moved since it was drafted: DECISIONS.md changed in $(printf %.12s "$C"), and SP redrafts it" || { grep "^- $Q " .vid/RUN-STATE.md > "$T/out" || :; fail 'the list does not say what staled the draft'; }
MD='GitHub manual'; T=$T0/m; mkdir "$T"; mn_project "$T/p"
N1=$(gh_issue 'Skeleton'); mn_ticket "$N1" S01 skeleton ROW-003 ROW-004 > "$T/t1"; gh_writing "$N1" "$T/t1" body 2; printf '%s S01\n' "$N1" > "$T/register"
mn_switch --applied "$AP" --words 'yes, ratify'; [ "$MN_RC" = 0 ] || { cp "$T/mo" "$T/out"; fail "the switch exited $MN_RC"; }
printf 'stage name=replan state=start session=call records=29 at=%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/metrics-events
stands ROW-007 'opens the unsubscribe page with no sign-in' 'opens the unsubscribe page at once, with no sign-in'
ld 1 --words 'Yes, land it'; landed_; [ "$(cat .vid/tw/applied)" = "$AP" ] || fail 'the landing moved the applied version'
# its own file moved, then a refresh
reword ROW-007 'page at once, with' 'page in one step, with'; draft 2 'ROW-007 again'
reword ROW-005 'the job stored once' 'the job stored once and dated'; g commit -qam 'a row by hand'; C=$(git rev-parse HEAD); refresh 9.2; H=$(git rev-parse HEAD)
ld 2 --words 'Yes, land it'; stale_ 2 INVENTORY.md "$C"
T=$T0; exit 0
