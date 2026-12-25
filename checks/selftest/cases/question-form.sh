#!/bin/sh
# Purpose: selftest case — one form for every question to the owner. It stands in the vid-answer skill alone, its section at most 25 written lines:
# the form, the trivial form, four rules, and two samples that keep it, the full one within about 130 words, its options each with what it
# brings and one of them the pick, the trivial one within 45 with no list. No other skill writes it out; every skill that
# asks the owner in ticket mode points to it, and no text has the run say each new question at once. The sort flags an `about` and a `choice` over 30 words, never the
# choice of an operation on staging or production, which holds the owner's full words. Env: CHECKS.
# selftest-reads: the whole tree — every skill's text, for the form written out a second time
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/sort.sh"
fail() { echo "question-form: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
so_toy "$T/p"; so_ok backlog add 'the first'
w() { i=0; o=''; while [ $i -lt "$1" ]; do i=$((i + 1)); o="$o word"; done; echo "${o# }"; }
# s <words of about> <choice> [<choice>]
s() { { printf 'line todo B1\ntitle Pick one\ndo Say which\nwhat The team waits.\nask Which one?\nabout %s\nchoice %s\n' "$(w "$1")" "$2"; [ -z "${3:-}" ] || printf 'choice %s\n' "$3"; printf 'then The team is told.\n'; } > "$T/s"; so_ok sort "$T/s"; grep '^flag: ' "$T/out" > "$T/fl" || : > "$T/fl"; }
n() { [ "$(grep -c . "$T/fl" || :)" = "$1" ] || { cp "$T/fl" "$T/out"; fail "$2: not $1 flag(s)"; }; }
s 30 "Yes: $(w 29)" "Later: $(w 29)"; n 0 'thirty words each'
s 31 "Yes: $(w 30)" "No: $(w 5)"; n 2 'thirty-one words'; grep -q 'B1: its about has 31 words, over 30' "$T/fl" && grep -q 'B1: its choice has 31 words, over 30' "$T/fl" || fail 'the flag names no part, or no count'
grep -q "^about $(w 31)\$" "$SO" || fail 'a flagged sort was not written'
s 5 "Deploy stage 1 to production, $(w 40)" 'Put it off'; n 0 "an operation on production"; s 5 "Deploy stage 1 to staging, $(w 40)"; n 0 'an operation on staging'
s 5 "Deploy stage 1 to staging, $(w 40)" 'Wait until tomorrow'; n 0 'an operation, or waiting'; s 5 "Use live chat: $(w 40)" 'No'; n 1 'a decision with the word live'
s 5 "Fix it before staging runs: $(w 40)" "Leave it: $(w 5)"; n 1 'a decision that names staging'
K=$CHECKS/../skills; [ -d "$K/vid-answer" ] || { echo 'question-form: ok (a project layout: no skills)'; exit 0; }
A=$K/vid-answer/SKILL.md; H='## The form of a question'; [ "$(grep -cxF "$H" "$A")" = 1 ] || fail 'vid-answer has no one section for the form'
awk -v H="$H" '$0 == H { on = 1; next } /^## / { on = 0 } on' "$A" > "$T/f"; cp "$T/f" "$T/out"; [ "$(grep -c . "$T/f")" -le 25 ] || fail 'the section is over 25 lines'
for x in '**What it is about**' 'What happens today and what is wrong with it. Two to four sentences' '**The question, in one sentence?**' '(my pick):** what you get. What it costs or risks. Why I pick it' 'What waits for your answer, and what happens until then.' '**When it is trivial**' '45 words at most' 'No list.' 'One question at a time' 'says how many more there are' 'in one word' 'look up first' 'repeat the question in one line'; do grep -qF -- "$x" "$T/f" || fail "the section lacks: $x"; done
[ "$(grep -c '^[1-4]\. ' "$T/f")" = 4 ] || fail 'the section has not four rules'
# the samples: the quoted blocks after the rules
awk '/^4\. / { on = 1; next } on' "$T/f" > "$T/sm"; awk '/^>/ { if (!q) k++; q = 1; print > (D "/sm" k); next } { q = 0 }' D="$T" "$T/sm"; [ -s "$T/sm1" ] && [ -s "$T/sm2" ] && [ ! -e "$T/sm3" ] || fail 'the section has not two samples'
[ "$(tr -d '>*' < "$T/sm1" | wc -w)" -le 135 ] || fail 'the full sample is too long'; [ "$(tr -d '>*' < "$T/sm2" | wc -w)" -le 45 ] || fail 'the trivial sample is over 45 words'
[ "$(grep -c '^> - \*\*.*:\*\* .' "$T/sm1")" -ge 2 ] && [ "$(grep -c '(my pick):\*\*' "$T/sm1")" = 1 ] || fail 'the full sample has an option without what it brings, or not one pick'
! grep -q '^> -' "$T/sm2" && grep -q 'My pick: ' "$T/sm2" || fail 'the trivial sample has a list, or no pick'; ! grep -qE 'Q[0-9]+|ROW-|/vid|[0-9a-f]{12}' "$T/sm1" "$T/sm2" || fail 'a sample holds a word of ViD'"'"'s own'
# one copy; the others point to it
[ "$(grep -rlF -- "What it costs or risks" "$K" | grep -c .)" = 1 ] && [ "$(grep -rlF -- "The question, in one sentence" "$K" | grep -c .)" = 1 ] || fail 'the form is written out in a second skill'
# every skill that puts a question on the owner's list in ticket mode, found by its command, and those whose ticket mode asks in the chat alone
for x in $(grep -lE 'queue\.sh ask (own|draft|decision)' "$K"/*/SKILL.md | sed 's|/SKILL.md$||; s|.*/||') vid-run vid-next vid-sort vid-add vid-stage vid-incorporate vid-mode vid-stage-close vid-accept-step vid-plan vid-connect; do tr '\n' ' ' < "$K/$x/SKILL.md" | tr -s ' ' | grep -q 'The form of a question' || fail "$x does not point to the form"; done
R=$K/vid-run/SKILL.md; ! grep -q 'line new in RUN-STATE.md, whole' "$R" && ! grep -qF 'say each now, whole' "$R" || fail 'the run skill still has every new question said at once'
grep '^2\. ' "$R" | grep -qF 'One question is out at a time' && grep '^2\. ' "$R" | grep -qF 'the round goes on meanwhile' || fail 'the run skill does not say that one question is out at a time, the round going on'
echo 'question-form: ok'
