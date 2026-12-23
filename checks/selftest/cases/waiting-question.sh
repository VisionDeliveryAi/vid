#!/bin/sh
# Purpose: selftest case — an open question of PRD.md that planned rows wait on is put to the owner, in GitHub auto and in GitHub manual. On
# TW's toy, ROW-018 (in S02, beside other rows) and ROW-019 (alone in S06) are `owed: owner-decision — OQ-9 pending`, OQ-9 open in PRD.md: each
# sync prints one line naming the question, its rows and its words until an asked draft answers it, the status and the stage's refusal name
# them, and a row accepted already is not among them; a project with no such row prints nothing new. In GitHub manual a call offers no
# publish of S06, counts both rows as waiting for the owner, and shows the question. The draft holds ViD's answer as its own A- row, the carrier
# RESOLVED and the rows as they stand once answered, and passes the real pre-commit hook: drafted and not asked, the line stays; asked, it goes;
# declined, it is back with the owner's words; another draft replaces it, and the owner's one yes lands it: nothing waits. A row
# written as waiting for a question PRD.md holds RESOLVED is named with its answer, in the sync's and the status's line, until a draft that repairs it is asked. Env: CHECKS.
# selftest-reads: its fixture alone — TW's toy and GitHub manual's, built in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
TT=$(mktemp -d); trap 'rm -rf "$TT"' EXIT; T=$TT/x; mkdir "$T"
export HOME="$TT/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
M=''; fail() { echo "waiting-question: $M: $*" >&2; tail -n 60 "$T/out" >&2 2>/dev/null; exit 1; }
QS=$CHECKS/queue.sh; TB=$(printf '\t'); W='how many links may a user open a day? ViD proposes 100.'
at_() { [ "$M" = auto ] || git rev-parse HEAD > .vid/tw/applied; }
field() { awk -v r="$1" -v f="$2" 'index($0, r " ") == 1 { sub(/ \| owed: .*/, " | owed: " f) } { print }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md; grep -q "^$1 .* | owed: $2\$" INVENTORY.md || fail "$1's test field was not set"; }
sync_() { sh "$QS" sync > "$T/out" 2>&1 || fail 'the sync failed'; }
says() { sync_; [ "$(grep -c '^waiting-question ' "$T/out")" = 1 ] && grep -qxF "waiting-question OQ-9 $1 — $W${2:-}" "$T/out" || fail "the sync does not say it: $1${2:-}"; }
silent() { sync_; ! grep -q '^waiting-question ' "$T/out" || fail "a line: $1"; }
status() { VID_STATUS_KEEP=1 sh "$QS" status > "$T/out" 2>&1 || fail 'the status failed'; grep -qxF "rows wait for the owner: ROW-018, ROW-019 on OQ-9, $W ($1)" "$T/out" || fail "the status does not say: $1"; }
# draft <A- id> <the answer> [--replaces <n>]: the answer, its carrier and the rows once answered; DN its number
draft() { _a=$1; _t=$2; shift 2; sed "s/^VID-QUESTION: (OQ-9) .*/RESOLVED: (OQ-9) $_a — how many links may a user open a day?/" PRD.md > "$T/p"; cat "$T/p" > PRD.md
  printf '\n### 2026-11-16 (the self-test, %s)\n\n```vid-prd-answers\n%s | human | 2026-11-16 | Q: how many links may a user open a day? | A: a yes to this draft approves: %s | settles: REQ-001\n```\n\nreview: delta, round 1, 0 findings\n' "$_a" "$_a" "$_t" >> PRD.md
  field ROW-018 'spec-only — ticket'; field ROW-019 'spec-only — ticket'; printf 'none\n' > "$T/rv"; RC=0; sh "$CHECKS/land.sh" draft --review "$T/rv" --why 'seen: the old words ; right: the links a user may open a day ; stays: the rest' "$@" > "$T/out" 2>&1 || RC=$?
  [ "$RC" = 0 ] || fail "the draft was refused"; DN=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); grep -q '^VID-QUESTION: (OQ-9)' PRD.md || fail 'the draft did not put PRD.md back'; }
for M in auto manual; do T=$TT/$M; mkdir "$T"; : > "$T/out"
  fm_toy "$T/toy" || fail 'the toy could not be made'
  if [ "$M" = auto ]; then printf 'setup-answered key=github-mode value="auto" words="auto" at=2026-11-19T09:10:00Z\n' >> .vid/plan/setup; grep -v '^issue-form:' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; fi
  # the hook a landing's commits pass is the real one; the courts it runs are stand-ins
  mkdir -p checks/hooks; for c in placement conformance imports seams inventory census design-cite prd harness; do printf '#!/bin/sh\n# Purpose: stub court %s\necho "%s ok"\n' "$c" "$c" > "checks/$c.sh"; done
  cp "$CHECKS/hooks/pre-commit" checks/hooks/; cp "$CHECKS/labels.sh" "$CHECKS/lawfiles" checks/; g add -A && g commit -qm 'the courts'; git config core.hooksPath checks/hooks
  am_move ROW-018 S04 S02; pt_rs 's/^\(step S03 .*\) ROW-019 /\1 /'; pt_rs 's/^\(needs .*\) ROW-019 /\1 /'
  pt_rs '/^step S05 /{p;s/.*/step S06 | name: the waiting step | modules: digest | builds-on: S01 | rows: ROW-019 | lane: devagent/;}'; pt_rs '/^needs ROW-017 /{p;s/.*/needs ROW-019 | -/;}'
  sh "$CHECKS/plan.sh" change rows 'S02 takes ROW-018, S06 holds ROW-019' --trigger scope-change --evidence "commit:$(git rev-parse --short HEAD)" --expect 'the same rows' > "$T/out" 2>&1 || fail 'the plan change was refused'
  printf '\nVID-QUESTION: (OQ-9) %s\n' "$W" >> PRD.md; grep -q '^## Appends' PRD.md || printf '\n## Appends\n' >> PRD.md; g add -A && g commit -qm 'OQ-9'; at_
  silent 'an open question no row waits on'; VID_STATUS_KEEP=1 sh "$QS" status > "$T/out" 2>&1; ! grep -q '^rows wait' "$T/out" || fail 'the status names a question no row waits on'
  field ROW-018 'owner-decision — OQ-9 pending'; field ROW-019 'owner-decision — OQ-9 pending'; g add -A && g commit -qm 'two rows wait'; at_; tw_ratify 'Yes, publish it' || fail 'the plan was not ratified again'
  # nothing asked: each sync says it, the status and the stage too
  says ROW-018,ROW-019; says ROW-018,ROW-019; status 'not asked yet'; sh "$QS" waiting > "$T/out" 2>&1; [ "$(cat "$T/out")" = "waiting-question OQ-9 ROW-018,ROW-019 — $W" ] || fail 'waiting prints another line'
  cp .vid/tw/handed "$T/h"; tw_hand 'row ROW-018 accepted'; says ROW-019; cp "$T/h" .vid/tw/handed
  sh "$CHECKS/close.sh" stage 1 > "$T/out" 2>&1 || :; for r in ROW-018 ROW-019; do case $r in ROW-019) grep -q 'ROW-019 waits' "$T/out" || continue ;; esac; grep -qF "row $r waits for the owner's answer, not decided (OQ-9)" "$T/out" || fail "the stage's refusal does not name the question of $r"; done
  if [ "$M" = manual ]; then sh "$CHECKS/next.sh" triggers > "$T/out" 2>&1 || fail 'triggers failed'; ! grep -q "^move${TB}publish${TB}S06" "$T/out" && grep -q "^move${TB}publish${TB}S02" "$T/out" || fail 'a step whose every row waits is offered for publish, or S02 is not'
    grep -qx "count${TB}waiting${TB}2" "$T/out" && grep -qx "counted${TB}waiting${TB}ROW-019${TB}step S06, waits for the owner on OQ-9" "$T/out" && ! grep -q "^counted${TB}unpublished${TB}ROW-01[89]" "$T/out" || fail 'the waiting rows are not counted as waiting'
    grep -qxF "context${TB}waiting-question${TB}OQ-9 ROW-018,ROW-019 — $W" "$T/out" || fail 'the call does not show the question'; fi
  # the draft: drafted alone it says nothing to the owner; asked, the line goes; declined, it is back with their words
  draft A-310 '100'; says ROW-018,ROW-019; sh "$QS" ask draft "$DN" > "$T/out" 2>&1 || fail 'the draft was not asked'; silent 'the draft is asked'; status "asked with draft $DN"; grep -q "^draft:$DN$TB" .vid/decide/queue/items || fail 'no line for the owner'
  sh "$QS" answer "draft:$DN" no 'Not yet' > "$T/out" 2>&1 || fail 'the no was refused'; says ROW-018,ROW-019 "; draft $DN asked it, and the owner said no: Not yet"; status "declined with draft $DN"
  D1=$DN; draft A-310 '50'; D2=$DN; sh "$QS" ask draft "$D2" > "$T/out" 2>&1; silent 'the second draft is asked'; draft A-310 '60' --replaces "$D2"; says ROW-018,ROW-019 "; draft $D1 asked it, and the owner said no: Not yet"; sh "$QS" ask draft "$DN" > "$T/out" 2>&1; silent 'the third draft is asked'
  [ "$M" = auto ] || printf 'stage name=replan state=start session=call records=29 at=%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/metrics-events
  sh "$QS" control continue 'go on' > /dev/null 2>&1 || :; sh "$QS" answer "draft:$DN" yes 'Yes, 60' > "$T/out" 2>&1 || fail "the owner's yes did not land it"
  grep -q '^RESOLVED: (OQ-9) A-310' PRD.md && [ "$(grep -c 'owner-decision' INVENTORY.md)" = 0 ] || fail 'the answer or its rows did not land'; silent 'the question is answered'
  at_; if [ "$M" = manual ]; then sh "$CHECKS/next.sh" triggers > "$T/out" 2>&1 || fail 'triggers failed'; grep -q "^move${TB}publish${TB}S06" "$T/out" && ! grep -q 'waiting' "$T/out" || fail 'the answered step is not offered for publish, or a row still waits'; fi
  # the question answered, a row still written as waiting for it: each sync and the status name the row and the answer, until a draft that repairs it is asked, or it is repaired
  ! grep -q '^answered-question ' "$T/out" || fail 'an answered question no row waits on is named'
  # an asked draft of another row, made before, is no repair of it
  sed 's/^\(ROW-012 | .*\)The listings at/\1The listings, at/' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md; printf 'none\n' > "$T/rv"; sh "$CHECKS/land.sh" draft --review "$T/rv" --why 'a comma; seen: no comma ; right: a comma ; stays: the rest' > "$T/out" 2>&1 || fail 'the draft of another row was refused'
  DN=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); sh "$QS" ask draft "$DN" > "$T/out" 2>&1 || fail 'the draft of another row was not asked'; field ROW-019 'owner-decision — OQ-9 pending'; g add -A && g commit -qm 'ROW-019 waits again'; at_; tw_ratify 'Yes, it waits' || fail 'the plan was not ratified again'
  A='A-310 — how many links may a user open a day?'; sync_; [ "$(grep -c '^answered-question ' "$T/out")" = 1 ] && grep -qxF "answered-question OQ-9 ROW-019 — $A" "$T/out" && ! grep -q '^waiting-question ' "$T/out" || fail 'the sync does not name the row whose question is answered'
  VID_STATUS_KEEP=1 sh "$QS" status > "$T/out" 2>&1 || fail 'the status failed'; grep -qxF "rows still wait on an answered question: ROW-019 on OQ-9, $A" "$T/out" && ! grep -q '^rows wait for the owner' "$T/out" || fail 'the status does not name it'
  field ROW-019 'spec-only — ticket'; printf 'none\n' > "$T/rv"; sh "$CHECKS/land.sh" draft --review "$T/rv" --why 'the row as its answer settles it; seen: the row waits on an answered question ; right: the row as its answer settles it ; stays: the rest' > "$T/out" 2>&1 || fail 'the repair was refused'; DN=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out")
  grep -q '^ROW-019 .*owner-decision' INVENTORY.md || fail 'the draft did not put the row back'; sync_; grep -q '^answered-question OQ-9' "$T/out" || fail 'the line goes before the repair is asked'
  sh "$QS" ask draft "$DN" > "$T/out" 2>&1 || fail 'the repair was not asked'; sync_; ! grep -q '^answered-question ' "$T/out" || fail 'the line stays while its repair is asked'
done
echo 'waiting-question: ok'
