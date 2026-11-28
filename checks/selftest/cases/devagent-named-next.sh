#!/bin/sh
# Purpose: selftest case — PARALLEL-DEVAGENTS §3, a DevAgent works only what carries its name: three named work folders on one stand-in
# repository (toy-a, toy-b and Toy S, the stage holder, its token toy-s), each set up by `dm.sh here <owner/repo> <name>` and read from the
# registry issue. Each next lists only the issues with its holder label or whose earliest mark is its own, and declares itself once; a ticket
# labelled for toy-b that toy-a claimed reads wait to toy-b and work to toy-a; merge and not-yet reach the mark's holder alone; a close run the
# stage holder started reads wait to toy-a; a bare mark is the bare-mark token's on an issue up to the registry's `before`, and no one's after it;
# `dm.sh mark` with two marks posted in turn prints mine once and taken once, and only one folder then reads work. Skips where devagent/ is
# absent. Env: CHECKS.
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-named-next: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; g() { gh "$@" > /dev/null; }
cm() { printf '%s\n' "$2" > "$T/c"; g issue comment "$1" -R owner/code --body-file "$T/c"; }
# the registry issue, #1, as ViD's round writes it
printf 'vid: registry\nlabels-prefix: vid:\ndevagent-form: 1\nbare-marks: toy-s before #9\n' > "$T/reg"
for l in 'toy-a | token: toy-a | engineer: ann' 'toy-b | token: toy-b | engineer: bo' 'Toy S | token: toy-s | engineer: cy | stage'; do
  printf 'devagent: %s | time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit: 500\n' "$l" >> "$T/reg"; done
g issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label vid:registry
tk() { g issue create -R owner/code --title "t$1" --body "$2" --label "$3"; }
tk 2 x vid:ticket,vid:dev-toy-a; tk 3 x vid:ticket,vid:dev-toy-b; tk 4 x vid:ticket,vid:dev-toy-b; tk 5 x vid:ticket,vid:dev-toy-b; tk 6 x vid:ticket,vid:dev-toy-a
printf 'commit: abc\n- chunk p1c1, toy: ROW-1\n' > "$T/rb"; g issue create -R owner/code --title 'Close run: s1' --body-file "$T/rb" --label vid:run,vid:dev-toy-a
tk 8 x vid:ticket,vid:dev-toy-a; tk 9 x vid:ticket; tk 10 x vid:ticket,vid:dev-toy-a
cm 3 'vid: claimed toy-a'; cm 4 'vid: claimed toy-b'; cm 5 'vid: claimed toy-b'; cm 6 'vid: claimed toy-b'; cm 6 'vid: claimed toy-a'; cm 7 'vid: started toy-s'; cm 9 'vid: claimed'; cm 10 'vid: claimed'
br() { git -C "$T/s" checkout -q -B "$1" origin/main 2>/dev/null || true; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m "$1"; git -C "$T/s" push -q -f "$T/code.git" "HEAD:refs/heads/$1"; git -C "$T/s" rev-parse HEAD; }
rm -rf "$T/s"; git clone -q "$T/code.git" "$T/s" 2>/dev/null; H4=$(br t-4); H5=$(br t-5); H6=$(br t-6)
for k in 4 5 6; do g pr create -R owner/code --head "t-$k" --base main --title x --body "ticket: #$k"; done
cm 11 "vid: decide $H4"; cm 11 "$(printf 'vid: decision %s\nticket: accepted' "$H4")"
cm 12 "vid: decide $H5"; cm 12 "$(printf 'vid: decision %s\nticket: not yet\nROW-9 failing, a product failure' "$H5")"
cm 13 "vid: decide $H6"; cm 13 "$(printf 'vid: decision %s\nticket: accepted' "$H6")"
# the three folders, each by its repository and its name
for x in a b s; do mkdir -p "$T/w$x"; done
up_() { RC=0; (cd "$T/w$1" && sh "$DM" here owner/code "$2") > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here owner/code $2 failed ($RC): no named start"; }
up_ a toy-a; up_ b toy-b; up_ s 'Toy S'
nx() { RC=0; (cd "$T/w$1" && DM_WORK=$T/w$1 sh "$DM" next) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next in $1's folder failed ($RC)"; }
is() { nx "$1"; [ "$(cat "$T/out")" = "$2" ] || { printf 'wanted:\n%s\n' "$2" >&2; fail "$1's next printed the wrong lines"; }; }
is a 'wait 7
claim 2
work 3
wait 6
claim 8
wait 10'
is b 'wait 3
merge 4
not-yet 5
merge 6'
is s 'work 7
work 9'
# each declared once, by its token and its manifest's engineer, after a second next too
nx a; nx b; nx s
for d in 'toy-a | engineer: ann' 'toy-b | engineer: bo' 'toy-s | engineer: cy'; do
  c=$(for k in $(ls "$T/gh/issues/1/comments"); do head -n 1 "$T/gh/issues/1/comments/$k"; done | grep -cxF "vid: devagent $d" || true); [ "$c" = 1 ] || fail "the declaration 'vid: devagent $d' is posted $c times"; done
# the mark: two posted in turn on #8, the first mine, the second taken; nothing more posted
mk() { RC=0; (cd "$T/w$1" && DM_WORK=$T/w$1 sh "$DM" mark 8 claimed) > "$T/out" 2>&1 || RC=$?; }
mk a; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = mine ] || fail "toy-a's mark on #8 did not read mine ($RC)"
mk b; [ "$RC" = 1 ] && [ "$(cat "$T/out")" = 'taken toy-a' ] || fail "toy-b's mark on #8 did not read taken toy-a ($RC)"
[ "$(ls "$T/gh/issues/8/comments" | wc -l | tr -d ' ')" = 2 ] || fail "#8 holds $(ls "$T/gh/issues/8/comments" | wc -l | tr -d ' ') comments, not the two marks"
[ "$(cat "$T/gh/issues/8/comments/1")" = "$(printf 'vid: claimed toy-a\nby: DM')" ] || fail "the mark's form: $(cat "$T/gh/issues/8/comments/1")"
nx a; grep -qx 'work 8' "$T/out" || fail "toy-a does not read work on #8 after its mark"
nx b; ! grep -q ' 8$' "$T/out" || fail "toy-b lists #8, which toy-a took"
nx s; ! grep -q ' 8$' "$T/out" || fail "the stage holder lists #8"
exit 0
