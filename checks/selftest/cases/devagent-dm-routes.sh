#!/bin/sh
# Purpose: selftest case — two of the dev manager's routes, by its words (FP-P4 §3, §8). The measure rides on the red run: when a measure is due
# at a step ticket's tests first and the red report's selection is the measure's, the setup pass is started before the red run and runs it,
# its job note giving the red report's command word for word, `measured:` written from that run, its hand-back once the run has ended; the
# dev manager reads that run's pushed report as the red report, with no measuring run of its own; any other selection, or a measure due for
# another reason, runs the setup's step 3 as before. And the `evidence missing` route reports again for a `fault inconclusive` line, with no
# route of its own. And the other DevAgents' doors (SHARED-LISTS R4 to R6): read before a setup pass and before four job notes, never in a head
# report, a failed read noted; the door a step replaces, in two job notes and two role files, the tests moved first; at the claim of a ticket
# that moved begun, the known limits of ViD's decision on its closed pull request. And a known limit ends when ViD asks its test again (TRUST-FIXES B):
# its line goes out of known-limits.txt at the claim or the amendment, else at the decision that lacks its evidence; the selection rule says so. Skips where devagent/ is absent. Env: CHECKS.
# selftest-reads: the files devagent/agents/dev-manager.md, devagent/agents/test-author.md, devagent/agents/builder.md, devagent/test-manager/SKILL.md — the documents it reads by name
set -eu
DMA=$CHECKS/../devagent/agents/dev-manager.md
[ -f "$DMA" ] || { echo 'needs devagent/'; exit 77; }
fail() { echo "devagent-dm-routes: $*" >&2; exit 1; }
A=$(awk '/^\*\*The measure on the red run\*\*/ { on = 1 } on && /^$/ { exit } on' "$DMA" | tr '\n' ' ' | tr -s ' ')
[ -n "$A" ] || fail 'dev-manager.md has no paragraph for the measure on the red run'
for w in "a step ticket's tests first" "the red report's selection is the one the measure would take" 'the setup pass is started before the red run and runs it' \
  "its job note gives the red report's command, word for word" 'it starts that run with `run.sh start`' 'writes `measured:` from it' 'hands back once the run has ended, with its folder' \
  "You read that run's pushed report as the red report" 'no measuring run of its own' 'With any other selection, or a measure due for another reason' 'step 3 runs as before'; do
  printf '%s' "$A" | grep -qF -- "$w" || fail "the measure on the red run lacks: $w"; done
E=$(grep '^- `evidence missing`: ' "$DMA" || true); [ -n "$E" ] || fail 'the evidence missing route is gone'
printf '%s' "$E" | grep -qF 'by what the line names, a `fault inconclusive` among them' || fail 'the evidence missing route does not name fault inconclusive'
[ "$(grep -c 'fault inconclusive' "$DMA")" = 1 ] || fail 'fault inconclusive has a route of its own'
has() { h_f=$1; h_l=$2; shift 2; h_t=$(grep -F -- "$h_l" "$h_f" || true); [ -n "$h_t" ] || fail "${h_f##*/} has no line: $h_l"; for w in "$@"; do printf '%s' "$h_t" | grep -qF -- "$w" || fail "${h_f##*/}, $h_l lacks: $w"; done; }
has "$DMA" "- **The other DevAgents' doors**" '`sh dm.sh others` before every setup pass' "before the job note of a ticket's test author, builder, grade and sort" 'under *other DevAgents*' 'never in a head report' "note it in the ticket's record"
has "$DMA" '- **The step that replaces a door:**' "this ticket's own rows build the real path" 'under *doors to take out*' 'the test author first moves every test off the door, then the builder takes it out' 'A follow-up whose rows do not build that path leaves the door'
has "$DMA" '**A ticket that moved to you begun,**' 'holds a `vid: released`' 'at its claim' 'add each row it reads `known limit` to' "ViD's newest decision on the ticket's closed pull request" 'your own `known-limits.txt`' '`vid: amended` comment has changed since' 'or no decision there, add nothing'
has "${DMA%/*}/test-author.md" "- **Other DevAgents' doors:**" 'ask for no second one'; has "${DMA%/*}/test-author.md" '- **A door under *doors to take out***' 'first of all move every test that uses it' 'onto the real path'
has "${DMA%/*}/builder.md" '- **Doors:**' 'under *other DevAgents*' 'you take out of the product once the real path works'
has "$DMA" '**A row ViD asks anew is no known limit any more.**' 'Before any job note' 'and its transitions'"'"', out of `known-limits.txt`' 'the `rows:` of a ticket you claim, but not of one that moved to you begun' 'a `vid: amended` comment you had not read adds or changes'
has "$DMA" 'reads `evidence missing` and that `known-limits.txt` keeps out' "by its own line, its journey's or one of its transitions'" 'take those lines out first, then its route' 'with no test of it on the branch, a test author'
[ "$(grep -n 'keeps out, by its own line' "$DMA" | cut -d: -f1)" -lt "$(grep -n '^- `sort evidence missing`: ' "$DMA" | cut -d: -f1)" ] || fail 'the limit asked again does not come before the routes'
tr '\n' ' ' < "${DMA%/*}/../test-manager/SKILL.md" | tr -s ' ' | grep -qF 'leaves every later selection and needed fault, this ticket'"'"'s and later tickets'"'"', until ViD asks for it again' || fail 'the selection rule keeps a known limit out for good'
echo 'devagent-dm-routes: ok'
