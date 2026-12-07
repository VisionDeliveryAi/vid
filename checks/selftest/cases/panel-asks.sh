#!/bin/sh
# Purpose: selftest case — the asks in the owner's panel (FP-P1 §2, F-34 panel). On the toy of the board (fixtures/plan-page.sh), in
# GitHub manual: each `context ask` line of the call's lines gives one `asks` entry of list.json, its words and its command as the
# line has them, and each `context unit-ask` line one `pieceAsks` entry; no line, no entry; the asks become no queue item (the
# owner's records are as they were, and neither what ViD holds nor My to do names them); in GitHub auto both are empty, the same
# lines kept. Then the panel: its own tests of it (hooks/face, named FP-P1 F-34) all pass with Claude Code's test kit: the two
# groups at the end of My to do and of Waiting, My to do not empty while an ask stands, Waiting likewise, and a list.json written
# before (no such keys) read as none. Convicts on any of these. The panel's part is gated on the plugin's hooks/face/ beside
# checks/ and on a claude on PATH (exit 77 once the list's part passed). Env: CHECKS.
# selftest-reads: the files hooks/face/register.test.tsx — the file it reads by name
set -eu
command -v python3 >/dev/null 2>&1 || { echo 'needs python3 to read the JSON'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/plan-page.sh"
fail() { echo "panel-asks: $*" >&2; cat "$T/pw" >&2 2>/dev/null; exit 1; }
w_() { pp_write "$1"; [ "$PP_RC" = 0 ] || fail "next-page.sh write failed ($PP_RC)"; }
pp_toy "$T/toy"; pp_scene; mkdir -p .vid/decide/queue
printf 'Q1\tk1\tto do\tyou\tthe first\tan action\t-\t2026-11-18T09:00:00Z\t-\n' > .vid/decide/queue/backlog
printf 'sorted 2026-11-19T09:00:00Z\nstate sorted\n\nline todo 1.1 Q1\ntitle One\ndo Two\nwhat Three\n' > "$T/sorted"
# no ask line: no entry
w_ "$T/trig"
pj_is "[d['asks'], d['pieceAsks']]" '[[], []]' 'no ask line'
qs() { find .vid/decide -type f | sort | while read -r f; do cksum "$f"; done; }
qs > "$T/q0"
# two asks of tickets, one of a piece
cp "$T/trig" "$T/trig2"
printf 'context\task\t#2\tabc123def456\t/vid:vid-accept-step 2 abc123def456\n' >> "$T/trig2"
printf 'context\task\t#3\t0123456789ab\t/vid:vid-accept-step 3 0123456789ab\n' >> "$T/trig2"
printf 'context\tunit-ask\t#7\t4\tfedcba987654\tits step is S02, ticket #2: /vid:vid-accept-step 2 <commit>; the team rules are in its guide\n' >> "$T/trig2"
w_ "$T/trig2"
pj_is "d['asks']" '[{"what": "Ticket #2 asks ViD to decide whether its work is done, at commit abc123def456.", "command": "/vid:vid-accept-step 2 abc123def456"}, {"what": "Ticket #3 asks ViD to decide whether its work is done, at commit 0123456789ab.", "command": "/vid:vid-accept-step 3 0123456789ab"}]' 'the asks of tickets'
pj_is "d['pieceAsks']" '["Pull request #7 asks for a decision at fedcba987654: its step is S02, ticket #2: /vid:vid-accept-step 2 <commit>; the team rules are in its guide"]' 'the ask of a piece'
# no queue item, no answer: the owner's records as they were, and what ViD holds and My to do name none of them
qs > "$T/q1"; cmp -s "$T/q0" "$T/q1" || fail 'the asks changed the owner'"'"'s records'
pj_is "[[x['id'] for x in d['rest']['holds']], [x['n'] for x in d['todo']]]" '[["Q1"], ["1.1"]]' 'the asks are no item'
# the lines of the last call alone: an ask gone from the lines is gone from the list
awk -F'\t' '$3 != "#3"' "$T/trig2" > "$T/trig3"; w_ "$T/trig3"
pj_is "[[x['command'] for x in d['asks']], len(d['pieceAsks'])]" '[["/vid:vid-accept-step 2 abc123def456"], 1]' 'an ask the lines no longer hold'
# GitHub auto: both empty, the same lines kept
sed -i.bak '/github-mode/d' .vid/plan/setup; w_ "$T/trig2"
pj_is "[d['asks'], d['pieceAsks']]" '[[], []]' 'GitHub auto'
# the panel's part
P=$(cd "$CHECKS/.." && pwd -P); F="$P/hooks/face"
[ -f "$F/register.test.tsx" ] || { echo 'panel-asks: the list ok; the panel part needs the plugin'"'"'s hooks/face/'; exit 77; }
n=$(grep -c "^test('FP-P1 F-34 " "$F/register.test.tsx" || true); [ "$n" -ge 3 ] || fail "the panel has $n tests of FP-P1 F-34, not its 3"
command -v claude >/dev/null 2>&1 || { echo 'panel-asks: the list ok; the panel part needs claude on PATH for its test kit'; exit 77; }
mkdir -p "$T/khome"; set +e; ( cd "$P" && HOME="$T/khome" claude plugin test "$P" ) > "$T/out" 2>&1 < /dev/null; set -e
grep '^(fail) FP-P1 F-34 ' "$T/out" >&2 && fail 'a panel test of FP-P1 F-34 failed'
p=$(grep -c '^(pass) FP-P1 F-34 ' "$T/out" || true); [ "$p" = "$n" ] || { tail -n 20 "$T/out" >&2; fail "the kit passed $p of the $n tests of FP-P1 F-34"; }
echo "panel-asks: ok ($p panel tests)"
