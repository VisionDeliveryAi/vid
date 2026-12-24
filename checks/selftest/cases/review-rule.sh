#!/bin/sh
# Purpose: selftest case — each comment ruled by the person in charge (SPEC-ON-GITHUB part 2, R4). `rule` takes the four outcomes, a text and the person's words,
# for an open item alone, and changes neither the spec nor GitHub; `in` takes a commit that the spec holds, made after the pages, that changes a file of the
# spec, for a comment ruled a change. In ticket mode another login than the one in charge is refused, and in a spec folder everybody, naming who is. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN SPC 2>/dev/null || true
T=$(mktemp -d); T=$(cd "$T" && pwd -P); trap 'rm -rf "$T"' EXIT; export HOME="$T/home" VID_NET_WAIT=0; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "review-rule: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/pages-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/spec-review.sh"
sr_project "$T/toy"; sr_open; sr_line ana product.md:3 'one'; A=line-$ID; sr_whole bo 'two'; B=whole-1001; sr_whole bo 'three'; C=whole-1002
no() { _w=$1; shift; cp .vid/tw/reviews/1/rulings "$T/r0" 2>/dev/null || : > "$T/r0"; S "$@"; [ "$RC" != 0 ] || fail "$_w was taken"; cat .vid/tw/reviews/1/rulings 2>/dev/null | cmp -s - "$T/r0" || fail "$_w was recorded"; }
no 'a ruling before a read' rule 1 $A spec 'REQ-001' --words ok; S read; [ "$RC" = 0 ] || fail 'unread'; git rev-parse HEAD > "$T/h"; : > "$T/gh/writes"
no 'no words' rule 1 $A spec 'REQ-001' --words ''; no 'no --words' rule 1 $A spec 'REQ-001'; no 'no text' rule 1 $A spec ' ' --words ok; no 'a fifth outcome' rule 1 $A yes 'REQ-001' --words ok; no 'no such item' rule 1 line-9 spec x --words ok
for o in "$A spec" "$B change" "$C team" "$C later"; do S rule 1 $o "the text of $o" --words 'all as recommended'; [ "$RC" = 0 ] || fail "$o was refused"; done
[ "$(git rev-parse HEAD)" = "$(cat "$T/h")" ] && [ -z "$(git status --porcelain -- ./*.md)" ] && [ ! -s "$T/gh/writes" ] || fail 'a ruling changed the spec or GitHub'
S read; grep -qx "  ruled: later — the text of $C later" "$T/out" && ! grep -q "ruled: team" "$T/out" && grep -qx '  its change is not in the spec yet' "$T/out" || fail 'the newest ruling is not shown'
# in: the commit of a change
no 'a commit from before' in 1 $B HEAD; echo x > notes; git add notes; git commit -qm notes; no 'a commit with no spec file' in 1 $B HEAD
git checkout -q -b beside; echo beside >> PRD.md; git commit -qam beside; X=$(git rev-parse HEAD); git checkout -q -; no 'a commit the spec does not hold' in 1 $B "$X"
echo in >> PRD.md; git commit -qam in; no 'one not ruled a change' in 1 $A HEAD; no 'one of two not a change' in 1 $B $A HEAD; S in 1 $B HEAD; [ "$RC" = 0 ] || fail 'the commit was refused'
S read; grep -q 'not in the spec yet' "$T/out" && fail 'the commit was not kept'
# who is in charge
mkdir -p .vid/tw; printf 'mode: tickets\n' > .vid/RUN-STATE.md; printf 'in-charge toy since=2026-12-01T00:00:00Z by=toy words="-"\nin-charge dana since=2026-12-02T00:00:00Z by=dana words="mine"\n' > .vid/tw/in-charge
git config vid.login toy; no 'the ruling of another login' rule 1 $A later x --words ok; grep -q 'dana is in charge' "$T/out" || fail 'who is in charge is not named'; S answer 1; [ "$RC" = 1 ] && [ ! -s "$T/gh/writes" ] || fail 'another login answered'
git config vid.login Dana; S rule 1 $A later x --words ok; [ "$RC" = 0 ] || fail 'the login in charge was refused'
echo 'home owner/x' > .vid/spec-folder; no 'a ruling in a spec folder' rule 1 $A later x --words ok; grep -q 'ask dana' "$T/out" || fail 'the spec folder does not name who is in charge'
echo 'review-rule: ok'
