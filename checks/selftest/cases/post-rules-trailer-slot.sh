#!/bin/sh
# Purpose: selftest case — a trailer rule's slot is any one part of the team's line, the part the session marks {issue}: nothing
# about the characters that part holds is built in. On the form fixture's toy (fixtures/form.sh), GitHub manual, the copy made by
# hand (fixtures/post-rules.sh) with the team's guide holding five lines whose number placeholders are written five ways
# (`Refs: #ISSUE_NUMBER`, `Refs: #issue-number`, `Refs: #___`, `Ticket {id}+`, `Задача: #НОМЕР`): each installs (`planner.sh setup
# post-rules`) with its placeholder made {issue}, and the publish's check (`post-rules.sh trailer pr 1015`) prints the team's line
# with 1015 in the placeholder's place. A value that adds, drops or changes a character outside its slot, or whose slot is empty,
# or with two slots, is refused at the install. `trailer <post> <issue> --record <draft>` prints, for each trailer rule of that
# post in the draft's order, the team's line, a tab and the filled line, writes nothing, and refuses a rule that does not fit with
# the words and the exit it has without --record. Env: CHECKS.
# selftest-reads: its fixture alone — the form toy and the copy
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/post-rules.sh"
fail() { echo "post-rules-trailer-slot: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TAB=$(printf '\t'); PRS=$CHECKS/post-rules.sh
fm_toy "$T/toy" || fail 'the toy could not be made'; pr_copy
printf 'Each pull request ends with one of:\nRefs: #ISSUE_NUMBER\nRefs: #issue-number\nRefs: #___\nTicket {id}+\nЗадача: #НОМЕР\nIssue: #N\nRefs: #\n' >> .vid/tw/rules-src/CONTRIBUTING.md
PR_SRC=$(git hash-object .vid/tw/rules-src/CONTRIBUTING.md); S="source${TAB}CONTRIBUTING.md${TAB}$PR_SRC"
inst() { printf '%s\n' "$1" > "$T/prd"; cp .vid/plan/setup "$T/s0"; rm -f .vid/tw/post-rules; RC=0
  sh "$CHECKS/planner.sh" setup post-rules "$T/prd" --words 'Yes, those are the team rules' > "$T/out" 2>&1 || RC=$?; }
# the five ways a team writes its number placeholder: each installs, and its publish check posts the team's line with the number
for l in 'Refs: #ISSUE_NUMBER|Refs: #{issue}|Refs: #1015' 'Refs: #issue-number|Refs: #{issue}|Refs: #1015' 'Refs: #___|Refs: #{issue}|Refs: #1015' \
         'Ticket {id}+|Ticket {issue}|Ticket 1015' 'Задача: #НОМЕР|Задача: #{issue}|Задача: #1015'; do
  team=${l%%|*}; rest=${l#*|}; val=${rest%%|*}; want=${rest#*|}
  inst "$S
rule${TAB}pr${TAB}trailer${TAB}$val${TAB}CONTRIBUTING.md${TAB}$team"
  [ "$RC" = 0 ] || fail "the install refused $val for the team's line $team"
  cmp -s "$T/prd" .vid/tw/post-rules || fail "the record was not written whole: $val for $team"
  RC=0; sh "$PRS" trailer pr 1015 > "$T/out" 2>&1 || RC=$?
  [ "$RC" = 0 ] || fail "the publish's check refused $val for the team's line $team (exit $RC)"
  [ "$(cat "$T/out")" = "$want" ] || fail "the publish's check printed other than \"$want\" for $team"
done
# a value that changes, adds or drops a character outside its one slot, an empty slot, two slots: refused, nothing written
bad() { inst "$S
rule${TAB}pr${TAB}trailer${TAB}$1${TAB}CONTRIBUTING.md${TAB}$2"
  [ "$RC" != 0 ] || fail "installed $1 for the team's line $2"; [ ! -f .vid/tw/post-rules ] && cmp -s "$T/s0" .vid/plan/setup || fail "a refused draft wrote something: $1"
  grep -F -- "$1" "$T/out" | grep -qF -- "$2" || fail "the refusal does not name $1 and $2 in one line"; }
bad 'Issue: #{issue}.' 'Issue: #N'
bad 'Issue #{issue}' 'Issue: #N'
bad 'Issue: x{issue}' 'Issue: #N'
bad 'Refs: #{issue}' 'Refs: #'
bad 'Refs: #{issue}{issue}' 'Refs: #___'
# --record: the draft read instead of the record, the team's line beside the filled line, in the draft's order, nothing written
cat > "$T/draft" <<D
$S
rule${TAB}pr${TAB}title${TAB}^S[0-9]${TAB}CONTRIBUTING.md
rule${TAB}pr${TAB}trailer${TAB}Refs: #{issue}${TAB}CONTRIBUTING.md${TAB}Refs: #ISSUE_NUMBER
rule${TAB}commit${TAB}trailer${TAB}Ticket {issue}${TAB}CONTRIBUTING.md${TAB}Ticket {id}+
rule${TAB}pr${TAB}trailer${TAB}Задача: #{issue}${TAB}CONTRIBUTING.md${TAB}Задача: #НОМЕР
rule${TAB}pr${TAB}trailer${TAB}Issue: #{issue}${TAB}CONTRIBUTING.md${TAB}Issue: #N
D
pr_put "$S
rule${TAB}pr${TAB}trailer${TAB}Refs: #{issue}${TAB}CONTRIBUTING.md${TAB}Refs: #___"
snap() { { find . -path ./.git -prune -o -type f -print | LC_ALL=C sort | while read -r f; do printf '%s %s\n' "$f" "$(cksum < "$f")"; done; git status --porcelain; } > "$1"; }
snap "$T/before"
RC=0; sh "$PRS" trailer pr 1015 --record "$T/draft" > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] || fail "trailer --record exited $RC"
printf 'Refs: #ISSUE_NUMBER\tRefs: #1015\nЗадача: #НОМЕР\tЗадача: #1015\nIssue: #N\tIssue: #1015\n' > "$T/want"
cmp -s "$T/want" "$T/out" || fail 'trailer --record printed other than the team'"'"'s line and the filled line, a rule a line, in the draft'"'"'s order'
RC=0; sh "$PRS" trailer commit 1015 --record "$T/draft" > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && [ "$(cat "$T/out")" = "Ticket {id}+${TAB}Ticket 1015" ] || fail "trailer commit --record printed other than the commit's rule (exit $RC)"
snap "$T/after"; cmp -s "$T/before" "$T/after" || fail 'trailer --record wrote something'
# without --record, the installed record as before: the filled line alone
RC=0; sh "$PRS" trailer pr 1015 > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && [ "$(cat "$T/out")" = 'Refs: #1015' ] || fail "trailer without --record printed other than the record's filled line (exit $RC)"
# a draft rule that does not fit: the words and the exit it has without --record
printf '%s\nrule\tpr\ttrailer\tIssue: #{issue}.\tCONTRIBUTING.md\tIssue: #N\n' "$S" > "$T/draft2"
pr_put "$(cat "$T/draft2")"; RC0=0; sh "$PRS" trailer pr 1015 > "$T/out0" 2>&1 || RC0=$?
RC=0; sh "$PRS" trailer pr 1015 --record "$T/draft2" > "$T/out" 2>&1 || RC=$?
[ "$RC0" = 1 ] && [ "$RC" = 1 ] || fail "a rule that does not fit exited $RC0 without --record and $RC with it"
cmp -s "$T/out0" "$T/out" || fail 'a rule that does not fit was refused in other words with --record'
grep -qF 'mode manual' "$T/out" || fail 'the refusal does not say /vid mode manual takes stock again'
exit 0
