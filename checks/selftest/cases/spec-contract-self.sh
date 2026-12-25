#!/bin/sh
# Purpose: selftest case — the contract between the spec side and the planner holds together (contract/check.sh -C contract/spec self and posts).
# As shipped, its tables are well formed and each sample gives what its `expect` says. In a copy, each fault contract-self plants in the other
# contract is found by name here too, and an id, a writer or a title of the other contract. Then what a test leaves on a stand-in for GitHub: every form
# in its place passes and is named in `posted:`, and a line missing, an unknown line, a misspelt first line and a message of the other contract are
# found. Without -C the check reads the other contract, and knows no side of this one; -C with no folder or a wrong one is wrong use. Skips where neither
# contract/ nor devagent/ is beside checks/ (a project's layout); fails where devagent/ is and the contract is not. Env: CHECKS.
# selftest-reads: the whole tree — every file of contract/
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
fail() { echo "spec-contract-self: $*" >&2; exit 1; }
R=$(cd "$CHECKS/.." && pwd -P); [ -d "$R/contract" ] || [ -d "$R/devagent" ] || { echo 'needs contract/'; exit 77; }
K=$R/contract/spec; C=$R/contract/check.sh; [ -f "$C" ] && [ -f "$K/CONTRACT.md" ] || fail 'no contract/check.sh or no contract/spec/CONTRACT.md'
run() { RC=0; "$@" > "$T/o" 2>&1 || RC=$?; }
has() { [ "$RC" = 1 ] && grep -qF -- "$1" "$T/o" || fail "$2: rc $RC, $(head -n 5 "$T/o")"; }
run sh "$C" -C "$K" self; [ "$RC" = 0 ] && [ ! -s "$T/o" ] || fail "as shipped: rc $RC, $(cat "$T/o")"
( cd "$R" && sh contract/check.sh -C contract/spec self ) > "$T/o" 2>&1 || fail "by the folder's short path: $(cat "$T/o")"
run sh "$C" -C; [ "$RC" = 2 ] || fail "-C with no folder: rc $RC"; run sh "$C" -C '' self; [ "$RC" = 2 ] || fail "-C with an empty name: rc $RC"; run sh "$C" -C "$T/none" self; [ "$RC" = 2 ] || fail "-C with no such folder: rc $RC"
run sh "$C" -C "$K"; [ "$RC" = 2 ] || fail "no command: rc $RC"
# the tables, in a copy: every fault at once, each named
cp -R "$K" "$T/k"; X=$T/k/CONTRACT.md
ed() { awk -F'\t' -v OFS='\t' "$1" "$K/CONTRACT.md" > "$X"; }
ed 'NF == 11 && $1 == "S-9" { $1 = "S-6" } NF == 11 && $1 == "S-5" { print $1, $2, $3; next } NF == 11 && $1 == "S-3" { $6 = "=S-99" } NF == 11 && $1 == "S-7" { $6 = "^vid: no (" } NF == 11 && $1 == "S-1" { $2 = "vid" }
  NF == 11 && $1 == "S-6" { $9 = "perhaps"; $7 = "none" } NF == 11 && $1 == "S-10" { $1 = "M-10" } NF == 5 && $1 == "S-11" && $5 ~ /^.to/ { $4 = "should" } NF == 5 && $1 == "S-4" && $5 ~ /^.why/ { $1 = "S-44" } { print }'
printf 'ok\n' > "$T/k/examples/S-8-unknown/expect"; rm -rf "$T/k/examples/S-4-change" "$T/k/examples/S-4-answers" "$T/k/examples/S-2-no-number"
run sh "$C" -C "$T/k" self
has 'S-6: the id is there twice' 'an id twice'; has 'S-5: 3 fields, not 11' 'fields missing'; has 'S-3: =S-99 names no line' '=S-<n>'; has 'S-7: grep -E does not take the expression' 'an expression'; has 'S-6: team perhaps' 'a word of no column'
has 'S-1: writer vid' 'a side of the other contract'; has 'M-10: no id' 'an id of the other contract'; has 'S-44: no such message' 'lines of no message'; has 'S-11: need should' 'a need'; has 'S-6: found by none with words' 'words with found by none'
has 'the sample S-8-unknown is read as wrong: S-8: comment may not hold the line: moved: x' 'a sample that says otherwise'; has 'S-4: no sample that is right' 'no sample'; has 'S-2: no sample that is wrong' 'a closed file with no wrong sample'
# a line that lets anything through, and the number: the title and the history
ed 'NF == 5 && $1 == "S-8" && $4 == "may" { $4 = "any"; $5 = "-" } { print }'; cp -R "$K/examples" "$T/k"; run sh "$C" -C "$T/k" self; has 'the sample S-8-unknown does not give' 'a file no longer closed'
N=$(sed -n '1s/^# ViD spec contract //p' "$K/CONTRACT.md"); sed "1s/.*/# ViD spec contract $((N + 1))/" "$K/CONTRACT.md" > "$X"; run sh "$C" -C "$T/k" self; has "HISTORY.md's newest entry that raised the number says $N, the contract $((N + 1))" 'a number the history lacks'
sed '1s/.*/# ViD contract 1/' "$K/CONTRACT.md" > "$X"; run sh "$C" -C "$T/k" self; has "CONTRACT.md's first line is not its title with the number: # ViD contract 1" "the other contract's title"

# what a test leaves on the home and on the review's repository: <kind> <n> <file: body or a comment's number> <sample>
G=$T/g; put() { mkdir -p "$G/$1/$2/comments"; case $3 in body) _f=$G/$1/$2/body ;; *) _f=$G/$1/$2/comments/$3 ;; esac; cat "$K/examples/$4/message" > "$_f"; }
put prs 3 body S-4-change; put prs 3 1 S-5-yes; put prs 3 2 S-6-back; put prs 3 3 S-8-in; put prs 4 body S-4-change; put prs 4 1 S-7-no; echo 'A word from a person.' > "$G/prs/4/comments/2"
put issues 8 body S-12-wanted; put issues 8 1 S-13-question; put issues 8 2 S-13-nothing; put prs 9 body S-4-answers
put prs 5 body S-10-review; put prs 5 1 S-11-answered; put issues 6 1 S-11-answered; echo 'The list is too long.' > "$G/issues/6/body"
for m in auto manual both; do run sh "$C" -C "$K" posts $m "$G"; [ "$RC" = 0 ] && [ "$(cat "$T/o")" = 'posted: S-4 S-5 S-6 S-7 S-8 S-10 S-11 S-12 S-13' ] || fail "a clean set, $m: rc $RC, $(cat "$T/o")"; done
put prs 3 4 S-8-no-head; put prs 3 5 S-8-unknown; put prs 7 body S-4-no-base; echo 'vid: claimed' > "$G/prs/3/comments/6"; echo 'vid: back 12 — short' > "$G/prs/3/comments/7"
run sh "$C" -C "$K" posts auto "$G"
has "S-8: comment lacks the line ^change: [0-9a-f]{40}\$, pull request #3's comment 4" 'an S-8 with no head'; has "S-8: comment may not hold the line: moved: x, pull request #3's comment 5" 'an S-8 with an unknown line'
has "S-4: body lacks the line ^base: [0-9a-f]{40}\$, pull request #7's body" 'a change with no base'; has "no form for: vid: claimed, pull request #3's comment 6" 'a message of the other contract'; has "no form for: vid: back 12 — short, pull request #3's comment 7" 'a first line cut short'
[ "$(grep -c '' "$T/o")" = 6 ] || fail "not five findings and what was posted: $(cat "$T/o")"
# without -C: the other contract, whatever stands beside it, a file sides too
run sh "$C" posts auto "$G"; has "no form for: vid: change — the search page keeps its filters, pull request #4's body" 'a change read under the other contract'
echo x > "$T/x"; run sh "$C" words spec "$T/x"; [ "$RC" = 2 ] || fail "the other contract knows the side spec: rc $RC"; mkdir "$T/b"; cp "$C" "$R/contract/CONTRACT.md" "$R/contract/not-messages" "$K/sides" "$T/b"; run sh "$T/b/check.sh" words spec "$T/x"; [ "$RC" = 2 ] || fail "a file sides is read without -C: rc $RC"
run sh "$C" -C "$K" words vid "$T/x"; [ "$RC" = 2 ] || fail "this contract knows the side vid: rc $RC"
exit 0
