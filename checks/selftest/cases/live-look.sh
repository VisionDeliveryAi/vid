#!/bin/sh
# Purpose: selftest case — the folders the panel is looked at with (LIVE-PANELS §12): fixtures/live-look.sh lays `Big
# project` and `Big DevAgent` in a folder it is given, each console whole JSON at a large project's size, each tab to look at with the line
# it ends in; `turn` writes both again, an entry more at the top of each list, the end's line where it was and no half file left; it starts
# no GitHub and no model, and lays nothing over a folder that is there. And the two halves of PACE-TAB held together: `Manual project`, whose
# records the real next-page.sh write and lib/pace.awk read, has the history `pace` in its list, the same line in Big project's console, its last day
# today and one test more a turn; and the panel's own reading of both files (hooks/face, by Claude Code's test kit) takes it: the days, three
# releases, a date at each period of both modes, a week-ago line with both its parts, the tab drawn. That part needs the plugin's
# hooks/face/ and a claude on PATH, and is said to be left out without them. Env: CHECKS.
# selftest-reads: the whole tree — hooks/face/'s sources, which read the two files
set -eu
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
fail() { echo "live-look: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
L="$CHECKS/selftest/fixtures/live-look.sh"; [ -f "$L" ] || fail 'no fixtures/live-look.sh'
# a gh or a claude started is written down; the kit's is the real one
KIT=$(command -v claude 2> /dev/null || true)
mkdir -p "$T/bin"; for p in gh claude; do printf '#!/bin/sh\necho started >> "%s/started"\nexit 1\n' "$T" > "$T/bin/$p"; chmod +x "$T/bin/$p"; done
PATH=$T/bin:$PATH; export PATH
V="$T/look/Big project/.vid/face/console.json"; D="$T/look/Big DevAgent/.vid-watch/console.json"
# n <file> <word>: how many of it the file holds
n() { grep -o "$2" "$1" | grep -c . || true; }
# holds <how many more>: each list's size, the newest entry first in it, and the end's line once a tab
holds() { for f in "$V" "$D"; do [ -f "$f" ] && [ ! -e "$f.new" ] || fail "turn $1: no whole file ${f##*/}"
    ! command -v python3 > /dev/null 2>&1 || python3 -c 'import json, sys
c = json.load(open(sys.argv[1])); k = int(sys.argv[2]); end = "the end of this tab"; vid = c.get("kind") == "vid"
b = c["board"]; msgs = c["messages"]["all"] if vid else []
assert len(c["cards"]) == 1000 + k and c["cards"][24]["what"] == end, "the decisions"
assert len(b["stages"]) == 9 and [len(s["waves"][0]["steps"]) if s["waves"] else 0 for s in b["stages"]] == [0, 0, 40 + k, 40, 40, 0, 0, 0, 0], "the steps"
assert len(b["done"]) == 15 and b["done"][14]["text"] == end and b["doneMore"] == 0, "what has been done"
assert not vid or (len(msgs) == 600 + k and msgs[24]["say"] == end and sum(m["open"] for m in msgs) == 15 and msgs[0]["sent"] > msgs[1]["sent"]), "the messages"
for d in ([x["file"] for x in c["devagents"]] if vid else [c]): assert len(d["agents"]) == 85 + k and len(d["log"]) == 200 + k, "a DevAgent"
assert not vid or len(c["devagents"]) == 3 and c["findings"]["md"].count("| high |") == 300 + k, "the findings"' "$f" "$1" 2> "$T/out" || fail "turn $1: ${f##*/} of $f"; done
  [ "$(n "$V" 'the end of this tab')" = 3 ] && [ "$(n "$D" 'the end of this tab')" = 2 ] || fail "turn $1: a tab's end is not there once"
  [ "$(n "$V" '"family":')" = $((1000 + $1)) ] && [ "$(n "$D" '"family":')" = $((1000 + $1)) ] && [ "$(n "$V" '"k":')" = $((600 + $1)) ] || fail "turn $1: the lists are not $1 longer"; }
# story <how many>: the one line of the history in both files, its last day today (the day before or after a midnight passed) and so many accepted
M="$T/look/Manual project/.vid/face/list.json"
story() { P=$(sed -n 's/^\("pace":.*\),$/\1/p' "$M"); [ -n "$P" ] && grep -qF -- ",$P," "$V" || fail "turn $1: the history is not one line in the list and the console"
  case $P in *"[\"$DAY\",$2,420,"*'],"releases":[{"n":0,'*|*"[\"$(date -u +%Y-%m-%d)\",$2,420,"*'],"releases":[{"n":0,'*) ;; *) fail "turn $1: the history does not end today with $2 of 420 accepted: $P" ;; esac
  grep -qF "\"rowsAccepted\":$2}" "$V" || grep -qF "\"rowsAccepted\":$2," "$V" || fail "turn $1: the Project tab counts other tests accepted than $2"; }
DAY=$(date -u +%Y-%m-%d); sh "$L" "$T/look" > "$T/out" 2>&1 || fail 'the folders were not laid'
holds 0; story 0 197; DAY=$(date -u +%Y-%m-%d); sh "$L" turn "$T/look" 2 0 > "$T/out" 2>&1 || fail 'a turn failed'; holds 2; story 2 199
# nothing of GitHub's: no folder names a place the panel reads, and nothing was started
! grep -qE '^(state|spec)-repo:' "$T/look/Big project/.vid/tw/settings" && [ ! -e "$T/look/Big DevAgent/watch-note.txt" ] || fail 'a folder names a place on GitHub to read'
[ ! -e "$T/started" ] || fail 'gh or claude was started'
# a folder that is there, and a turn of none, are refused
rc=0; sh "$L" "$T/look" > "$T/out" 2>&1 || rc=$?; [ "$rc" = 2 ] || fail 'a folder that is there was laid over'
rc=0; sh "$L" turn "$T/none" 1 0 > "$T/out" 2>&1 || rc=$?; [ "$rc" = 2 ] || fail 'a turn of no folder was not refused'
# the panel's reading of what the scripts wrote
P=$(cd "$CHECKS/.." && pwd -P); [ -f "$P/hooks/face/pace.ts" ] && [ -n "$KIT" ] || { echo 'live-look: ok (the panel'"'"'s reading left out: no hooks/face/ or no claude here)'; exit 0; }
mkdir -p "$T/kit"; cp -R "$P/hooks" "$P/.claude-plugin" "$T/kit/"; rm -f "$T/kit/.claude-plugin/marketplace.json"; find "$T/kit/hooks" -name '*.test.ts*' -exec rm -f {} +
{ echo "import { expect, test } from 'claude-code/testing'"; echo "import { parseConsole, tabsOf } from './consolemodel'"; echo "import { parseList } from './list'"
  echo "import { PERIODS, dayOf, finishLines, forecast } from './pace'"; echo "import { drawPace } from './pacedraw'"
  printf 'const CONSOLE: string = '; od -An -v -tx1 "$V" | tr -d ' \n' | sed 's/^/"/; s/$/"/'; echo; printf 'const LIST: string = '; od -An -v -tx1 "$M" | tr -d ' \n' | sed 's/^/"/; s/$/"/'; echo
  cat <<'TSX'
const text = (hex: string) => new TextDecoder().decode(Uint8Array.from({ length: hex.length / 2 }, (_, i) => parseInt(hex.slice(2 * i, 2 * i + 2), 16)))
test('PACE-TAB what the scripts wrote is what the panel reads', { timeoutMs: 60000 }, async () => {
  const c = parseConsole(text(CONSOLE)).value!, l = parseList(text(LIST)).value!, p = c.vid!.pace!
  expect(p === null).toBe(false)
  expect(l.pace).toEqual(p)
  expect(tabsOf(c).map(x => x[0]).slice(0, 2)).toEqual(['project', 'progress'])
  const end = p.days[p.days.length - 1]!, sum = (k: 'add' | 'back') => p.days.reduce((n, x) => n + x[k], 0)
  expect([end.done, end.plan, p.old, p.noDay, p.toPlace, sum('add'), sum('back'), p.releases.map(r => r.n)]).toEqual([199, 420, false, 0, 0, 20, 1, [0, 1, 2]])
  expect(p.releases.reduce((n, r) => n + r.days[r.days.length - 1]!.done, 0)).toBe(199)
  for (const mode of ['auto', 'manual'] as const)
    for (const k of PERIODS[mode]) {
      const f = forecast(p, end.d, k, mode)
      expect([mode, k, f.kind]).toEqual([mode, k, 'date'])
      // the period the look is made with: a week-ago line with the tests' part and the pace's
      if (k === 7) expect(finishLines(f, p, end.d, k, mode).map(x => x[0])).toEqual(['date', 'sum', 'moved', 'tests', 'pace'])
      const pic = (source: string, alt: string) => ({ source, alt })
      const words = JSON.stringify(drawPace({ Box: 'Box', Text: 'Text', Button: 'Button', pic, px: 900, now: end.d * 86400000 + 1 } as any, p, { mode, kept: k, names: {} }, { take: async () => undefined } as any))
      expect([words.includes('199 of 420 tests accepted'), words.includes('if the pace holds'), words.includes('1 opened again')]).toEqual([true, true, true])
    }
})
TSX
} > "$T/kit/hooks/face/joined.test.tsx"
set +e; ( cd "$T/kit" && "$KIT" plugin test "$T/kit" ) > "$T/out" 2>&1 < /dev/null; RC=$?; set -e
[ "$RC" = 0 ] && grep -q '^(pass) PACE-TAB what the scripts wrote' "$T/out" || fail "the panel does not read what the scripts wrote (the kit: exit $RC)"
echo 'live-look: ok, the panel reads what the scripts wrote'
