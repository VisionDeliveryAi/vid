#!/bin/sh
# Purpose: selftest case — a small table in an item, `| table: <condition>, <condition> -> <result>; …` (testing strategy, G).
# prd.sh knows the field; a cell that is `?` is a gap while no open question names the item and none once one does (its id in the
# question, or the item's confirms_via: naming it); a question on another item, or a comment's example of one, does not count. --failifs gives the table with
# the fail-if, and an item without one as before. One cell changed: `inventory.sh impact` and its --tickets form reach the
# item's rows and no other, a row's authority is flagged, design-follows.sh names the screen that cites it; a fail-if's arms are
# counted as without it. The page draws it, a column for each condition. The item goes with it, word for word, into a local
# builder's brief (develop) and a published ticket (GitHub auto, and GitHub manual). A PRD of today holds none. Env: CHECKS.
# selftest-reads: the files checks/selftest/fixtures/prd-094-good.md — the fixture it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; export HOME="$T/home"; mkdir -p "$HOME"; : > "$T/out"
fail() { echo "prd-item-table: $*" >&2; tail -n 12 "$T/out" >&2; exit 1; }
TB='table: feed up, job new -> in the digest; feed up, job sent before -> left out; feed down -> held for the next day'
add() { awk -v t="$2" -v i="$1 | " 'index($0, i) == 1 { $0 = $0 " | " t } { print }' "$3"; }   # <item> <field> <file>
G0=$CHECKS/selftest/fixtures/prd-094-good.md; cd "$T"
prd() { RC=0; sh "$CHECKS/prd.sh" "$1" > "$T/out" 2>&1 || RC=$?; }
add REQ-003 "$TB" "$G0" > a.md; prd a.md; [ "$RC" = 0 ] || fail 'an item with a table is refused'
Q=$(printf '%s' "$TB" | sed 's/-> held.*/-> ?/'); add REQ-003 "$Q" "$G0" > b.md; prd b.md
[ "$RC" != 0 ] && grep -q '^GAP  .*(REQ-003): table: holds a `?`' "$T/out" || fail 'a `?` nobody asked is accepted'
ask() { awk -v q="$1" '/^VID-QUESTION: \(OQ-3\)/ && !d { print q; print ""; d = 1 } { print }' b.md > c.md; grep -qF "$1" c.md || fail 'the question was not added'; prd c.md; }
ask 'VID-QUESTION: (OQ-9) REQ-003 — What does a search give while its feed is down?'; [ "$RC" = 0 ] || fail 'a `?` whose question names the item is refused'
# the template's own comment names a carrier as an example: it is no question, and hides none
sed 's/^## Open decisions$/&\
\
<!-- carrier id: `VID-QUESTION: (OQ-9) …`. -->/' c.md > c2.md; grep -q '^<!-- carrier id: .*(OQ-9)' c2.md || fail 'no comment added'; prd c2.md; [ "$RC" = 0 ] || fail "the template's comment hides the question"
ask 'VID-QUESTION: (OQ-9) REQ-0031 and REQ-006 — What does a search give while its feed is down?'; [ "$RC" != 0 ] || fail 'a question on another item settles it'
add REQ-020 "$Q" "$G0" > d.md; prd d.md; [ "$RC" = 0 ] || fail "a \`?\` whose item's confirms_via: names the open question is refused"
sh "$CHECKS/prd.sh" --failifs "$G0" > f0; sh "$CHECKS/prd.sh" --failifs a.md > f1
[ "$(grep '^REQ-003' f1)" = "$(grep '^REQ-003' f0) | $TB" ] && [ "$(grep -v '^REQ-003' f1)" = "$(grep -v '^REQ-003' f0)" ] || fail '--failifs does not give the table with its fail-if alone'
# the writer's toy: one cell changed, its rows; then its ticket, in each GitHub mode
. "$CHECKS/selftest/fixtures/tw-toy.sh"
tw_toy "$T/toy" > "$T/out" 2>&1 || fail 'the toy could not be made'
tw_skel || fail "the skeleton round failed: $(cat "$T/werr" "$T/sk" 2> /dev/null | tail -n 3)"
A0=$(sh "$CHECKS/inventory.sh" --report 2> /dev/null | grep -i 'arm' || :)
add REQ-001 "$TB" PRD.md > "$T/p"; cp "$T/p" PRD.md; g commit -qam 'the table'
[ "$(sh "$CHECKS/inventory.sh" --report 2> /dev/null | grep -i 'arm' || :)" = "$A0" ] || fail 'the table is counted as an arm'
sh "$CHECKS/inventory.sh" impact --tickets > "$T/i0" 2>&1; ! grep -q '^reached ROW' "$T/i0" || fail 'an unchanged table reaches a row'
sed '/^REQ-001 | /s/job sent before -> left out/job sent before -> shown as seen/' PRD.md > "$T/p2"; ! cmp -s "$T/p2" PRD.md || fail 'no cell changed'
RR=$(awk -F' [|] ' '/^ROW-/ && $7 ~ /(^|[ ,])REQ-001([ ,]|$)/ { print $1 }' INVENTORY.md | sort); [ -n "$RR" ] || fail 'no row of REQ-001'
sh "$CHECKS/inventory.sh" impact --tickets --prd "$T/p2" > "$T/out" 2>&1 || fail 'the count failed'
for r in $RR; do grep '^reached ' "$T/out" | tr ' ' ',' | tr ',' '\n' | grep -qx "$r" || fail "the changed cell does not reach $r"; done
! grep '^reached ' "$T/out" | grep -q 'ROW-017' || fail "another item's row is reached"
for M in auto manual; do
  if [ "$M" = auto ]; then tw_ratify 'Yes, publish it' || fail 'the plan was not ratified again'; sh "$CHECKS/github.sh" spec-export > "$T/out" 2>&1 && sh "$CHECKS/github.sh" tw-sync >> "$T/out" 2>&1 || fail 'the export failed'; tw_start S02 || { cp "$T/start" "$T/out"; fail 'S02 was refused'; }
  else git rev-parse HEAD > .vid/tw/applied; printf 'setup-answered key=github-mode value="manual" words="by hand" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup; fi
  F=$(sh "$CHECKS/writer.sh" write step S02 2> "$T/werr") || { cp "$T/werr" "$T/out"; fail "$M: S02's ticket was not written"; }
  grep -qxF "> $(grep '^REQ-001 | ' PRD.md)" "$F" || { grep 'REQ-001' "$F" > "$T/out" || :; fail "$M: the ticket does not carry the item with its table"; }
done
# the page
. "$CHECKS/selftest/fixtures/pages-toy.sh"; (
  pg_toy "$T/pages"; add REQ-003 "$Q" PRD.md > "$T/pp"; cp "$T/pp" PRD.md; sh "$CHECKS/pages.sh" prd > "$T/out" 2>&1 || fail 'the page failed'; M=.vid/pages/PRD.md; cp "$M" "$T/out"
  grep -qxF '| When | and | Then |' "$M" && grep -qxF '| feed up | job new | in the digest |' "$M" && grep -qxF '| feed down |  | not decided yet |' "$M" || fail 'the page does not draw the table'
  ! grep -q '^- .*table:' "$M" || fail 'the table is read as a way to fail' )
# the local brief, and a row's authority
. "$CHECKS/selftest/fixtures/brief-write.sh"; . "$CHECKS/selftest/fixtures/authority.sh"
( bw_plugin; bw_repo "$T/b"; bw_builder; add REQ-001 "$TB" PRD.md > "$T/bp"; cp "$T/bp" PRD.md; g commit -qam 'the table'
  bw_write --role builder --slice 1 --step S1 --rows ROW-101,ROW-102 || { cp "$T/wout" "$T/out"; fail 'the brief was refused'; }
  grep -qF "$(grep '^REQ-001 | ' PRD.md)" "$(bw_out)" || fail 'the local brief does not carry the item with its table' )
( au_repo "$T/au"; cp "$CHECKS/inventory.sh" checks/; add REQ-001 "$TB" PRD.md > "$T/ap"; cp "$T/ap" PRD.md; g add -A; g commit -qm inventory; au_stamp; [ -z "$(au_flags)" ] || fail 'a row with a table is flagged as it stands'
  sed '/^REQ-001 | /s/-> left out/-> shown as seen/' PRD.md > "$T/ap"; sh checks/inventory.sh impact --prd "$T/ap" > "$T/out" 2>&1 || fail 'the local count failed'; grep -qx 'confirm ROW-201' "$T/out" || fail 'the local count does not ask the row of the changed cell to be confirmed'
  cp "$T/ap" PRD.md; g commit -qam 'one cell'; [ "$(au_flags)" = 'ROW-201 REQ-001' ] || fail "the changed cell flags '$(au_flags)'" )
exit 0
