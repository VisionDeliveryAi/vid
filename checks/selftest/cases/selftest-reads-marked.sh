#!/bin/sh
# Purpose: selftest case — every case that reads the shipped tree by a glob or a recursive read says what it reads, in one
# line of its own, `# selftest-reads: the whole tree — <what>` or `# selftest-reads: its fixture alone — <why>`, so a step
# run (run.sh <names>) can run the courts that read the whole tree beside the cases it names. The scan: a line that is not
# a comment and reads by a glob (`*` in a path), `grep -r`, `find` or `ls` over a path rooted at $CHECKS, or at a variable
# the case sets from it (or run after `cd` into such a path), makes the case one that must carry the line; without it the case is refused by name and line.
# The scan proves itself on planted cases first; then every case here passes it, and the courts known to read the whole
# tree (some by name, every line, which the scan does not see) carry `the whole tree`. Env: CHECKS.
# selftest-reads: the whole tree — every case in checks/selftest/cases/
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "selftest-reads-marked: $*" >&2; exit 1; }
# scan <file>…: `<name> <line>` for each case with such a read and no selftest-reads line, its first such line
scan() { awk '
  function refs(x,   k) { for (k in V) if (x ~ ("\\$\\{?" k "([^A-Za-z0-9_]|$)")) return 1; return 0 }
  # a glob after the root (a pattern'"'"'s `.*` is none), or the root an operand of find, ls or grep -r (single-quoted text
  # left out: it expands nothing)
  function reads(x,   k, r) { gsub(/\047[^\047]*\047/, "", x); for (k in V) { r = "\\$\\{?" k "([^A-Za-z0-9_]|$)"
      if (match(x, "\\$\\{?" k "\\}?[\"/A-Za-z0-9_.{}$-]*\\*") && substr(x, RSTART + RLENGTH - 2, 2) != ".*") return 1
      if (x ~ ("(^|[[:space:](|;&`])(find|ls)[[:space:]][^;&|)]*" r) || x ~ ("grep[[:space:]]+(-[A-Za-z]*[rR]|--recursive)[^;&|)]*" r)) return 1
      # cd into the root, then ls, find or grep -r there
      if (x ~ ("(^|[[:space:](|;&`])cd[[:space:]]+\"?" r "[^;&|)]*(&&|;)[[:space:]]*(ls|find|grep[[:space:]]+(-[A-Za-z]*[rR]|--recursive))([[:space:]]|$)")) return 1 }
    return 0 }
  function done_() { if (f != "" && hit != "" && !mark) print hit }
  FNR == 1 { done_(); f = FILENAME; split("", V); V["CHECKS"] = 1; hit = ""; mark = 0 }
  /^# selftest-reads: (the whole tree|its fixture alone) — ./ { mark = 1 }
  /^[[:space:]]*#/ { next }
  { s = $0
    while (match(s, /(^|[^A-Za-z0-9_$])[A-Za-z_][A-Za-z0-9_]*=/)) {
      a = substr(s, RSTART, RLENGTH); sub(/^[^A-Za-z_]/, "", a); nm = substr(a, 1, length(a) - 1); s = substr(s, RSTART + RLENGTH); r = s
      if (substr(r, 1, 2) == "$(") { i = index(r, ")"); if (i) r = substr(r, 1, i) } else if (match(r, /[[:space:];]/)) r = substr(r, 1, RSTART - 1)
      if (refs(r)) V[nm] = 1 }
    if (hit == "" && reads($0)) { n = f; sub(/.*\//, "", n); sub(/\.sh$/, "", n); hit = n " " FNR } }
  END { done_() }' "$@"; }
# planted cases: the three forms unmarked, refused; marked either way, passed; a glob over scratch and a commented line, passed
D='$'; mkdir "$T/p"
pl() { { printf '#!/bin/sh\n# Purpose: planted. Env: CHECKS.\n'; [ -z "$2" ] || printf '# selftest-reads: %s — planted\n' "$2"; printf 'set -eu\n'; printf '%s\n' "$3" | sed "s/@/$D/g"; } > "$T/p/$1.sh"; }
pl globu '' 'for f in "@CHECKS"/*.sh; do :; done'
pl grepu '' 'R=@CHECKS/..
grep -rn x "@R/devagent" || true'
pl findu '' 'P=$(cd "@CHECKS/.." && pwd -P)
find "@P" -name x'
pl globm 'the whole tree' 'for f in "@CHECKS"/*.sh; do :; done'
pl grepm 'its fixture alone' 'R=@CHECKS/..
grep -rn x "@R/devagent" || true'
pl findm 'the whole tree' 'P=$(cd "@CHECKS/.." && pwd -P)
find "@P" -name x'
pl scratch '' 'T=$(mktemp -d); for f in "@T"/*.sh; do :; done; grep -rn x "@T"'
pl comment '' '# for f in "@CHECKS"/*.sh; do :; done
echo ok'
pl cdu '' '( cd "@CHECKS/selftest/cases" && ls ) > /dev/null'
pl cdm 'the whole tree' '( cd "@CHECKS" && find . -type f ) > /dev/null'
scan "$T"/p/*.sh > "$T/out"
for c in globu:4 grepu:5 findu:5 cdu:4; do grep -qx "${c%:*} ${c#*:}" "$T/out" || fail "the planted ${c%:*} was not refused at line ${c#*:}: $(cat "$T/out")"; done
[ "$(grep -c . "$T/out")" = 4 ] || fail "the scan refused more than the four unmarked: $(cat "$T/out")"
# every case here, nested ones too: none refused (a case's path holds no blank)
scan $(find "$CHECKS/selftest/cases" -type f -name '*.sh' | LC_ALL=C sort) > "$T/out"
[ ! -s "$T/out" ] || fail "cases that read the shipped tree by a glob or a recursive read and carry no selftest-reads line (name, line): $(tr '\n' ',' < "$T/out")"
# the courts known to read the whole tree carry `the whole tree`
for c in release-set rule-copyback writer-one-rules plan-rows-unreadable gawk-names cases-own-home citations deploy-down-verb passes devagent-model devagent-dm; do
  [ -f "$CHECKS/selftest/cases/$c.sh" ] || fail "no case $c"
  grep -q '^# selftest-reads: the whole tree — .' "$CHECKS/selftest/cases/$c.sh" || fail "$c.sh reads the whole tree and is not marked so"
done
echo 'selftest-reads-marked: ok'
