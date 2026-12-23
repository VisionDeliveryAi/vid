#!/bin/sh
# Purpose: selftest case — a yes carries its speaker (SPEC-ON-GITHUB R7; checks/hooks/commit-msg, checks/mode.sh, checks/land.sh's dry run). In
# a repository with the hook on: with vid.login set, a commit whose message holds an `Owner:` line gets one last line, `Said-by: <login>`,
# before the comments and the diff an editor's message ends with, in a linked worktree and a merge too; with none set, no `Owner:` line, or a
# `Said-by:` there already, the message stays as written, and so does a draft checked by hand, one VID_NEEDS=1 reads, and a refused one. The
# first approval, made with no login known, names nobody; the second, after it is known, does. A landing's commits, in GitHub auto and in
# GitHub manual: the dry run's and the landing's are the same, each yes with its speaker once. /vid mode manual's take-over commit, made where
# no hook runs, and the commit that adds its rows at HEAD name the login the start read; with no login, neither would. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID VID_NEEDS 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0
fail() { echo "said-by: $*" >&2; cat "$T/out" "$T/mo" >&2 2>/dev/null; exit 1; }
hooks() { mkdir -p "$T/hooks"; cp "$CHECKS/hooks/commit-msg" "$T/hooks/"; git config core.hooksPath "$T/hooks"; }
body() { git log -1 --format=%B "${1:-HEAD}" | sed '/^$/d'; }
said() { git log -1 --format=%B "${1:-HEAD}" | grep -c '^Said-by:' || true; }
msg() { printf 'The spec approved\n\nDecisions: none — nothing surprising\n%s' "${1:-}"; }
ci() { git commit -q --allow-empty "$@" > "$T/out" 2>&1 || fail 'a commit was refused'; }
OW='Owner: "Yes, that is right"
'
mkdir "$T/r"; cd "$T/r"; git init -q; git config user.email vid@selftest; git config user.name vid; hooks
msg "$OW" > "$T/m"; ci -F "$T/m"; [ "$(said)" = 0 ] || fail 'with no login known a commit names somebody'; B=$(git rev-parse HEAD)
git config vid.login ana; ci -F "$T/m"; [ "$(body | tail -n 1)" = 'Said-by: ana' ] && [ "$(said)" = 1 ] && [ "$(body | sed '$d')" = "$(sed '/^$/d' "$T/m")" ] || fail "the second approval: $(body)"
cmp -s "$T/m" - <<M || fail 'the file the message was read from changed'
$(msg "$OW")
M
[ "$(git log -1 --format='%(trailers:key=Said-by,valueonly)' | sed '/^$/d')" = ana ] || fail 'git does not read the line as a trailer'
[ -z "$(ls "$(git rev-parse --git-dir)" | grep '\.vid$' || true)" ] || fail 'a file left in the git folder'
git config vid.login bo; git commit -q --amend --no-edit --allow-empty; [ "$(body | tail -n 1)" = 'Said-by: ana' ] && [ "$(said)" = 1 ] || fail 'an amended message lost its speaker, or gained another'
msg "${OW}Said-by: cy
" > "$T/m2"; ci -F "$T/m2"; [ "$(body | tail -n 1)" = 'Said-by: cy' ] && [ "$(said)" = 1 ] || fail 'a message that names its speaker was changed'
msg '' > "$T/m3"; ci -F "$T/m3"; [ "$(said)" = 0 ] || fail 'a commit with no yes names somebody'
# an editor's message, with git's comments and, with -v, the diff
printf '#!/bin/sh\ncat "$1" > "%s"; { cat "%s"; cat "%s"; } > "$1"\n' "$T/ed" "$T/m" "$T/ed" > "$T/editor"; chmod +x "$T/editor"
echo one > f; git add f; GIT_EDITOR="$T/editor" git commit -q -v > "$T/out" 2>&1 || fail 'the editor commit was refused'; grep -q '>8' "$T/ed" || fail 'the toy: no scissors'; [ "$(body | tail -n 1)" = 'Said-by: bo' ] && [ "$(said)" = 1 ] || fail "an editor's message: $(body)"
echo more > f; GIT_EDITOR="$T/editor" git -c core.commentChar=';' commit -q -a -v > "$T/out" 2>&1 || fail 'the editor commit with another comment sign was refused'; grep -q '^; -.*>8' "$T/ed" || fail 'the toy: no scissors of the other sign'; [ "$(said)" = 1 ] || fail "an editor's message with another comment sign: $(body)"
# a linked worktree, a merge
git worktree add -q "$T/wt" -b side; ( cd "$T/wt"; echo two > g; git add g; git commit -q -F "$T/m" ); [ "$(said side)" = 1 ] || fail 'a commit in a linked worktree names nobody'
git merge -q --no-ff -m "$(cat "$T/m")" side > "$T/out" 2>&1 || fail 'the merge was refused'; [ "$(body | tail -n 1)" = 'Said-by: bo' ] || fail 'a merge names nobody'
# drafts and refusals
for f in "$T/m" COMMIT_EDITMSG "$(git rev-parse --git-dir)/draft"; do [ "$f" = "$T/m" ] || cp "$T/m" "$f"; sh "$CHECKS/hooks/commit-msg" "$f" > "$T/out" 2>&1 || fail 'the draft was refused'; [ "$(grep -c Said-by "$f" || true)" = 0 ] || fail "a draft checked by hand was changed: $f"; done; rm COMMIT_EDITMSG
E=$(git rev-parse --git-dir)/COMMIT_EDITMSG; cp "$T/m" "$E"; VID_NEEDS=1 sh "$CHECKS/hooks/commit-msg" "$E" > "$T/out" 2>&1 || fail 'the needs were refused'; cmp -s "$T/m" "$E" || fail 'VID_NEEDS=1 changed the message'
printf 'no decisions\n\n%s' "$OW" > "$E"; cp "$E" "$T/e0"; ! sh "$CHECKS/hooks/commit-msg" "$E" > "$T/out" 2>&1 || fail 'the toy: a message without Decisions: passed'; cmp -s "$T/e0" "$E" || fail 'a refused message was changed'
# a landing's commits
. "$CHECKS/selftest/fixtures/arch.sh"
for M in auto manual; do T=$T0/$M; mkdir -p "$T"; ar_toy "$M"; hooks; git config vid.login ana; H=$(git rev-parse HEAD); printf 'none\n' > "$T/rv"; ar_move digest mail
  sh "$CHECKS/land.sh" draft --review "$T/rv" --why 'the mail keeps them' > "$T/out" 2>&1 || fail "$M: the draft was refused"; N=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out")
  sh "$CHECKS/land.sh" "$N" --words 'Yes, land it' > "$T/out" 2>&1 || fail "$M: it did not land"; k=0
  for c in $(git rev-list "$H..HEAD"); do git log -1 --format=%B "$c" | grep -q '^Owner:' || continue; k=$((k + 1)); [ "$(said "$c")" = 1 ] && [ "$(body "$c" | tail -n 1)" = 'Said-by: ana' ] || fail "$M: a landing's commit names nobody: $(body "$c")"; done
  [ "$k" -gt 0 ] || fail "$M: the toy landed no commit with a yes"; [ "$(cut -c1-12 ".vid/decide/drafts/$N/landed")" = "$(git rev-parse HEAD | cut -c1-12)" ] || fail "$M: the landing recorded is not the commit made"; done
# the switch's take-over
. "$CHECKS/selftest/fixtures/manual.sh"; T=$T0/sw; mkdir "$T"; FAKE_GH_LOGIN=ana; export FAKE_GH_LOGIN; mn_takeover "$T/p"; hooks
sh "$CHECKS/mode.sh" manual --register "$T/register" --applied "$MN_H" --review "$T/review" --from "$T/copy" --take-over 'yes, write them' > "$T/mo" 2>&1 || true
A=$(git rev-parse -q --verify refs/vid/applied/1) || fail 'no take-over commit'; [ "$(body "$A" | tail -n 2 | paste -sd '|' -)" = 'Owner: "yes, write them"|Said-by: ana' ] || fail "the take-over commit: $(body "$A")"
C=$(git log -1 --format=%H -- INVENTORY.md); [ "$C" != "$A" ] && [ "$(said "$C")" = 1 ] && [ "$(body "$C" | tail -n 1)" = 'Said-by: ana' ] || fail "the rows' commit at HEAD: $(body "$C")"
echo 'said-by: ok'
