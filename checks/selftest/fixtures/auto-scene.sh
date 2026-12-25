#!/bin/sh
# Purpose: selftest fixture — automated mode's scene, on the ticket writer's toy (tw-toy.sh), in GitHub auto. Sourced by the auto-* cases.
# `au_scene <dir>`: ticket #7 of step S02, its newest evidence with three findings; ROW-001 held for a weak test, ROW-002 held by its
# step's stop with the product at fault; two questions of ViD's own, own:1 and own:2; all of them synced. Helpers: `qs <queue.sh's arguments>`,
# its output in $T/out and its exit in $RC; `qof <key>`, its Q number; `ans <key>`, the newest answer's `<value> <who>`; `au_on`, the mode
# switched on; `au_draft <n> <for|-> <row|->`, a draft planted as asked, with one new row; `ok <text>`, `no <text>`, `refused <why> <text> <answer's
# arguments…>`: refused with that text, no answer recorded. The case defines fail. Env: CHECKS, T.
. "$CHECKS/selftest/fixtures/tw-toy.sh"
TB=$(printf '\t'); QS=$CHECKS/queue.sh; QD=.vid/decide/queue; AU_H=0123456789ab0123456789ab0123456789ab0123; AU_h=0123456789ab
qs() { RC=0; sh "$QS" "$@" > "$T/out" 2>&1 || RC=$?; }
qof() { awk -F'\t' -v k="$1" '$1 == k { print $2; exit }' "$QD/ids"; }
ans() { awk -F'\t' -v k="$1" '$2 == k { l = $3 " " $5 } END { print l }' "$QD/answers"; }
ok() { grep -qF -- "$1" "$T/out" || fail "no line: $1"; }
no() { ! grep -qF -- "$1" "$T/out" || fail "a line: $1"; }
au_on() { qs control auto on 'Decide for me until I am back'; [ "$RC" = 0 ] || fail 'the mode was not switched on'; }
refused() { _w=$1; _t=$2; shift 2; cksum < "$QD/answers" > "$T/a0"; qs answer "$@"; [ "$RC" != 0 ] || fail "not refused: $_w"; ok "$_t"; cksum < "$QD/answers" | cmp -s - "$T/a0" || fail "an answer was recorded: $_w"; }
au_draft() { X=.vid/decide/drafts/$1; mkdir -p "$X/files"; git rev-parse HEAD > "$X/base"; echo 'a change' > "$X/why"; echo 'adds 1' > "$X/words"; echo none > "$X/review"; : > "$X/asked"; : > "$X/sets"; [ "$2" = - ] || printf '%s\n' "$2" | tr ',' '\n' > "$X/for"
  [ "$3" = - ] || { awk -v l="$3 | behavior | REQ-001 | anonymous | n/a | A digest says its day. Fails if it does not. | REQ-001 | owed: spec-only — ticket | origin: REQ-001" '{ print } index($0, "ROW-020 ") == 1 { print l }' INVENTORY.md > "$X/files/INVENTORY.md"; printf 'added\t%s\n' "$3" > "$X/sets"; }; }
au_scene() { tw_toy "$1"; mkdir -p .vid/round .vid/decide/queue .vid/results
  printf 'published 7 kind=step step=S02 rows=ROW-001,ROW-002 at=2026-11-09T10:00:00Z\n' >> .vid/tw/log
  printf 'open\t4\t7\t%s\tfalse\t\t1\t1\t2026-11-09T10:00:00Z\t\n' "$AU_H" > .vid/round/read
  printf 'ROW-001\tROW-001\theld\tevidence missing\tnot-proven\theld — evidence missing, a weak test\t0\tpassed\tw\t1\tw\nROW-002\tROW-002\theld\tfailing\tnot-proven\theld — the step stopped — failing, a product failure\t2\tfailed\tw\t1\tw\n' > .vid/decide/pr-4-$AU_h.rows
  printf 'ROW-001\theld\tevidence missing\t4\t%s\nROW-002\theld\tfailing\t4\t%s\n' "$AU_h" "$AU_h" > .vid/decide/state
  printf '7\t4\t%s\t4\t2026-11-09T11:00:00Z\tthe budget is spent, 4 of 4\n' "$AU_h" > .vid/decide/stops; printf '4\tROW-002\ts\n' > .vid/decide/halted
  : > .vid/decide/rulings; : > .vid/decide/counts; : > .vid/decide/limits; : > .vid/decide/record; : > .vid/decide/accepted-at; : > "$QD/answers"
  printf 'ticket 7, pull request 4, head %s\nfinding: bug medium — one digest lists a job twice — the digest — two feeds\nfinding: rule medium — the export test is thin — the export — read it\nfinding: bug high — the footer lacks the address — the digest — open it\n' "$AU_H" > .vid/results/pr-4-$AU_h.txt
  sh "$QS" ask own 'Which day does the week start on?' --gates ROW-005 > "$T/out" 2>&1 && sh "$QS" ask own 'Is the footer in two languages?' --gates ROW-006 > "$T/out" 2>&1 && sh "$QS" sync > "$T/out" 2>&1 || fail 'the scene is wrong: the sync failed'
  [ -n "$(qof own:1)" ] && [ -n "$(qof findings:7)" ] && [ -n "$(qof held:ROW-001)" ] && [ -n "$(qof held:ROW-002)" ] || { cat .vid/RUN-STATE.md > "$T/out"; fail 'the scene is wrong: a question is missing'; }; }
