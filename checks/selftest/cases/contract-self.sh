#!/bin/sh
# Purpose: selftest case — the contract holds together (contract/check.sh self and posts). As shipped, its tables are well formed and each
# sample gives what its `expect` says. In a copy, each of these is found by name: an id twice, a field missing, an expression grep -E does not
# take, a `=M-<n>` naming no line, lines for no message, a sample that says otherwise, a message with no sample, a form the table has no words
# for (a retested: line's `| why:`), a number that HISTORY.md does not name. Then what a test leaves on a stand-in for GitHub: every form in its place passes and
# is named in `posted:`; a person's text is passed over; a misspelt first line, a form of the other mode, a line missing or unknown in a closed
# file, a report with no file, and a whole ticket that lacks a line are found, while a ticket whose parts are not all there is not judged; `both` judges each message
# under one mode and then the other. Skips where neither contract/ nor devagent/ is beside checks/ (a project's layout); fails where
# devagent/ is and the contract is not. Env: CHECKS.
# selftest-reads: the whole tree — every file of contract/
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
fail() { echo "contract-self: $*" >&2; exit 1; }
R=$(cd "$CHECKS/.." && pwd -P); [ -d "$R/contract" ] || [ -d "$R/devagent" ] || { echo 'needs contract/'; exit 77; }
K=$R/contract; [ -f "$K/check.sh" ] && [ -f "$K/CONTRACT.md" ] || fail 'no contract/check.sh or no contract/CONTRACT.md'
run() { RC=0; "$@" > "$T/o" 2>&1 || RC=$?; }
has() { grep -qF -- "$1" "$T/o" || fail "$2: rc $RC, $(head -n 5 "$T/o")"; }
run sh "$K/check.sh" self; [ "$RC" = 0 ] && [ ! -s "$T/o" ] || fail "as shipped: rc $RC, $(cat "$T/o")"
run sh "$K/check.sh"; [ "$RC" = 2 ] || fail "no command: rc $RC"; run sh "$K/check.sh" posts auto "$T/none"; [ "$RC" = 2 ] || fail "posts of no folder: rc $RC"
# the tables, in a copy: every fault at once, each named
cp -R "$K" "$T/k"; X=$T/k/CONTRACT.md
ed() { awk -F'\t' -v OFS='\t' "$1" "$K/CONTRACT.md" > "$X"; }
ed 'NF == 11 && $1 == "M-9" { $1 = "M-8" } NF == 11 && $1 == "M-12" { print $1, $2, $3; next } NF == 11 && $1 == "M-21" { $6 = "=M-999" } NF == 11 && $1 == "M-31" { $6 = "^vid: failed at (" }
  NF == 11 && $1 == "M-40" { $9 = "perhaps" } NF == 5 && $1 == "M-92" { $1 = "M-992" } NF == 5 && $1 == "M-94" && $5 ~ /^.by/ { $4 = "should" } NF == 11 && $1 == "M-45" { $7 = "none" } { print }'
printf 'ok\n' > "$T/k/examples/M-79-unknown-word/expect"; rm -rf "$T/k/examples"/M-38-*; rm -rf "$T/k/examples"/M-75-unknown-line
run sh "$T/k/check.sh" self; [ "$RC" = 1 ] || fail "a contract with faults: rc $RC"
has 'M-8: the id is there twice' 'an id twice'; has 'M-12: 3 fields, not 11' 'fields missing'; has 'M-21: =M-999 names no line' '=M-<n>'; has 'M-31: grep -E does not take the expression' 'an expression'; has 'M-40: team perhaps' 'a word of no column'
has 'M-992: no such message' 'lines of no message'; has 'M-94: need should' 'a need'; has 'M-45: found by none with words' 'words with found by none'; has 'the sample M-79-unknown-word is read as wrong: M-79: sorted.txt may not hold the line: ROW-16 skip it' 'a sample that says otherwise'
has 'M-38: no sample that is right' 'no sample'; has 'M-75: no sample that is wrong' 'a closed file with no wrong sample'
# the table before a retested: line could say why, and a line that lets anything through
ed 'NF == 5 && index($5, "^retested: ") == 1 { sub(/\( .[|] why.*$/, "$", $5) } NF == 5 && $1 == "M-50" && $4 == "may" { $4 = "any"; $5 = "-" } { print }'; run sh "$T/k/check.sh" self
has 'the sample M-77-head is read as wrong: M-77: results.txt may not hold the line: retested: ROW-12 | why: weak' 'a why: the table has no words for'; has 'the sample M-50-unknown-line does not give' 'a file no longer closed'
# the number: the title and the history
sed '1s/.*/# ViD contract 3/' "$K/CONTRACT.md" > "$X"; run sh "$T/k/check.sh" self; has "HISTORY.md's newest entry that raised the number says 2, the contract 3" 'a number the history lacks'

# what a test leaves: <kind> <n> <file: body or a comment's number> <text>
G=$T/g; put() { mkdir -p "$G/$1/$2/comments"; case $3 in body) _f=$G/$1/$2/body ;; *) _f=$G/$1/$2/comments/$3 ;; esac; cat "$K/examples/$4/message" > "$_f"; }
say() { mkdir -p "$G/$1/$2/comments"; case $3 in body) _f=$G/$1/$2/body ;; *) _f=$G/$1/$2/comments/$3 ;; esac; printf '%b\n' "$4" > "$_f"; }
git init -q --bare "$T/code.git"; git init -q "$T/w"; ( cd "$T/w" && git config user.email a@b.c && git config user.name a && git commit -q --allow-empty -m x )
report() { ( cd "$T/w" && git checkout -q --orphan "b$(git for-each-ref refs/heads | grep -c .)-$1"; git rm -rqf . > /dev/null 2>&1 || :; cp -R "$2" "./$1" && git add -A && git commit -qm "$1" && git push -q "$T/code.git" "HEAD:refs/heads/vid-results/$1" ); }
posts() { run sh "$K/check.sh" posts "$1" "$G" "$T/code.git"; }
put issues 12 body M-1-ticket; put issues 12 1 M-35-claimed; put issues 12 2 M-62-question; put issues 12 3 M-54-answer; put issues 12 4 M-59-taken-answer; put issues 12 5 M-66-note
say issues 12 6 'A word from a person.\nvid: mumbled'; printf 'vid: started\r\nby: DM\r\n' > "$G/issues/12/comments/7"; put issues 31 body M-20-step-close; put prs 21 body M-68-pull; put prs 21 1 M-41-ask; put prs 21 2 M-17-accepted
report "$(ls "$K/examples/M-77-head" | grep '^pr-')" "$K"/examples/M-77-head/pr-*; report stopped-3 "$K/examples/M-75-stopped/stopped-3"
posts auto; [ "$RC" = 0 ] || fail "a clean set: $(cat "$T/o")"; [ "$(cat "$T/o")" = 'posted: M-1 M-2 M-17 M-20 M-21 M-22 M-35 M-36 M-41 M-54 M-59 M-62 M-66 M-68 M-75 M-77' ] || fail "what was posted: $(cat "$T/o")"
# each fault, named with its place
put issues 12 8 M-59-unclosed; put issues 14 1 M-35-misspelt; say issues 14 2 'DM: done vid: tell 4'; say issues 12 9 'Questions about the rows'; put issues 12 10 M-6-amended; say issues 12 11 'vid: tell 3 — go\nBuild on it.'; say prs 22 body 'ticket: #12, the search'; say issues 32 body 'okay: production'
say issues 13 body 'Ticket #13, part 1 of 2, writing 0718f98392ac.\n\n# Step ticket S02: x'; report grade-pr-1 "$K/examples/M-73-stage-grade/grade-33-1"; mkdir "$T/e"; echo x > "$T/e/x"; report req-9-p1c1-1 "$T/e"; report stopped-4 "$K/examples/M-75-unknown-line/stopped-4"
posts auto; [ "$RC" = 1 ] || fail "a set with faults: rc $RC"
has "no form for: DM: taken \"vid: tell 3 — go, issue #12's comment 8" 'a taken line whose quote is not closed'; has 'no form for: DM: done vid: tell 4, issue #14' 'a done line with no quote'; has "no form for: vid: claimd, issue #14's comment 1" 'a misspelt first line'; has "no form for: Questions about the rows, issue #12's comment 9" 'a question that begins otherwise'; has "no form for: vid: amended. Cause: the search takes two words., issue #12's comment 10" 'a form of GitHub manual alone'
has "M-51: comment lacks the line ^by: RM\$, issue #12's comment 11" 'a line missing'; has "no form for: ticket: #12, the search, pull request #22's body" "a pull request's line"; has "M-27: body lacks the line ^commit: [0-9a-f]{40}\$, issue #32's body" 'an okay with no commit'
has 'no form for: grade-pr-1, the branch vid-results/grade-pr-1' 'a report of no name'; has 'M-72: no results.txt, the branch vid-results/req-9-p1c1-1' 'a report with no file'; has 'M-75: results.txt may not hold the line: ticket: #12, the branch vid-results/stopped-4' 'an unknown line of a closed file'
! grep -q "issue #13\|a person\|comment 7" "$T/o" || fail "a ticket not all there, a person's words or a line end is found: $(cat "$T/o")"; [ "$(grep -c '' "$T/o")" = 12 ] || fail "not eleven findings and what was posted: $(cat "$T/o")"
# the ticket's second part comes: it is judged whole
say issues 13 1 'Ticket #13, part 2 of 2, writing 0718f98392ac.\n\n## Header\n\n- number: 13\n- kind: step\n- step: S02'; posts auto; has "M-1: body lacks the line ^- export: .+\$, issue #13's body" 'a whole ticket that lacks a line'
# GitHub manual, and a test that changes the mode on the way
rm -rf "$G" "$T/code.git"; git init -q --bare "$T/code.git"; put issues 12 body M-1-replaced; put issues 12 1 M-6-amended; put issues 12 2 M-43-ask; put issues 12 3 M-18-accepted; put prs 21 body M-69-pull
report step-12-1 "$(ls -d "$K"/examples/M-80-results/*/)"; report req-31-p1c1-1 "$K/examples/M-72-manual-chunk/req-31-p1c1-1"; report pr-21-4f1c0b7d2a9e-1 "$(ls -d "$K"/examples/M-80-pull-request/*/)"
posts manual; [ "$RC" = 0 ] && [ "$(cat "$T/o")" = 'posted: M-1 M-2 M-6 M-18 M-43 M-69 M-72 M-80' ] || fail "GitHub manual: rc $RC, $(cat "$T/o")"
posts auto; has 'M-72: results.txt lacks the line ^by: TM$' "a team's report read as DevAgent's"
put issues 12 4 M-41-ask; put issues 12 5 M-5-amended; posts manual; has "no form for: vid: amended after a fact" 'a form of GitHub auto alone'; posts both; [ "$RC" = 0 ] || fail "both: $(cat "$T/o")"
report grade-31-9 "$K/examples/M-73-unknown-line/grade-33-2"; posts both; has 'M-73: grade.txt may not hold the line: note:' 'a wrong form in both modes'; posts manual; has 'no form for: grade-31-9, the branch' "a grade in GitHub manual"
exit 0
