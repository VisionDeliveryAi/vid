#!/bin/sh
# Purpose: selftest case — a review of the spec in a project with no home, never planned, in local develop (SPEC-ON-GITHUB part 2, R5): a whole round, from the
# pages to its end, changes nothing outside .vid/tw/reviews/ but what the person commits, keeps no settings, no lock and no log of GitHub's, and the project
# answers as before: its mode, its pages, its commit hooks' courts. Without a round nothing of the kind is made or asked. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN SPC 2>/dev/null || true
T=$(mktemp -d); T=$(cd "$T" && pwd -P); trap 'rm -rf "$T"' EXIT; export HOME="$T/home" VID_NET_WAIT=0; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "review-none: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/pages-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/spec-review.sh"
sr_project "$T/toy"; echo keep > .vid/kept
tree() { find . -type f ! -path './.git/*' ! -path './.vid/tw/reviews/*' | LC_ALL=C sort | while IFS= read -r f; do printf '%s %s\n' "$(cksum < "$f")" "$f"; done; git config --list --local | sort; git for-each-ref; git rev-parse HEAD; git status --porcelain -- . ':!.vid'; }
says() { sh "$CHECKS/github.sh" copy held 2>&1 || echo "$?"; sh "$CHECKS/devagent-start.sh" mode 2>&1 || echo "$?"; sh "$CHECKS/github.sh" home-place 2>&1 || echo "$?"; }
[ ! -e .vid/tw ] || fail 'the toy is not local develop'; tree > "$T/before"; says > "$T/says"; tree | cmp -s - "$T/before" || fail 'asking the toy changed it'
sr_open; sr_line ana product.md:3 'one'; sr_issue bo 'two' 'words'; I=$ID; S read; [ "$RC" = 0 ] || fail unread; S rule 1 "$(sed -n 's/^\(line-[0-9]*\) .*/\1/p' "$T/out")" spec 'REQ-001' --words ok; S rule 1 issue-$I later 'later' --words ok; S answer 1; [ "$RC" = 0 ] || fail 'the round did not end'
tree > "$T/after"; diff "$T/before" "$T/after" > "$T/out" || fail 'the round changed something outside .vid/tw/reviews'
[ "$(ls .vid/tw)" = reviews ] || fail "the round left more in .vid/tw: $(ls .vid/tw)"; says > "$T/says2"; diff "$T/says" "$T/says2" > "$T/out" || fail 'the project answers otherwise after a round'
grep -v "^$RV " "$T/gh/writes" > "$T/out" && fail 'something was written elsewhere'
echo 'review-none: ok'
