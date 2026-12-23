#!/bin/sh
# Purpose: selftest case — a row that waits for the owner goes into no ticket (part I, "Limits nobody set"), in GitHub auto and in GitHub
# manual. On TW's toy, S02 holds ROW-018, `owed: owner-decision — OQ-3 pending`: the step's ticket is written with its other rows and without
# it, owes nothing for it while it waits, and the step's stage says the row waits for the owner's answer, so it closes over none; a step whose
# every row waits is no ticket owed, and writing it is refused in words that name the row. Answered (its test field says so no more), the row
# is owed: its step's open ticket takes it in. A row that waits and that a ticket already holds stays in it. Through the door a draft carries its own
# answer row, so ViD may not land it and the owner's one yes lands a row that waits for nothing. In GitHub manual a row answered after its step's last ticket closed goes
# out in a follow-up of its own, and the stage names it until it is in. Env: CHECKS.
# selftest-reads: its fixture alone — TW's toy and GitHub manual's, built in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
TT=$(mktemp -d); trap 'rm -rf "$TT"' EXIT; T=$TT/x; mkdir "$T"
export HOME="$TT/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
M=''; fail() { echo "limit-waits: $M: $*" >&2; tail -n 5 "$T/post" "$T/out" >&2 2>/dev/null; exit 1; }
WR=$CHECKS/writer.sh
at_() { [ "$M" = auto ] || git rev-parse HEAD > .vid/tw/applied; }   # GitHub manual: the applied version is this one
field() { awk -v r="$1" -v f="$2" 'index($0, r " ") == 1 { sub(/ \| owed: .*/, " | owed: " f) } { print }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md; grep -q "^$1 .* | owed: $2\$" INVENTORY.md || fail "$1's test field was not set"; g add -A && g commit -qm "$1: $2"; at_; }
sync_() { sh "$CHECKS/github.sh" spec-export > "$T/post" 2>&1 && sh "$CHECKS/github.sh" tw-sync >> "$T/post" 2>&1 || fail 'the export or the sync failed'; }
due() { sync_; sh "$WR" due > "$T/out" 2>&1 || fail 'writer.sh due failed'; }
newest() { awk '($1 == "published" || $1 == "amended") && / step=S02 / { l = $0 } END { print l }' .vid/tw/log | tr ' ' '\n' | sed -n 's/^rows=//p' | tr , '\n' | sort | paste -sd ' ' -; }
stage() { sh "$CHECKS/close.sh" stage 1 > "$T/out" 2>&1 || :; }
OD='owner-decision — OQ-3 pending'; W='row ROW-018 waits for the owner'"'"'s answer, not decided'
for M in auto manual; do T=$TT/$M; mkdir "$T"
  fm_toy "$T/toy" || fail 'the toy could not be made'
  if [ "$M" = auto ]; then printf 'setup-answered key=github-mode value="auto" words="auto" at=2026-11-19T09:10:00Z\n' >> .vid/plan/setup; grep -v '^issue-form:' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; fi
  # ROW-018 into S02, beside ten rows; ROW-019 alone in a step of its own, S06; both wait for the owner
  am_move ROW-018 S04 S02; pt_rs 's/^\(step S03 .*\) ROW-019 /\1 /'; pt_rs 's/^\(needs .*\) ROW-019 /\1 /'
  pt_rs '/^step S05 /{p;s/.*/step S06 | name: the waiting step | modules: digest | builds-on: S01 | rows: ROW-019 | lane: devagent/;}'; pt_rs '/^needs ROW-017 /{p;s/.*/needs ROW-019 | -/;}'
  sh "$CHECKS/plan.sh" change rows 'S02 takes ROW-018, S06 holds ROW-019' --trigger scope-change --evidence "commit:$(git rev-parse --short HEAD)" --expect 'the same rows' > "$T/out" 2>&1 || fail 'the plan change was refused'
  field ROW-018 "$OD"; field ROW-019 "$OD"; tw_ratify 'Yes, publish it' || fail 'the plan was not ratified again'
  # the step's ticket: its other rows, not the waiting one; it owes nothing while the row waits
  fm_prep S02 || fail 'the step ticket was refused'; sh "$CHECKS/github.sh" tw-post --words 'Yes, publish S02' "$FM_F" > "$T/post" 2>&1 || fail 'the ticket was not posted'
  N2=$(awk '$1 == "published" && / step=S02 / { print $2 }' .vid/tw/log); H='DIF-002 HOS-001 ROW-001 ROW-005 ROW-008 ROW-012 ROW-013 ROW-015 ROW-016 RULE-005 SEAM-002'
  [ "$(newest)" = "$H" ] || fail "the ticket holds $(newest)"; ! grep -v '^> step ' ".vid/tw/out/issue-$N2.md" | grep 'ROW-018' || fail 'the ticket names the waiting row'
  due; ! grep -q "S02\|amend $N2" "$T/out" || fail 'the step owes a ticket or an amendment while its row waits'
  stage; grep -qF "$W" "$T/out" || fail 'the stage does not say that a row waits for the owner'
  cp .vid/tw/handed "$T/handed"; tw_hand 'row ROW-018 accepted'; stage; ! grep -qF "$W" "$T/out" || fail 'the stage waits for a row accepted outside its tickets'; cp "$T/handed" .vid/tw/handed
  # a step whose every row waits: not due a readiness read, beside S03, which is; admitted,
  sh "$CHECKS/plan.sh" ready due > "$T/out" 2>&1 || fail 'plan.sh ready due failed'; grep -qx 'ready-due S03' "$T/out" || fail 'S03 is not due its reading'; ! grep -qx 'ready-due S06' "$T/out" || fail 'a step whose every row waits is due a reading'
  # no ticket is owed, and writing one is refused naming the row
  sh "$CHECKS/plan.sh" start S06 > "$T/out" 2>&1 || fail 'S06 was not admitted'; due; ! grep -q 'new step S06' "$T/out" || fail 'a step whose every row waits is owed a ticket'
  RC=0; sh "$WR" write step S06 > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] && grep -qF "or waits for the owner's answer (ROW-019)" "$T/out" || fail 'the refusal does not name the waiting row'
  # a row the ticket holds that comes to wait stays in it
  field ROW-005 "$OD"; tw_ratify 'Yes, go on' || :; am_amend "$N2" "Yes, amend #$N2" || [ "$(newest)" = "$H" ] || fail 'the ticket was not amended'; [ "$(newest)" = "$H" ] || fail "a row the ticket held left it: $(newest)"
  # answered: the row is owed, and the step's open ticket takes it in; S06 is owed its ticket
  field ROW-018 'spec-only — ticket'; field ROW-019 'spec-only — ticket'; tw_ratify 'Yes, go on' || fail 'the answered plan was not ratified'
  due; grep -qx "amend $N2" "$T/out" || fail 'the answered row is not owed'; grep -qx 'new step S06' "$T/out" || fail 'the answered step is not owed its ticket'
  am_amend "$N2" "Yes, amend #$N2" || fail 'the ticket was not amended'
  [ "$(newest)" = "$(echo "$H ROW-018" | tr ' ' '\n' | sort | paste -sd ' ' -)" ] || fail "the answered row is not in the ticket: $(newest)"
  stage; ! grep -qF "$W" "$T/out" || fail 'the stage still says the answered row waits'
  # through the door the draft carries its own answer, so the owner's one yes lands a row that waits for nothing: a ticket is owed it
  # (in GitHub manual once the apply brings it)
  due; ! grep -q "amend $N2" "$T/out" || fail 'the ticket is owed an amendment before the draft'
  R31='ROW-031 | behavior | REQ-005 | (process) | n/a | A digest is built in time. Fails if one is still not built 10 minutes after its hour. | REQ-005 | owed: spec-only — ticket'
  awk -v r="$R31" '{ print } /^ROW-020 [|]/ { print r }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
  { cat PRD.md; printf '\n### 2026-11-16 (the self-test)\n\n```vid-prd-answers\nA-309 | human | 2026-11-16 | Q: which limits does this change set? | A: a yes to this draft approves: ROW-031, a digest is built within 10 minutes, against a digest that comes after the morning | settles: REQ-005\n```\n'; } > "$T/p" && cat "$T/p" > PRD.md
  sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed '1d;$d' | sed 's/^\(step S02 .*rows: \)/\1ROW-031 /; s/^needs ROW-001 /needs ROW-001 ROW-031 /' > "$T/blk"; printf 'none\n' > "$T/rv"
  set -- --review "$T/rv" --why 'a digest built in time'; [ "$M" = manual ] || set -- "$@" --plan "$T/blk"; sh "$CHECKS/land.sh" draft "$@" > "$T/out" 2>&1 || fail 'the draft with its own answer was refused'
  n=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); RC=0; sh "$CHECKS/queue.sh" answer "draft:$n" --by RM yes REQ-005 > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] && grep -q "draft $n is the owner's to answer, and is asked" "$T/out" || fail 'ViD answered a draft that holds a limit nobody set'
  [ "$M" = auto ] || printf 'stage name=replan state=start session=call records=29 at=%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/metrics-events   # the call's stage, as vid-connect's start opens it
  sh "$CHECKS/queue.sh" control continue 'go on' > /dev/null 2>&1 || :; sh "$CHECKS/queue.sh" answer "draft:$n" yes 'Yes, with that limit' > "$T/out" 2>&1 || fail "the owner's yes did not land it"
  if [ "$M" = manual ]; then sh "$CHECKS/next.sh" pending > "$T/out" 2>&1 || :; grep -q "^pending$(printf '\t')added$(printf '\t')ROW-031" "$T/out" || fail 'the landed row does not wait for the apply'; at_
    pt_rs 's/^\(step S02 .*rows: \)/\1ROW-031 /'; pt_rs 's/^needs ROW-001 /needs ROW-001 ROW-031 /'   # the analysis places it
    sh "$CHECKS/plan.sh" change rows 'S02 takes ROW-031' --trigger scope-change --evidence "commit:$(git rev-parse --short HEAD)" --expect 'a row more' > "$T/out" 2>&1 && tw_ratify 'Yes, place it' || fail 'ROW-031 was not placed'; fi
  # GitHub manual: the step's open ticket takes the row in. GitHub auto: a landed row goes out in a ticket of its own once the open one is closed
  if [ "$M" = manual ]; then due; grep -qx "amend $N2" "$T/out" || fail 'the landed row is not owed: it waits'; am_amend "$N2" "Yes, amend #$N2" || fail 'the ticket was not amended with the landed row'
    newest | tr ' ' '\n' | grep -qx ROW-031 || fail "the landed row is not in the ticket: $(newest)"
  else echo CLOSED > "$FAKEGH/issues/$N2/state"; due; grep -qx 'new step S02' "$T/out" || fail 'the landed row is not owed a ticket: it waits'
    F=$(sh "$WR" write step S02 2> "$T/out") && grep -v '^> step ' "$F" | grep -q 'ROW-031' || fail 'the follow-up ticket does not hold the landed row'; fi
  [ "$M" = manual ] || continue
  # GitHub manual, a row that waits when its step's last ticket closes: nothing is owed for it while it waits; answered, a follow-up holding it
  # is owed, and the stage names it until it is in a ticket. ROW-033, deploy-owed and in no ticket either, waits for nobody: the follow-up owed holds it throughout (manual-owed-row-told)
  R32='ROW-032 | behavior | REQ-005 | (process) | n/a | A digest names its day. Fails if one names another day. | REQ-005 | owed: '"$OD"; R33='ROW-033 | behavior | REQ-005 | (process) | n/a | A digest leaves from the real sender. Fails if one leaves from another. | REQ-005 | owed: paid by /vid deploy gate 2'
  awk -v r="$R32" -v q="$R33" '{ print } /^ROW-031 [|]/ { print r; print q }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md; g add -A && g commit -qm 'ROW-032 and ROW-033'; at_
  echo CLOSED > "$FAKEGH/issues/$N2/state"; pt_rs 's/^\(step S02 .*rows: \)/\1ROW-032 ROW-033 /'; pt_rs 's/^needs ROW-001 /needs ROW-001 ROW-032 ROW-033 /'
  sh "$CHECKS/plan.sh" change rows 'S02 takes ROW-032 and ROW-033' --trigger scope-change --evidence "commit:$(git rev-parse --short HEAD)" --expect 'two rows more' > "$T/out" 2>&1 && tw_ratify 'Yes, place them' || fail 'ROW-032 and ROW-033 were not placed'
  W2='row ROW-032 waits for the owner'"'"'s answer, not decided'; I2='row ROW-032 is in no ticket yet, not decided'
  due; sh "$WR" due --why > "$T/out" 2>&1; grep -qx 'followup S02 ROW-033' "$T/out" || fail 'a closed step owes a ticket for a row that waits, or none for its deploy-owed row'; stage; grep -qF "$W2" "$T/out" && ! grep -qF "$I2" "$T/out" || fail 'the stage does not say that the row waits'
  field ROW-032 'spec-only — ticket'; tw_ratify 'Yes, go on' || fail 'the second answer was not ratified'
  due; grep -qx 'new step S02' "$T/out" || fail 'the answered row of a closed step is owed no ticket'; sh "$WR" due --why > "$T/out" 2>&1; grep -qx 'followup S02 ROW-032,ROW-033' "$T/out" || fail 'the follow-up owed is not the two rows no ticket held'
  stage; grep -qF "$I2" "$T/out" && grep -qF 'row ROW-033 is in no ticket yet, not decided' "$T/out" && ! grep -q 'ROW-032 waits' "$T/out" || fail 'the stage does not name the two rows in no ticket yet'
  sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || :; sh "$CHECKS/next.sh" triggers > "$T/out" 2>&1 || fail 'triggers failed'; grep '^move' "$T/out" | grep -qF 'publishes the follow-up of S02, the reset or reached tests of its closed ticket and its tests in no ticket yet, ROW-032,ROW-033, as writer.sh due owes it' || fail 'the move does not name the tests in no ticket yet'
  tw_hand 'row ROW-032 accepted'; sh "$WR" due --why > "$T/out" 2>&1; ! grep -q 'ROW-032' "$T/out" || fail 'a row accepted outside ViD is owed a ticket'; stage; ! grep -qF 'ROW-032' "$T/out" || fail 'the stage waits for a row accepted outside ViD'; grep -v '^row ROW-032 ' .vid/tw/handed > "$T/h" && cat "$T/h" > .vid/tw/handed
  fm_prep S02 || fail 'the follow-up was refused'; sh "$CHECKS/github.sh" tw-post --words 'Yes, publish it' "$FM_F" > "$T/post" 2>&1 || fail 'the follow-up was not posted'; [ "$(newest)" = 'ROW-032 ROW-033' ] || fail "the follow-up holds $(newest)"
  due; ! grep -q 'new step S02' "$T/out" || fail 'the follow-up is owed again'; stage; ! grep -qF "$I2" "$T/out" || fail 'the stage still says the row is in no ticket'
done
echo 'limit-waits: ok'
