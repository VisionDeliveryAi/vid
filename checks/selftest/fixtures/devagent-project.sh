#!/bin/sh
# Purpose: selftest fixture — a tiny code repository for DevAgent's run script (v0.26.10.24.1 R4). Sourced by the
# devagent-run case. `sp_project` makes $T/origin.git, a local bare repository, and pushes to it one commit ($SP_C) of a
# runner and four cases: ROW-001 passes, ROW-002 reaches for the product, ROW-003 hangs, ROW-004 passes after it. It
# writes the dev setup record $T/work/dev-setup.txt: engines alpha and beta, a case limit of 3 seconds, the product a
# background process. v0.26.10.24.4: product.txt, ROW-005 reads it, and ROW-006 stays green whatever it says. The runner honours SELECTION as a pattern over case names, CASE_LIMIT and RESULTS, and six
# selections of its own: noreport writes no results report; quoted writes one whole, whose error quotes a file's bytes, a NUL among them; cut writes one with no closing tag; noreport-once writes none the first time; stray leaves a
# process behind; quiet and dies go silent, dies after marking a service dead. Reads only files under checks/. Env: T.
# sp_split: three test files more, of cases of their own (their `# case` lines), pushed to main ($SP_C): tests/files/a.sh, data.sh, whose name holds the first's,
# and sub/a.sh. The runner keeps to ONLY_FILES and NOT_FILES, but with SP_DEAF set; each report's case names its test file. A case logs its start and end in
# $T/ran, `<RUN_ID> <ENGINE> <test file> <case> <start|end> <seconds>`, and does what $T/do-<case> says; $T/drop-<case> leaves it out, $T/time-<case> is the seconds its report gives. $T/work/split.txt is that project's record: up to three
# environments, each product its own ($T/up/<RUN_ID>, its pid), split: files, names chosen by <words>. sp_times <case>=<seconds> …:
# the newest cases files there are, in alpha and beta
# sp_rows <test file, less its folder and ending>=<case> …: those files more, pushed ($SP_C, $H its first 12), and $T/work/rows.txt, split.txt with one environment, rows of up to five and
# shares:, which prints $T/shares, `<test file> <names>` a line. The runner stands being called twice at once: all it writes is beside RESULTS
# 0.26.11.1.1 (R5): the record's kept: line, which a rehearsal needs; the toy keeps no permanent records.
SP_T=$T; export SP_T
# the case's runs count their places in a folder of the case's own, however the case was started, never in the user's ~/.devagent
case ${DEVAGENT_ENVIRONMENTS:-} in "$T"/*) ;; *) DEVAGENT_ENVIRONMENTS=$T/slots; export DEVAGENT_ENVIRONMENTS ;; esac
sp_git() { git -c user.email=sp@selftest -c user.name=sp "$@"; }
sp_project() {
  git init -q --bare "$T/origin.git"; git -C "$T/origin.git" symbolic-ref HEAD refs/heads/main
  git init -q "$T/dev"; git -C "$T/dev" symbolic-ref HEAD refs/heads/main; mkdir -p "$T/dev/tests/cases" "$T/work"
  cat > "$T/dev/tests/runner.sh" <<'R'
#!/bin/sh
echo "runner: $ENGINE, selection ${SELECTION:-all}"
case ${SELECTION:-} in
  noreport) echo 'nothing collected'; exit 4 ;;
  noreport-once) if [ ! -f "$SP_T/tried" ]; then : > "$SP_T/tried"; echo 'nothing collected'; exit 4; fi; SELECTION=ROW-001 ;;
  quoted) printf '<testsuite name="toy"><testcase name="collection"><error message="SyntaxError: ._a.spec: \000\005 unexpected">Mac\000</error></testcase></testsuite>\n' > "$RESULTS"; exit 1 ;;
  cut) echo '<testsuite name="toy"><testcase name="ROW-001-home"/>' > "$RESULTS"; exit 1 ;;
  stray) sleep 300 & echo $! > "$SP_T/stray"; SELECTION=ROW-001 ;;
  quiet) exec sleep 30 ;;
  dies) echo dead > "$SP_T/dead"; exec sleep 30 ;;
esac
exec 3>&1; { echo '<testsuite name="toy">'
  for c in tests/cases/*.sh tests/files/*.sh tests/files/*/*.sh; do [ -f "$c" ] || continue
    [ -n "${SP_DEAF:-}" ] || { [ -z "${ONLY_FILES:-}" ] || printf '%s\n' "$ONLY_FILES" | grep -qxF "$c" || continue; [ -z "${NOT_FILES:-}" ] || ! printf '%s\n' "$NOT_FILES" | grep -qxF "$c" || continue; }
    a=; [ ! -d tests/files ] || a=" file=\"$c\""
   for n in $(case $c in (tests/cases/*) basename "$c" .sh ;; (*) sed -n 's/^# case //p' "$c" ;; esac); do
    echo "$n" | grep -Eq "${SELECTION:-.}" && [ ! -f "$SP_T/drop-$n" ] || continue
    sh "$c" "$n" > "$RESULTS.out" 2>&1 & p=$!; s=0
    while kill -0 "$p" 2>/dev/null && [ "$s" -lt "$CASE_LIMIT" ]; do sleep 1; s=$((s + 1)); done
    if kill -0 "$p" 2>/dev/null; then kill -9 "$p"; wait "$p" 2>/dev/null
      echo "<testcase$a name=\"$n\" time=\"$s\"><failure message=\"stopped at the case limit\"/></testcase>"; continue; fi
    rc=0; wait "$p" || rc=$?; [ ! -f "$SP_T/time-$n" ] || s=$(cat "$SP_T/time-$n"); grep '^covers: ' "$RESULTS.out" >&3 || true
    if [ "$rc" = 0 ]; then echo "<testcase$a name=\"$n\" time=\"$s\"/>"
    else echo "<testcase$a name=\"$n\" time=\"$s\"><failure message=\"$(head -n 1 "$RESULTS.out")\"/></testcase>"; fi
   done; done
  echo '</testsuite>'; } > "$RESULTS.tmp"; rm -f "$RESULTS.out"
mv "$RESULTS.tmp" "$RESULTS"
R
  printf '[ -z "${SP_COVER:-}" ] || echo "covers: ROW-001 3"\nexit 0\n' > "$T/dev/tests/cases/ROW-001-home.sh"; echo 'exit 0' > "$T/dev/tests/cases/ROW-004-after.sh"
  echo 'exec sleep 30' > "$T/dev/tests/cases/ROW-003-hangs.sh"
  echo good > "$T/dev/product.txt"; echo 'exit 0' > "$T/dev/tests/cases/ROW-006-weak.sh"
  printf 'grep -q good product.txt || { echo "ROW-005: promised good, saw $(cat product.txt)"; exit 1; }\n' > "$T/dev/tests/cases/ROW-005-value.sh"
  cat > "$T/dev/tests/cases/ROW-002-product.sh" <<'R'
[ -f "$SP_T/product.pid" ] && kill -0 "$(cat "$SP_T/product.pid")" && exit 0
echo 'setup: no product to reach'; exit 1
R
  ( cd "$T/dev" && git add -A && sp_git commit -qm 'the toy' && git remote add origin "$T/origin.git" && git push -q origin main )
  SP_C=$(git -C "$T/dev" rev-parse HEAD)
  cat > "$T/work/dev-setup.txt" <<R
repo: $T/origin.git
engines: alpha beta
environments: 1
case-limit: 3
start: [ -n "\$NO_PRODUCT" ] || { sleep 300 > /dev/null 2>&1 & echo \$! > "\$SP_T/product.pid"; }
stop: [ ! -f "\$SP_T/product.pid" ] || { kill "\$(cat "\$SP_T/product.pid")"; mv "\$SP_T/product.pid" "\$SP_T/product.was"; }
run: sh tests/runner.sh
kept: echo 'kept: none — the toy keeps no permanent records'
R
}
sp_split() {
  mkdir -p "$T/dev/tests/files/sub" "$T/up"; for x in 'a ROW-021-one ROW-021-two' 'data ROW-022-one' 'sub/a ROW-023-one'; do set -- $x; f=$T/dev/tests/files/$1.sh; shift; { printf '# case %s\n' "$@"
    echo 'l() { echo "$RUN_ID $ENGINE $0 $1 $2 $(date +%s)" >> "$SP_T/ran"; }; l "$1" start; r=0; [ ! -f "$SP_T/do-$1" ] || . "$SP_T/do-$1"; l "$1" end; exit "$r"'; } > "$f"; done
  ( cd "$T/dev" && git add -A && sp_git commit -qm 'three test files' && git push -q origin main ); SP_C=$(git -C "$T/dev" rev-parse HEAD)
  cat > "$T/work/split.txt" <<R
repo: $T/origin.git
engines: alpha beta gamma
environments: 3
case-limit: 60
start: echo "up \$RUN_ID \$(date +%s)" >> "\$SP_T/envs"; [ ! -f "\$SP_T/do-start" ] || . "\$SP_T/do-start"; sleep 300 > /dev/null 2>&1 & echo \$! > "\$SP_T/up/\$RUN_ID"
stop: [ ! -f "\$SP_T/up/\$RUN_ID" ] || { kill "\$(cat "\$SP_T/up/\$RUN_ID")" 2>/dev/null || true; mv "\$SP_T/up/\$RUN_ID" "\$SP_T/up/\$RUN_ID.was"; }; echo "down \$RUN_ID \$(date +%s)" >> "\$SP_T/envs"
leftovers: [ ! -f "\$SP_T/up/\$RUN_ID" ] || echo "\$RUN_ID is up"
run: sh tests/runner.sh
split: files
entry: the product line of start:
R
}
sp_times() { mkdir -p "$T/work/runs/99990101T000000Z-1"; for e in alpha beta; do { echo '<testsuites>'; for x in "$@"; do case $x in *=*) n=${x%%=*}; f=$(cd "$T/dev" && grep -l "^# case $n\$" tests/files/*.sh tests/files/*/*.sh); echo "<testcase file=\"$f\" name=\"$n\" time=\"${x#*=}\"/>" ;; esac; done; echo '</testsuites>'; } > "$T/work/runs/99990101T000000Z-1/cases-$e.xml"; done; }
sp_rows() {
  for x in "$@"; do sed -e '/^# case /d' "$T/dev/tests/files/data.sh" > "$T/x"; { echo "# case ${x#*=}"; cat "$T/x"; } > "$T/dev/tests/files/${x%%=*}.sh"; done
  ( cd "$T/dev" && git add -A && sp_git commit -qm 'more test files' && git push -q origin main ); SP_C=$(git -C "$T/dev" rev-parse HEAD); H=$(printf %.12s "$SP_C")
  printf 'while read -r f n; do printf "tests/files/%%s.sh\\t%%s\\n" "$f" "$n"; done < "$SP_T/shares"\n' > "$T/work/shares.sh"
  { sed 's/^environments: .*/environments: 1/' "$T/work/split.txt"; printf 'measured: 9 100 x\ntogether: 5\nshares: sh "$SP_T/work/shares.sh"\n'; } > "$T/work/rows.txt"; }
