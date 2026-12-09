#!/bin/sh
# Purpose: selftest case — develop's briefs join an owner's answer to a row through the answer's settles: and unchanged: too,
# not only through the source: of the items the row derives from. On the authority fixture's toy (fixtures/authority.sh) the PRD
# gains four answers no source: cites: A-003 whose settles: names REQ-001 (ROW-201's item), A-004 whose unchanged: names
# REQ-001, A-005 whose settles: names ROW-201 itself, and A-006 whose settles: names REQ-002 (ROW-202's). Convicts unless
# `authority --row ROW-201` (and its digest, and `authority --changed` since the answers came) and a test author's and a
# grader's brief for ROW-201 carry A-001 (cited) then A-003, A-004 and A-005, each once, its newest row, and neither A-002 nor
# A-006; unless ROW-202's carry A-002 then A-006 and none of A-003, A-004 and A-005; unless the check passes both briefs; unless
# a builder's brief (the brief-write toy with its plan) is the same, but for its commit and its try, before and after three
# answers naming its item, its row and a rule row; and unless a test author's brief for that rule row (RULE-001, origin REQ-004)
# carries the answers naming its item and the rule row itself. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/brief-write.sh"
. "$CHECKS/selftest/fixtures/authority.sh"
fail() { echo "brief-answers-settles: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
au_repo "$T/repo"
dg() { sh checks/brief.sh authority --row ROW-201 | sed -n 's/^digest //p'; }
D0=$(dg); P0=$(git rev-parse HEAD)
printf '\n### Append 2026-10-07 (owner answers)\n\n```vid-prd-answers\nA-003 | human | 2026-10-07 | Q: may a link be renewed? | A: no, never | settles: REQ-001\nA-004 | human | 2026-10-07 | Q: does the lifetime change? | A: no | unchanged: REQ-001\nA-005 | human | 2026-10-07 | Q: is the refusal a page? | A: a plain page | settles: ROW-201\nA-006 | human | 2026-10-07 | Q: are codes case-blind? | A: yes | settles: REQ-002\nA-003 AMENDED | human | 2026-10-08 | Q: may a link be renewed? | A: no, a new link instead | settles: REQ-001\n```\n' >> PRD.md
g add -A && g commit -qm 'four answers no source: cites'
[ "$(dg)" != "$D0" ] || fail "ROW-201's authority digest did not change with the answers naming it"
sh checks/brief.sh authority --changed --rows ROW-201 --since "$P0" > "$T/out" 2>&1 || fail 'authority --changed refused'
grep -q '^authority-changed row=ROW-201 .*what=.*A-003' "$T/out" || fail 'authority --changed does not name A-003 for ROW-201'
A3='A-003 AMENDED | human | 2026-10-08 | Q: may a link be renewed? | A: no, a new link instead | settles: REQ-001'
ans() { sh checks/brief.sh authority --row "$1" > "$T/out" 2>&1 || fail "authority --row $1 refused"; sed -n 's/^answer \(A-[0-9]*\) .*/\1/p' "$T/out" | paste -sd ' ' -; }
[ "$(ans ROW-201)" = 'A-001 A-003 A-004 A-005' ] || fail "ROW-201's bundle answers are '$(ans ROW-201)'"
grep -qx 'answer A-003 A: no, a new link instead' "$T/out" || { ans ROW-201 > /dev/null; fail "ROW-201's bundle does not carry A-003's newest row"; }
[ "$(ans ROW-202)" = 'A-002 A-006' ] || fail "ROW-202's bundle answers are '$(ans ROW-202)'"
w() { CLAUDE_PLUGIN_ROOT=$P sh checks/brief.sh write "$@" > "$T/out" 2>&1 || fail "the brief was refused: $*"; sed -n 's/^ViD brief write: //p' "$T/out" | head -n 1; }
s15() { awk '/^## [0-9]/ { on = ($2 == 15); next } on' "$1" | grep -oE '^A-[0-9]+' | paste -sd ' ' -; }
mkdir -p .vid/ledger-results; printf '<report/>\n' > .vid/ledger-results/r.xml
for role in test-author grader; do
  case $role in grader) X='--receipt r.xml' ;; *) X='' ;; esac
  # shellcheck disable=SC2086
  B=$(w --role $role --slice 1 --rows ROW-201 $X)
  [ "$(s15 "$B")" = 'A-001 A-003 A-004 A-005' ] || fail "the $role brief for ROW-201 carries '$(s15 "$B")' in section 15"
  awk '/^## [0-9]/ { on = ($2 == 15); next } on' "$B" | grep -qxF -- "$A3" || fail "the $role brief does not quote A-003's newest row"
  grep -v '^written: ' "$B" > "$T/b.md"; sh checks/brief.sh "$T/b.md" > "$T/out" 2>&1 || fail "the check refused the $role brief for ROW-201"
  # shellcheck disable=SC2086
  B=$(w --role $role --slice 1 --rows ROW-202 $X)
  [ "$(s15 "$B")" = 'A-002 A-006' ] || fail "the $role brief for ROW-202 carries '$(s15 "$B")' in section 15"
done
# a builder's brief carries no answer in any form: on the brief-write toy with its plan (bw_builder), the same builder brief
# written before and after two answers naming its item and its row is the same but for its commit and its try
cd "$T"; bw_repo "$T/brep"; bw_builder
nb() { bw_write --role builder --slice 2 --step S2 --rows ROW-104,ROW-120,ROW-105 || { cat "$T/wout" >&2; fail 'the builder brief was refused'; }
  grep -vE '^(quoted-at|try|branch|return|written|start):|^sh checks/test\.sh request ' "$(bw_out)" > "$1"; }
nb "$T/b0"
printf '\n```vid-prd-answers\nA-009 | human | 2026-10-07 | Q: may a token be reused? | A: no | settles: REQ-004\nA-010 | human | 2026-10-07 | Q: does the form change? | A: no | unchanged: ROW-104\nA-011 | human | 2026-10-07 | Q: is a wrong token logged? | A: yes | settles: RULE-001\n```\n' >> PRD.md
g add -A && g commit -qm 'three answers no source: cites'
nb "$T/b1"; cmp -s "$T/b0" "$T/b1" || { diff "$T/b0" "$T/b1" > "$T/out" || :; fail 'the builder brief changed with the answers'; }
B=$(w --role test-author --slice 1 --rows RULE-001)
[ "$(s15 "$B")" = 'A-009 A-011' ] || fail "the test author's brief for RULE-001 carries '$(s15 "$B")' in section 15"
exit 0
