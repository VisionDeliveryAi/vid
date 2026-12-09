#!/bin/sh
# Purpose: selftest case — the setup's access check says what an existing code repository holds. With the fake gh
# (fixtures/tickets.sh gh_fake) behind a wrapper of this case's own, which answers `gh repo view <name> --json
# isEmpty,issues,pullRequests` from the case's files (the empty flag, then the open issues' and open pull requests' counts) and
# passes every other call to the fake: a code repository holding commits, 3 open issues and 2 open pull requests ends its line
# `; holds commits, 3 open issues, 2 open pull requests`; one empty with none open keeps today's line; one empty with an open issue
# says it holds no commits; an answer of more than one line adds nothing; the spec repository's line is today's whatever it
# holds; `access: ok` and the count as today; the read made in one `gh repo view` call per code repository, every call gh auth status or gh repo view, nothing written. vid-plan's setup,
# where it runs the access check, asks the owner whether to use a repository that holds anything as it is or to name a new one,
# recorded as a setup answer (checked by its words, where skills/ is present). Made-up data only. Env: CHECKS.
# selftest-reads: the files skills/vid-plan/SKILL.md — the skill text it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "access-repo-holds: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/tickets.sh"
gh_fake
# the wrapper, first on PATH: the contents read answered from $T/holds/<owner%name>, every other call the fake's
mkdir -p "$T/wbin" "$T/holds"
cat > "$T/wbin/gh" <<EOF
#!/bin/sh
if [ "\${1:-} \${2:-}" = 'repo view' ] && [ "\${4:-}" = --json ] && [ "\${5:-}" = isEmpty,issues,pullRequests ]; then
  printf '%s\n' "\$*" >> '$T/holds-log'; f='$T/holds/'\$(printf '%s' "\$3" | tr '/' '%')
  [ -f "\$f" ] || { echo "Could not resolve to a Repository with the name '\$3'." >&2; exit 1; }; cat "\$f"; exit 0; fi
exec '$T/bin/gh' "\$@"
EOF
chmod +x "$T/wbin/gh"; PATH="$T/wbin:$PATH"; export PATH
mkdir -p "$T/v/.vid/tw" "$T/gh/repos/owner%code-spec" "$T/gh/repos/owner%fresh"
echo true > "$T/gh/repos/owner%code-spec/private"; echo true > "$T/gh/repos/owner%fresh/private"; cd "$T/v"
set_() { printf '%b' "$1" > .vid/tw/settings; }
acc() { RC=0; sh "$CHECKS/github.sh" access > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "access exited $RC"; }
is() { [ "$(cat "$T/out")" = "$(printf '%b' "$1")" ] || fail "not as expected: $2"; }
G='access gh — signed in\n'; S='access spec-repo owner/code-spec — reached, ADMIN, private\n'
echo 'false 3 2' > "$T/holds/owner%code"; echo 'false 5 1' > "$T/holds/owner%code-spec"
echo 'true 0 0' > "$T/holds/owner%fresh"
set_ 'repo: owner/code\nspec-repo: owner/code-spec\n'
acc; is "${G}access repo owner/code — reached, ADMIN, private; holds commits, 3 open issues, 2 open pull requests\n${S}access: ok" 'a code repository holding commits, issues and pull requests'
[ "$(grep -c 'owner/code ' "$T/holds-log")" = 1 ] || fail 'the code repository'"'"'s contents not read in one gh repo view call'
! grep -q 'owner/code-spec' "$T/holds-log" || fail 'the spec repository'"'"'s contents were read'
set_ 'repo: owner/fresh\nspec-repo: owner/code-spec\n'
acc; is "${G}access repo owner/fresh — reached, ADMIN, private\n${S}access: ok" 'an empty code repository with none open'
echo 'true 1 0' > "$T/holds/owner%fresh"
acc; is "${G}access repo owner/fresh — reached, ADMIN, private; holds no commits, 1 open issues, 0 open pull requests\n${S}access: ok" 'an empty code repository with an open issue'
echo 'false 0 0' > "$T/holds/owner%fresh"
acc; is "${G}access repo owner/fresh — reached, ADMIN, private; holds commits, 0 open issues, 0 open pull requests\n${S}access: ok" 'a code repository holding commits alone'
printf 'false 3 2\nmore\n' > "$T/holds/owner%fresh"
acc; is "${G}access repo owner/fresh — reached, ADMIN, private\n${S}access: ok" 'an answer of more than one line'
set_ 'repo: owner/none\nspec-repo: owner/code-spec\n'
acc; grep -q '^access repo owner/none — not reached: .*; the connect makes it if it does not exist yet$' "$T/out" && grep -qx 'access: 1 of 3 not ready' "$T/out" || fail 'a missing code repository'"'"'s line or count changed'
[ -z "$(sed -e '/^gh auth status$/d' -e '/^gh repo view /d' "$T/gh/log")" ] || fail "a call but auth status and repo view: $(sed -e '/^gh auth status$/d' -e '/^gh repo view /d' "$T/gh/log" | head -n 1)"
[ ! -s "$T/gh/writes" ] || fail "access wrote to GitHub: $(head -n 1 "$T/gh/writes")"
# vid-plan's setup asks
VP=$CHECKS/../skills/vid-plan/SKILL.md
if [ -f "$VP" ]; then
  A=$(awk '/^ *Then the access check, read only:/ { on = 1 } on && /^ *\*\*The engineers\*\*/ { exit } on' "$VP" | tr '\n' ' ' | tr -s ' ')
  [ -n "$A" ] || fail "no access step in vid-plan's setup"
  printf '%s' "$A" | grep -qF 'holds' || fail 'the access step does not say what the code repository holds'
  printf '%s' "$A" | grep -qF 'use it as it is or a new one should be named' || fail 'the access step does not ask whether to use the repository as it is or name a new one'
  printf '%s' "$A" | grep -qF 'planner.sh setup repo <name> --words' || fail 'the access step does not record the answer as a setup answer'
fi
exit 0
