#!/bin/sh
# Purpose: selftest case — checks/prd-consolidate.sh on a PRD whose own sections stand above `## Items` (CODEX-TRY-FIXES R3). The
# five the script writes itself (Answer ledger, Open decisions, Findings, Ratifications, Appends), each alone and all five, moved
# above the requirements: PRD.md, the history and SEED.md come out byte for byte as from the template's order, and a second run
# changes nothing and writes no second history. The template's order gives the bytes it gave before. A source above the
# requirements that holds such a heading of its own, the real section standing below, stays where it is, word for word. Env: CHECKS.
# selftest-reads: the files checks/prd-consolidate.sh, checks/prd.sh, checks/selftest/fixtures/prd-known-good.md — the script, its court and the fixture it reads by name
set -eu
S=$CHECKS/prd-consolidate.sh; K=$CHECKS/selftest/fixtures/prd-known-good.md
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"
bad=0; no() { echo "prd-consolidate-above: $*" >&2; bad=1; }
# the appends amend no row: prd.sh refuses an amendment that stands before its row
awk '/^## Appends$/ { exit } { print }' "$K" > in.md
printf '## Appends\n\n<!-- what came after the ratification -->\n\n### 2026-08-28 (owner remark)\n\nThe first readers are roofers.\n\n' >> in.md
# up <name|...>: in.md with the sections named moved above ## Items, in their order
up() { awk -v names="$1" 'BEGIN { k = split(names, a, "|"); for (i = 1; i <= k; i++) M["## " a[i]] = 1 }
  /^## / { mv = ($0 in M); if ($0 == "## Items") at = 1 }
  mv { u[++m] = $0; next } at { d[++n] = $0; next } { print }
  END { for (i = 1; i <= m; i++) print u[i]; for (i = 1; i <= n; i++) print d[i] }' in.md; }
# tidy <folder>: the court passes the PRD there and the tidy-up takes it
tidy() { sh "$CHECKS/prd.sh" "$1/PRD.md" > out 2>&1 || { cat out >&2; no "$1: the input does not pass prd.sh"; return 1; }
  sh "$S" "$1/PRD.md" --date 2026-09-21 > out 2>&1 || { cat out >&2; no "$1: refused"; return 1; }; }
# run <folder>: tidy, and a second run a day later changes nothing
run() { tidy "$1" || return 1
  cp "$1/PRD.md" first; sh "$S" "$1/PRD.md" --date 2026-09-22 > out 2>&1 || { cat out >&2; no "$1: the second run is refused"; return 1; }
  cmp -s first "$1/PRD.md" && [ ! -f "$1/PRD-HISTORY-2026-09-22.md" ] || no "$1: a second run changes its output"; }
mkdir template; cp in.md template/PRD.md; run template || exit 1
[ "$(cksum < template/PRD.md)" = '860460250 9558' ] || no "the template's order gives other bytes than before: $(cksum < template/PRD.md)"
for n in 'Answer ledger' 'Open decisions' Findings Ratifications Appends 'Answer ledger|Open decisions|Findings|Ratifications|Appends'; do
  d=$(printf '%s' "$n" | tr ' |' '-+'); mkdir "$d"; up "$n" > "$d/PRD.md"
  ! cmp -s in.md "$d/PRD.md" || no "$d: nothing was moved"
  run "$d" || continue
  for f in PRD.md SEED.md PRD-HISTORY-2026-09-21.md; do cmp -s "template/$f" "$d/$f" || { diff "template/$f" "$d/$f" | head -n 8 >&2; no "$d: $f is not as from the template's order"; }; done
done
# a source with such a heading of its own (the blank lines before ## Items have always gone)
above() { awk '/^## Items$/ { exit } /^## Sources$/ { on = 1 } on' "$1"; }
for n in 'Answer ledger' 'Open decisions' Findings Ratifications Appends; do
  d=source-$(printf '%s' "$n" | tr ' ' -); mkdir "$d"
  awk -v h="$n" '/^## Thesis$/ { print "## Sources\n\nThe brief, word for word:\n\n## " h "\n\nTwo of three readers left.\n" } { print }' in.md > "$d/PRD.md"
  want=$(above "$d/PRD.md"); case $want in *'Two of three readers left.'*) ;; *) exit 1 ;; esac
  tidy "$d" || continue
  [ "$(above "$d/PRD.md")" = "$want" ] || no "$d: the source is not where and as it stood"
done
exit $bad
