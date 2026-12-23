#!/bin/sh
# Purpose: selftest case — what a plan change does to `.vid/plan/later` (the testing strategy, part K), on ask-pull's toy, in GitHub manual, where
# the inventory is the version the team has, and in GitHub auto. A row moved into the step that was to show its part, or past it: the item
# ends, said in one line, and the part is the row's own again; moved so that the step no longer builds on the row's: refused, naming the
# item; moved where it still does: kept. A deploy-owed row that carries a part is retired: refused, naming it, until `later` gives the
# carried item another place. The row's parts in the new inventory: one gone ends its item, one whose words stand under another number takes
# that number, two that changed places both do, one reworded stays; each said in one line and nothing refused, an item already shown or given
# up the same. Said again by no later change. A new item's parts are read from the inventory as it is. An apply whose plan is the recorded
# one does the same (`land.sh step --if-new`). With no record, nothing of it is written or said. Env: CHECKS.
# selftest-reads: its fixture alone — the toy, the fake gh and the records it writes
set -eu
unset VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/ask-pull.sh"
LR=.vid/plan/later; LA=.vid/plan/later-at; SL='ViD plan: shown later — '
fail() { echo "later-plan ($MODE): $*" >&2; cat "$T/out" $LR >&2 2>/dev/null; exit 1; }
lat() { RC=0; sh "$CHECKS/plan.sh" later "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "refused: later $*"; }
chg() { sh "$CHECKS/event.sh" 'stage name=replan state=start session=ac-plan records=29' > /dev/null 2>&1; RC=0; sh "$CHECKS/plan.sh" change rows "$1" --trigger unknown --expect 'the same rows' > "$T/out" 2>&1 || RC=$?; sh "$CHECKS/event.sh" 'stage name=replan state=end session=ac-plan' > /dev/null 2>&1; }
rs() { sed "$@" .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md; }
# inv <awk program>: the inventory through it, committed, and in GitHub manual with the team, as an apply leaves it
inv() { awk -F'|' -v OFS='|' "$1" INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md; git commit -qam 'the inventory'; [ "$MODE" = auto ] || { sleep 1; git rev-parse HEAD > .vid/tw/applied; printf '%s\t%s\tapply\n' "$(git rev-parse HEAD)" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/tw/applied.log; sleep 1; }; }
row1() { inv '$1 == "ROW-001 " { $6 = " Each saved search gets one digest a day. Fails if '"$1"'. "; for (i = 7; i <= NF; i++) if ($i ~ /cases:/) $i = " cases: '"$2"'" } { print }'; }
rec() { printf '%b' "$1" > $LR; }
is() { printf '%b' "$1" | cmp -s - $LR || fail "$2: the record"; }
said() { [ "$(grep -c "^$SL" "$T/out")" = "$1" ] || fail "$3: not said in $1 line(s)"; [ -z "$2" ] || grep -qF -- "$SL$2" "$T/out" || fail "$3: not said: $2"; }
F2='(1) a job appears again in a later digest; (2) one search gets two digests on the same day'; C3='[1] two days in a row; [2] a job held over a day; [3] the mail service sends one digest twice'
for MODE in manual auto; do T=$T0/$MODE; mkdir -p "$T"; ac_project "$T/p" || fail 'the toy could not be made'
  [ "$MODE" = manual ] || printf 'setup-answered key=github-mode value="auto" words="auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup
  [ "$MODE" = auto ] || printf '%s\t2026-11-19T08:00:00Z\tseed\n' "$(cat .vid/tw/applied)" > .vid/tw/applied.log
  inv '$1 == "ROW-001 " { $0 = $0 " | cases: -" } { print }'; row1 "$F2" "$C3"; ac_plan || fail 'the plan could not be recorded'
  # a project of today: no record, nothing written, nothing said
  rs 's/^\(step S05 .*name: \)/\1the /'; chg 'a name'; [ "$RC" = 0 ] && [ ! -e $LR ] && [ ! -e $LA ] || fail 'no record: something is written'; said 0 '' 'no record'
  cp .vid/RUN-STATE.md "$T/rs0"; I0='ROW-001\t[3]\tS04\topen\tonly there\t-\n'; IC='ROW-012\t(1)\tROW-010\tcarried\ton the test site\t-\n'
  # moved into the step, and past it; then where the step still builds on it, and where it does not
  rec "$I0$IC"; rs -e 's/^\(step S02 .*\) ROW-001 /\1 /' -e 's/^\(step S04 .*\) ROW-002 /\1 ROW-002 ROW-001 /'; chg 'ROW-001 in S04'; [ "$RC" = 0 ] || fail 'a row moved into the step is refused'; is "$IC" 'moved into the step'
  said 1 "ROW-001 [3] is the row's own again: ROW-001 stands in S04, the step that was to show it" 'moved into the step'
  cat "$T/rs0" > .vid/RUN-STATE.md; chg 'back'; rec "$I0$IC"; rs -e 's/^\(step S02 .*\) ROW-001 /\1 /' -e '/^step S05 /{p;s/.*/step S06 | name: more | modules: digest | builds-on: S04 | rows: ROW-001 | lane: devagent/;}'; chg 'ROW-001 past S04'; [ "$RC" = 0 ] || fail 'a row moved past the step is refused'
  is "$IC" 'moved past the step'; said 1 "ROW-001 [3] is the row's own again: ROW-001 stands in S06, past S04, which was to show it" 'moved past the step'
  cat "$T/rs0" > .vid/RUN-STATE.md; chg 'back'; rec "$I0"; rs -e 's/^\(step S02 .*\) ROW-001 /\1 /' -e 's/^\(step S03 .*\) ROW-006 /\1 ROW-006 ROW-001 /'; chg 'ROW-001 in S03'; [ "$RC" = 0 ] || fail 'a row moved where the step builds on it is refused'; is "$I0" 'moved where it holds'; said 0 '' 'moved where it holds'
  cat "$T/rs0" > .vid/RUN-STATE.md; chg 'back'; rec 'ROW-001\t[3]\tS05\topen\tonly there\t-\n'; rs -e 's/^\(step S02 .*\) ROW-001 /\1 /' -e 's/^\(step S03 .*\) ROW-006 /\1 ROW-006 ROW-001 /'; chg 'ROW-001 in S03'
  [ "$RC" = 1 ] && grep -q '^ViD plan: refused — .*ROW-001 \[3\], to be shown by S05, which does not build on S03' "$T/out" || fail 'a row moved away from under its step is not refused'; is 'ROW-001\t[3]\tS05\topen\tonly there\t-\n' 'refused'
  cat "$T/rs0" > .vid/RUN-STATE.md
  # the deploy-owed row retired: refused until the carried part has another place
  rec "$IC"; cp INVENTORY.md "$T/i0"; inv '$1 == "ROW-010 " { next } { print }'; rs 's/^\(step S03 .*\) ROW-010 /\1 /'; chg 'ROW-010 retired'
  [ "$RC" = 1 ] && grep -q '^ViD plan: refused — .*retires a deploy-owed row that is to show a part of a row: ROW-012 (1), to be shown by ROW-010' "$T/out" || fail 'a deploy-owed row that carries a part is retired'; is "$IC" 'refused'
  cp "$T/i0" INVENTORY.md; git commit -qam 'back'; [ "$MODE" = auto ] || git rev-parse HEAD > .vid/tw/applied
  inv '$1 == "ROW-012 " { sub(/Fails if a page/, "Fails if (1) a page"); sub(/is missing a job or/, "is missing a job; (2) it is") } { print }'
  lat 'ROW-012:(1)' ROW-011 'on the live product'; is 'ROW-012\t(1)\tROW-011\tcarried\ton the live product\t-\n' 'a carried item given another row'; lat 'ROW-012:(1)' S04 'there too'; is 'ROW-012\t(1)\tS04\topen\tthere too\t-\n' 'a carried item given a step'
  lat 'ROW-012:(1)' ROW-011 'on the live product'
  inv '$1 == "ROW-010 " { next } { print }'; chg 'ROW-010 retired'; [ "$RC" = 0 ] || fail 'refused still'; cp .vid/RUN-STATE.md "$T/rs0"
  # the parts: the first failure gone, so the second is the first; two cases change places; one is reworded; one given up is renumbered too
  rm -f $LA; rec 'ROW-001\t(2)[3]\tS04\topen\tonly there\t-\nROW-001\t(1)\tS05\topen\tmore\t-\nROW-001\t[2]\tS04\truled\tx\tthe owner: no\nROW-001\t[1]\tS05\topen\ty\t-\n'
  row1 '(1) one search gets two digests on the same day' '[1] two days following; [2] The mail service sends  one digest twice; [3] a job held over a day'; rs 's/^\(step S05 .*name: \)/\1a /'; chg 'a name'
  [ "$RC" = 0 ] || fail 'a part renumbered is refused'; is 'ROW-001\t(1)[2]\tS04\topen\tonly there\t-\nROW-001\t[3]\tS04\truled\tx\tthe owner: no\nROW-001\t[1]\tS05\topen\ty\t-\n' 'the new numbers'
  said 4 'ROW-001 (2) is (1) now, its words the same; ROW-001 [3] is [2] now, its words the same' 'renumbered'; said 4 'ROW-001 no longer has (1), so nothing of it is left to be shown by S05' 'gone'
  said 4 'ROW-001 [2] is [3] now, its words the same' 'renumbered, given up'; said 4 'ROW-001 [1] has other words now, and keeps its place: two days following' 'reworded'
  cp $LR "$T/l0"; rs 's/^\(step S05 .*name: \)/\1b /'; chg 'a name'; said 0 '' 'a later change'; cmp -s $LR "$T/l0" || fail 'a later change changed it again'
  # the inventory moved with no plan change: a new item reads its parts, and the others', as they are; and so does an apply whose plan is the recorded one
  rec 'ROW-001\t(1)[2]\tS04\topen\tonly there\t-\n'
  row1 '(1) the digest is empty; (2) one search gets two digests on the same day' '[1] two days following; [2] The mail service sends  one digest twice; [3] a job held over a day'; lat 'ROW-001:(1)' S05 'the mail is read there'
  said 1 'ROW-001 (1) is (2) now, its words the same' 'a new item'; grep -q '^ROW-001	(2)\[2\]	S04	open' $LR && grep -q '^ROW-001	(1)	S05	open	the mail' $LR || fail 'a new item over old numbers'
  row1 '(1) one search gets two digests on the same day; (2) the digest is empty' '[1] two days following; [2] The mail service sends  one digest twice; [3] a job held over a day'
  awk '/^## The plan/ { s = 1; next } s && /^```vid-plan/ { b = 1; next } b && /^```/ { exit } b' .vid/RUN-STATE.md > "$T/blk"; n=$(grep -c '^plan-change ' .vid/metrics-events); printf 'none\n' > "$T/rv"
  RC=0; sh "$CHECKS/land.sh" step --plan-only --block "$T/blk" --if-new --why x --trigger unknown --expect x --review "$T/rv" --words yes > "$T/out" 2>&1 || RC=$?
  [ "$RC" = 0 ] && [ "$(grep -c '^plan-change ' .vid/metrics-events)" = "$n" ] || fail "the apply of the recorded plan ($RC)"; said 2 'ROW-001 (2) is (1) now' 'the apply of the recorded plan'; grep -q '^ROW-001	(1)\[2\]	S04	open' $LR || fail 'the apply of the recorded plan'
  # a number of two digits: the tenth failure is the ninth once the first is gone
  N9='b; (2) c; (3) d; (4) e; (5) f; (6) g; (7) h; (8) i'; row1 "(1) a; (2) ${N9%%;*}; (3) c; (4) d; (5) e; (6) f; (7) g; (8) h; (9) i; (10) the digest is empty; (11) k" "$C3"; rm -f $LR $LA; lat 'ROW-001:(10)' S05 'the mail is read there'
  row1 "(1) $N9; (9) the digest is empty; (10) k" "$C3"; rs 's/^\(step S05 .*name: \)/\1c /'; chg 'a name'; said 1 'ROW-001 (10) is (9) now, its words the same' 'the tenth'; grep -q '^ROW-001	(9)	S05	open' $LR || fail 'the tenth failure is not the ninth'
  cd "$T0"; done
echo 'later-plan: ok'
