#!/bin/sh
# Purpose: selftest case — a text written from a drawing or a stage goes with it (INIT-PHASES R1, R3). When a screen's file changes, the walk's sentences of it and the note of the feature it
# shows are not on the page, their pictures stay, the feature's own sentence stays, and `owed` names each; when a `STAGE-` line changes, a decision about the order of it goes the same way. What the
# tests will not prove: the `gap` sentences, each gone once its row changed; with `DIF-` rows and no gap `owed` says so, once, and with neither nothing; the page draws what each `DIF-` row says; an entry without its `of:` is owed, one that names another view refused. Env: CHECKS.
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "overview-sources: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/overview-toy.sh"
ov_toy "$T/toy"; D=.vid/pages/overview/data.js; pg() { ov page; [ "$RC" = 0 ] && ov_flat || fail "the page: $1"; }; has() { grep -qF "$1" $D; }; owed() { ov owed; grep -qF "$1" "$T/out" || fail "not owed: $1"; }
pg first; for w in 'You type your password.' 'Everything you wrote.' 'The first thing you see.' 'Nobody shares an empty page.' 'A letter that a real mail service loses.'; do has "$w" || fail "not shown: $w"; done
echo '<!-- new -->' >> 'design/screens/S01 Home.dc.html'; g commit -qam 'the screen'; pg screen
for w in 'You type your password.' 'Everything you wrote.' 'The first thing you see.'; do ! has "$w" || fail "an old text is shown: $w"; done; has 'You come in, and nobody else does.' || fail 'the feature'"'"'s own sentence is gone too'
[ "$(ov_get parts.0.walk.0.list.1.again) $(ov_get parts.0.walk.0.list.1.screen.name) $(ov_get parts.0.features.0.noteAgain)" = '1 S01 / notes 1' ] || fail 'not said that they are written again'
for x in 'walk 1 — S01 / default' 'walk 2 — S01 / notes' 'feature F1 — S01 / default'; do owed "owed $x changed | of: "; done; ov_fill; g commit -qam texts; pg again; has 'You type your password.' && has 'The first thing you see.' || fail 'the texts written again are not shown'
sed 's/^STAGE-2 | sharing/STAGE-2 | sharing with one/' STAGES.md > "$T/n"; ! cmp -s "$T/n" STAGES.md || fail 'nothing planted'; cp "$T/n" STAGES.md; g commit -qam cut; pg stage; ! has 'Nobody shares an empty page.' && [ "$(ov_get parts.0.order.0.again)" = 1 ] || fail 'an old decision about the order is shown'; owed 'owed stage-decision one — STAGE-2 changed'
sed 's/a mailbox of ours/a file/' INVENTORY.md > "$T/n"; cp "$T/n" INVENTORY.md; g commit -qam dif; pg gap; ! has 'A letter that' && [ "$(ov_get parts.0.sure.gaps.0.again)" = 1 ] || fail 'an old gap is shown'; owed 'owed gap 1 — DIF-001 changed'
[ -z "$JS" ] || { ov_draw summary/state; grep -q 'The one place where a test uses something else.*<b>mail</b>: a file\. In use: the real mail service\.' "$T/html"; } || fail 'the page does not say what a test uses in place of the real thing'
awk '/^## gap/ { s = 1; next } /^## / { s = 0 } !s' OVERVIEW.md > "$T/n"; cp "$T/n" OVERVIEW.md; ov owed; [ "$(grep -c '^owed gap — none yet' "$T/out")" = 1 ] || fail 'rows without a gap are not owed, once'
sed '/^difference/d' INVENTORY.md > "$T/n"; cp "$T/n" INVENTORY.md; g commit -qam none; ov owed; ! grep -q 'owed gap' "$T/out" || fail 'a gap is owed without a row'
sed '/^of: S01/d' OVERVIEW.md > "$T/n"; cp "$T/n" OVERVIEW.md; for x in 'walk 1' 'feature F1'; do owed "owed $x — it names no source for S01 / default | of: S01 / default"; done
sed 's/^press: Sign in/&\
of: S01 \/ notes 000000000000/' OVERVIEW.md > "$T/n"; cp "$T/n" OVERVIEW.md; ov check; [ "$RC" = 1 ] && grep -q 'walk 1 .*is not its screen' "$T/out" || fail 'another view as its source'
exit 0
