#!/bin/sh
# Purpose: selftest case — on the engineers' finding form a slash alone no longer refuses a field. On watch-cards' fixture
# (fixtures/watch-project.sh), `watch.sh check` passes a whole defect whose promise: says "A/B tests" and whose saw: names a route,
# and still refuses, in where:'s words, a word with a file's name in it (src/lists.txt, src/README.MD and src/élèves.txt in promise:) and one that begins ./, ../ or
# ~/ (in saw:), in quotes or marks too, one field marked each. Env: CHECKS.
# selftest-reads: its fixture alone — watch-cards' fixture, in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "watch-slash-words: $*" >&2; [ ! -f "$T/out" ] || sed -n 1,30p "$T/out" >&2; exit 1; }
WS=$CHECKS/watch.sh; [ -f "$WS" ] || fail 'there is no checks/watch.sh'
. "$CHECKS/selftest/fixtures/watch-project.sh"; HOME=$T/home; mkdir -p "$HOME"; export HOME
wp_build
ws() { RC=0; ( cd "$T/wc" && FAKE_GH_LOGIN=cara-eng sh "$WS" "$@" ) > "$T/out" 2>&1 < /dev/null || RC=$?; }
wp_note cara-eng t "$T/wc"; ws refresh; [ "$RC" = 0 ] || fail "refresh exited $RC"
fnd() { { echo 'vid: watch finding'; echo 'kind: defect'; echo 'stage: 1'; echo 'about: si ROW-1@#4, ROW-1, #3'; echo "promise: $1"
  echo 'breaks-if: a person never learns which wording won'; echo "saw: $2"; echo "where: $WP_H4, the mail sender"
  echo 'evidence: https://github.com/owner/code/issues/20#issuecomment-1 confirmed'; echo 'proposal: '; echo 'same-as: none'; echo 'hold: no'; } > "$T/f"; }
fnd 'the A/B tests report which wording won' 'the page at /api/v1/products shows no winner'
ws check "$T/f"; [ "$RC" = 0 ] && ! grep -q '✗' "$T/out" || fail "a finding saying A/B tests and a route was refused: $(grep '✗' "$T/out" | paste -sd ';' -)"
one() { ws check "$T/f"; [ "$RC" != 0 ] || fail "check passed $1"; [ "$(grep -c '^✗ ' "$T/out")" = 1 ] && grep -q "^✗ $2 — a file path (a / outside a web address): give it in where: alone$" "$T/out" || fail "check of $1 did not mark $2 alone, in where:'s words: $(grep '^✗' "$T/out" | paste -sd ';' -)"; }
fnd 'a list is never kept in src/lists.txt' 'nothing is reported'; one 'a word with a file name' promise
fnd 'a list is never kept in src/README.MD' 'nothing is reported'; one 'a word with a file name in capitals' promise
fnd 'a list is never kept in src/élèves.txt' 'nothing is reported'; one 'a word with a file name in accented letters' promise
for w in ./run ../lists '~/notes' '“./run”' '*./run*'; do fnd 'a list is kept' "the list lives in $w today"; one "a word beginning ${w%%[a-z]*}" saw; done
exit 0
