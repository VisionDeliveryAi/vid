#!/bin/sh
# Purpose: selftest case — the per-item lint court (call-cost design §10.3, "No per-item process"; its rule C2): no `while read` or `for`
# loop of checks/*.sh has a body that starts a ViD script or gh, but those fixtures/call-cost-loops-allowed names, each with the reason it
# is bounded. The reading is static: fixtures/call-cost-loops.awk says what a start is and what the reader does not see. The court fails
# on a loop the list does not name (its file, its function, the loop, what it starts), on a listed loop that is not there any more, on a
# line with no reason or given twice, and on a file the reader could not follow to its end. Planted loops prove each form first.
# To re-cut the list: `sh checks/selftest/cases/call-cost-loops.sh keys` prints the key of every matching loop, one a line, as the list
# writes it, no reason; `… starts` prints each key with what its loop starts; `… diff` prints `+ <key>` for a loop to list, `- <key>`
# for a line to drop. Env: CHECKS.
# selftest-reads: the whole tree — every checks/*.sh, and the list
set -eu
CHECKS=${CHECKS:-$(cd "$(dirname "$0")/../.." && pwd)}
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "call-cost-loops: $*" >&2; exit 1; }
FX=$CHECKS/selftest/fixtures; TAB=$(printf '\t')
# scan <checks folder>: the reader's lines, byte by byte whatever the locale
scan() { LC_ALL=C awk -f "$FX/call-cost-loops.awk" "$1"/*.sh; }
# court <scan's lines> <list>: what is wrong, a line each; nothing when the two agree
court() { awk -F'\t' '
  FILENAME == ARGV[1] { if ($0 ~ /^#/ || $0 ~ /^[ \t]*$/) next; k = $1 "\t" $2 "\t" $3
    if (NF != 4 || $4 !~ /[^ \t]/) print "line " FNR " of the list: not `<file> TAB <function> TAB <loop> TAB <reason>`: " $0
    if (k in L) print "listed twice: " $1 " " $2 ": " $3; L[k] = 1; O[++n] = k; next }
  $1 == "lost" { print "not read to its end: " $2 ", at line" $3; next }
  { k = $1 "\t" $2 "\t" $3; F[k] = 1; if (!(k in L)) print "a loop the list does not name: " $1 ", " ($2 == "-" ? "outside a function" : "function " $2) ": " $3 " — starts " $4 }
  END { for (i = 1; i <= n; i++) if (!(O[i] in F)) { split(O[i], a, "\t"); print "a listed loop that is not there: " a[1] ", " (a[2] == "-" ? "outside a function" : "function " a[2]) ": " a[3] } }' "$2" "$1"; }
AL=$FX/call-cost-loops-allowed
case ${1:-} in
  keys) scan "$CHECKS" | grep -v '^lost' | cut -f1-3; exit 0 ;;
  starts) scan "$CHECKS"; exit 0 ;;
  diff) scan "$CHECKS" | grep -v '^lost' | cut -f1-3 | awk 'FILENAME == ARGV[1] { if ($0 ~ /^#/ || $0 == "") next; sub(/\t[^\t]*$/, ""); L[$0] = 1; O[++n] = $0; next } { F[$0] = 1; if (!($0 in L)) print "+ " $0 }
      END { for (i = 1; i <= n; i++) if (!(O[i] in F)) print "- " O[i] }' "$AL" -; exit 0 ;;
  '') ;;
  *) echo 'usage: call-cost-loops.sh [keys | starts | diff]' >&2; exit 2 ;;
esac

# --- the planted tree: what must be found (y_…) and what must not (n_…), each in a function named for its form
mkdir "$T/c"
printf '#!/bin/sh\necho one\n' > "$T/c/one.sh"; printf '#!/bin/sh\necho two\n' > "$T/c/two.sh"
cat > "$T/c/lib.sh" <<'PLANT'
#!/bin/sh
# a helper other files source
say_() { sh "$HERE/one.sh" "$1" > /dev/null; }
PLANT
# a part of p.sh, which sources it: its loop calls a function only p.sh defines
printf '#!/bin/sh\ny_part() { for r in a b; do inner "$r"; done; }\n' > "$T/c/part.sh"
cat > "$T/c/p.sh" <<'PLANT'
#!/bin/sh
HERE=$(cd "$(dirname "$0")" && pwd); . "$HERE/lib.sh"; . "$HERE/part.sh"
ONE=$HERE/one.sh
y_oneline() { for x in a b; do sh "$HERE/one.sh" "$x"; done; }
y_multi() {
  printf '%s\n' a b | while IFS= read -r l; do   # a comment, no part of the key
    [ -n "$l" ] || continue
    v=$(sh "$HERE/two.sh" "$l" 2> /dev/null) || exit 1
    echo "$v"
  done
}
y_nested() {
  for a in 1 2; do
    while read -r b; do
      if [ "$b" = x ]; then "$HERE/one.sh" "$a"; fi
    done < list
  done
}
inner() { [ -z "$1" ] || sh "$HERE/two.sh" "$1"; }
outer() { inner "$1"; }
y_func() { while read -r r || [ -n "$r" ]; do inner "$r"; done < list; }
y_deep() { for r in a b; do outer "$r"; done; }
y_sourced() { for r in a b; do say_ "$r"; done; }
y_gh() { for n in $(cat list); do gh api "repos/o/r/issues/$n" --jq .id; done; }
y_ghquoted() { for n in 1 2; do echo "state: $(gh issue view "$n" --json state)"; done; }
y_var() { for n in 1 2; do sh "$ONE" "$n"; done; }
y_self() { for n in 1 2; do sh "$0" sub "$n"; done; }
y_built() { for n in one two; do sh "$HERE/$n.sh"; done; }
y_braced() { for n in 1 2; do sh "${HERE%/}/one.sh" "$n"; done; }
y_prefix() { for n in 1 2; do X=1 env A=b timeout 5 sh -e "$HERE/one.sh" "$n"; done; }
keep() { _w=$1; shift; "$@" > "$_w" || return 1; }
y_wrapper() { while read -r k; do keep 'the words' sh "$HERE/one.sh" "$k" || return 0; done < list; }
y_case() {
  for n in 1 2; do
    case $n in
      1) sh "$HERE/one.sh" ;;
      *) : ;;
    esac
  done
}
y_subshell() { ( for n in 1 2; do ( cd / && sh "$HERE/one.sh" "$n" ); done ) }
y_heredocrun() { for n in 1 2; do cat <<IN
at $(sh "$HERE/one.sh" "$n")
IN
done; }
y_heredoclines() { for n in 1 2; do cat <<IN
it's "open $(
  gh api "$n"
)
IN
done; }
y_arith() { for n in 1 2; do echo $((1 + (2 * $(gh api x)))); done; }
y_afterquote() {
  awk 'BEGIN { for (i = 1; i < 2; i++) print "done; }"
    # it`s ( an awk program { of several lines' < list
  for n in 1 2; do sh "$HERE/one.sh"; done
}
for z in 1 2; do sh "$HERE/one.sh"; done
for z in 1 2; do sh "$HERE/one.sh"; done
n_comment() {
  for n in 1 2; do
    # sh "$HERE/one.sh" "$n", and gh api x
    echo "$n"   # gh issue view
  done
}
n_heredoc() { for n in 1 2; do cat <<'IN'
sh "$HERE/one.sh" $(gh api x)
for x in a; do sh "$HERE/one.sh"; done
IN
done; }
n_heredocword() { for n in 1 2; do cat <<"$(gh api x)"
sh "$HERE/one.sh"
$(gh api x)
done; }
n_heredocplain() { for n in 1 2; do cat <<-IN
	gh api "x"
	sh "$HERE/one.sh"
	IN
done; }
n_string() { for n in 1 2; do echo "; gh api x; sh $HERE/one.sh $n" '$(sh "$HERE/one.sh")' "\$(gh x)"; printf 'gh %s\n' gh; done; }
n_word() { for n in 1 2; do ghost "$n"; gh_x=1; my-gh x; grep gh list; [ "$n" = gh ]; case $n in gh) echo "$n" ;; esac; command -v gh; done; }
n_list() { for n in $(sh "$HERE/one.sh" list); do echo "$n"; done; }
n_around() { sh "$HERE/one.sh" | while read -r n; do echo "$n"; done | sh "$HERE/two.sh"; gh api x; }
n_source() { for n in 1 2; do . "$HERE/lib.sh"; done; }
n_other() { for n in 1 2; do sh "$n/own.sh"; sh checks/extractors/one.sh "$n"; sh -c 'echo "$1"' one "$n"; done; }
n_define() { for n in 1; do later() { sh "$HERE/one.sh"; }; done; }
n_wait() { while :; do sh "$HERE/one.sh" && break; sleep 1; done; }
PLANT
sh -n "$T/c/p.sh" || fail 'the planted script is no shell script'
scan "$T/c" > "$T/found"; ! grep -q '^lost' "$T/found" || fail "the reader lost its place in the planted script: $(grep '^lost' "$T/found")"
# <function> TAB <the loop's first line> TAB <what it starts>
sed "s/@/$TAB/g" > "$T/want" <<'WANT'
y_oneline@for x in a b; do sh "$HERE/one.sh" "$x"; done; }@one.sh
y_multi@while IFS= read -r l; do@two.sh
y_nested@for a in 1 2; do@one.sh
y_nested@while read -r b; do@one.sh
y_func@while read -r r || [ -n "$r" ]; do inner "$r"; done < list; }@two.sh (through inner)
y_deep@for r in a b; do outer "$r"; done; }@two.sh (through outer)
y_sourced@for r in a b; do say_ "$r"; done; }@one.sh (through say_)
y_gh@for n in $(cat list); do gh api "repos/o/r/issues/$n" --jq .id; done; }@gh
y_ghquoted@for n in 1 2; do echo "state: $(gh issue view "$n" --json state)"; done; }@gh
y_var@for n in 1 2; do sh "$ONE" "$n"; done; }@one.sh
y_self@for n in 1 2; do sh "$0" sub "$n"; done; }@p.sh
y_built@for n in one two; do sh "$HERE/$n.sh"; done; }@$n.sh
y_braced@for n in 1 2; do sh "${HERE%/}/one.sh" "$n"; done; }@one.sh
y_prefix@for n in 1 2; do X=1 env A=b timeout 5 sh -e "$HERE/one.sh" "$n"; done; }@one.sh
y_wrapper@while read -r k; do keep 'the words' sh "$HERE/one.sh" "$k" || return 0; done < list; }@one.sh
y_case@for n in 1 2; do@one.sh
y_subshell@for n in 1 2; do ( cd / && sh "$HERE/one.sh" "$n" ); done ) }@one.sh
y_heredocrun@for n in 1 2; do cat <<IN@one.sh
y_heredoclines@for n in 1 2; do cat <<IN@gh
y_arith@for n in 1 2; do echo $((1 + (2 * $(gh api x)))); done; }@gh
y_afterquote@for n in 1 2; do sh "$HERE/one.sh"; done@one.sh
-@for z in 1 2; do sh "$HERE/one.sh"; done@one.sh
-@for z in 1 2; do sh "$HERE/one.sh"; done [2]@one.sh
y_part@for r in a b; do inner "$r"; done; }@two.sh (through inner)
WANT
cut -f2- "$T/found" > "$T/got"; diff "$T/want" "$T/got" > "$T/d" || { cat "$T/d" >&2; fail 'the planted loops found are not those planted to be found (< wanted, > found)'; }

# the court on the planted tree: every loop listed passes; one left out, a stale line, a line with no reason, one twice, each fail
awk -F'\t' '{ print $1 "\t" $2 "\t" $3 "\tplanted" }' "$T/found" > "$T/al"; court "$T/found" "$T/al" > "$T/o"; [ ! -s "$T/o" ] || fail "a full list is refused: $(cat "$T/o")"
for f in y_oneline y_multi y_nested y_func y_gh; do grep -v "$TAB$f$TAB" "$T/al" > "$T/al1"; court "$T/found" "$T/al1" > "$T/o"
  grep -q "^a loop the list does not name: checks/p.sh, function $f: .* — starts " "$T/o" || fail "$f, not listed, is not refused by its file, its function, the loop and what it starts: $(cat "$T/o")"; done
{ cat "$T/al"; printf 'checks/p.sh\tgone\tfor x in a; do\tplanted\n'; } > "$T/al1"; court "$T/found" "$T/al1" > "$T/o"
[ "$(cat "$T/o")" = 'a listed loop that is not there: checks/p.sh, function gone: for x in a; do' ] || fail "a stale line is not refused: $(cat "$T/o")"
sed '3s/planted$//' "$T/al" > "$T/al1"; court "$T/found" "$T/al1" | grep -q '^line 3 of the list: not ' || fail 'a line with no reason is not refused'
{ cat "$T/al"; sed -n 1p "$T/al"; } > "$T/al1"; court "$T/found" "$T/al1" | grep -q '^listed twice: checks/p.sh y_oneline: ' || fail 'a line given twice is not refused'
# the key holds no line number: lines put above and a deeper indent change no key
{ printf '#!/bin/sh\n\n# moved down\n\n'; sed -e 1d -e 's/^  for /      for /' "$T/c/p.sh"; } > "$T/p2"; mv "$T/p2" "$T/c/p.sh"; scan "$T/c" | cmp -s - "$T/found" || fail 'a key changed though only lines around its loop moved'
# a script whose quotes do not close is not vouched for
mkdir "$T/l"; printf '#!/bin/sh\nfor x in a; do echo "open; done\n' > "$T/l/q.sh"; scan "$T/l" > "$T/lo"; : > "$T/none"; court "$T/lo" "$T/none" | grep -q '^not read to its end: checks/q.sh' || fail 'a script the reader cannot follow passes'

# --- the scripts of checks/, against the list
[ -f "$AL" ] || fail "no list of allowed loops ($AL)"
scan "$CHECKS" > "$T/found"; [ -s "$T/found" ] || fail 'no loop is found in checks/*.sh: the reader sees nothing'
court "$T/found" "$AL" > "$T/o"
[ ! -s "$T/o" ] || { cat "$T/o" >&2; fail "the loops of checks/*.sh that start a ViD script or gh, and the list (above). Work over items goes in one process (one awk, one batched read); a loop that is bounded is listed in fixtures/call-cost-loops-allowed with the reason; \`sh checks/selftest/cases/call-cost-loops.sh diff\` prints the keys"; }
echo "call-cost-loops: ok ($(grep -c . "$T/found") loops, each listed with its reason)"
