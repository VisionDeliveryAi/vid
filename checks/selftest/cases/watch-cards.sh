#!/bin/sh
# Purpose: selftest case — ENGINEERS-WATCH EW-1, the decision record: checks/watch.sh on a made-up recorded project on the stand-in
# GitHub (fixtures/watch-project.sh). It refuses a folder holding .vid or PRD.md; `refresh` makes at least one card of each family,
# every field filled or `not found`; each of flags 1 to 8 sits on the cards the fixture built for it and on no other, flag 4 matching
# the finding's second field exactly and not a near one; the ranking is by the strongest flag, a doubt first within its flag, then the
# engineer's own modules; a `fine` check takes a card off the list until a new head names it; `mark` shows the agent's flag 9 and moves
# nothing else; two rowless findings of one grade are two cards, each checked on its own; refresh reads only the reads named, writes
# nothing to GitHub, and asks git for no file of the code (the paths it asked for are listed); in GitHub manual a merged pull request
# found by its closing reference to a ticket's sub-issue gives its commit's Decisions line as a card on that ticket; the newest grade and sort are the newest by time, not by name; a recorded decision `— decided by <login>` is that
# login's; call-cost part 8: a refresh in a ViD call's folder counts each gh call there, the sub-issues one batched query. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "watch-cards: $*" >&2; [ ! -f "$T/out" ] || sed -n 1,40p "$T/out" >&2; exit 1; }
WS=$CHECKS/watch.sh; [ -f "$WS" ] || fail 'there is no checks/watch.sh'
. "$CHECKS/selftest/fixtures/watch-project.sh"; HOME=$T/home; mkdir -p "$HOME"; export HOME
wp_build
ws() { RC=0; ( cd "${WD:-$T/w}" && FAKE_GH_LOGIN=$(sed -n 's/^login: //p' watch-note.txt) sh "$WS" "$@" ) > "$T/out" 2>&1 < /dev/null || RC=$?; }
# refused in a ViD project's folder
mkdir -p "$T/p1/.vid" "$T/p2"; : > "$T/p2/PRD.md"; wp_note ana-eng s "$T/p1"; wp_note ana-eng s "$T/p2"
for d in p1 p2; do WD=$T/$d; ws refresh; [ "$RC" != 0 ] && grep -q 'refused' "$T/out" || fail "refresh ran in a folder holding .vid or PRD.md ($d)"; [ ! -e "$T/$d/.vid-watch" ] || fail "refresh wrote .vid-watch in $d"; done; WD=$T/w
# refresh: what it reads, and nothing written
: > "$T/gh/writes"; ws refresh; [ "$RC" = 0 ] || fail "refresh exited $RC"
grep -q '^as of 20' "$T/out" || fail 'refresh printed no as of line'
[ ! -s "$T/gh/writes" ] || fail "refresh wrote to GitHub: $(head -n 1 "$T/gh/writes")"
while IFS= read -r l; do case "$l" in
  'gh api repos/owner/code/issues?state=open&per_page=100 '*|'gh api repos/owner/code/issues/'[0-9]*|'gh api repos/owner/code/issues?labels=vid%3Aticket&state=all&per_page=100 '*) ;;
  'gh api repos/owner/code/issues?labels=vid%3Awatch&state=all&per_page=100 '*|'gh pr list -R owner/code --state all '*|'gh repo view owner/code '*|'gh pr view '[0-9]*' -R owner/code --json number,commits '*) ;;
  *) fail "refresh made a read not named: $l" ;; esac; done < "$T/gh/log"
grep -E ' (show|cat-file -e) ' "$T/gitlog" | sed -n 's/.* refs\/[^ :]*:\([^ ]*\).*/\1/p' | sort -u > "$T/paths"
[ -s "$T/paths" ] || fail 'git was asked for no report file'
while IFS= read -r p; do case "$p" in
  */results.txt|*/grade.txt|*/sorted.txt|*/report.txt|*/staging.txt|agents.txt|known-limits.txt|dm-report.txt|live.txt|runs.txt|tickets/[0-9]*.txt|spec/DECISIONS.md|spec/TEST-DIFFERENCES.md) ;;
  *) fail "git was asked for a file outside the reports, the notes' records and the export: $p" ;; esac
  case "$p" in tickets/*-plain.md|*app.txt) fail "git was asked for $p" ;; esac; done < "$T/paths"
! grep -qE 'app\.txt|10-plain' "$T/gitlog" || fail 'git was asked for a file of the code or the plain ticket'
# the cards: every family, every field
ws list --all; cp "$T/out" "$T/all"; [ "$RC" = 0 ] || fail "list --all exited $RC"
ids() { sed -n 's/^[0-9]*\. \([^|]*[^| ]\) |.*/\1/p' "$1"; }
ids "$T/all" > "$T/ids"
for f in P B T A O; do grep -q "^[0-9]*\. [^|]* | $f |" "$T/all" || fail "no card of family $f"; done
for id in 'D-002' 'D-003' 'D-004' 'pr#11.1' 'pr#11.2' 'pr#11.3' 'q#10:2' 'q#10:3' 'si ROW-1@#4' 'si ROW-1@#9' 'ac#4' 'ac#7' 'ac#11' 'ac#13' 'ac#11 ROW-4' 'ac#11.1' 'ac#11.2' 'ac#13.1' 'ac#13.2' 'own Q1' 'own Q2' 'own A-001'; do
  grep -qxF "$id" "$T/ids" || fail "no card $id"; done
while IFS= read -r id; do ws card "$id"; [ "$RC" = 0 ] || fail "card $id exited $RC"
  for k in what who why when binds 'held by' undo moved overlaps struggle checked; do v=$(sed -n "s/^$k: //p" "$T/out" | head -n 1); [ -n "$v" ] || fail "the card $id has no $k (filled or not found)"; done; done < "$T/ids"
! grep -qxF 'D-001' "$T/ids" || fail 'D-001, logged fine by ana-eng, is still listed'
ws card 'q#10:2'; grep -qx 'why: no limit, the work goes on with none' "$T/out" || fail 'q#10:2 does not give the default as its why'
ws card 'D-003'; grep -qx 'when: not found' "$T/out" || fail 'D-003, quoted by no ticket, does not say its when is not found'
ws card 'pr#11.1'; grep -q '^who: .*Role: BU' "$T/out" || fail "pr#11.1's who does not name its commit's Role: BU"
# flags 1 to 8: on the fixture's cards, and no other
fl() { awk -v n="$1" -F' [|] ' '{ k = split($3, a, /[ ,]+/); for (i = 1; i <= k; i++) { x = a[i]; sub(/\*$/, "", x); if (x == n) { id = $1; sub(/^[0-9]+\. /, "", id); print id } } }' "$T/all" | sort | paste -sd ';' -; }
for e in '1 ac#4;si ROW-1@#4;si ROW-1@#9' '2 ac#11 ROW-4' '3 D-002;q#10:2' '4 ac#11.1;ac#13.1' '5 D-003' '6 pr#11.2' '7 pr#11.3' '8 ac#13'; do
  n=${e%% *}; w=${e#* }; g=$(fl "$n"); [ "$g" = "$w" ] || fail "flag $n is on [$g], not [$w]"; done
# the ranking: flags in order, unflagged last; the doubt (ben-eng's, on si ROW-1@#4) first in flag 1
awk -F' [|] ' '{ f = 99; k = split($3, a, /[ ,]+/); for (i = 1; i <= k; i++) { x = a[i]; sub(/\*$/, "", x); if (x ~ /^[0-9]+$/ && x + 0 < f) f = x + 0 } if (f < p) { print "out of order: " $0; exit 1 } p = f }' p=0 "$T/all" > "$T/o" || fail "the list is not in flag order: $(cat "$T/o")"
[ "$(sed -n '1,3p' "$T/ids" | paste -sd ';' -)" = 'si ROW-1@#4;ac#4;si ROW-1@#9' ] || fail "flag 1's cards are not ranked doubt first, then newest: $(sed -n '1,3p' "$T/ids" | paste -sd ';' -)"
bef() { awk -v a="$2" -v b="$3" '$0 == a { i = NR } $0 == b { j = NR } END { exit !(i && j && i < j) }' "$1"; }
bef "$T/ids" 'ac#11.1' 'ac#13.1' || fail "ana-eng's own module's finding (ac#11.1) is not ranked before ac#13.1"
wp_note ben-eng t "$T/wb"; WD=$T/wb; ws refresh; ws list --all; ids "$T/out" > "$T/idsb"
bef "$T/idsb" 'ac#13.1' 'ac#11.1' || fail "ben-eng's own module's finding (ac#13.1) is not ranked before ac#11.1 on his list"
[ "$(sed -n 1p "$T/idsb")" = 'si ROW-1@#4' ] || fail "ben-eng's doubt does not keep si ROW-1@#4 first for him too"; WD=$T/w
# scope: ana-eng's default list holds her modules' and her DevAgent's cards and the flags 1, 2 and 4, not ben-eng's module alone
ws list; ids "$T/out" > "$T/scoped"; grep -qxF 'ac#13.1' "$T/scoped" || fail 'a flag 4 card left the scoped list'; ! grep -qxF 'ac#13.2' "$T/scoped" || fail "ben-eng's module's card ac#13.2 is on ana-eng's scoped list"
ws list --family T --all; [ "$(ids "$T/out" | paste -sd ';' -)" = 'si ROW-1@#4;si ROW-1@#9' ] || fail "--family T lists $(ids "$T/out" | paste -sd ';' -)"
ws list --flag 4 --all; [ "$(ids "$T/out" | paste -sd ';' -)" = 'ac#11.1;ac#13.1' ] || fail '--flag 4 does not list the two repeats'
# sizes
ws card 'si ROW-1@#9'; grep -qx 'size: real' "$T/out" || fail 'a staging difference is not sized real'
ws card 'si ROW-1@#4'; grep -qx 'size: probe' "$T/out" || fail 'a stand-in is not sized probe'
ws card 'ac#11 ROW-4'; grep -qx 'size: real' "$T/out" || fail 'a known limit is not sized real'
ws card 'D-001'; grep -qx 'size: read' "$T/out" || fail 'a spec decision is not sized read'
# two rowless findings of one grade are two cards, each checked on its own (before the new head below: the stand-in dates a
# comment it is given 2026-11-20, so a check posted after that head would read older than it)
ws post checked 'ac#13.2' fine 'the owner address never shows'; ws list --all; ids "$T/out" > "$T/i2"
! grep -qxF 'ac#13.2' "$T/i2" && grep -qxF 'ac#13.1' "$T/i2" || fail 'a check of ac#13.2 did not leave ac#13.1 on the list alone'
# a fine check takes a card off the list until a new head names it
ws post checked 'ac#13' fine 'the three heads are one bug'; [ "$RC" = 0 ] || fail "post checked exited $RC"
ws list --all; ! ids "$T/out" | grep -qxF 'ac#13' || fail 'ac#13, logged fine, is still listed'
H=$(wp_head 13 2026-11-25T09:00:00Z 'share, fourth'); wp_comment 13 vid-bot 2026-11-25T10:00:00Z "vid: decision $H
ticket: not yet
ROW-5 failing, a product failure — its test failed"
ws refresh; ws list --all; ids "$T/out" | grep -qxF 'ac#13' || fail 'ac#13 did not come back once a new head named it'
# mark: the agent's flag 9, and nothing else moves
ws list --all; ids "$T/out" | grep -vxF 'ac#7' > "$T/before"
ws mark 'ac#7' flag 9 'the test uses three items for a promised five hundred'; [ "$RC" = 0 ] || fail "mark exited $RC"
ws card 'ac#7'; grep -q '^flags: .*9 too small (the agent' "$T/out" || fail 'mark did not show flag 9 as the agent'"'"'s reading on ac#7'
ws list --all; grep -q '^[0-9]*\. ac#7 | A | [^|]*9\*' "$T/out" || fail 'the list does not draw flag 9 as the agent'"'"'s (9*)'
ids "$T/out" | grep -vxF 'ac#7' > "$T/after"; cmp -s "$T/before" "$T/after" || fail 'mark moved another card'
grep -q 'ac#7' "$T/w/.vid-watch/readings" || fail 'the reading is not kept in the watch folder'
! grep -q 'too small' "$T/gh/writes" 2>/dev/null || fail 'the reading reached GitHub'
# GitHub manual: a pull request found by its closing reference to a ticket's sub-issue, its body no more than Closes #31, merged as one
# unit of a ticket still open: its commit's Decisions line is a card on the ticket, and its trace names the ticket
wp_ticket 30 OPEN x S1.4 '1, lists' share S1.1 ROW-6 '| share | sharing a list | - |'; wp_issue 31 OPEN '' dev-bot 'a unit of #30' "$(wp_body 'the share page')"; echo 30 > "$T/gh/issues/31/parent"
"$WP_GIT" -C "$T/dev" checkout -q main; "$WP_GIT" -C "$T/dev" checkout -q -b unit-31; wpc 2026-11-19T09:00:00Z -m 'the share page' -m 'Decisions: keep shares in one table | why: one query a share
Role: BU'; "$WP_GIT" -C "$T/dev" checkout -q main; wpg 2026-11-19T10:00:00Z merge -q --no-ff unit-31 -m 'Merge #32'; M32=$("$WP_GIT" -C "$T/dev" rev-parse HEAD)
"$WP_GIT" -C "$T/dev" push -q origin main unit-31 2>/dev/null; wp_pr 32 unit-31 MERGED "$(wp_body 'Closes #31')" "$M32"; echo 32 > "$T/gh/next"
sed 's/^mode: auto$/mode: manual/' "$T/gh/issues/2/body" > "$T/b2" && cp "$T/b2" "$T/gh/issues/2/body"
ws refresh; [ "$RC" = 0 ] || fail "refresh in GitHub manual exited $RC"
ws card 'pr#32.1'; [ "$RC" = 0 ] || fail 'GitHub manual: the pull request that closes a sub-issue of #30 made no card'
grep -qx 'what: keep shares in one table' "$T/out" && grep -q '^when: .*ticket #30, pull request #32' "$T/out" || fail "pr#32.1 is not the commit's Decisions line on ticket #30: $(grep -E '^(what|when):' "$T/out" | paste -sd ';' -)"
grep -qx 'moved: none' "$T/out" || fail 'a pull request with no Decisions section has its commit lines read as dropped'
# call-cost part 8 (CALL-COST §8.2): in a ViD call's folder (VID_CALL_DIR) each gh call of a refresh is a line of the call's count, and
# the tickets' sub-issues are read in one batched query, no GET a ticket; the cards as above
mkdir -p "$T/vcf"; g0=$(grep -c . "$T/gh/log"); VID_CALL_DIR=$T/vcf; export VID_CALL_DIR; ws refresh; unset VID_CALL_DIR; [ "$RC" = 0 ] || fail "a counted refresh in GitHub manual exited $RC"
sed -n "$((g0 + 1)),\$p" "$T/gh/log" > "$T/g"; [ "$(grep -c . "$T/vcf/count")" = "$(grep -c . "$T/g")" ] || fail "the call's count holds $(grep -c . "$T/vcf/count") lines for $(grep -c . "$T/g") gh calls"
! grep -q '/sub_issues' "$T/g" && [ "$(grep -c '^gh api graphql ' "$T/g")" = 2 ] || fail "the sub-issues and the pull requests' closing links were not one batched query each: $(grep -c '/sub_issues' "$T/g") GETs, $(grep -c '^gh api graphql ' "$T/g") queries"
ws card 'pr#32.1'; grep -qx 'what: keep shares in one table' "$T/out" || fail 'after a counted refresh, pr#32.1 is not the commit'"'"'s Decisions line'
ws trace 'pr#32.1'; grep -q '^ticket: #30 S1\.4.* — ticket #30' "$T/out" || fail "the trace of pr#32.1 does not name ticket #30: $(grep '^ticket:' "$T/out")"
# in GitHub manual ViD decides a ticket, its decision a comment on the ticket: its acceptance and its known limit are cards, and its rows' results
wp_comment 30 vid-bot 2026-11-19T12:00:00Z "vid: decision $M32
ticket: not yet
ROW-6 known limit"; echo 2026-11-19T12:00:00Z > "$T/gh/issues/30/updated"   # GitHub's own, at a comment
ws refresh; ws card 'ac#30'; [ "$RC" = 0 ] || fail "GitHub manual: ViD's decision on ticket #30 made no card"
ws card 'ac#30 ROW-6'; [ "$RC" = 0 ] || fail "GitHub manual: the known limit in ViD's decision on #30 made no card"
ws card 'pr#32.1'; grep -q '^held by: ROW-6 known limit' "$T/out" || fail "GitHub manual: a row of #30 is not held by ViD's decision on the ticket: $(grep '^held by:' "$T/out")"
# the newest grade and sort are the newest by the report's own time, not by its branch's name: an older grade and sort of #11 whose
# head sorts after the newer one's change neither ac#11.1 nor the rows accepted short
WP_RDATE=2026-11-10T09:00:00Z wp_report grade-pr-11-ffffffffffff-1 grade.txt 'by: GR
commit: ffffffffffff
finding: bug low — an older grade'"'"'s finding — the list page — open a list'
WP_RDATE=2026-11-10T09:00:00Z wp_report sort-pr-11-ffffffffffff-1 sorted.txt 'by: SR
commit: ffffffffffff
ROW-3 note it — an older sort — ROW-3 breached test — an older line'
ws refresh; ws card 'ac#11.1'; grep -qx 'what: a list title over 200 characters is cut with no word to the user' "$T/out" || fail "ac#11.1 is not the newest grade's first finding: $(grep '^what:' "$T/out")"
ws card 'ac#11 ROW-3'; [ "$RC" != 0 ] || fail 'an older sort report of #11 made the card ac#11 ROW-3'
ws card 'ac#11 ROW-4'; grep -q '^what: .*prove it real' "$T/out" || fail "ac#11 ROW-4 lost the newest sort's prove it real line"
# a recorded EN: decision, as DevAgent writes it in the Decisions section and ViD records it: `— decided by <login>` ends its why
"$WP_GIT" -C "$T/dev" checkout -q main; echo "- **D-005** retry a failed save twice | why: one retry hides a flaky disk — decided by ana-eng | enforced: ticket 6 | applies-to: lists | origin: dev-side" >> "$T/dev/spec/DECISIONS.md"
"$WP_GIT" -C "$T/dev" add spec/DECISIONS.md; wpc 2026-11-20T09:00:00Z -m 'ViD records #7'"'"'s decisions'; "$WP_GIT" -C "$T/dev" push -q origin main 2>/dev/null
ws refresh; ws card 'D-005'; [ "$RC" = 0 ] || fail 'the recorded decision made no card'
grep -q '^who: ana-eng (decided by)' "$T/out" || fail "a decision decided by ana-eng does not say so: $(grep '^who:' "$T/out")"
grep -qx 'why: one retry hides a flaky disk' "$T/out" || fail "its why keeps the decided by words: $(grep '^why:' "$T/out")"
# report times compared as times, not as text: a grade made at 13:00 at +10:00 is older than one made at 12:00 UTC the same day
WP_RDATE=2026-11-30T12:00:00Z wp_report grade-pr-11-aaaaaaaaaaaa-1 grade.txt 'by: GR
commit: aaaaaaaaaaaa
finding: bug low — the newest grade'"'"'s finding — the list page — open a list'
WP_RDATE=2026-11-30T13:00:00+10:00 wp_report grade-pr-11-eeeeeeeeeeee-1 grade.txt 'by: GR
commit: eeeeeeeeeeee
finding: bug low — an earlier grade'"'"'s finding — the list page — open a list'
ws refresh; ws card 'ac#11.1'; grep -qx "what: the newest grade's finding" "$T/out" || fail "a grade at 13:00 +10:00 was read as newer than one at 12:00 UTC: $(grep '^what:' "$T/out")"
# a decision of the export that changed after a check shows again, in a fresh watch folder too (its change is the export's history)
"$WP_GIT" -C "$T/dev" checkout -q main; sed 's/^- \*\*D-001\*\* a list holds at most 500 items | why:/- **D-001** a list holds at most 500 items | replaced-by: D-005 | why:/' "$T/dev/spec/DECISIONS.md" > "$T/dd" && cp "$T/dd" "$T/dev/spec/DECISIONS.md"
"$WP_GIT" -C "$T/dev" add spec/DECISIONS.md; wpc 2026-11-25T09:00:00Z -m 'D-001 replaced'; "$WP_GIT" -C "$T/dev" push -q origin main 2>/dev/null
wp_note ana-eng s "$T/w2"; WD=$T/w2; ws refresh; ws list --all; ids "$T/out" | grep -qxF 'D-001' || fail "D-001, changed in the export after ana-eng's fine check, is hidden in a fresh watch folder"; WD=$T/w
echo 'watch-cards: ok'
