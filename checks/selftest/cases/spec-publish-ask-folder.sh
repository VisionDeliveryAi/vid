#!/bin/sh
# Purpose: selftest case — the first spec publish asks for the folder (FP-P1 F-40). On the form fixture's toy (fixtures/form.sh),
# GitHub manual with `layout: one`, no `spec-path:` and no `spec-published` line, after the export: with the code repository's main
# gone, `github.sh spec-publish` still exits 0 with its one no-main line, nothing posted (the refusal comes after that exit); with
# main back, it is refused (exit 1), nothing posted, nothing logged, its line naming `sh checks/planner.sh setup spec-path <folder>`
# and `spec-stamp`. Convicts a first publish that goes to docs/specs unasked. With `spec-path: docs/specs` set it publishes there, as
# any folder; with that line dropped again after that publish, the earlier `spec-published` line lets a newer export go on into
# docs/specs. GitHub auto with `layout: one` and no `spec-path:` (TW's toy): the publish goes into docs/specs as today. The plan page,
# before the first publish in GitHub manual, says the folder is not set yet and is asked before it (never `docs/specs (the
# default)`); in GitHub auto it keeps today's words. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0/man; mkdir -p "$T"
. "$CHECKS/selftest/fixtures/form.sh"
fail() { echo "spec-publish-ask-folder: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
GS=$CHECKS/github.sh
sp() { RC=0; sh "$GS" spec-publish > "$T/out" 2>&1 || RC=$?; }
lastl() { grep '^spec-published ' .vid/tw/log | tail -n 1; }
fm_toy "$T/toy" || fail 'the manual toy could not be made'
grep -v '^layout:\|^spec-path:\|^spec-stamp:' .vid/tw/settings > "$T/s"; printf 'layout: one\n' >> "$T/s"; cat "$T/s" > .vid/tw/settings
C=$T/code.git; M0=$(git --git-dir="$C" rev-parse main)
sh "$GS" spec-export > "$T/out" 2>&1 || fail 'the export failed'
# no main yet: the no-main exit as today, not the refusal
git --git-dir="$C" update-ref -d refs/heads/main; gh_wclear; sp
[ "$RC" = 0 ] && grep -q 'no main' "$T/out" && [ ! -s "$FAKEGH/writes" ] || fail "with no main the call did not exit 0 on its no-main line, nothing posted ($RC)"
git --git-dir="$C" update-ref refs/heads/main "$M0"
# main there, no spec-path:, no earlier publish: refused, nothing posted or logged, the setup command named
gh_wclear; sp; [ "$RC" = 1 ] || fail "a first publish with no spec-path: was not refused (exit $RC)"
[ ! -s "$FAKEGH/writes" ] || { cp "$FAKEGH/writes" "$T/out"; fail 'a first publish with no spec-path: posted'; }
! grep -q '^spec-published ' .vid/tw/log || fail 'a refused first publish was logged'
grep -qF 'sh checks/planner.sh setup spec-path <folder> --words' "$T/out" && grep -qF 'spec-stamp <file>' "$T/out" || fail 'the refusal does not name the setup command'
! git --git-dir="$C" for-each-ref --format='%(refname)' refs/heads/vid-spec/ | grep -q . || fail 'a refused first publish made a branch'
# the plan page says the folder is not set yet, never the default
sh "$CHECKS/planner.sh" page > "$T/out" 2>&1 || fail 'the plan page could not be made'; grep '^- \*\*Where the code lives' .vid/plan/PLAN-PAGE.md > "$T/out" || :
grep -q 'its folder (not set yet: asked before the first publish)' "$T/out" && ! grep -q '(the default)' "$T/out" || fail 'the plan page does not say the folder is not set yet'
# spec-path: docs/specs, set: accepted as any folder
printf 'spec-path: docs/specs\n' >> .vid/tw/settings; sp; [ "$RC" = 0 ] || fail "with spec-path: docs/specs the publish exited $RC"
lastl | grep -q " path=docs/specs stamp=- " || fail "the publish did not go into docs/specs: $(lastl)"
# an earlier publish, the line dropped: a newer export goes on into docs/specs
grep -v '^spec-path:' .vid/tw/settings > "$T/s"; cat "$T/s" > .vid/tw/settings
echo 'A second line for the spec.' >> PRD.md; g commit -qam 'the spec changed'; git rev-parse HEAD > .vid/tw/applied
sh "$GS" spec-export > "$T/out" 2>&1 || fail 'the second export failed'; E2=$(awk '$1 == "export" { v = $2 } END { print substr(v, 1, 12) }' .vid/tw/log)
sp; [ "$RC" = 0 ] || fail "after an earlier publish, a newer export with no spec-path: exited $RC"
lastl | grep -q " export=$E2 path=docs/specs " || fail "the newer export did not go on into docs/specs: $(lastl)"

# GitHub auto, layout: one, no spec-path:: docs/specs as today
T=$T0/auto; mkdir -p "$T"; tw_toy "$T/toy"; printf 'layout: one\n' >> .vid/tw/settings
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'GitHub auto: spec-setup failed'
sp; [ "$RC" = 0 ] || fail "GitHub auto: the publish with no spec-path: exited $RC"
lastl | grep -q " path=docs/specs " || fail "GitHub auto: the publish did not go into docs/specs: $(lastl)"
sh "$CHECKS/planner.sh" page > "$T/out" 2>&1 || fail 'GitHub auto: the plan page could not be made'
grep -q 'its folder docs/specs (the default)' .vid/plan/PLAN-PAGE.md || fail "GitHub auto: the plan page does not keep today's words"
exit 0
