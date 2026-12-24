#!/bin/sh
# Purpose: selftest case — the planner's read of the changes (SPEC-ON-GITHUB part 2, R12). A new whole change is due for a check, once more at the next read and nothing else; one whose body
# names another commit is none yet. One closed by a person is gone, said once; one merged by a person is told `not taken: hand it in again`, once, and the main
# it moved is put aside by a save at once. A landing of the history with no S-8 is told, once, once the spec is saved: with the save refused nothing is posted, and
# it stays owed. An S-6 and an S-7 not said are said, the S-7's pull request closed; one said and not recorded is not said again. A pull request that is no
# change is named once and left alone. Past 30 open it says so. GitHub unread, a landing that runs: `changes unread`, exit 0. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "change-read: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
for f in planner-toy tickets manual records home change; do . "$CHECKS/selftest/fixtures/$f.sh"; done
W='/vid fix: seen: the old words ; right: at once ; stays: the rest'
ch_project auto; H=$(dirname "$HOMR"); ch_open "$T/w" ben; ch_row 'with no sign-in' 'at once, with no sign-in'; ch_draft "$W"
mk() { CH hand-in $DN; [ "$RC" = 0 ] || fail 'not handed in'; rm ".vid/decide/drafts/$DN/handed"; sleep 1; }; mk; mk; mk; mk; mk; ch_p
sayc() { cat "$H"/prs/*/comments/* 2>/dev/null | grep -c "$1" || :; }
sed 's/^commit: .*/commit: 0000000000000000000000000000000000000000/' "$H/prs/5/body" > "$T/b"; cp "$H/prs/5/body" "$T/b5"; cp "$T/b" "$H/prs/5/body"; mkdir -p "$H/prs/6/comments"; for f in title body head base state; do cp "$H/prs/5/$f" "$H/prs/6/$f"; done; echo a-persons-branch > "$H/prs/6/head"; printf 'my own idea' > "$H/prs/6/title"; echo 6 > "$H/n" 2>/dev/null || :
CH read; [ "$RC" = 0 ] && printf 'change-due 1\nchange-due 2\nchange-due 3\nchange-due 4\nchange-other 6 my own idea\n' | cmp -s - "$T/out" || fail 'the first read'; cp .vid/tw/changes/log "$T/l0"; hm_zero
touch -t 202001010000 .vid/tw/changes/log "$T/old"; CH read; [ ! .vid/tw/changes/log -nt "$T/old" ] || fail 'a read that records nothing made the log newer, which ends the round'"'"'s wait'; printf 'change-due 1\nchange-due 2\nchange-due 3\nchange-due 4\n' | cmp -s - "$T/out" && cmp -s "$T/l0" .vid/tw/changes/log && [ ! -s "$T/gh/writes" ] && [ "$(sayc .)" = 0 ] || fail 'a second read says, records or posts anything new'
[ "$(grep -c 'api graphql' "$T/gh/log")" = 1 ] || fail 'more than one call'
# closed by a person; merged by a person, main moved
echo CLOSED > "$H/prs/1/state"; echo MERGED > "$H/prs/2/state"; M=$(git --git-dir="$HOMR" commit-tree "$(ch_head 2)^{tree}" -p "$(hm_h)" -p "$(ch_head 2)" -m merged); git --git-dir="$HOMR" update-ref refs/heads/main "$M"
CH read; [ "$(sed -n 1p "$T/out")" = 'change-gone 1' ] && sed -n 2p "$T/out" | grep -q '^change-back 2 — not taken: .*hand it in again$' && [ "$(wc -l < "$T/out" | tr -d ' ')" = 4 ] || fail 'closed and merged'; ch_last 2 | grep -q "^vid: back $(ch_head 2) — not taken: " || fail 'the writer of a merged one is not told'
[ "$(hm_h)" = "$(git rev-parse HEAD)" ] && hm_ls | grep -q "^$M vid-kept/" || fail "main is not put right, or its commit not kept: $(hm_ls)"; CH read; printf 'change-due 3\nchange-due 4\n' | cmp -s - "$T/out" && [ "$(sayc 'vid: ')" = 1 ] || fail 'told again'
# in the history, its writer not told: the save refused, then not
echo x >> PRD.md; git -c core.hooksPath=/dev/null commit -qam "Land draft 9, the PRD: x

Change: #3 $(ch_head 3)
Proposed-by: ben
Renumbered: ROW-001 -> ROW-002, D-001 -> D-002"; C=$(git rev-parse HEAD); hm_no "$HOM"; CH read; printf 'change-due 4\n' | cmp -s - "$T/out" && [ -z "$(ch_last 3)" ] || fail 'told with the spec not saved'; hm_yes "$HOM"
CH read; grep -q "^change-in 3 $(printf %.12s "$C")$" "$T/out" && [ "$(cat "$H/prs/3/state")" = CLOSED ] && [ "$(hm_h)" = "$C" ] || fail 'not told once the spec is saved'; printf 'vid: in at %s\nchange: %s\nrenumbered: ROW-001 -> ROW-002\nrenumbered: D-001 -> D-002\n' "$C" "$(ch_head 3)" > "$T/w1"; ch_last 3 | cmp -s - "$T/w1" || fail "S-8 is other: $(ch_last 3)"
CH read; printf 'change-due 4\n' | cmp -s - "$T/out" && [ "$(sayc 'vid: in')" = 1 ] || fail 'a landed change is told again'; grep '^landed\|^in' .vid/tw/changes/log > /dev/null || fail 'not recorded'
# the records lost after S-8: it is not told twice, nor called withdrawn
grep -v '^in #3' .vid/tw/changes/log > "$T/l"; cp "$T/l" .vid/tw/changes/log; CH read; [ "$(sayc 'vid: in')" = 1 ] && ! grep -q 'gone 3' "$T/out" || fail 'told twice after the records went back'
# S-6 and S-7 recorded and not said
HD=$(ch_head 4); echo "vid: back $HD — a reason" > .vid/tw/changes/4/say; echo "back #4 $HD at=2026-12-01T00:00:00Z words=\"a reason\"" >> .vid/tw/changes/log; CH read; CH read; [ "$(sayc 'vid: back .* a reason')" = 1 ] && [ "$(cat "$H/prs/4/state")" = OPEN ] || fail 'S-6 is not said once'
# S-6 owed, and the pull request closed meanwhile: said all the same, and not called withdrawn
echo "vid: back $HD — another" > .vid/tw/changes/4/say; echo "back #4 $HD at=2026-12-01T00:00:00Z words=\"another\"" >> .vid/tw/changes/log; echo CLOSED > "$H/prs/4/state"; CH read; [ "$(sayc 'vid: back .* another')" = 1 ] && ! grep -q 'gone 4' "$T/out" || fail 'S-6 owed is lost with the closing'
cp "$T/b5" "$H/prs/5/body"; ch_say 5 eva "vid: no $(ch_head 5) — I do not want it"; CH read; grep -q '^change-due 5$' "$T/out" && [ "$(cat "$H/prs/5/state")" = OPEN ] || fail 'a hand-in that ended is not due, or a no of another login ended it'; echo 'a word' > "$H/prs/5/comments/$_k"; CH no 5 'not before the first release'; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = 'change-gone 5' ] && [ "$(ch_last 5)" = "vid: no $(ch_head 5) — not before the first release" ] && [ "$(cat "$H/prs/5/state")" = CLOSED ] || fail "no (exit $RC)"
echo OPEN > "$H/prs/5/state"; grep -v 'no #5 .* said=yes' .vid/tw/changes/log > "$T/l"; cp "$T/l" .vid/tw/changes/log; CH read; [ "$(cat "$H/prs/5/state")" = CLOSED ] && [ "$(sayc 'vid: no')" = 1 ] && ! grep -q 'due 5' "$T/out" || fail 'an S-7 whose closing failed'
# more than 30; unread; a landing that runs
for i in $(seq 10 41); do cp -R "$H/prs/6" "$H/prs/$i"; done; CH read; grep -q '^changes unread — 3[0-9] are open, and the oldest 30 are read$' "$T/out" || fail 'past 30 it does not say so'; CH read; [ "$(grep -c change-other "$T/out" || :)" = 0 ] || fail 'one that is no change is named twice'
ch_posts; mv "$HOMR" "$HOMR.away"; mv "$H" "$H.away"; CH read; [ "$RC" = 0 ] && grep -q '^changes unread — ' "$T/out" && [ "$(wc -l < "$T/out" | tr -d ' ')" = 1 ] || fail 'unread is not one line at exit 0'
