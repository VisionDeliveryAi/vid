#!/bin/sh
# Purpose: selftest case — a refused draft shows what refused it (FP-P2 F-46), checks/land.sh draft on the writer's toy and the fake gh,
# with the real pre-commit hook and stand-in courts (as fixtures/stub-courts.sh writes them). A draft whose PRD change adds a decision
# labelled `applies-to: CON-001` is refused at its dry run's commits: its standard error holds `ViD land: the dry run's checks said:`,
# then the hook's lines indented, pre-commit's `rejected — DECISIONS.md lines without a label` and the `CON-001: not a screen code` reason
# ending `it bears on instead, or use | scope: project`, and the draft's refusal line last; no draft is made and the tree keeps the
# change to correct. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "land-draft-hook-lines: $*" >&2; sed 's/^/    /' "$T/e" >&2 2>/dev/null; exit 1; }
: > "$T/e"; tw_toy "$T/toy"; tw_skel || fail "the skeleton round failed: $(cat "$T/werr" "$T/sk" 2>/dev/null | tail -n 3)"
# the real commit check, its courts stood in for, switched on
mkdir -p checks/hooks .ran .fail
for c in placement conformance imports seams inventory census design-cite prd harness; do
  printf '#!/bin/sh\n# Purpose: stub court %s\n: > .ran/%s\nif [ -f .fail/%s ]; then echo "%s refuses" >&2; exit 1; fi\necho "%s ok"\n' "$c" "$c" "$c" "$c" "$c" > "checks/$c.sh"; done
cp "$CHECKS/hooks/pre-commit" checks/hooks/pre-commit; cp "$CHECKS/labels.sh" checks/labels.sh; printf '# stub lawfiles\n' > checks/lawfiles
printf '.ran/\n.fail/\n' >> .gitignore; g add -A && g commit -qm 'the commit check and its stand-in courts' || fail 'the hook could not be committed'
git config core.hooksPath checks/hooks
# the PRD change: a decision labelled with a PRD constraint id, which no brief joins on
printf -- '- **D-005** the digest goes out at eight | why: the owner reads it at breakfast | enforced: convention | applies-to: CON-001\n' >> DECISIONS.md
printf 'none\n' > "$T/rv"; RC=0; sh "$CHECKS/land.sh" draft --review "$T/rv" --why 'D-005 added' > "$T/o" 2> "$T/e" || RC=$?
[ "$RC" != 0 ] || fail 'a draft whose dry run the hook refuses was made'
grep -qx "ViD land: the dry run's checks said:" "$T/e" || fail "the refused draft does not show the dry run's checks (no \"ViD land: the dry run's checks said:\" line)"
grep -q '^    .*ViD pre-commit: rejected — DECISIONS.md lines without a label' "$T/e" || fail "the hook's own refusal line is not shown, indented"
grep -q '^    .*CON-001: not a screen code.*it bears on instead, or use | scope: project$' "$T/e" || fail "the hook's reason for CON-001 is not shown, or does not say what to do"
tail -n 1 "$T/e" | grep -q "^ViD land: refused — the draft could not land, so it is not made, and the tree is kept to correct: " || fail 'the refusal line is not last'
[ -z "$(ls .vid/decide/drafts 2>/dev/null)" ] || fail "a draft folder is left: $(ls .vid/decide/drafts)"
grep -q '^- \*\*D-005\*\* ' DECISIONS.md || fail 'the refused draft did not keep the change in the tree'
exit 0
