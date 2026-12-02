#!/bin/sh
# Purpose: selftest case — the plan by team on the code repository's branch vid-plan (FP-P1 F-45, §14 design 3 to 5; its case
# team-plan-branch). In GitHub manual, after a switch on the fake gh (the branch, the kept body and the copy an earlier end made taken
# away): with no copy (.vid/face/team-plan.md), team-plan makes no request and prints nothing. A call's end (connect.sh end) makes the
# list again (.vid/face/list.json written anew), makes the branch with one file, TEAM-PLAN.md, the copy byte for byte, in a commit
# with no parent, says `team-plan made <12 hex> <the file's link>`, keeps the body (its first line `repo: owner/code`) and saves it
# with the records. The copy with its drawn-at line alone changed makes no request, nor after a restore into an empty folder. A
# commit someone else put on the branch is kept: a changed copy is written as a fast-forward parented on it (`team-plan written <12
# hex>`), the branch holding TEAM-PLAN.md alone. A refused PATCH (the fake's ref-refuse): the end says `team-plan unwritten — <GitHub's
# words>`, exits 0, saves the records and frees the lock, the branch and the kept body as they were; the next call writes it. A changed
# repo: writes there (`made`, its link). A team-plan refused by ViD before any request (the copy, changed, unreadable): the end's own
# line, `team-plan unwritten — <ViD's refusal words>`, exit 0, the records saved, the lock freed, no request. No git push, no pull request. In GitHub auto: nothing, no request. Where the case writes the
# copy itself, checks/next-page.sh is made to fail, so the copy stays the case's: a write that fails leaves it as it was. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "team-plan-branch: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
mn_project "$T/p"
N1=$(gh_issue 'Skeleton'); mn_ticket "$N1" S01 skeleton ROW-003 ROW-004 > "$T/t1"; gh_writing "$N1" "$T/t1" body 2; printf '%s S01\n' "$N1" > "$T/register"
mn_switch --applied "$AP" --words 'yes, ratify'; [ "$MN_RC" = 0 ] || { cp "$T/mo" "$T/out"; fail "the switch exited $MN_RC"; }
CG=$T/code.git; LK=https://github.com/owner/code/blob/vid-plan/TEAM-PLAN.md; TP=.vid/face/team-plan.md; TB=.vid/tw/team-plan-body
git --git-dir="$CG" update-ref -d refs/heads/vid-plan 2>/dev/null || :; rm -f "$TB" "$TP"; gh_wclear
cp checks/next-page.sh "$T/np"
stub() { printf '#!/bin/sh\nexit 1\n' > checks/next-page.sh; }; real() { cat "$T/np" > checks/next-page.sh; }
# tp <time> <who>: the case's own copy, any small Markdown with a drawn-at line
tp() { mkdir -p .vid/face; printf '# The plan by team: JobDigest\n\nDrawn at %s.\n\nViD rewrites this file at the owner'"'"'s calls; nothing in it is to be edited.\n\n## Release 1: the digest\n\n- step: S01, the skeleton\n- who: %s\n' "$1" "$2" > "$TP"; }
mark() { M=$(wc -l < "$FAKEGH/log"); }; calls() { sed -n "$((M + 1)),\$p" "$FAKEGH/log"; }
tpc() { sh checks/github.sh team-plan > "$T/out" 2>&1; }
head_() { git --git-dir="$1" rev-parse -q --verify refs/heads/vid-plan 2>/dev/null || true; }
# no copy: no request, nothing printed
stub; mark; tpc || fail 'team-plan failed with no copy'; [ ! -s "$T/out" ] || fail 'team-plan printed something with no copy'
[ -z "$(calls)" ] || { calls > "$T/out"; fail 'team-plan made a request with no copy'; }
# the first call: the end makes the list again, then the branch
real; tp 2026-12-01T09:00:00Z 'the core team'; rm -f .vid/face/list.json
sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || fail 'connect.sh start failed'
sh checks/connect.sh end > "$T/out" 2>&1 || fail 'connect.sh end failed'
[ -s .vid/face/list.json ] || fail 'the end did not make the list again'
H1=$(head_ "$CG"); [ -n "$H1" ] || fail 'the first call made no branch vid-plan'
grep -qx "team-plan made $(printf %.12s "$H1") $LK" "$T/out" || fail 'the end did not say team-plan made with its commit and link'
[ "$(git --git-dir="$CG" ls-tree --name-only "$H1")" = TEAM-PLAN.md ] || fail "the branch holds $(git --git-dir="$CG" ls-tree --name-only "$H1" | paste -sd ' ' -)"
git --git-dir="$CG" show "$H1:TEAM-PLAN.md" | cmp -s - "$TP" || fail 'the branch file is not the copy byte for byte'
[ "$(git --git-dir="$CG" rev-list --count "$H1")" = 1 ] || fail 'the first commit has a parent'
[ "$(sed -n 1p "$TB")" = 'repo: owner/code' ] && sed 1d "$TB" | cmp -s - "$TP" || fail 'the body is not kept with its repo: line'
[ "$(grep '^owner/code ' "$FAKEGH/writes" | paste -sd '|' -)" = 'owner/code git tree|owner/code git commit|owner/code git ref refs/heads/vid-plan' ] || { cp "$FAKEGH/writes" "$T/out"; fail "the first call's writes to the code repository are not one tree, one commit and the ref vid-plan"; }
git init -q "$T/r"; git -C "$T/r" fetch -q "$(mn_state)" refs/heads/vid-state/records && git -C "$T/r" show FETCH_HEAD:tw/team-plan-body | cmp -s - "$TB" || fail 'the kept body is not saved with the records'
# the drawn-at line alone changed: no request
stub; sed 's/^Drawn at .*/Drawn at 2026-12-01T10:00:00Z./' "$TP" > "$T/c" && cat "$T/c" > "$TP"; mark
tpc || fail 'team-plan failed with the copy unchanged'; [ ! -s "$T/out" ] && [ -z "$(calls)" ] || fail 'a copy changed in its drawn-at line alone made a request'
# after a restore into an empty folder: no request
mkdir "$T/q"; cd "$T/q"; sh "$CHECKS/github.sh" state-restore owner/vid-state > "$T/out" 2>&1 || fail 'the restore failed'
mkdir -p .vid/face; sed 's/^Drawn at .*/Drawn at 2026-12-01T11:00:00Z./' "$T/p/$TP" > "$TP"; mark
sh "$CHECKS/github.sh" team-plan > "$T/out" 2>&1 || fail 'team-plan failed after the restore'
[ ! -s "$T/out" ] && [ -z "$(calls)" ] || { calls >> "$T/out"; fail 'the call after a restore made a request'; }
cd "$T/p"
# a commit someone else put on the branch is kept: the next write a fast-forward on it
O=$(printf 'a note from the team\n' | git --git-dir="$CG" hash-object -w --stdin)
GIT_INDEX_FILE=$T/oi git --git-dir="$CG" read-tree "$H1" && GIT_INDEX_FILE=$T/oi git --git-dir="$CG" update-index --add --cacheinfo "100644,$O,NOTE.md"
OT=$(GIT_INDEX_FILE=$T/oi git --git-dir="$CG" write-tree); OC=$(printf 'a note\n' | GIT_AUTHOR_NAME=dev GIT_AUTHOR_EMAIL=dev@team.invalid GIT_COMMITTER_NAME=dev GIT_COMMITTER_EMAIL=dev@team.invalid git --git-dir="$CG" commit-tree "$OT" -p "$H1")
git --git-dir="$CG" update-ref refs/heads/vid-plan "$OC" "$H1"
stub; tp 2026-12-01T12:00:00Z 'the core team | the pipeline'
tpc || fail 'team-plan failed on a changed copy'; H2=$(head_ "$CG")
grep -qx "team-plan written $(printf %.12s "$H2")" "$T/out" || fail 'a changed copy did not say team-plan written with its commit'
[ "$(git --git-dir="$CG" rev-parse "$H2^")" = "$OC" ] || fail "the write is not parented on the branch's head, the team's commit"
[ "$(git --git-dir="$CG" ls-tree --name-only "$H2")" = TEAM-PLAN.md ] && git --git-dir="$CG" show "$H2:TEAM-PLAN.md" | cmp -s - "$TP" || fail 'the written branch does not hold the changed copy alone'
grep -q '| the pipeline$' "$TB" || fail 'the changed body is not kept'
# a refused PATCH: the line, the end goes on, the records saved, the body not kept
real; sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || fail 'connect.sh start failed before the refusal'
stub; tp 2026-12-01T13:00:00Z 'the data team'; cp "$TB" "$T/b0"
printf 'Cannot update this protected ref. (HTTP 422)\n' > "$FAKEGH/ref-refuse"
_r=0; sh checks/connect.sh end > "$T/out" 2>&1 || _r=$?; real
[ "$_r" = 0 ] || fail "a refused write failed the call's end (exit $_r)"
grep -q '^team-plan unwritten — .*Cannot update this protected ref' "$T/out" || fail "the refusal is not said in one line with GitHub's words"
grep -q '^connect records: ViD github: the records saved to owner/vid-state' "$T/out" || fail 'the records were not saved after the refusal'
[ -z "$(mn_lock)" ] || fail 'the lock is held after a refused write'
cmp -s "$TB" "$T/b0" && [ "$(head_ "$CG")" = "$H2" ] || fail 'a refused write kept the body or moved the branch'
# the next call tries again
rm -f "$FAKEGH/ref-refuse"; stub; tpc || fail 'the next call did not write'; H3=$(head_ "$CG")
grep -qx "team-plan written $(printf %.12s "$H3")" "$T/out" && [ "$(git --git-dir="$CG" rev-parse "$H3^")" = "$H2" ] || fail 'the next call did not write the copy a refusal left'
# a changed repo: writes there
gh repo create owner/code2 --private > /dev/null; C2=$(cat "$FAKEGH/repos/owner%code2/remote")
cp .vid/tw/settings "$T/set"; sed 's#^repo: .*#repo: owner/code2#' "$T/set" > .vid/tw/settings
tpc || fail 'team-plan failed on a changed repo:'; H4=$(head_ "$C2")
grep -qx "team-plan made $(printf %.12s "$H4") https://github.com/owner/code2/blob/vid-plan/TEAM-PLAN.md" "$T/out" || fail 'a changed repo: was not written there'
[ "$(sed -n 1p "$TB")" = 'repo: owner/code2' ] && [ "$(head_ "$CG")" = "$H3" ] || fail "the body does not name the new repository, or the old one's branch moved"
cp "$T/set" .vid/tw/settings
# refused by ViD before any request (the copy unreadable): the end's own line, the end goes on, the records saved
real; sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || fail 'connect.sh start failed before the unreadable copy'
stub; tp 2026-12-01T13:30:00Z 'the mail team'; chmod 000 "$TP"; mark
_r=0; sh checks/connect.sh end > "$T/out" 2>&1 || _r=$?; chmod 644 "$TP"; real
[ "$_r" = 0 ] || fail "team-plan refused before any request failed the call's end (exit $_r)"
grep -qx 'team-plan unwritten — the copy .vid/face/team-plan.md could not be read' "$T/out" || fail "the end did not say team-plan unwritten with ViD's refusal words"
grep -q '^connect records: ViD github: the records saved to owner/vid-state' "$T/out" || fail 'the records were not saved after the refusal before any request'
[ -z "$(mn_lock)" ] || fail 'the lock is held after the refusal before any request'
! calls | grep -q 'vid-plan\|git/trees\|git/commits' || { calls > "$T/out"; fail 'a team-plan request was made with the copy unreadable'; }
# no git push, no pull request
! grep -qE '^owner/code2? push' "$FAKEGH/writes" || { cp "$FAKEGH/writes" "$T/out"; fail 'a push reached the code repository'; }
! grep -q '^gh pr create' "$FAKEGH/log" || fail 'a pull request was opened'
# GitHub auto: nothing
printf 'setup-answered key=github-mode value="auto" words="back to auto" at=2026-12-01T14:00:00Z\n' >> .vid/plan/setup
tp 2026-12-01T14:00:00Z 'the auto team'; mark; tpc || fail 'team-plan failed in GitHub auto'
[ ! -s "$T/out" ] && [ -z "$(calls)" ] || { calls >> "$T/out"; fail 'GitHub auto made a team-plan request or printed a line'; }
real
echo 'team-plan-branch: ok'
