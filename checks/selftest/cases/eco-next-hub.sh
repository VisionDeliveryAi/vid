#!/bin/sh
# Purpose: selftest case — EC-3.7 (ECOSYSTEM): GitHub manual shows the hub's lines at /vid next's call. On the planner's toy in
# GitHub manual, .vid/round/eco as round.sh read leaves it (`hub-changed <main>`, `hub-proposal #<n> <head12>`, `hub-baseline
# <main12>`, the standing `eco-index`): `next.sh triggers` shows the first three as context lines, outside the tiers, each with the
# command that judges it (`context hub-changed <main> sh checks/ecosystem.sh judged <main> …`, `context hub-proposal #<n> <head12>
# sh checks/ecosystem.sh judged-pr #<n> <head12> …`, `context hub-baseline <main12> …`), in --short too, and again at a second call
# after the first was kept (next-move.sh call) while the read still holds them; none is a trigger. eco-index stays an important
# trigger. In GitHub auto the step prints the three and next.sh shows them not. Made-up data only. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T/home; export HOME; mkdir "$HOME"
. "$CHECKS/selftest/fixtures/planner-toy.sh"
fail() { echo "eco-next-hub: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
g() { git -c user.email=vid@selftest -c user.name=vid "$@"; }
TB=$(printf '\t')
pt_toy "$T/toy"; git init -q; printf '.vid/\n' > .gitignore; g add -A; g commit -qm 'the spec'
printf 'setup-answered key=github-mode value="manual" words="the toy, manual" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
mkdir -p .vid/round .vid/tw/out; git rev-parse HEAD > .vid/tw/applied; : > .vid/round/read
M=0123456789abcdef0123456789abcdef01234567; M12=$(printf %.12s "$M"); H12=fedcba987654
printf 'hub-changed %s\nhub-proposal #12 %s\nhub-baseline %s\neco-index\n' "$M" "$H12" "$M12" > .vid/round/eco
nx() { sh "$CHECKS/next.sh" triggers $2 > "$T/out" 2>&1 || fail "next.sh triggers $2 failed ($1)"; }
hubctx() { grep -q "^context${TB}hub-changed${TB}$M${TB}sh checks/ecosystem.sh judged $M" "$T/out" || fail "$1: hub-changed is not a context line with its whole main and its judge command"
  grep -q "^context${TB}hub-proposal${TB}#12${TB}$H12${TB}sh checks/ecosystem.sh judged-pr #12 $H12 " "$T/out" || fail "$1: hub-proposal is not a context line with #12, its head and its judge command"
  grep -q "^context${TB}hub-baseline${TB}$M12${TB}." "$T/out" || fail "$1: hub-baseline is not a context line"
  ! grep "${TB}hub-\(changed\|proposal\|baseline\)${TB}" "$T/out" | grep -qv '^context' || fail "$1: a hub line is a trigger, outside the context"; }
nx 'the first call' ''; hubctx 'the first call'
grep -q "^trigger${TB}important${TB}eco-index${TB}" "$T/out" || fail 'the standing eco-index is not an important trigger'
nx 'the first call, short' --short; hubctx 'the first call, short'
sh "$CHECKS/next-move.sh" call > /dev/null 2>&1 || fail 'next-move.sh call failed'
nx 'a second call' ''; hubctx 'a second call, the hub lines still unjudged'
# GitHub auto: the step prints them (round.sh), next.sh does not
printf 'setup-answered key=github-mode value="auto" words="the toy, auto" at=2026-11-19T10:00:00Z\n' >> .vid/plan/setup
sh "$CHECKS/next.sh" triggers > "$T/out" 2>&1 || fail 'next.sh triggers failed in GitHub auto'
! grep -q "${TB}hub-\(changed\|proposal\|baseline\)${TB}" "$T/out" || fail 'GitHub auto lists the hub lines its step prints'
grep -q "^\(trigger\|quiet\)${TB}important${TB}eco-index${TB}" "$T/out" || fail 'GitHub auto lost the standing eco-index'   # quiet: unchanged since the kept call
exit 0
