#!/bin/sh
# Purpose: selftest case — a decision labelled with a row the same draft adds lands (FP-P2 §11.2), checks/land.sh on the writer's toy in
# GitHub auto and the fake gh, with the real pre-commit hook and stand-in courts (as fixtures/stub-courts.sh writes them). A draft adds a
# made-up row ROW-077 to INVENTORY.md (placed in S04) and a decision labelled `applies-to: ROW-077`: it is drafted, with no refusal, and
# lands; its commits, oldest first, are the law, then the decisions (DECISIONS.md last, so the label court reads the staged inventory
# that holds the row), and the decision line is in HEAD's DECISIONS.md. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "land-draft-new-row-label: $*" >&2; sed 's/^/    /' "$T/out" >&2 2>/dev/null; exit 1; }
: > "$T/out"; LS=$CHECKS/land.sh
tw_toy "$T/toy"; tw_skel || fail "the skeleton round failed: $(cat "$T/werr" "$T/sk" 2>/dev/null | tail -n 3)"
sed "s/^open-tickets: 2$/open-tickets: 9/" .vid/tw/settings > "$T/st" && cp "$T/st" .vid/tw/settings
tw_start S02 || fail "S02 was refused: $(cat "$T/start")"; tw_start S03 || fail "S03 was refused: $(cat "$T/start")"
tw_closed S02; tw_closed S03; tw_start S04 || fail "S04 was refused: $(cat "$T/start")"
# the real commit check, its courts stood in for, switched on
mkdir -p checks/hooks .ran .fail
for c in placement conformance imports seams inventory census design-cite prd harness; do
  printf '#!/bin/sh\n# Purpose: stub court %s\nmkdir -p .ran; : > .ran/%s\nif [ -f .fail/%s ]; then echo "%s refuses" >&2; exit 1; fi\necho "%s ok"\n' "$c" "$c" "$c" "$c" "$c" > "checks/$c.sh"; done
cp "$CHECKS/hooks/pre-commit" checks/hooks/pre-commit; cp "$CHECKS/labels.sh" checks/labels.sh; printf '# stub lawfiles\n' > checks/lawfiles
printf '.ran/\n.fail/\n' >> .gitignore; g add -A && g commit -qm 'the commit check and its stand-in courts' || fail 'the hook could not be committed'
git config core.hooksPath checks/hooks
# the draft: ROW-077 added and placed in S04, and a decision labelled with it
awk '/^ROW-020 \|/ { print; print "ROW-077 | behavior | REQ-001 | (process) | n/a | A digest sent twice in a day lists each job once. Fails if a job appears in both. | REQ-001 | owed: spec-only — ticket"; next } { print }' INVENTORY.md > "$T/inv" && cp "$T/inv" INVENTORY.md
sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed '1d;$d' | sed 's/^\(step S04 .*rows: [^|]*RULE-004\) /\1 ROW-077 /; s/^\(needs ROW-002 .*RULE-004\) /\1 ROW-077 /' > "$T/plan"
grep -q 'RULE-004 ROW-077 |' "$T/plan" || fail 'the plan block does not place ROW-077 in S04'
printf -- '- **D-005** a digest lists a job once a day | why: a reader skims it | enforced: convention | applies-to: ROW-077\n' >> DECISIONS.md
B=$(git rev-parse HEAD); printf 'none\n' > "$T/rv"
sh "$LS" draft --review "$T/rv" --why 'ROW-077 added with its decision' --plan "$T/plan" > "$T/out" 2>&1 || fail 'the draft was refused'
grep -qx 'draft 1' "$T/out" || fail 'no draft 1'
sh "$LS" 1 --words 'Yes, land it' > "$T/out" 2>&1 || fail 'the landing was refused'
grep -q '^landed 1 at ' "$T/out" || fail 'no landed line'
git log --reverse --format=%s "$B..HEAD" | sed -n 's/^Land draft 1, \([^:]*\):.*/\1/p' | paste -sd '|' - > "$T/order"
[ "$(cat "$T/order")" = 'the law|the decisions' ] || { cp "$T/order" "$T/out"; fail "the landing's commits are not, oldest first, the law then the decisions"; }
for c in $(git rev-list --reverse "$B..HEAD"); do git diff-tree --no-commit-id --name-only -r "$c" | sort | paste -sd ' ' -; done | paste -sd '|' - > "$T/files"
[ "$(cat "$T/files")" = 'INVENTORY.md|DECISIONS.md' ] || { cp "$T/files" "$T/out"; fail "the landing's commits do not carry INVENTORY.md then DECISIONS.md"; }
git show HEAD:DECISIONS.md | grep -q '^- \*\*D-005\*\* .*| applies-to: ROW-077$' || fail "the decision is not in HEAD's DECISIONS.md"
exit 0
