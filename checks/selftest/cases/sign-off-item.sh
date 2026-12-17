#!/bin/sh
# Purpose: selftest case — a sign-off owed is one item on the owner's list once its gate is reached (docs/specs/R12-SMALL-SPEC.md, P8-4), checks/queue.sh and land.sh on stage 1's
# toy and the fake gh, in GitHub auto and GitHub manual. Not listed before its gate; listed with who signs what and the answer it takes, at each kind of gate. Answered `signed`
# in the owner's words alone, it prints the door's line for /vid fix and stands until a draft made for it is asked; that draft declined, it is back; landed, it is gone. In
# GitHub manual the landed signature waits for the next apply and takes no answer; applied, it is gone. It gates no stage as an item. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}" "$T.m"' EXIT
MD=auto; fail() { echo "sign-off-item ($MD): $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/sign-off.sh"
LD=$CHECKS/land.sh
man() { [ "$MD" = manual ]; }; ap() { ! man || so_apply; }
W='ROW-099 waits for the records owner to sign the signed release form'; A='answer signed "<their words>"'
is() { so_item ROW-099; [ "$(cut -f2- "$T/out")" = "$(printf 'signoff:ROW-099\tsigned "<their words>"\t%s %s · %s' "$W" "$1" "$A")" ] || fail "not its line, $1"; }
isno() { so_list; no 'ROW-099'; }
an() { RC=0; sh "$QS" answer "$@" > "$T/out" 2>&1 || RC=$?; }
# sign: the row signed in the working tree, and its draft asked as /vid fix does, its number in DN
sign() { sed '/^ROW-099 |/ s/$/ · signed 2026-12-10/' INVENTORY.md > "$T/iv"; cat "$T/iv" > INVENTORY.md; echo none > "$T/rv"; sh "$LD" draft --review "$T/rv" --why '/vid fix: the release form is signed' --for signoff:ROW-099 > "$T/out" 2>&1 || fail 'the draft was refused'; DN=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); [ -n "$DN" ] || fail 'no draft'; sh "$QS" ask draft "$DN" > "$T/out" 2>&1 || fail 'the draft was not asked'; }
ok_cl; cp -pR "$T" "$T.m"
for MD in auto manual; do cd /; rm -rf "${T:?}"; cp -pR "$T.m" "$T"; cd "$T/toy"; ! man || te_manual
  # its gate: a later stage's is not reached, this stage's is, by its candidate; the staging deploy's by a full run passed; the others' by a close
  so_row ROW-099 'stage 2'; ap; isno; for n in 1 3; do so_row ROW-099 "/vid deploy gate $n"; ap; tw_hand 'nothing'; isno; done
  so_row ROW-099 '/vid deploy gate 2'; ap; is 'before the test site is deployed'; so_row ROW-099 'stage 0'; ap; is 'before release 0 closes'; so_row ROW-099 'stage 9'; ap; isno
  cp .vid/tw/handed "$T/hd"; tw_hand "stage-closed 1 | stand-in: RM at $(printf %.12s "$X") candidate 1"; so_row ROW-099 '/vid deploy gate 1'; ap; is 'before the rehearsal of the live deploy'; so_row ROW-099 '/vid deploy gate 3'; ap; is 'before the live product is deployed'
  cat "$T/hd" > .vid/tw/handed; so_row ROW-099 'stage 1'; ap; is 'before release 1 closes'; Q=$(cut -f1 "$T/out"); tw_ratify 'Yes, with the form' || fail 'the fixture: not ratified'
  # the answer: the owner's words alone, and the door's line; a draft not made, it stands
  an "$Q" signed; [ "$RC" != 0 ] || fail 'signed with no words'; an "$Q" --by RM signed 'for the owner'; [ "$RC" != 0 ] || fail 'RM signed for the owner'; an "$Q" yes 'the form is signed'; [ "$RC" != 0 ] || fail 'an answer it does not take'
  is 'before release 1 closes'; an "$Q" signed 'the records owner signed it today'; [ "$RC" = 0 ] || fail 'the answer was refused'; ok '^door: /vid fix — a sign-off received: ROW-099 .*the records owner signed it today.* --for signoff:ROW-099$'; is 'before release 1 closes'
  # its draft asked: its own line alone; declined: back, with the same number; answered and landed: gone
  sign; so_list; no '	signoff:ROW-099	'; ok "	draft:$DN	"; an "$Q" signed 'again'; [ "$RC" != 0 ] || fail 'answered while its draft is asked'
  an "draft:$DN" no 'not that form'; [ "$RC" = 0 ] || fail 'the draft was not declined'; git checkout -q -- INVENTORY.md 2>/dev/null || :; is 'before release 1 closes'; [ "$(cut -f1 "$T/out")" = "$Q" ] || fail 'it came back under another number'
  an "$Q" signed 'this one is signed'; [ "$RC" = 0 ] || fail 'the second answer was refused'; sign; an "draft:$DN" yes 'land it'; [ "$RC" = 0 ] || fail 'the draft did not land'
  grep -q '^ROW-099 |.* · signed 2026-12-10$' INVENTORY.md || fail 'the row is not signed'
  if man; then so_item ROW-099; grep -q '	none: the next apply takes it to the team	ROW-099 (the signed release form) is signed and waits for the next apply$' "$T/out" || fail 'landed, not applied'
    an "$Q" signed 'once more'; [ "$RC" != 0 ] || fail 'it took an answer while the apply waits'; cs conds 1; ok "^6 $W\$"; so_apply; fi
  isno; cs conds 1; no 'ROW-099'
done
echo 'sign-off-item: ok'
