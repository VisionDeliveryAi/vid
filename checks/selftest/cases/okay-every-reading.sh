#!/bin/sh
# Purpose: selftest case — every reading of a staging okay that leaves it open is said on it (the DevAgent communication design §5.1), checks/close.sh on
# stage 1's toy and the fake gh, in GitHub auto: one line or item for the owner, one comment DevAgent's own loop takes as work, and once it is taken the
# loop waits. One okay goes through them in turn: a failed step needing no change (deploy again); failed there again (the owner's); ruled again; a
# line missing (posted back); missing still (the owner's); a duty not done, with no report asked again first (the owner's at once); no report for the
# wait (asked again); none after it (the owner's, the okay standing). A message that could not be posted is posted at the next read, once. Then it
# passes: closed and said, and a close GitHub failed is made at the next round's owed. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}"' EXIT
fail() { echo "okay-every-reading: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/okay.sh"
ok_cl; ok_okay 1; D1=$K/d1
# one <what> <comments more> <the newest's first line> <what DevAgent's loop then says>
n0=$(ncom "$O"); one() { n1=$(ncom "$O"); last "$O" > "$T/l"; [ "$n1" = $((n0 + $2)) ] || { cat "$T/l" >> "$T/out"; fail "$1: $((n1 - n0)) comments more, not $2"; }; grep -q "$3" "$T/l" || { cat "$T/l" > "$T/out"; fail "$1: the comment"; }; n0=$n1; dmis "$O" "$4" "$1"; }
rep() { say "$O" 'vid: started'; dep "$O" "$@"; say "$O" "vid: reported d1-$1"; dec; n0=$((n0 + 2)); }
took() { tkn "$O"; n0=$(ncom "$O"); dmis "$O" wait "$1, taken"; dec; [ "$(ncom "$O")" = "$n0" ] || fail "$1: said twice"; }
it() { [ "$(grep -c "^d1-item 1 $1" "$T/out")" = 1 ] || fail "no owner line: $1"; }
FL='outcome: failed push the image
product change: no'
rep 1 "$FL"; ok '^d1-failed 1 push the image$'; one 'failed' 1 '^vid: failed at push the image: deploy again' work
rep 2 "$FL"; it 'failed d1 at push the image'; one 'failed again' 1 '^vid: tell [0-9]* — note$' work; grep -q '^> failed at push the image$' "$T/l" && grep -q "^It waits on the owner's ruling; nothing to do until ViD's next word" "$T/l" || fail 'the words'; took 'failed again'
QA=$(qn 'failed twice at push the image'); sh "$QS" answer "$QA" again 'try it once more' > "$T/out" 2>&1 || fail 'again refused'; dec; one 'ruled again' 1 '^vid: failed at push the image: deploy again' work
DU=$(printf '%s\n' "$DUT" | grep -v '^captures'); rep 3 'outcome: passed' "$ST"; ok '^d1-refused 1 3$'; one 'a line missing' 1 '^vid: refused d1-3' work
# the second with the same line missing: its message cannot be posted (GitHub fails), and goes once at the next read
mkdir -p "$T/b1"; printf '#!/bin/sh\n[ ! -f "%s" ] || [ "$1 $2" != "issue comment" ] || { echo "HTTP 502" >&2; exit 1; }\nexec "%s" "$@"\n' "$T/nocom" "$(command -v gh)" > "$T/b1/gh"; chmod +x "$T/b1/gh"; PATH=$T/b1:$PATH; export PATH
say "$O" 'vid: started'; dep "$O" 4 'outcome: passed' "$ST"; say "$O" 'vid: reported d1-4'; n0=$((n0 + 2)); : > "$T/nocom"; dec; it 'refused d1 twice'; ok 'could not be said'; [ "$(ncom "$O")" = "$n0" ] || fail 'a comment got through'; rm -f "$T/nocom"
[ ! -s .vid/tell/pending ] || { awk -F'\t' -v OFS='\t' -v u="$(ago 60)" '{ $5 = u; print }' .vid/tell/pending > "$T/pe"; cat "$T/pe" > .vid/tell/pending; sleep 1; fet; tl_ok read; }
dec; no '^d1-item'; one 'a line missing still' 1 '^vid: tell [0-9]* — note$' work; took 'a line missing still'
QB=$(qn 'its report refused twice'); sh "$QS" answer "$QB" again 'ask again' > "$T/out" 2>&1 || fail 'again refused'; dec; one 'the report ruled again' 1 '^vid: refused d1-4' work
DU=$(printf '%s\n' "$DUT" | sed 's/^captures: .*/captures: not done — no screen yet/'); rep 5 'outcome: passed' "$ST"; DU=''; it 'notdone captures'; one 'a duty not done' 1 '^vid: tell [0-9]* — note$' work; grep -q '^Read d1-5: a duty is not done' "$T/l" || fail 'the duty'"'"'s words'; took 'a duty not done'
# no report: asked again once, then the owner's, the okay standing. The wait is the setting's ten hours
QD=$(qn 'the duty captures is not done'); sh "$QS" answer "$QD" again 'again' > "$T/out" 2>&1 || fail 'again refused'; dec; one 'the duty ruled again' 1 '^vid: refused d1-5' work
fet; quiet "$O" 700; cs decide --stage 1; ok '^close-again staging-1 d1$'; one 'no report' 1 '^vid: again d1' work
fet; quiet "$O" 700; cs decide --stage 1; it 'lost d1'; one 'none after it' 1 '^vid: tell [0-9]* — note$' work; grep -q 'This okay still stands' "$T/l" || fail 'the okay does not stand'
# passed, and its close fails: closed at the next owed
tkn "$O"; say "$O" 'vid: started'; dep "$O" 6 'outcome: passed' "$ST"; say "$O" 'vid: reported d1-6'; failclose "$O"; dec; ok '^d1 1 passed$'; [ "$(cat "$G/issues/$O/state")" != CLOSED ] || fail 'the close did not fail'
fet; cs owed; [ "$(cat "$G/issues/$O/state")" = CLOSED ] || fail 'an okay read to its end stays open'
echo 'okay-every-reading: ok'
