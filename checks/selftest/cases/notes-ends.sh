#!/bin/sh
# Purpose: selftest case — every note has its end (`checks/inventory.sh notes`). On a small project: a project without NOTES.md is asked
# nothing, silently, even where a row's fail-if is cut off; each kind of end is taken (a row, its numbered failure, its case, a hostility row,
# a rule's case, an answer, an open question of PRD.md and of RUN-STATE, words of the grading checklist, `none: <why>`, several with commas).
# Refused and named, exit 1: no end, `none:` with no words, a row that is gone, a failure and a case that do not exist, an answer, a question
# never asked, a word that is nothing, and `owed` once INVENTORY.md at HEAD has a row of the note's item; `owed` before that is OWED and
# refuses nothing, and a note of an item with no row, or of none, is not asked for its end. Two NOTE lines refuse nothing: a `cases:` list that
# skips a number, a fail-if cut off (its last word or, and, a comma, or a number). A question answered since,
# of PRD.md or of the run record, is a NOTE too: the owner answering stops no plan and no landing. In every mode the same script stops two things: a plan is
# not recorded (plan.sh change, TW's toy) and a draft is not made (land.sh draft's dry run, in GitHub auto and in GitHub manual) while a
# note's end is missing or dangling, the refusal naming it; repaired, both go on: a draft whose new row made the note dangle lands once the
# note is repaired beside it, and HEAD's NOTES.md holds the repaired line, in the PRD's commit, never the law's. Env: CHECKS.
# selftest-reads: its fixture alone — a small project, TW's toy and GitHub manual's, built in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
TT=$(mktemp -d); trap 'rm -rf "$TT"' EXIT; T=$TT/auto; mkdir "$T"
export HOME="$TT/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "notes-ends: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
GIT_CEILING_DIRECTORIES=$TT; export GIT_CEILING_DIRECTORIES
IV=$CHECKS/inventory.sh
mkdir -p "$T/p/.vid"; cd "$T/p"; printf '.vid/\n' > .gitignore; g init -q
printf -- '- Q4 · asked 2026-12-01T09:00:00Z · gates all remaining work · how many searches may a user keep?\n' > .vid/RUN-STATE.md
printf '# Checklist\n\n- **Harness attacks.** Check the harness itself.\n' > GRADING-CHECKLIST.md
printf '# PRD\n\n```vid-prd-answers\nA-031 | human | 2026-12-01 | Q: how long? | A: a day\n```\n\nVID-QUESTION: (OQ-5) how many?\nRESOLVED: (OQ-6) A-031 — a day\n' > PRD.md
inv() { printf '# Inventory\n\n```vid-inventory\ngrammar: 0.9.3\n%s\nROW-013 | behavior | send | user | n/a | One mail goes out. Fails if none does. | REQ-003 | owed: spec-only — ticket\nhostility | HOS-4 | send twice | protects: REQ-002 | disable: the check | owed: guard-first — its guard\nrule | RULE-7 | each send reads consent | sites: every send | 1 | owed: census-armed — none yet | origin: INV-001 | cases: [1] a retry; [2] a batch\n```\n' "$1" > INVENTORY.md; }
P12='ROW-12 | behavior | send | user | n/a | The mail goes out once a day. Fails if'; Q12='| REQ-002 | owed: spec-only — ticket'
R12="$P12 (1) it goes twice; (2) it never goes. $Q12 | cases: [1] at midnight; [2] after a restart; [3] while it is read"
nt() { RC=0; sh "$IV" notes > "$T/out" 2>&1 || RC=$?; }
# no NOTES.md: nothing asked, silent
inv "$P12 it goes twice or $Q12"; nt; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail 'a project with no NOTES.md was asked something'
inv "$R12"
n=0; printf '# Notes\n\n' > NOTES.md
for e in 'ROW-12' 'ROW-12 (2)' 'ROW-12 [3]' 'ROW-12 (1) [2]' 'HOS-4' 'RULE-7' 'RULE-7 [2]' 'A-031' 'OQ-5' 'Q4' 'Harness attacks' 'none: the mail is read nowhere else, so nobody sees it' 'ROW-12 (1), HOS-4, none: the rest, a typo, is harmless'; do
  n=$((n + 1)); printf 'N-%s | REQ-002 | it goes twice | after a restart | end: %s\n' "$n" "$e" >> NOTES.md; done
nt; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = "notes: $n read, gaps=0 owed=0" ] || fail 'a good end is refused'
# each bad end, refused and named
bad() { printf 'N-21 | REQ-002 | it goes twice, after a restart%s\n' "$1" > NOTES.md; nt; [ "$RC" = 1 ] && grep -qxF -- "GAP  N-21 (REQ-002) — $2" "$T/out" && grep -qx 'notes: 1 read, gaps=1 owed=0' "$T/out" || fail "not refused, or not so named: [$1]"; }
NE='it has no end: name the row, the case, the answer or the question that holds it, or none: <why>'
bad '' "$NE"; bad ' | end:' "$NE"; bad ' | end: none:' 'none: has no words: say why'; bad ' | end: none' 'none: has no words: say why'
bad ' | end: ROW-99' 'dangling: ROW-99 is no row of INVENTORY.md (retired, or never written)'
bad ' | end: ROW-1' 'dangling: ROW-1 is no row of INVENTORY.md (retired, or never written)'
bad ' | end: HOS-4, ROW-12 (3)' 'dangling: ROW-12 has no failure (3)'; bad ' | end: ROW-12 [4]' 'dangling: ROW-12 has no case [4]'; bad ' | end: RULE-7 [3]' 'dangling: RULE-7 has no case [3]'
bad ' | end: A-032' 'dangling: A-032 is no answer of PRD.md'; bad ' | end: OQ-7' 'dangling: OQ-7 is no open question of PRD.md'
bad ' | end: Q5' 'dangling: Q5 is no open question of RUN-STATE'; bad ' | end: decided' 'dangling: "decided" is no row, answer, open question or line of GRADING-CHECKLIST.md'
mv .vid/RUN-STATE.md .vid/rs; bad ' | end: Q4' 'dangling: Q4 is no open question of RUN-STATE'; mv .vid/rs .vid/RUN-STATE.md
# a question answered since is a NOTE, never a gap: RESOLVED in PRD.md, under the run record's next number, or among the queue's; one never asked stays a gap
was() { printf 'N-21 | REQ-002 | it goes twice, after a restart | end: ROW-12, %s\n' "$1" > NOTES.md; nt; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = "$(printf 'NOTE  N-21 (REQ-002) — its question %s is answered: give it its end with the next change that touches its item\nnotes: 1 read, gaps=0 owed=0' "$1")" ] || fail "an answered question stops, or is not noted: $1"; }
was OQ-6; cp .vid/RUN-STATE.md .vid/rs; printf 'questions: 1 open · next Q5\n' >> .vid/RUN-STATE.md; was Q3; bad ' | end: Q5' 'dangling: Q5 is no open question of RUN-STATE'; mv .vid/rs .vid/RUN-STATE.md
mkdir -p .vid/decide/queue; printf 'own:1\tQ7\t2026-12-01T09:00:00Z\n' > .vid/decide/queue/ids; was Q7; bad ' | end: Q8' 'dangling: Q8 is no open question of RUN-STATE'; rm -r .vid/decide
# owed: before the ratification (no row of the item at HEAD) and after it; an item with no row, and a note with none
printf 'N-1 | REQ-002 | it goes twice | end: owed\nN-2 | REQ-009 | not derived yet | end: owed\nN-3 | REQ-009 | no end yet\nN-4 | - | a thought | end: owed\n' > NOTES.md
nt; [ "$RC" = 0 ] && grep -qxF 'OWED  N-1 (REQ-002) — its end is owed: give it before the sitting' "$T/out" && [ "$(grep -c . "$T/out")" = 2 ] || fail 'owed, before the rows are ratified'
g add -A && g commit -qm 'the rows'; nt; [ "$RC" = 1 ] && grep -qxF 'GAP  N-1 (REQ-002) — its end is owed, and INVENTORY.md is ratified for REQ-002' "$T/out" && [ "$(grep -c . "$T/out")" = 2 ] || fail 'owed, once the rows are ratified'
# the two NOTE lines
printf 'N-1 | REQ-002 | it goes twice | end: ROW-12\n' > NOTES.md
inv "${R12% | cases:*} | cases: [1] at midnight; [3] while it is read"; nt; [ "$RC" = 0 ] && grep -qxF 'NOTE  ROW-12 — its cases skip a number: [2] is missing' "$T/out" || fail 'a skipped case number'
for w in 'it goes twice or' 'it goes twice, and.' '(1) it goes twice; (2)' 'it goes twice,'; do inv "$P12 $w $Q12"; nt
  [ "$RC" = 0 ] && grep -qF 'NOTE  ROW-12 — its fail-if is cut off: it ends "' "$T/out" || fail "a fail-if cut off at [$w]"; done
inv "$P12 the error is older than 5. $Q12"; nt; ! grep -q '^NOTE' "$T/out" || fail 'a fail-if that ends in a number is called cut off'

# a plan is not recorded, in GitHub auto's toy; plan.sh change is the same in develop and in GitHub manual
tw_toy "$T/toy"; tw_skel || fail "the skeleton round failed: $(cat "$T/werr" "$T/sk" 2>/dev/null | tail -n 3)"
H0=$(grep -c '^plan-change ' .vid/metrics-events)
pc() { RC=0; sh "$CHECKS/plan.sh" change other 'kept as it is' --trigger initial --expect 'nothing moves' > "$T/out" 2>&1 || RC=$?; }
printf 'N-1 | REQ-005 | lost while a feed is down | end: ROW-999\n' > NOTES.md; pc
[ "$RC" != 0 ] && grep -qF 'ViD plan: refused — NOTES.md: 1 note(s) with no end, or one that is not there' "$T/out" && grep -qF 'N-1 (REQ-005) — dangling: ROW-999' "$T/out" || fail 'a plan was recorded over a dangling note'
[ "$(grep -c '^plan-change ' .vid/metrics-events)" = "$H0" ] || fail 'the refused change was recorded'
sed '/^ROW-015 /s/ fails if .* | REQ-005 / fails if (1) a feed outage loses a saved search; (2) a re-read resets its time. | REQ-005 /' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md; grep -q '^ROW-015 .*; (2) ' INVENTORY.md || fail 'ROW-015 was not numbered'
printf 'N-1 | REQ-005 | lost while a feed is down | end: ROW-015 (2)\n' > NOTES.md; g add -A && g commit -qm 'the note' && tw_ratify 'Yes, again' || fail 'the plan was not ratified again'
pc; [ "$RC" = 0 ] || fail 'the repaired note still refuses the plan'
# a draft that takes the row's second failure away leaves the note dangling
drop() { sed 's/ (1) a feed outage loses a saved search; (2) a re-read resets its time\./ a feed outage loses a saved search./' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md; ! git diff --quiet -- INVENTORY.md || fail 'the row was not changed'; }
dr() { printf 'none\n' > "$T/rv"; RC=0; sh "$CHECKS/land.sh" draft --review "$T/rv" --why 'seen: the old words ; right: one failure less ; stays: the rest' "$@" > "$T/out" 2>&1 || RC=$?; }
drop; dr; [ "$RC" != 0 ] && grep -qF 'NOTES.md: 1 note(s) with no end, or one that is not there (N-1 (REQ-005) — dangling: ROW-015 has no failure (2))' "$T/out" || fail 'GitHub auto: the draft was made over a dangling note'
[ -z "$(ls .vid/decide/drafts 2>/dev/null)" ] || fail 'GitHub auto: the refused draft was made'
git checkout -q -- INVENTORY.md
# the second failure goes into a new row: the note dangles and the draft is refused; with the note repaired beside the row the same draft is
# made and lands, and HEAD's NOTES.md holds the repaired line, committed with the PRD's group, never beside the law
split_() { drop; awk -v r="$1" '{ print } /^ROW-020 [|]/ { print r }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md; grep -q '^ROW-031 ' INVENTORY.md || fail 'the new row was not added'; }
note() { sed "s/^\(N-1 .* end: \).*/\1$1/" NOTES.md > "$T/n" && cat "$T/n" > NOTES.md; }
landed() { [ "$RC" = 0 ] || fail "$1: the draft was refused though its note is repaired"; n=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); [ -n "$n" ] || fail "$1: no draft was made"
  grep -q "end: $2\$" NOTES.md || fail "$1: the draft did not put NOTES.md back"; B=$(git rev-parse HEAD); RC=0; sh "$CHECKS/land.sh" "$n" --words 'Yes, land it' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "$1: the landing was refused"
  git show HEAD:NOTES.md | grep -q '^N-1 .* end: ROW-031$' && git show HEAD:INVENTORY.md | grep -q '^ROW-031 ' || fail "$1: HEAD lacks the repaired note or its row"
  C=$(git log -1 --format=%H "$B..HEAD" -- NOTES.md); [ -n "$C" ] && git log -1 --format=%s "$C" | grep -q ', the PRD: ' && [ "$(git show --name-only --format= "$C")" = NOTES.md ] || fail "$1: the note is not committed with the PRD's group"; }
R31='ROW-031 | behavior | REQ-005 | (process) | n/a | A re-read keeps the last-digest time. Fails if a re-read resets it. | REQ-005 | owed: spec-only — ticket'
sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed '1d;$d' | sed 's/^\(step S02 .*RULE-005\) /\1 ROW-031 /; s/^\(needs ROW-001 .*RULE-005\) /\1 ROW-031 /' > "$T/plan"; grep -q 'ROW-031' "$T/plan" || fail 'ROW-031 is in no step'
split_ "$R31"; dr --plan "$T/plan"; [ "$RC" != 0 ] && grep -qF '(N-1 (REQ-005) — dangling: ROW-015 has no failure (2))' "$T/out" && [ -z "$(ls .vid/decide/drafts 2>/dev/null)" ] || fail 'GitHub auto: a draft was made whose new row leaves a note dangling'
note ROW-031; dr --plan "$T/plan"; sh "$CHECKS/queue.sh" control continue 'go on' > /dev/null 2>&1 || :; landed 'GitHub auto' 'ROW-015 (2)'
# a note that ends on ViD's own question, a draft made while it is open, then the owner's answer: the draft lands, and the plan is recorded
late() { _m=$1; _i=$2; shift 2; sh "$CHECKS/queue.sh" ask own 'How long may a digest be late?' > "$T/out" 2>&1 && sh "$CHECKS/queue.sh" sync > "$T/out" 2>&1 || fail "$_m: the question was not asked"
  Q=$(awk -F'\t' '$1 ~ /^own:/ { print $2; exit }' .vid/decide/queue/ids); [ -n "$Q" ] || fail "$_m: the question has no number"; note "$Q"; g add NOTES.md && g commit -qm 'the note waits'
  awk -v r="ROW-032 | behavior | $_i | (process) | n/a | A digest names its day. Fails if it names another. | $_i | owed: spec-only — ticket" '{ print } /^ROW-031 [|]/ { print r }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
  dr "$@"; [ "$RC" = 0 ] || fail "$_m: the draft was refused over an open question"; n=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out")
  RC=0; sh "$CHECKS/queue.sh" answer "$Q" 'A day at most' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "$_m: the answer was refused"; sh "$CHECKS/queue.sh" sync > /dev/null 2>&1 || :; ! grep -q "^- $Q " .vid/RUN-STATE.md || fail "$_m: the question is still open"
  RC=0; sh "$CHECKS/land.sh" "$n" --words 'Yes, land it' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && git show HEAD:INVENTORY.md | grep -q '^ROW-032 ' || fail "$_m: a note whose question was answered stops the landing"
  sh "$CHECKS/inventory.sh" notes > "$T/out" 2>&1 && grep -q "^NOTE  N-1 .* its question $Q is answered" "$T/out" || fail "$_m: the answered question is not noted"; }
sed 's/^\(step S02 .*\) ROW-031 /\1 ROW-031 ROW-032 /; s/^\(needs ROW-001 .*\) ROW-031 /\1 ROW-031 ROW-032 /' "$T/plan" > "$T/plan2"; late 'GitHub auto' REQ-005 --plan "$T/plan2"; pc; [ "$RC" = 0 ] || fail 'a note whose question was answered stops the plan'
# GitHub manual: the same dry run, in a folder of its own
T=$TT/manual; mkdir "$T"; mn_project "$T/m"; printf 'N-1 | REQ-002 | asked to sign in | end: ROW-007 (1)\nN-2 | REQ-002 | in a second tab | end: ROW-007\n' > NOTES.md
sed 's/^\(ROW-007 .*\) (entry: the digest)\./\1. Fails if (1) it asks to sign in; (2) it opens nothing./' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md; grep -q '^ROW-007 .*; (2) ' INVENTORY.md || fail 'ROW-007 was not numbered'
g add -A && g commit -qm 'the notes'; AP=$(git rev-parse HEAD)
N1=$(gh_issue 'Skeleton'); mn_ticket "$N1" S01 skeleton ROW-003 ROW-004 > "$T/t1"; gh_writing "$N1" "$T/t1" body 2; printf '%s S01\n' "$N1" > "$T/register"
mn_switch --applied "$AP" --words 'yes, ratify'; [ "$MN_RC" = 0 ] || { cp "$T/mo" "$T/out"; fail "the switch exited $MN_RC"; }
sed 's/ Fails if (1) it asks to sign in; (2) it opens nothing\./ Fails if it opens nothing./' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md; dr
[ "$RC" != 0 ] && grep -qF 'NOTES.md: 1 note(s) with no end, or one that is not there (N-1 (REQ-002) — dangling: ROW-007 has no failure (1))' "$T/out" || fail 'GitHub manual: the draft was made over a dangling note'
[ ! -d .vid/decide/drafts/1 ] || fail 'GitHub manual: the refused draft was made'
git checkout -q -- INVENTORY.md
drop() { sed 's/ Fails if (1) it asks to sign in; (2) it opens nothing\./ Fails if it opens nothing./' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md; ! git diff --quiet -- INVENTORY.md || fail 'the row was not changed'; }
split_ 'ROW-031 | behavior | REQ-002 | recipient | n/a | The unsubscribe link asks for no sign-in. Fails if it asks for one. | REQ-002 | owed: spec-only — ticket'; dr
[ "$RC" != 0 ] && grep -qF '(N-1 (REQ-002) — dangling: ROW-007 has no failure (1))' "$T/out" && [ ! -d .vid/decide/drafts/1 ] || fail 'GitHub manual: a draft was made whose new row leaves a note dangling'
printf 'stage name=replan state=start session=call records=29 at=%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/metrics-events   # the call's stage, as vid-connect's start opens it
note ROW-031; dr; landed 'GitHub manual' 'ROW-007 (1)'; late 'GitHub manual' REQ-002
echo 'notes-ends: ok'
