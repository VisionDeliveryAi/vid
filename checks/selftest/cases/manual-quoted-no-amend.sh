#!/bin/sh
# Purpose: selftest case — in GitHub manual quoted text alone never owes an amendment (BL-B1 R4, F-53). On the form
# fixture's toy (fixtures/form.sh), S02 posted as #N2 and S03 as #N3, each quoting D-001. Then D-001's words changed and ROW-012
# (#N2's) reworded, committed. `writer.sh due --why` read at HEAD owes `amend <N2>` with `why <N2> reset ROW-012`, owes #N3 nothing
# and prints no `writing` line. The apply with its own proposal amends #N2 once, its new parts quoting D-001's new words, and posts
# nothing to #N3: no amended line, no new comment, no write on the fake GitHub naming it. And a canvas deleted counts nothing: the
# applied commit draws S01/form and S02/list in two canvases using one token, ROW-001 and ROW-012 (both #N2's) on them; a commit
# deleting S01/form's canvas and changing the token owes #N2 `reset ROW-012` alone in `due --why`, read at that commit while the
# working tree's design/ is the earlier commit's (then put back). Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "manual-quoted-no-amend: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
fm_toy "$T/toy" || fail 'the toy could not be made'
printf 'none\n' > "$T/none"   # the fresh agent's review of the rows ViD adds, as the apply's skill step makes it
# the design at the applied commit: two canvases using the token --ink, ROW-001 on S01/form and ROW-012 on S02/list
mkdir -p design/screens; DS1='design/screens/S01 Form.dc.html'
printf '<!doctype html>\n<html><head><style>body { color: var(--ink); }</style></head><body>\n<!-- @screen S01 state=form reqs=REQ-001 -->\n<section>the search field</section>\n</body></html>\n' > "$DS1"
printf '<!doctype html>\n<html><head><style>body { color: var(--ink); }</style></head><body>\n<!-- @screen S02 state=list reqs=REQ-001 -->\n<section>the listings</section>\n</body></html>\n' > 'design/screens/S02 List.dc.html'
printf ':root { --ink: #222; }\n' > design/screens/tokens.css
sed 's/^\(ROW-001 | behavior | REQ-001 | anonymous | \)n\/a |/\1S01\/form |/; s/^\(ROW-012 | behavior | listings | anonymous | \)n\/a |/\1S02\/list |/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
grep -q '^ROW-001 .* | S01/form |' INVENTORY.md && grep -q '^ROW-012 .* | S02/list |' INVENTORY.md || fail 'the markers could not be set on ROW-001 and ROW-012'
g add -A && g commit -qm 'the design' && git rev-parse HEAD > .vid/tw/applied || fail 'the design could not be committed'
tw_ratify 'Yes, publish it' || fail 'the plan could not be ratified again with the design'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N2=$FM_N
fm_post S03 || { cp "$T/post" "$T/out"; fail 'S03 was not posted in manual'; }; N3=$FM_N
for n in "$N2" "$N3"; do grep -q '^> - \*\*D-001\*\* the mail provider is the one the owner named |' ".vid/tw/out/issue-$n.md" || fail "#$n does not quote D-001"; done
# a commit deleting S01/form's canvas and changing --ink: ROW-012 reset, ROW-001 (its marker gone) not; then put back
H0=$(git rev-parse HEAD); git rm -q "$DS1"; sed 's/#222/#333/' design/screens/tokens.css > "$T/tk" && cat "$T/tk" > design/screens/tokens.css
g commit -qam 'S01/form no longer drawn, --ink changed'
am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail 'next.sh read or changes failed'; }
# the tree's design/ the earlier commit's (S01's canvas back, --ink as it was): the commit's own design is read, not the tree's
git checkout -q "$H0" -- design && ! git diff --quiet HEAD -- design || fail "the tree's design/ could not be set to the earlier commit's"
VID_WRITER_AT=$(git rev-parse HEAD) sh "$CHECKS/writer.sh" due --why > "$T/out" 2>&1 || fail 'writer.sh due --why failed'
grep -qx "why $N2 reset ROW-012" "$T/out" || fail "#$N2's ROW-012, its canvas's token changed, is not owed reset"
! grep -q "^why $N2 [a-z]* ROW-001\$" "$T/out" || fail "#$N2's ROW-001 is owed for a canvas the commit deleted"
git reset -q --hard "$H0"
# the changes: D-001's words, and ROW-012 (#N2's) reworded
sed 's/^\(- \*\*D-001\*\* the mail provider is the one the owner named\) |/\1 in writing |/' DECISIONS.md > "$T/d" && cat "$T/d" > DECISIONS.md
sed 's/at the stated size of 10,000 active jobs/at the stated size of 20,000 active jobs/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
! git diff --quiet -- DECISIONS.md INVENTORY.md || fail 'D-001 or ROW-012 could not be changed'
g commit -qam "D-001's words and ROW-012 changed"
am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail 'next.sh read or changes failed'; }
VID_WRITER_AT=$(git rev-parse HEAD) sh "$CHECKS/writer.sh" due --why > "$T/out" 2>&1 || fail 'writer.sh due --why failed'
grep -qx "amend $N2" "$T/out" && grep -Eqx "why $N2 (reset|reached) ROW-012" "$T/out" || fail "#$N2, whose ROW-012 was reworded, is not owed its amendment"
! grep -qx "amend $N3" "$T/out" || fail "#$N3 is owed an amendment for the decision it quotes alone"
! grep -q "^why $N3 " "$T/out" || fail "#$N3 is named owed for the decision it quotes alone"
! grep -q '^why [0-9]* writing' "$T/out" || fail 'due --why still prints a writing line'
c3=$(ls "$FAKEGH/issues/$N3/comments" | grep -c .); c2=$(ls "$FAKEGH/issues/$N2/comments" | sort -n | tail -n 1)
sh "$CHECKS/replan.sh" own > "$T/out" 2>&1 || fail "the apply's own proposal could not be made"
gh_wclear; RC=0; sh "$CHECKS/replan.sh" apply --review "$T/none" --words 'Yes, apply what changed' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] || fail "the apply exited $RC"
[ "$(grep -c "^amended $N2 " .vid/tw/log)" = 1 ] || fail "#$N2 was not amended once"
! grep -q "^amended $N3 " .vid/tw/log || fail "#$N3 was amended for the decision it quotes alone"
[ "$(ls "$FAKEGH/issues/$N3/comments" | grep -c .)" = "$c3" ] || fail "the apply commented on #$N3"
! grep -Eq " (comment|issue [a-z]+) $N3\$" "$FAKEGH/writes" || { cp "$FAKEGH/writes" "$T/out"; fail "the apply wrote to #$N3 on GitHub"; }
for k in $(ls "$FAKEGH/issues/$N2/comments" | sort -n); do [ "$k" -gt "$c2" ] && cat "$FAKEGH/issues/$N2/comments/$k"; done > "$T/new" || :
grep -q 'D-001\*\* the mail provider is the one the owner named in writing' "$T/new" || { cp "$T/new" "$T/out"; fail "#$N2's amendment does not quote D-001's new words"; }
exit 0
