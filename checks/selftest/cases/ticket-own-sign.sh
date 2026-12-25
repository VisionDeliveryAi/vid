#!/bin/sh
# Purpose: selftest case — a ticket keeps an equals sign that is the product's own (checks/writer.sh), on the ticket writer's toy, in GitHub
# auto. While the spec uses `=` only as a mark between two values, a readiness line's ` = ` is written `is` in the ticket's `Read this
# first`, as before. Once PRD.md speaks of the key (`Enter or = sends the search`), the sign stays as it was written, and the ticket's
# check passes it; a word that holds the sign as code (`KEY=abc`) is left out all the same. The common ways of naming the key are read as
# it, in backticks or quotes too, and `the key = value form` is not. Env: CHECKS.
# selftest-reads: the files checks/writer.sh — the function it takes from the script
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "ticket-own-sign: $*" >&2; cat "$T/out" "$T/werr" "$T/post" 2> /dev/null | tail -n 12 >&2; exit 1; }
for O in '' own; do T=$T0/t$O; mkdir "$T"; tw_toy "$T/toy" > "$T/out" 2>&1 || fail 'no toy'
  L='the page has a timeout = 5 minutes'; [ -z "$O" ] || L='on the search page, Enter or = sends the search'
  awk -v l="$L" '{ print } NR == 3 { print "\n" l ".\n" }' PRD.md > "$T/p" && cat "$T/p" > PRD.md; git commit -qam 'a line' > "$T/out" 2>&1 || fail 'no commit'
  tw_ratify 'Yes, publish it' || fail 'no ratification'; tw_skel || fail 'the skeleton round failed'
  mkdir -p .vid/plan; printf 'applies S02 ROW-001 D-003 | Enter or = sends it, 5 + = shows 5, and KEY=abc is set\n' > .vid/plan/ready
  tw_start S02 || fail 'S02 was not admitted'; tw_post step S02 || fail "S02's ticket was refused"
  W='Enter or is sends it, 5 + is shows 5'; [ -z "$O" ] || W='Enter or = sends it, 5 + = shows 5'
  grep -qxF -- "- ROW-001, D-003: $W, and (left out) is set." "$TW_F" || { grep -F 'ROW-001, D-003' "$TW_F" > "$T/out" || :; fail "${O:-no own sign}: the line is not: $W"; }; done
# the ways a spec names the key, each read by itself (writer.sh slashw); and an equals sign between a name and its value, which is none
eval "$(sed -n '/^slashw()/,/^  .$/p' "$CHECKS/writer.sh")"
while IFS= read -r l; do [ "$(printf '%s\n' "$l" | slashw)" = = ] || fail "not read as the key: $l"; done <<'K'
press `=` to finish
pressing = shows the total
tap = to finish
type = to finish
hit “=” to finish
entering = ends it
the = sign
the "=" key
the equals key (=) ends it
the key ‘=’ ends it
K
while IFS= read -r l; do [ -z "$(printf '%s\n' "$l" | slashw)" ] || fail "read as the key: $l"; done <<'K'
the key = value form
a field of type = text
the page has a timeout = 5 minutes
K
exit 0
