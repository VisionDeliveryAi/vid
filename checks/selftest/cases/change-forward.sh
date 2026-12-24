#!/bin/sh
# Purpose: selftest case — a change brought forward (SPEC-ON-GITHUB part 2, R11), no model and no GitHub. Two add a row and a decision at once: both stay, main's
# first; the change's numbers go on after main's and after a reserved one, in its own lines, its review, its map and its why, a range among them; a word of main's
# that names the same number stays, an example value CAT-0412 and an id main alone defines stay, and a transition keeps its -T. What both touched is a
# stop, exit 3, with file, line and commit, the folder byte for byte as before: the same row, an item both amended, a file one removed, a range that would come
# apart. What each did to lines of its own stands though they touch: a last line edited by one and lines added by the other, either way round, above it too, and two
# lines side by side; an addition inside a stretch the other rewrote or removed is a stop. A design file each made goes in; a file that holds no newline at its end keeps none. Brought forward to its own base it is the same change. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "change-forward: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
g() { git -c core.hooksPath=/dev/null "$@"; }
mkdir "$T/r"; cd "$T/r"; g init -q -b main .
printf '# PRD\n\n```vid-prd\nREQ-001 | one\nREQ-002 | two\n```\n\n```vid-prd-findings\nF-001 | first | noted\n```\n' > PRD.md
printf '# INVENTORY\n\n```vid-inventory\nROW-001 | a | the page opens\nROW-002 | b | the value CAT-0412 is shown\nROW-003 | c | the mail goes out\n```\n' > INVENTORY.md
printf -- '- **D-001** one | why: x | enforced: ROW-001\n' > DECISIONS.md; printf 'no newline at the end' > NOTES.md; mkdir design; echo a > design/a.html; g add -A; g commit -qm base; B=$(git rev-parse HEAD)
# the change <folder>: what the tree holds now as a draft's form on $B, the tree put back
mk() { X=$T/$1; rm -rf "$X"; mkdir -p "$X/files"; echo "$B" > "$X/base"; for f in $(g diff --name-only "$B" -- . ':!design'); do if [ -f "$f" ]; then cp "$f" "$X/files/"; else echo "$f" >> "$X/deleted"; fi; done
  for f in $(g ls-files -mo design); do [ -f "$f" ] || { echo "$f" >> "$X/deleted"; continue; }; mkdir -p "$X/design"; cp "$f" "$X/$f"; done; printf 'none\n' > "$X/review"; echo 'a change' > "$X/why"; g reset -q --hard "$B"; g clean -qfd; }
ed() { sed "$2" "$1" > "$T/e" && cat "$T/e" > "$1"; }
F() { RC=0; sh "$CHECKS/change.sh" forward "$@" > "$T/out" 2> "$T/err" || RC=$?; }
sum() { (cd "$1" && find . -type f | sort | xargs cksum); }
# the change: two rows, a finding and a decision, naming each other; its review, map and why too
ed INVENTORY.md 's/^\(ROW-003 .*\)$/\1\
ROW-004 | d | as ROW-004 and ROW-002, the value CAT-0412; ROW-004-T1; ROW-004..005 and ROW-004..ROW-005; not XROW-004\
ROW-005 | e | by D-002/'; ed PRD.md 's/^\(F-001 .*\)$/\1\
F-002 | second, on ROW-005 | noted/'; echo '- **D-002** two, for ROW-004 | why: y | enforced: ROW-004' >> DECISIONS.md; printf 'no newline here either' > NOTES.md; echo b > design/b.html; mk c
printf 'finding ROW-004, D-002 | words on F-002\n' > "$X/review"; echo 'ROW-004: added from D-002' > "$X/map"; echo '/vid add: ROW-004 and ROW-005' > "$X/why"; cp -R "$X" "$T/c0"
# main meanwhile: the same numbers, others' words, one of them naming ROW-004 and D-002
ed INVENTORY.md 's/^\(ROW-003 .*\)$/\1\
ROW-004 | m | main'"'"'s, as ROW-004 says\
ROW-005 | m | main'"'"'s too/'; ed PRD.md 's/^\(F-001 .*\)$/\1\
F-002 | main'"'"'s | noted/'; echo '- **D-002** main'"'"'s | why: z | enforced: ROW-004' >> DECISIONS.md; echo c > design/c.html; g add -A; g commit -qm 'main moved'; M=$(git rev-parse HEAD)
mkdir -p .vid; printf 'D-003\tmanager\t2026-01-01T00:00:00Z\n' > .vid/decision-ids
F "$X" "$M"; [ "$RC" = 0 ] || fail "not brought forward (exit $RC)"; [ "$(cat "$X/base")" = "$M" ] || fail 'its base is not the commit'
printf 'D-002 -> D-004\nF-002 -> F-003\nROW-004 -> ROW-006\nROW-005 -> ROW-007\n' > "$T/w"; sort "$X/renumbered" | cmp -s - "$T/w" || fail "other numbers: $(cat "$X/renumbered")"
cat > "$T/w" <<'EOF2'
# INVENTORY

```vid-inventory
ROW-001 | a | the page opens
ROW-002 | b | the value CAT-0412 is shown
ROW-003 | c | the mail goes out
ROW-004 | m | main's, as ROW-004 says
ROW-005 | m | main's too
ROW-006 | d | as ROW-006 and ROW-002, the value CAT-0412; ROW-006-T1; ROW-006..007 and ROW-006..ROW-007; not XROW-004
ROW-007 | e | by D-004
```
EOF2
cmp -s "$X/files/INVENTORY.md" "$T/w" || fail "the rows are other: $(diff "$X/files/INVENTORY.md" "$T/w")"
[ "$(tail -n 2 "$X/files/DECISIONS.md")" = "- **D-002** main's | why: z | enforced: ROW-004
- **D-004** two, for ROW-006 | why: y | enforced: ROW-006" ] || fail 'the decisions are other'; grep -q '^F-003 | second, on ROW-007 | noted$' "$X/files/PRD.md" && grep -q "^F-002 | main's | noted$" "$X/files/PRD.md" || fail 'the findings are other'
[ "$(cat "$X/review" "$X/map" "$X/why")" = 'finding ROW-006, D-004 | words on F-003
ROW-006: added from D-004
/vid add: ROW-006 and ROW-007' ] || fail 'its review, its map or its why keeps an old number'; [ "$(cat "$X/files/NOTES.md"; echo x)" = 'no newline here eitherx' ] || fail 'a newline was added'; [ "$(ls "$X/design")" = b.html ] || fail 'its design file is lost, or main'"'"'s came along'
# to its own base: the same change, but for the reserved number
rm .vid/decision-ids; cp -R "$T/c0" "$T/c1"; F "$T/c1" "$B"; [ "$RC" = 0 ] && [ ! -s "$T/c1/renumbered" ] && rm "$T/c1/renumbered" && diff -r "$T/c0" "$T/c1" > "$T/err" || fail 'a change brought forward to its own base is another one'
# stops: <what> <file:line expected>, the folder as it was
stop() { S0=$(sum "$X"); F "$X" "$M"; [ "$RC" = 3 ] || fail "$1: no stop (exit $RC)"; grep -q "^$2 " "$T/out" || fail "$1: not said as $2"; [ "$(sum "$X")" = "$S0" ] || fail "$1: the folder changed"; }
main() { g add -A; g commit -qm "$1"; M=$(git rev-parse HEAD); }
back0() { g reset -q --hard "$B"; }
back0; ed INVENTORY.md 's/the page opens/the page opens at once/'; mk c; ed INVENTORY.md 's/the page opens/the page opens slowly/'; main same; stop 'the same row' "INVENTORY.md:4 $(printf %.12s "$M")"
back0; ed PRD.md 's/^\(REQ-002 .*\)$/\1\
REQ-002 AMENDED | two, once more/'; mk c; ed PRD.md 's/^\(REQ-001 .*\)$/\1\
REQ-002 AMENDED | two, otherwise/'; main amended; stop 'an item both amended' "PRD.md:5 $(printf %.12s "$M")"
back0; echo b > design/a.html; mk c; rm design/a.html; main removed; stop 'a file main removed' "design/a.html $(printf %.12s "$M")"
back0; rm design/a.html; mk c; echo z > design/a.html; main changed; stop 'a file the change removes' "design/a.html $(printf %.12s "$M")"
back0; echo n > design/n.html; mk c; echo m > design/n.html; main both; stop 'a file both made' "design/n.html $(printf %.12s "$M")"
back0; ed INVENTORY.md 's/^\(ROW-003 .*\)$/\1\
ROW-005 | d | the rows ROW-004..ROW-005\
ROW-004 | e | x/'; mk c; ed INVENTORY.md 's/^\(ROW-003 .*\)$/\1\
ROW-005 | m | main/'; main apart; stop 'a range that comes apart' 'INVENTORY.md: the range'
# a rule's number stands after its class word: renumbered as any
back0; ed INVENTORY.md 's/^\(ROW-003 .*\)$/\1\
rule | RULE-004 | theirs, as RULE-004 | sites: x/'; mk c; back0; ed INVENTORY.md 's/^\(ROW-003 .*\)$/\1\
rule | RULE-004 | main | sites: y/'; main rule; F "$X" "$M"; [ "$RC" = 0 ] && grep -qx 'rule | RULE-004 | main | sites: y' "$X/files/INVENTORY.md" && grep -qx 'rule | RULE-005 | theirs, as RULE-005 | sites: x' "$X/files/INVENTORY.md" || fail 'two rules of one number'
# one removes what the other did not touch; a change of main elsewhere stays
back0; ed INVENTORY.md '/^ROW-001 /d'; mk c; ed INVENTORY.md 's/the mail goes out/the mail goes out twice/'; ed PRD.md 's/| one$/| one more/'; main elsewhere; F "$X" "$M"; [ "$RC" = 0 ] && ! grep -q '^ROW-001' "$X/files/INVENTORY.md" && grep -q 'goes out twice$' "$X/files/INVENTORY.md" && [ ! -f "$X/files/PRD.md" ] || fail 'a word of main elsewhere is lost, or a file the change does not hold came along'
F "$X" 0000000000000000000000000000000000000000; [ "$RC" = 1 ] || fail 'a commit that is not there'
# lines that touch: near <what> <the file expected>, from the file n the change holds and the one main holds
near() { F "$X" "$M"; [ "$RC" = 0 ] || fail "$1: sent back (exit $RC)"; printf %s "$3" > "$T/w"; cmp -s "$X/files/$2" "$T/w" || fail "$1: $(diff "$X/files/$2" "$T/w")"; }
two() { back0; printf %s "$2" > "$1"; mk c; back0; printf %s "$3" > "$1"; main touch; }
D1='- **D-001** one | why: x | enforced: ROW-001'; N='
'
two DECISIONS.md "$D1 | replaced-by: D-002$N- **D-002** theirs | why: y | enforced: none$N" "$D1$N- **D-002** main's, on D-002 | why: z | enforced: none$N"
near 'the last decision replaced, and one of main below it' DECISIONS.md "$D1 | replaced-by: D-003$N- **D-002** main's, on D-002 | why: z | enforced: none$N- **D-003** theirs | why: y | enforced: none$N"
grep -qx 'D-002 -> D-003' "$X/renumbered" || fail 'the change did not take the next number'
two DECISIONS.md "$D1$N- **D-002** theirs | why: y | enforced: none$N" "$D1 | replaced-by: D-002$N- **D-002** main's | why: z | enforced: none$N"
near 'main replaced the last decision, and the change adds one' DECISIONS.md "$D1 | replaced-by: D-002$N- **D-002** main's | why: z | enforced: none$N- **D-003** theirs | why: y | enforced: none$N"
two DECISIONS.md "a line above$N$D1$N" "$D1, edited$N"; near 'an addition above an edited line' DECISIONS.md "a line above$N$D1, edited$N"
two DECISIONS.md "$D1, edited$N" "a line above$N$D1${N}a line below$N"; near 'additions of main on both sides of an edited line' DECISIONS.md "a line above$N$D1, edited${N}a line below$N"
B0=$B; back0; printf '01\n02\n' > DECISIONS.md; main numbers; B=$M; two DECISIONS.md "01${N}2$N" "1${N}02$N"; near 'lines of digits, one each' DECISIONS.md "1${N}2$N"
back0; printf 'one\ntwo\nthree\nfour\n' > DECISIONS.md; main lines; B=$M
two DECISIONS.md "one${N}2${N}three${N}four$N" "one${N}two${N}3${N}four$N"; near 'two lines side by side, one each' DECISIONS.md "one${N}2${N}3${N}four$N"
two DECISIONS.md "one${N}two${N}three$N" "one${N}two${N}three${N}four${N}main's$N"; near 'one line removed, and one added below it' DECISIONS.md "one${N}two${N}three${N}main's$N"
back1() { stop "$1" "DECISIONS.md:$2 $(printf %.12s "$M")"; }
two DECISIONS.md "one${N}2${N}three${N}four$N" "one${N}TWO${N}three${N}main's$N"; back1 'the same line, another of main beside it' 2
two DECISIONS.md "one${N}2${N}3${N}four$N" "one${N}two${N}main's${N}three${N}four$N"; back1 'an addition inside two lines rewritten' 3
two DECISIONS.md "one${N}two${N}theirs${N}three${N}four$N" "one${N}2${N}3${N}four$N"; back1 'an addition of the change inside what main rewrote' 2
two DECISIONS.md "one${N}four$N" "one${N}two${N}three${N}main's${N}four$N"; back1 'an addition at the end of lines removed' 4
two DECISIONS.md "one${N}three${N}four$N" "one${N}2${N}three${N}four$N"; back1 'a line edited and removed' 2
B=$B0
