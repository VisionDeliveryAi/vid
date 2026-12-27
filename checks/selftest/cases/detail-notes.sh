#!/bin/sh
# Purpose: selftest case — the list, the score and what a mode asks for (docs/specs/SPEC-DETAIL-SPEC.md, R1 to R3; `checks/inventory.sh notes`).
# Without PRD.md's `detail:` a project behaves as before: the same list gives the same lines, a line with no score is asked for none, the item's
# own id is no end. With it: a small, rare case is left out in normal and refused so in cautious; a serious one needs its test in both, however
# rare; of two harms the higher counts; a score with one harm, with `owner` in a harm's place, or annoying with no "how often" is refused;
# installing (`once`) counts as frequent; `guess` takes away words, never a test; `users:` adds a rare case only above about 52,000; the item's own
# `detail:` goes before the header's; `none: repeats [n]` stands in normal alone, never for a serious variant or the owner's, and its [n] is there;
# `none: superseded by A-NNN` names an answer; a line HEAD holds and the list no longer does is named. The five readings that print and judge
# nothing: --needs, --blind (no score, no end), --cases (no result), --no-words, --left-out (no superseded line, no repetition). Env: CHECKS.
# selftest-reads: its fixture alone — a small project built in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2> /dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
GIT_CEILING_DIRECTORIES=$T; export GIT_CEILING_DIRECTORIES
fail() { echo "detail-notes: $*" >&2; cat "$T/out" >&2 2> /dev/null; exit 1; }
IV=$CHECKS/inventory.sh; mkdir "$T/p"; cd "$T/p"; git init -q .
# prd <header lines> [<REQ-002's detail>]
prd() { { printf '# PRD\ngrammar: 0.26.11.1.2\n'; [ -z "$1" ] || printf '%b\n' "$1"; printf '\n## Items\n\n```vid-prd\nREQ-002 | functional | T1 | A mail goes out. | fail-if: (1) it never goes%s\nREQ-009 | functional | T1 | Later. | fail-if: (1) never\n```\n\n```vid-prd-answers\nA-031 | human | 2026-12-01 | Q: how long? | A: a day\n```\n\nVID-QUESTION: (OQ-5) how many?\n' "${2:+ | detail: $2}"; } > PRD.md; }
printf '# Inventory\n\n```vid-inventory\ngrammar: 0.9.3\nROW-12 | behavior | send | user | n/a | The mail goes out. Fails if (1) it goes twice; (2) it never goes. | REQ-002 | owed: spec-only — ticket | cases: [1] at midnight; [2] after a restart\n```\n' > INVENTORY.md
nt() { RC=0; sh "$IV" notes "$@" > "$T/out" 2>&1 || RC=$?; }
one() { printf 'N-4 | REQ-002 | %s\n' "$1" > NOTES.md; nt; }
good() { one "$1"; [ "$RC" = 0 ] && ! grep -q '^GAP' "$T/out" || fail "refused: [$1]"; }
bad() { one "$1"; [ "$RC" = 1 ] && grep -qF -- "GAP  N-4 (REQ-002) — $2" "$T/out" || fail "not refused, or not so named: [$1] ($2)"; }
C='nobody has a job -> the mail says so'; W='it goes twice'
# no detail: as before
prd ''; good "$W | end: ROW-12 (1)"; [ "$(cat "$T/out")" = 'notes: 1 read, gaps=0 owed=0' ] || fail 'an existing project reads otherwise than before'
good "$W | end: none: left out, so rare"; good "$C | score: serious | end: none: nobody asks"; bad "$C | end: REQ-002" 'dangling: "REQ-002" is no row'
# normal
prd 'detail: normal\nusers: 1,000'
good "$C | score: small/small | end: none: left out, hardly noticed"; grep -qx 'notes: 1 read, gaps=0 owed=0 no-words=1 left-out=1' "$T/out" || fail 'the count of what has no words and what is left out'
bad "$C | score: small/small | end: none: left out" 'left out without its reason'
bad "$C | score: small/small | end: none: nobody asks" 'what the mode leaves out ends none: left out, <why>'
for h in serious/small small/serious serious/serious; do bad "$W | score: $h, 0.01 a year | end: none: left out, so rare" 'left out, and its mode asks for its test: it is serious'; done
bad "$W | score: serious/serious | end: A-031" 'no end is a test, and its mode asks for one: it is serious'; good "$W | score: serious/serious | end: ROW-12 (1)"; good "$W | score: serious/serious | end: OQ-5"
bad "$W | score: small/small, owner | end: none: left out, so rare" "left out, and its mode asks for its test: it is the owner's"
cp INVENTORY.md "$T/i"; awk '/^ROW-12/ { print; print "exception | EXC-1 | RULE-1 | a place | why"; next } { print }' "$T/i" > INVENTORY.md; bad "$W | score: serious/serious | end: EXC-1" 'no end is a test'; cp "$T/i" INVENTORY.md
bad "$W | score: small/small | end: A-031" 'what the mode leaves out ends none: left out, <why>'; bad "$W | score: small/small | end: REQ-002" 'what the mode leaves out ends none: left out, <why>'
bad "$W | end: ROW-12" 'it has no score'; bad "$W | score: serious | end: ROW-12" 'its harm is scored once'; bad "$W | score: owner | end: ROW-12" 'its score begins with no harm'
bad "$W | score: owner/serious | end: ROW-12" 'its score begins with no harm'; bad "$W | score: annoying/small | end: ROW-12" 'it is annoying and does not say how often'; bad "$W | score: small/small, often | end: ROW-12" 'its score holds "often"'
# how often: installing is met once by most; a year; all users together
for f in once '1 a year' '12 a year'; do bad "$W | score: annoying/small, $f | end: none: left out, rare" 'left out, and its mode asks for its test: it is annoying and frequent'; done
good "$W | score: annoying/annoying, 0.5 a year | end: none: left out, once in two years"
prd 'detail: normal\nusers: 104,000'; bad "$W | score: annoying/annoying, 0.5 a year | end: none: left out, rare" 'left out, and its mode asks for its test: it is annoying and frequent'
prd 'detail: normal\nusers: 103000'; good "$W | score: annoying/annoying, 0.5 a year | end: none: left out, rare"; prd 'detail: normal'
# words: a case the mode gives words ends at its item too; a guess takes the words away, never the test; a way to break has none
bad "$C | score: serious/serious | end: ROW-12 [1]" "its mode gives it words, and no end is REQ-002, its requirement's own id"; good "$C | score: serious/serious | end: REQ-002, ROW-12 [1]"
good "$C | score: serious/serious, guess | end: ROW-12 [1]"; bad "$C | score: annoying/small, once, guess | end: none: left out, a good builder does it" 'left out, and its mode asks for its test: it is annoying and frequent'
bad "$C | score: serious/serious, guess | end: REQ-002" 'no end is a test'; bad "$C | score: serious/serious | end: REQ-009, ROW-12" "dangling: REQ-009 is another requirement's id"
# a dropped repetition, a changed decision, an idea that is no case here
good "$W | score: annoying/small, 3 a year | end: ROW-12, none: repeats [2]"; bad "$W | score: annoying/small, 3 a year | end: ROW-12, none: repeats [3]" 'dangling: ROW-12 has no case [3]'
bad "$W | score: annoying/small, 3 a year | end: none: repeats [2]" 'none: repeats names no case'; bad "$W | score: small/serious | end: ROW-12, none: repeats [2]" 'none: repeats, and it is serious: such a variant stays'
bad "$W | score: small/small, owner | end: ROW-12, none: repeats [2]" "none: repeats, and it is the owner's"
good "$W | score: serious/serious | end: none: superseded by A-031"; bad "$W | score: serious/serious | end: none: superseded by A-032" 'none: superseded by names no answer'; bad "$W | end: none: superseded" 'none: superseded by names no answer'
good "$W | end: none: the mail has no such button"; grep -qF 'NOTE  N-4 (REQ-002) — no score: it says that this is no case of this product (the mail has no such button)' "$T/out" || fail 'an idea that is no case here goes unnamed'
# cautious leaves nothing out; the item's own detail goes first
for h in 'detail: cautious|' 'detail: normal|cautious — it moves money'; do prd "${h%%|*}" "${h#*|}"
  bad "$C | score: small/small, 0.01 a year | end: none: left out, rare" 'left out, and its mode asks for its test: cautious leaves nothing out'; bad "$C | score: small/small, guess | end: ROW-12" 'its mode gives it words'
  bad "$W | score: small/small | end: ROW-12, none: repeats [2]" 'none: repeats, and its item is cautious'; good "$C | score: small/small | end: REQ-002, ROW-12"; done
prd 'detail: cautious' 'normal — a page nobody pays for'; good "$C | score: small/small | end: none: left out, rare"
# before its item has a row nothing is asked but that what stands there is right; owed as before; a line that disappears
prd 'detail: normal'; printf 'N-4 | REQ-009 | %s | end: owed\nN-5 | REQ-009 | x\nN-6 | - | a thought | end: owed\n' "$W" > NOTES.md; nt; [ "$RC" = 0 ] || fail 'an item with no row is asked'
one "$W | score: small/small | end: owed"; [ "$RC" = 0 ] && grep -q '^OWED  N-4' "$T/out" || fail 'owed, before the ratification'
git add -A; git commit -qm rows; printf 'N-7 | REQ-009 | x | end: owed\n' > NOTES.md; nt; [ "$RC" = 1 ] && grep -qF 'GAP  N-4 — it is gone: NOTES.md held it' "$T/out" || fail 'a line that disappears goes unnamed'
git commit -qam 'the line taken out'; nt; [ "$RC" = 1 ] && grep -qF 'GAP  N-4 — it is gone' "$T/out" || fail 'a line that disappears passes once it is committed'
rm NOTES.md; nt; [ "$RC" = 1 ] && grep -qF 'GAP  N-7 — it is gone' "$T/out" || fail 'a list that disappears whole goes unnamed'
prd ''; nt; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail 'a project with no detail: is asked for its list'
printf 'N-7 | REQ-009 | x | end: owed\n' > NOTES.md; nt; [ "$RC" = 0 ] || fail 'a line that disappears is asked for where there is no detail:'
prd 'detail: normal'; printf 'N-4 | REQ-002 | another idea | score: small/small | end: none: left out, rare\nN-7 | REQ-009 | y | end: owed\n' > NOTES.md; nt; [ "$RC" = 0 ] && ! grep -q 'its words are others' "$T/out" || fail 'an old line brought into the new form is named'
git add -A; git commit -qm 'scored'; sed -i.b 's/another idea/a third idea/' NOTES.md; nt; [ "$RC" = 0 ] && grep -qF 'NOTE  N-4 (REQ-002) — its words are others than at HEAD' "$T/out" || fail 'a number used again for another idea goes unnamed'
sed -i.b 's/^N-/  N-/' NOTES.md; git commit -qam 'indented'; rm NOTES.md; nt; [ "$RC" = 1 ] && grep -q 'it is gone' "$T/out" || fail 'an indented list disappears'
# the readings
prd 'detail: normal'; cat > NOTES.md <<'N'
N-1 | REQ-002 | the mail is off -> none goes | score: serious/small, 2 a year | end: REQ-002, ROW-12 [1]
N-2 | REQ-002 | nobody has a job -> the mail says so | score: small/small | end: none: left out, hardly noticed
N-3 | REQ-002 | it goes twice | score: annoying/small, 0.2 a year | end: none: left out, rare
N-4 | REQ-002 | an old address -> it bounces | score: small/small | end: none: superseded by A-031
N-5 | REQ-002 | read in the app -> the same mail | score: annoying/small, 5 a year, guess | end: ROW-12, none: repeats [2]
N-6 | REQ-009 | later -> later | score: serious/serious, guess | end: owed
N
rd() { nt "$@"; [ "$RC" = 0 ] || fail "$* does not exit 0"; }
rd --needs REQ-002; printf 'N-1 | REQ-002 | serious | words, test\nN-2 | REQ-002 | small | nothing\nN-3 | REQ-002 | annoying | nothing\nN-4 | REQ-002 | small | nothing\nN-5 | REQ-002 | annoying | test\n' | cmp -s - "$T/out" || fail '--needs'
rd --blind; [ "$(grep -c . "$T/out")" = 6 ] && ! grep -Eq 'serious|small|annoying|end:|score' "$T/out" || fail '--blind shows a score or an end'
rd --cases; printf 'N-1 | REQ-002 | the mail is off\nN-2 | REQ-002 | nobody has a job\nN-5 | REQ-002 | read in the app\nN-6 | REQ-009 | later\n' | cmp -s - "$T/out" || fail '--cases'
rd --no-words; printf 'N-2 | REQ-002 | nobody has a job -> the mail says so\nN-6 | REQ-009 | later -> later\n' | cmp -s - "$T/out" || fail '--no-words'
rd --left-out REQ-002 REQ-009; printf 'N-2 | REQ-002 | nobody has a job -> the mail says so\nN-3 | REQ-002 | it goes twice\n' | cmp -s - "$T/out" || fail '--left-out'
RC=0; sh "$IV" notes --else > "$T/out" 2>&1 || RC=$?; [ "$RC" = 2 ] || fail 'an unknown reading is not named'
echo 'detail-notes: ok'
