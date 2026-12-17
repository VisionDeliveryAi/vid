#!/bin/sh
# Purpose: selftest case — LIVE-PANELS §7, each card's trail in a file of its own: on watch-cards' fixture with 1,000 decisions more in the export, each
# one its ticket's, its pull request's and its rows' trail: console.json names the folder (cardsDir, cards-<time>) and each card its file (k), holds
# no trail, is under 3.5 MB, and every trail and question list read back is watch.sh's own (its trace file; `trace <id>`). The folder is whole before the file
# that names it stands; the one before is kept until the next build, and older ones go. Past 3.5 MB the cards listed last are left out and
# cardsMore counts them, the limit counted in bytes. In GitHub auto and GitHub manual the same. The panel's own reading of what was
# written, hooks/face/consolemodel.ts run on it, finds every file by the names it accepts (where claude and the plugin's hooks are there).
# Needs jq (skips without it). Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
command -v jq > /dev/null 2>&1 || { echo 'watch-cards-files: needs jq'; exit 77; }
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "watch-cards-files: $*" >&2; [ ! -f "$T/out" ] || sed -n 1,20p "$T/out" >&2; exit 1; }
WS=$CHECKS/watch.sh; . "$CHECKS/selftest/fixtures/watch-project.sh"; HOME=$T/home; mkdir -p "$HOME"; export HOME
wp_build; V=$T/w/.vid-watch; J=$V/console.json; TAB=$(printf '\t')
ws() { RC=0; ( cd "$T/w" && FAKE_GH_LOGIN=ana-eng sh "$WS" "$@" ) > "$T/out" 2>&1 < /dev/null || RC=$?; }
# the decisions: <count> <words repeated that many times, each with a letter of two bytes>, in the kept read; the mark makes the build
more() { cp "$T/spec0" "$V/read/spec"; awk -v n="$1" -v r="$2" 'BEGIN { for (j = 1; j <= r; j++) w = w " a clear café word"; for (i = 1; i <= n; i++)
    printf "DECISIONS.md\t- **D-%d** choice %d of the toy%s | why: A-001 and REQ-10, choice %d | enforced: ticket %d | applies-to: ROW-%d | origin: dev-side\n", 1000 + i, i, w, i, (i % 2 ? 3 : 10), 100 + int(i / 3) }' >> "$V/read/spec"
  ws mark D-001 size read; [ "$RC" = 0 ] && ! grep -q 'not made again' "$T/out" || fail "($M) the build of $1 cards ($RC)"; }
bytes() { wc -c < "$J" | tr -d ' '; }
# trails: every card's file, by the names alone console.json gives, against the trace file
trails() { D=$(jq -r .cardsDir "$J"); printf '%s\n' "$D" | grep -Eq '^cards-[A-Za-z0-9._:-]+$' && [ -d "$V/$D" ] || fail "($M) the folder console.json names: '$D'"
  jq -r '.cards[] | .k + "\t" + .id' "$J" > "$T/ks"; [ "$(cut -f1 "$T/ks" | sort -u | wc -l)" -eq "$(jq '.cards | length' "$J")" ] && ! cut -f1 "$T/ks" | grep -Eqv '^[A-Za-z0-9_-][A-Za-z0-9._-]*$' || fail "($M) the cards' names are not each one its own, or not plain"
  while IFS="$TAB" read -r k id; do printf '{"id":"%s","f":' "$id"; cat "$V/$D/$k.json"; printf '}\n'; done < "$T/ks" > "$T/all"
  jq -r '.id as $i | .f.trace[] | $i + "\t" + .' "$T/all" > "$T/a" || fail "($M) a trail does not parse"; awk -F'\t' 'FILENAME == ARGV[1] { O[$2] = NR; next } $1 in O' "$T/ks" "$V/trace" > "$T/b"
  [ "$(wc -l < "$T/a")" -gt $((4 * $(wc -l < "$T/ks"))) ] && cmp -s "$T/a" "$T/b" || { diff "$T/a" "$T/b" | head -n 5 >&2; fail "($M) the trails read back are not watch.sh's"; }; }
for M in auto manual; do
  sed "s/^mode: .*/mode: $M/" "$T/gh/issues/2/body" > "$T/b2"; cp "$T/b2" "$T/gh/issues/2/body"; rm -rf "$T/w"; wp_note ana-eng s; ws refresh; [ "$RC" = 0 ] || fail "($M) refresh ($RC)"; cp "$V/read/spec" "$T/spec0"
  D1=$(jq -r .cardsDir "$J"); [ "$D1" != null ] || fail "($M) console.json names no cards folder"
  more 1000 1; [ "$(jq '.cards | length' "$J")" -gt 1000 ] && [ "$(jq .cardsMore "$J")" = 0 ] || fail "($M) not every card is listed: $(jq '.cards | length' "$J") and $(jq .cardsMore "$J") more"
  [ "$(bytes)" -lt 3500000 ] || fail "($M) console.json is $(bytes) bytes"; [ "$(jq '[.cards[] | has("trace") or has("questions")] | any' "$J")" = false ] || fail "($M) a card in console.json holds its trail"; trails
  ws trace D-1500; awk -F'\t' '$1 == "D-1500" { sub(/^[^\t]*\t/, ""); print }' "$T/a" > "$T/t2"; [ -s "$T/t2" ] && while IFS= read -r l; do grep -qF -- "$l" "$T/out" || fail "($M) trace D-1500 does not print: $l"; done < "$T/t2"
  [ "$(jq -s '[.[] | select(.id == "D-002") | .f.questions[] | select((.q | length) > 0 and (.a | length) > 0)] | length' "$T/all")" = 3 ] || fail "($M) D-002's three questions are not in its file"
  # the folders: this one and the one before it, no older
  [ -d "$V/$D1" ] || fail "($M) the folder of the file before is gone"; more 10 1; [ ! -d "$V/$D1" ] && [ -d "$V/$D" ] && [ "$(ls -d "$V"/cards-* | wc -l | tr -d ' ')" = 2 ] || fail "($M) the folders kept: $(ls -d "$V"/cards-*)"
  # past the limit: 1,000 cards of long words, the first in rank kept and the rest counted
  more 1000 190; n=$(jq '.cards | length' "$J"); m=$(jq .cardsMore "$J"); [ "$(bytes)" -le 3500000 ] && [ "$(bytes)" -gt 3400000 ] && [ "$m" -gt 0 ] || fail "($M) past the limit: $(bytes) bytes, $n cards and $m more"
  ws list --all; grep -c '^[0-9]*\. ' "$T/out" > "$T/n"; [ $((n + m)) = "$(cat "$T/n")" ] || fail "($M) $n and $m more are not the list's $(cat "$T/n")"
  sed -n 's/^[0-9]*\. \([^|]*[^| ]\) |.*/\1/p' "$T/out" | head -n "$n" > "$T/ids"; jq -r '.cards[].id' "$J" > "$T/cids"; cmp -s "$T/ids" "$T/cids" || fail "($M) the cards kept are not the list's first"; trails
done
[ "$(jq -r '.board | type' "$J")$(jq -r .format "$J")" = object1 ] || fail 'the file cut short is not whole'
# a project with no card yet: the console's file is made all the same
cp -R "$V/read" "$T/read0"; for f in "$V"/read/*; do [ ! -f "$f" ] || [ "${f##*/}" = meta ] || : > "$f"; done; ws mark D-001 size read; [ "$RC" = 0 ] && ! grep -q 'not made again' "$T/out" && [ "$(jq '.cards | length' "$J")" = 0 ] && [ ! -s "$V/cards" ] || fail "no card, no console: $(cat "$T/out")"
rm -rf "${V:?}/read"; mv "$T/read0" "$V/read"; ws refresh; [ "$RC" = 0 ] || fail "refresh after no card ($RC)"
# the panel's own reading of these files
F=$CHECKS/../hooks/face; if [ ! -f "$F/consolemodel.ts" ] || ! command -v claude > /dev/null 2>&1; then echo 'watch-cards-files: ok (the panel'"'"'s own reading not run: it needs hooks/face/ and claude)'; exit 0; fi
mkdir -p "$T/vid"; cp -R "$CHECKS/../hooks" "$CHECKS/../.claude-plugin" "$T/vid/"; rm -f "$T/vid/.claude-plugin/marketplace.json"; find "$T/vid/hooks" -name '*.test.ts*' -exec rm -f {} +
more 40 1; trails; M=$T/vid/hooks/face/made.ts; { printf 'export const want: any[] = '; jq -s . "$T/all"; printf 'export const text: string = '; jq -n --rawfile c "$J" '$c'; } > "$M"
D=$(jq -r .cardsDir "$J"); for f in "$V/$D"/*.json; do jq -n --arg p "$D/${f##*/}" --rawfile t "$f" '{($p): $t}'; done > "$T/fs"; { printf 'export const files: Record<string, string> = '; jq -s add "$T/fs"; } >> "$M"
cat > "$T/vid/hooks/face/made.test.tsx" <<'E'
import { expect, test } from 'claude-code/testing'
import { blankDesk, parseConsole, parseTrail, trailPath, withTrail } from './consolemodel'
import { files, text, want } from './made'

test('made: the panel reads each trail watch.sh wrote', async () => {
  const c = parseConsole(text)
  expect(c.problem).toBe('')
  let n = 0
  for (const w of want) {
    const d = { ...blankDesk(), file: c.value, open: w.id }
    const path = trailPath(d)
    const trail = files[path]
    expect([w.id, typeof trail]).toEqual([w.id, 'string'])
    const t = parseTrail(trail!)!
    const k = withTrail(c.value!, { ...d, trail: { key: path, ok: true, ...t } } as any).cards.find(x => x.id === w.id)!
    expect(k.trace).toEqual(w.f.trace)
    expect(k.questions).toEqual(w.f.questions)
    n++
  }
  expect(n).toBe(c.value!.cards.length)
  expect(n).toBeGreaterThan(40)
})
E
set +e; ( cd "$T/vid" && claude plugin test "$T/vid" ) > "$T/out" 2>&1 < /dev/null; RC=$?; set -e
[ "$RC" = 0 ] && grep -q '^(pass) made: ' "$T/out" || fail "the panel's own reading: exit $RC"
echo 'watch-cards-files: ok, the panel'"'"'s own reading with it'
