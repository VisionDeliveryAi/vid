#!/bin/sh
# Purpose: selftest case — usability 3 (0.26.10.29.6, S1): stop 7 is done when the design is ratified, and a stop the
# map has passed gets no sitting. Convicts unless: a design/ folder with no design event keeps today's mark (stop 7
# done); after the design verb's start event stop 7 is not done although design/ is there, a design sitting is
# written and waits there, and ending it leaves stop 7 current; the verb's end event marks stop 7 done; then a write
# of a design sitting writes nothing, leaves the sitting on disk byte for byte, says in one line that the stop is
# passed and exits 0, and an end of a sitting not written says so in one line, changes nothing and exits 0; a new
# start reopens stop 7; and after init's end a write of the test list's sitting leaves the waiting design sitting
# as it was and exits 0, and its end leaves it, the agreed lines and the map as they were. Before all that, the map
# counts the sitting on disk: with the interview ended and pause 1 waiting, a write of the interview writes nothing
# and leaves pause 1 waiting at stop 3, while a write of pause 1 again (the map's own stop) is taken. And in an open init
# (INIT-FIXES-5 F1, F3) with stops 7 and 8 passed, unless each of the design's three sittings and the consolidation's is
# written, waits, gives the person the turn and is ended, the map staying at stop 9; unless the end of the corrected
# design's approval says in one line to go on where the correction came from, also at stop 8 after a new start of the
# design verb, while the first approval's end leads to the architecture; and unless after init's end none is written.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"
fail() { echo "face-stop-7-mark: $*" >&2; exit 1; }
. "$CHECKS/selftest/fixtures/face.sh"
ev() { printf '%s at=2026-11-16T10:%02d:00Z\n' "$1" "$2" >> .vid/metrics-events; }
st7() { fc_run standing; fc_stand "d['current'], d['stops'][6]['state']" | tr -d "(),'"; }
# the sitting on disk counts: an earlier stop's sitting never replaces a waiting one
fc_run write interview lines.interview; fc_run end interview
fc_run write pause-1 lines.pause-1; [ "$RC" = 0 ] || fail "pause-1 refused: $OUT"
cp .vid/face/sitting.json p1
fc_run write interview lines.interview; [ "$RC" = 0 ] || fail "a write of the interview at a passed stop did not exit 0: $OUT"
cmp -s p1 .vid/face/sitting.json || fail 'a write of the interview replaced the waiting pause-1 sitting'
[ "$(fc_stand "d['current'], d['sitting']" | tr -d "(),'")" = '3 pause-1' ] || fail "after the refused interview the map is $(fc_stand "d['current'], d['sitting']")"
fc_run write pause-1 lines.pause-1; [ "$RC" = 0 ] && [ "$(fc_json "d['sitting'], d['state']" | tr -d "(),'")" = 'pause-1 waiting' ] || fail "a re-write at the map's own stop was not taken: $OUT"
mkdir design
[ "$(st7 | cut -d' ' -f2)" = done ] || fail "design/ with no design event: stop 7 is $(st7)"
ev 'stage name=design state=start session=sess-A records=1' 1
[ "$(st7 | cut -d' ' -f2)" = todo ] || fail "after the design verb's start stop 7 is $(st7), not to come"
printf 'section brief-only\nitem S-04 | The empty inbox screen\nrecommend | Draw it\nempty design-only | none\nempty unknown | none\n' > G
fc_run write design-gaps G; [ "$RC" = 0 ] || fail "design-gaps refused: $OUT"
[ "$(fc_stand "d['current'], d['turn'], d['sitting']" | tr -d "(),'")" = '7 person design-gaps' ] || fail "the design sitting does not wait at stop 7: $(fc_stand "d['current'], d['turn'], d['sitting']")"
fc_run end design-gaps; [ "$RC" = 0 ] || fail "end design-gaps refused: $OUT"
[ "$(st7)" = '7 here' ] || fail "ending design-gaps moved stop 7: $(st7)"
ev 'stage name=design state=end session=sess-A' 2
[ "$(st7)" = '8 done' ] || fail "after the design verb's end stop 7 is $(st7)"
cp .vid/face/sitting.json before
printf 'section lines\nitem L1 | Spacing\nrecommend | Design wins\n' > D
fc_run write design-lines D; [ "$RC" = 0 ] || fail "a write at a passed stop did not exit 0: $OUT"
cmp -s before .vid/face/sitting.json || fail 'a write at a passed stop changed the sitting on disk'
[ "$(printf '%s\n' "$OUT" | grep -c 'passed')" = 1 ] || fail "a write at a passed stop does not say so in one line: $OUT"
fc_run end design-lines; [ "$RC" = 0 ] || fail "an end of a sitting not written did not exit 0: $OUT"
cmp -s before .vid/face/sitting.json || fail 'an end of a sitting not written changed the sitting'
[ "$(printf '%s\n' "$OUT" | grep -c 'not written')" = 1 ] || fail "an end of a sitting not written does not say so in one line: $OUT"
# a new round of the design reopens stop 7
ev 'stage name=design state=start session=sess-A records=1' 3
[ "$(st7 | cut -d' ' -f2)" != done ] || fail 'a new start of the design verb did not reopen stop 7'
fc_run write design-lines D; [ "$RC" = 0 ] || fail "design-lines refused once stop 7 reopened: $OUT"
cp .vid/face/sitting.json waiting
# after init's end every stop is passed: nothing is written, the waiting sitting stays
ev 'stage name=init state=end session=sess-A' 4
printf 'section counted\nitem rows | Tests\nvalue | 3\nempty look | none\nempty kinds | none\nempty alone | none\n' > X
fc_run write tests X; [ "$RC" = 0 ] || fail "a write after init's end did not exit 0: $OUT"
cmp -s waiting .vid/face/sitting.json || fail "a write after init's end replaced the waiting sitting"
fc_run end tests; [ "$RC" = 0 ] || fail "an end of the test list's sitting, not written, did not exit 0: $OUT"
cmp -s waiting .vid/face/sitting.json || fail 'an end of a sitting not written changed the waiting one'
cp .vid/face/agreed agreed.before
fc_run end design-lines; [ "$RC" = 0 ] || fail "an end at a passed stop did not exit 0: $OUT"
cmp -s waiting .vid/face/sitting.json || fail 'an end at a passed stop ended the old sitting'
cmp -s agreed.before .vid/face/agreed || fail 'an end at a passed stop added an agreed line'
# --- in an open init a corrected design and the tidied requirements are asked at any later stop (INIT-FIXES-5 F1, F3)
rm -rf .vid/face .vid/metrics-events design; touch BASELINE.md ARCHITECTURE.md
ln -s "$CHECKS/../skills" "$PWD/skills" 2>/dev/null || :
printf 'section decides\nitem P1 | The design decides\ndetail | Two screens.\nempty findings | none\nempty alone | none\n' > A
printf 'section changes\nitem C1 | Two requirements merged\nempty alone | none\n' > K
to_arch='the corrected design is approved: go on where the correction came from'
ev 'stage name=init state=start session=sess-A records=1' 10
ev 'stage name=design state=start session=sess-A records=1' 11
fc_run write design-approval A; [ "$RC" = 0 ] || fail "the first design-approval refused: $OUT"
fc_run end design-approval; ! printf '%s\n' "$OUT" | grep -qF "$to_arch" || fail "the first approval's end speaks of a correction"
[ ! -f skills/vid-init/SKILL.md ] || printf '%s\n' "$OUT" | grep -q '^## 3b\. ' || fail "the first approval's end does not lead to the architecture"
ev 'stage name=design state=end session=sess-A' 12
# at stop 8, the design verb started again: the map is at its stop, the approval is a corrected one all the same
ev 'stage name=design state=start session=sess-A records=1' 13
fc_run write design-approval A; fc_run end design-approval
printf '%s\n' "$OUT" | grep -qF "$to_arch" && ! printf '%s\n' "$OUT" | grep -q '^## 3b\. ' || fail "a corrected design at stop 8 leads to: $OUT"
ev 'stage name=design state=end session=sess-A' 14
ev 'stage name=test-inventory state=end session=sess-A' 15
four() { for s in design-gaps:G design-lines:D design-approval:A consolidation:K; do "$1" "${s%%:*}" "${s#*:}"; done; }
cur() { sh "$FC/face.sh" current; }
[ "$(cur)" = 9 ] || fail "with the tests ratified the map is at $(cur)"
asked() { n=$(grep -c . .vid/face/agreed || :)
  fc_run write "$1" "$2"; [ "$RC" = 0 ] && [ "$(fc_json "d['sitting'], d['state']" | tr -d "(),'")" = "$1 waiting" ] || fail "in an open init past its stop $1 is not written: $OUT"
  [ "$(fc_stand "d['current'], d['turn'], d['sitting'], d['session']" | tr -d "(),'")" = "9 person $1 sess-A" ] || fail "$1 waits, and the standing is $(fc_stand "d['current'], d['turn'], d['sitting'], d['session']")"
  [ "$(sh "$FC/face.sh" waiting | sed -n '1s/	.*//p')" = "$1" ] || fail "waiting does not print $1: $(sh "$FC/face.sh" waiting)"
  fc_run end "$1"; [ "$RC" = 0 ] && [ "$(fc_json "d['state']")" = ended ] || fail "$1 cannot be ended: $OUT"
  [ "$(cur)" = 9 ] && [ "$(fc_stand "d['turn']")" = vid ] && [ -z "$(sh "$FC/face.sh" waiting)" ] || fail "after the end of $1: stop $(cur), turn $(fc_stand "d['turn']")"
  [ "$(grep -c . .vid/face/agreed)" = $((n + 1)) ] || fail "the end of $1 added no agreed line"
  if [ "$1" = design-approval ]; then [ "$(printf '%s\n' "$OUT" | grep -v '^ViD face: ' | grep -v '^standing: ')" = "steps: $to_arch" ] || fail "the end of the corrected design prints: $OUT"; fi; }
four asked
# any other sitting of a passed stop is still refused there
fc_run write tests X; printf '%s\n' "$OUT" | grep -q 'passed' || fail "the test list's sitting is written at stop 9: $OUT"
ev 'stage name=init state=end session=sess-A' 16; cp .vid/face/sitting.json ended; cp .vid/face/agreed agreed.before
none() { fc_run write "$1" "$2"; [ "$RC" = 0 ] && cmp -s ended .vid/face/sitting.json && printf '%s\n' "$OUT" | grep -q 'passed' || fail "after init's end $1 is written: $OUT"
  fc_run end "$1"; [ "$RC" = 0 ] && cmp -s ended .vid/face/sitting.json && cmp -s agreed.before .vid/face/agreed || fail "after init's end the end of $1 changes something: $OUT"
  ! printf '%s\n' "$OUT" | grep -qF "$to_arch" || fail "after init's end, the end of $1 speaks of a correction"; }
four none
exit 0
