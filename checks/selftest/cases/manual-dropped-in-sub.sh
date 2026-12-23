#!/bin/sh
# Purpose: selftest case — a test the team moved out of a ticket's body into a sub-issue of it is not dropped (SP-F75). On the planner's toy
# in GitHub manual with the fake gh, ticket A (S02) holds ROW-001, ROW-005, ROW-012 and ROW-015; its body names ROW-001 alone, a closed
# sub-issue names ROW-005, a sub-issue of that one ROW-012: the read gives each sub-issue's line the ids its body names, the same by the
# batched read and by today's, and `next.sh changes` prints ROW-015 alone dropped. The sub-issue reworded without ROW-005, the read of what
# changed gives it, and ROW-005 is dropped. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/plan-page.sh"
fail() { echo "manual-dropped-in-sub: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
pp_toy "$T/toy"; tk_code; gh_fake
printf 'The team wrote:\n- ROW-001\n' > "$T/ba"; printf 'Split out: ROW-005, xROW-015b and ROW-015-old\n' > "$T/b1"; printf -- '- (ROW-012)\n' > "$T/b2"
A=$(gh_issue 'Step S02' "$T/ba"); U1=$(gh_issue 'Unit one' "$T/b1"); U2=$(gh_issue 'Unit two' "$T/b2"); gh_sub "$A" "$U1"; gh_sub "$U1" "$U2"; gh_attr "$U1" state CLOSED
printf 'published %s kind=step step=S02 rows=ROW-001,ROW-005,ROW-012,ROW-015 at=2026-11-10T09:00:00Z words="go"\n' "$A" > .vid/tw/log
mkdir -p .vid/tw/out .vid/tw/body .vid/round; printf '# Step ticket S02\n\n## Rows\n\nROW-001 ROW-005 ROW-012 ROW-015\n' > ".vid/tw/out/issue-$A.md"; printf 'ROW-001\nROW-005\nROW-012\nROW-015\n' > ".vid/tw/body/issue-$A"
rd() { sh "$CHECKS/github.sh" round-read --bodies > "$T/r" 2> "$T/out" || fail "the read failed ($1)"; cp "$T/r" .vid/round/read; sh "$CHECKS/next.sh" changes > "$T/out" 2>&1 || fail "changes failed ($1)"; }
dropped() { awk -F'\t' '$1 == "dropped" { print $3 }' "$T/out" | sort | paste -sd , -; }
for F in differs same; do printf 'gql2 %s 1 2026-12-01T09:00:00Z\n' "$F" > .vid/tw/read-form; rm -rf .vid/round/kept; rd "$F"
  grep -qx "sub${TB}$A${TB}$A${TB}$U1${TB}CLOSED${TB}-${TB}Unit one${TB}ROW-005" .vid/round/read && grep -qx "sub${TB}$A${TB}$U1${TB}$U2${TB}OPEN${TB}-${TB}Unit two${TB}ROW-012" .vid/round/read || { cp .vid/round/read "$T/out"; fail "$F: the sub-issues' lines do not give the ids"; }
  [ "$(dropped)" = ROW-015 ] || fail "$F: dropped is $(dropped), not ROW-015 alone"; done
sleep 1; gh issue edit "$U1" -R owner/code --body 'Split out: nothing now' > /dev/null 2>&1 || { printf 'Split out: nothing now\n' > "$FAKEGH/issues/$U1/body"; date -u '+%Y-%m-%dT%H:%M:%SZ' > "$FAKEGH/issues/$U1/updated"; }
rd 'the sub-issue reworded'; [ "$(dropped)" = ROW-005,ROW-015 ] || fail "after the sub-issue lost ROW-005, dropped is $(dropped)"
echo 'manual-dropped-in-sub: ok'
