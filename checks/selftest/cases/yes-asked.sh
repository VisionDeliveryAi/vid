#!/bin/sh
# Purpose: selftest case — in an open init no sitting that is a yes ends without having been put to the owner (docs/specs/YES-ASKED-22-SPEC.md, 1a and 1b). Convicts unless the end of `product`, never
# written or there only as a draft, leaves with 1, prints no step, changes nothing and says the way on; unless that way works whole, to the commit where there is one, for pause 1 after its commit, for
# the product and for the stages after their event, the map staying where it is; unless a yes that was asked is kept when another sitting took its place before its end, a second end changes nothing, a
# pause between its commit and its end waits for nobody, a design's sitting ended at once passes, and the sittings that are no yes end as they did; and unless an init without `yeses=1`, and one that
# is over, end as before. The start event itself says `yeses=1`. Env: CHECKS.
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "yes-asked: $*" >&2; cat "$T/out" >&2 2> /dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/yes-asked.sh"
at() { sh "$CHECKS/face.sh" current 2> /dev/null; }
turn() { sh "$CHECKS/face.sh" standing 2> /dev/null | sed 's/.*"turn":"\([a-z]*\)","sitting":"\([a-z0-9-]*\)".*/\1 \2/'; }
no() { cp -R .vid/face "$T/before" 2> /dev/null || mkdir "$T/before"; fa end "$@"; [ "$RC" = 1 ] && grep -qF "ViD face: refused — $1 was never put to the owner, so there is no yes to it. Next: face.sh write $1 <file>, ask in the chat, end your turn; after the answer, this call again" "$T/out" && ! grep -q '^steps: ' "$T/out" || fail "$1, never put to the owner: not refused as it should be (rc $RC)"
  for f in agreed sitting.json; do cmp -s "$T/before/$f" ".vid/face/$f" || { [ ! -f "$T/before/$f" ] && [ ! -f ".vid/face/$f" ]; } || fail "a refused end changed $f"; done; rm -rf "$T/before"; }
ok() { [ "$RC" = 0 ] && grep -q '^steps: ' "$T/out" || fail "$1"; }

# the start event
mkdir "$T/e"; cd "$T/e"; git init -q; sh "$CHECKS/event.sh" 'stage name=init state=start session=x'; grep -q ' yeses=1 ' .vid/metrics-events || fail 'the start of an init does not say yeses=1'

# the product: never written, only drafted; then the whole way to the commit
ya_tree "$T/p"; no product; lines product > "$T/l"; fa draft product "$T/l"; [ "$RC" = 0 ] || fail 'the draft'; no product
hook 'the spec' 'the whole product was never put to the owner. Next: face.sh write product <file>, ask, end your turn; after the answer face.sh end product, then this commit'
ask product; ok 'the product, asked'; grep -q '^9	The whole product: 1 item, agreed ' .vid/face/agreed || fail 'the yes is not kept'; hook 'the spec' yes
n=$(grep -c . .vid/face/agreed); fa end product; ok 'a second end'; [ "$(grep -c . .vid/face/agreed)" = "$n" ] || fail 'a second end adds a line'

# pause 1, its commit made: refused, written, answered, ended; the map stays
ev() { echo "stage name=$1 at=2026-01-02T00:00:00Z" >> .vid/metrics-events; }
ya_tree "$T/a"; rm BASELINE.md ARCHITECTURE.md; awk '/^## / { r = /^## Ratifications/ } !r || /^## /' PRD.md > "$T/x"; cat "$T/x" > PRD.md; ev 'create-prd state=start'; ev 'create-prd state=pause-1'; m=$(at); [ "$m" = 4 ] || fail "the map is at $m"
no pause-1; put pause-1; [ "$(at) $(turn)" = '4 person pause-1' ] || fail "pause 1, asked again, does not wait: $(at) $(turn)"; [ -n "$(sh "$CHECKS/face.sh" waiting)" ] || fail 'the pages do not know that it waits'
fa end pause-1; ok 'pause 1, asked after its commit'; grep -q '^3	Agree the summary: ' .vid/face/agreed && [ "$(at)" = 4 ] || fail 'the yes to pause 1, or the map'
fa write pause-1 "$T/l"; [ "$RC" = 0 ] && grep -q 'which the map has passed' "$T/out" || fail 'a pause that has its yes is written at a later stop'
# in its order: asked, committed, ended; between the two nobody waits for the owner
rm -rf .vid/face .vid/metrics-events; echo 'stage name=init state=start session=x yeses=1 at=2026-01-01T00:00:00Z' > .vid/metrics-events; ev 'create-prd state=start'; put pause-1; [ "$(turn)" = 'person pause-1' ] || fail 'pause 1 does not wait'
ev 'create-prd state=pause-1'; [ "$(turn)" = 'vid ' ] && [ -z "$(sh "$CHECKS/face.sh" waiting)" ] || fail 'a committed pause still waits for the owner'; fa end pause-1; ok 'pause 1 in its order'; grep -q '^3	' .vid/face/agreed || fail 'its yes is not kept'

# a yes that was asked, and another sitting written before its end
for s in tests product; do o=tests-review; [ $s = tests ] || o=design-approval; put $s; put $o; fa end $s; ok "$s, its end after the next one was written"; grep -q "$( [ $s = tests ] && echo 'Approve the test list' || echo 'The whole product'): your yes, agreed " .vid/face/agreed || fail "$s: the yes is not kept"
  grep -q "\"sitting\":\"$o\".*\"state\":\"waiting\"" .vid/face/sitting.json || fail "$o no longer waits"; done
fa end design-approval; ok 'a design written and ended at once'; for s in interview technical stages-own; do fa end $s; [ "$RC" = 0 ] || fail "$s is no yes, and its end is refused"; done

# the stages after their event, to the commit
ya_tree "$T/s"; ask product; hook 'the spec' yes; S1='STAGE-1 | the digest | features: FEAT-01 FEAT-03'; S2='STAGE-2 | the search | features: FEAT-02'; plan two "$S1" "$S2"; echo 'stage-cut n=2 answer=A-1 at=2026-01-02T00:00:00Z' >> .vid/metrics-events; [ "$(at)" = 10 ] || fail 'the map is not past the stages'
no stages .vid/tmp/two; sh "$CHECKS/pages.sh" cuts .vid/tmp/two > /dev/null 2>&1 || fail 'no page of the plans'; ask stages .vid/tmp/two; ok 'the stages, asked after their event'; [ "$(at)" = 10 ] || fail 'the map moved'; cp .vid/tmp/two/STAGES.md .; hook 'the stages' yes
put stages; rm .vid/face/put .vid/face/agreed; fa end stages; ok 'a sitting that is known from the disk alone'; put stages; [ "$(turn)" = 'person stages' ] || fail 'the stages asked once more do not wait'

# an init begun by an older ViD, and after init: as before
for s in 'readings=0' over; do ya_tree "$T/${s%=*}" "$([ $s = over ] && echo yeses=1 || echo "$s")"; [ $s != over ] || ev 'init state=end'
  for x in product stages 'stages .vid/tmp' 'stages .vid/tmp words'; do fa end $x; ok "$s: the end of $x"; grep -q 'nothing to end, nothing changed' "$T/out" && [ ! -f .vid/face/agreed ] || fail "$s: the end of $x is not as it was"; done; done
exit 0
