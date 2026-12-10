#!/bin/sh
# Purpose: selftest case — an owner's answer holding a tab is quoted whole where briefs and tickets join answers (brief.sh section 15,
# writer.sh reqs). (a) On the authority fixture's toy (fixtures/authority.sh), PRD.md gains A-003, its question holding a tab,
# `settles: REQ-001`: a test author's and a grader's brief for ROW-201 (REQ-001's row) carry in section 15 A-001 then A-003, A-003's
# line whole, tab and all, under the label "answers (the items' source:, then settles: and unchanged:):". (b) On TW's toy, PRD.md gains A-010, its question holding a tab, `settles: INV-001` (an item S02's rows
# derive from): S02's step ticket quotes A-010's line whole under ## Requirements. Env: CHECKS.
# selftest-reads: its fixture alone — the authority toy and TW's toy, built in a scratch folder
set -eu
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0/a; mkdir -p "$T"
. "$CHECKS/selftest/fixtures/brief-write.sh"
. "$CHECKS/selftest/fixtures/authority.sh"
fail() { echo "answer-tab-joined: $*" >&2; cat "$T/out" "$T/werr" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
# (a) the briefs
au_repo "$T/repo"
A3="A-003 | human | 2026-12-01 | Q: may a link be renewed?${TB}(asked twice) | A: no, never | settles: REQ-001"
printf '\n### Append 2026-12-01 (owner answers)\n\n```vid-prd-answers\n%s\n```\n' "$A3" >> PRD.md
g add -A && g commit -qm 'an answer holding a tab'
w() { CLAUDE_PLUGIN_ROOT=$P sh checks/brief.sh write "$@" > "$T/out" 2>&1 || fail "the brief was refused: $*"; sed -n 's/^ViD brief write: //p' "$T/out" | head -n 1; }
s15() { awk '/^## [0-9]/ { on = ($2 == 15); next } on' "$1"; }
mkdir -p .vid/ledger-results; printf '<report/>\n' > .vid/ledger-results/r.xml
for role in test-author grader; do
  case $role in grader) X='--receipt r.xml' ;; *) X='' ;; esac
  # shellcheck disable=SC2086
  B=$(w --role $role --slice 1 --rows ROW-201 $X)
  [ "$(s15 "$B" | grep -oE '^A-[0-9]+' | paste -sd ' ' -)" = 'A-001 A-003' ] || fail "(a) the $role brief for ROW-201 carries '$(s15 "$B" | grep -oE '^A-[0-9]+' | paste -sd ' ' -)' in section 15"
  s15 "$B" | grep -qxF -- "$A3" || fail "(a) the $role brief does not quote A-003 whole: $(s15 "$B" | grep '^A-003' || echo none)"
  s15 "$B" | grep -qxF "answers (the items' source:, then settles: and unchanged:):" || fail "(a) the $role brief's section 15 label: $(s15 "$B" | grep '^answers' || echo none)"
done
# (b) the ticket
cd "$T0"; T=$T0/b; mkdir -p "$T"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
tw_toy "$T/toy"; W=$CHECKS/writer.sh
tw_skel || fail '(b) the skeleton round failed'
A10="A-010 | human | 2026-12-01 | Q: may a job listed twice be merged by hand?${TB}(asked twice) | A: never by hand — the listing keeps one | settles: INV-001"
awk -v l="$A10" '{ print } /^A-009 \| / { print l }' PRD.md > "$T/p" && cat "$T/p" > PRD.md; grep -qF -- "$A10" PRD.md || fail '(b) the answer was not planted'
g commit -qam 'an answer holding a tab'; tw_ratify 'Yes, with the answer' || fail '(b) the plan was not ratified again'
sh "$CHECKS/github.sh" spec-export > "$T/out" 2>&1 || fail '(b) the export failed'
tw_start S02 || fail '(b) S02 was refused'
F=$(sh "$W" write step S02 2> "$T/werr") || fail "(b) S02's ticket was refused"
awk '$0 == "## Requirements" { on = 1; next } on && /^## / { exit } on' "$F" > "$T/rq"
grep -qxF -- "> $A10" "$T/rq" || fail "(b) S02's ticket does not quote A-010 whole: $(grep '^> A-010' "$T/rq" || echo none)"
exit 0
