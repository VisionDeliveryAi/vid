#!/bin/sh
# Purpose: selftest case — the sitting `stages` says when the plan of stages changed how many tests there are (docs/specs/APP-SAYS-22-SPEC.md, 6). `pages.sh cuts` counts the recommended plan's tests
# and those of the committed list. Convicts unless the sitting has, once, the item "Tests in all" with the sum and how many more or fewer it is than in the approved list; unless it has none where the
# two are equal, where a commit came since, and once the plan is picked; each with the project's page and without. Env: CHECKS.
set -eu
unset VID_CALLER CODEX_THREAD_ID CLAUDECODE 2> /dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "face-stages-sum: $*" >&2; cat "$T/out" "$T/err" >&2 2> /dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/overview-toy.sh"
ov_toy "$T/toy"; CLAUDE_CODE_SESSION_ID=s; export CLAUDE_CODE_SESSION_ID
printf 'stage name=init state=start session=x at=2026-01-01T00:00:00Z\n' > .vid/metrics-events
printf 'section cuts\nitem one | Two stages\nvalue | 5 and 2\nsection stages\nitem s | All of it\nempty which | one\nempty open | none\nempty findings | none\n' > "$T/l"
row=$(grep '^ROW-001 ' INVENTORY.md); [ -n "$row" ] || fail 'the toy has no ROW-001'
cuts() { mkdir -p "$T/plan"; cp STAGES.md PRD.md "$T/plan/"; if [ "$1" = -1 ]; then grep -v '^ROW-001 ' INVENTORY.md; else cat INVENTORY.md; i=0; while [ $i -lt "$1" ]; do i=$((i + 1)); echo "$row" | sed "s/^ROW-001/ROW-90$i/"; done | sed 's/^/@/'; fi > "$T/i"
  awk '/^@/ { x = x substr($0, 2) "\n"; next } { L[++n] = $0 } END { for (i = 1; i <= n; i++) { print L[i]; if (L[i] ~ /^ROW-001 /) printf "%s", x } }' "$T/i" > "$T/plan/INVENTORY.md"; sh "$CHECKS/pages.sh" cuts "$T/plan" > "$T/out" 2> "$T/err" || fail "no page of the cuts ($1)"; }
said() { sh "$CHECKS/face.sh" write stages "$T/l" > "$T/out" 2>&1 || fail "$1: the sitting is not written"; x=$(grep -o '"text":"Tests in all"[^}]*' .vid/face/sitting.json | sed 's/.*"value":"\([^"]*\)".*/\1/'); [ "$x" = "$2" ] || fail "$1: “$x”, not “$2”"; }
all() { cuts 0; [ -f .vid/pages/cuts-tests ] || fail "$1: the tests are not counted"; n=$(cut -d' ' -f2 .vid/pages/cuts-tests); [ "$n" -gt 2 ] && [ "$(cat .vid/pages/cuts-tests)" = "$(git rev-parse HEAD) $n $n" ] || fail "$1: the two counts: $(cat .vid/pages/cuts-tests)"; said "$1, as many" ''
  cuts 2; said "$1, two more" "$((n + 2)), 2 more than in the list you approved: this plan of stages added them"; said "$1, written again" "$((n + 2)), 2 more than in the list you approved: this plan of stages added them"; cuts 1; said "$1, one more" "$((n + 1)), 1 more than in the list you approved: this plan of stages added it"
  cuts -1; said "$1, one fewer" "$((n - 1)), 1 fewer than in the list you approved: this plan of stages took it out"; cuts 2; git commit -q --allow-empty -m "$1"; said "$1, another commit since" ''
  cuts 2; sh "$CHECKS/pages.sh" stages > "$T/out" 2> "$T/err" || fail 'the plan is not picked'; [ ! -e .vid/pages/cuts-tests ] || fail "$1: the count stays when the plan is picked"; said "$1, picked" ''; }
all 'with the page'; [ -d .vid/pages/overview ] || fail 'no page of the project'
git rm -q --cached OVERVIEW.md; rm -rf OVERVIEW.md .vid/pages; git commit -qm 'no page'; all 'without it'; [ ! -f .vid/pages/overview/data.js ] || fail 'a page of the project'
