# Purpose: selftest fixture — a stand-in for checks/change.sh, for the cases of its callers (docs/specs/SPEC-ON-GITHUB-2-SPEC.md, §7's lines). Sourced
# (Env: CHECKS, T).
# ch_stub: CHECKS set to a copy whose change.sh is the stand-in; every call of it a line of $T/ch/calls. It keeps .vid/tw/changes/log as §7 has it, and
#   reads what GitHub would hold from $T/ch: open, a line `<n> <head>` for each change open there; more, lines printed once; fail, its words, a read
#   that fails; crash, one that dies; hold, a check runs until it is gone (running holds its pid, and its change is not named meanwhile); ask, the question's words; land, the exit of a landing that ends refused, its yes kept;
#   lines, printed at every read
# ch_calls <pattern>: how many calls match; ch_open <n> <head>: that change open there, in place of what it was; ch_state <state> <n> <head>: a line of the log
ch_stub() { mkdir -p "$T/ch"; cp -R "$CHECKS" "$T/ck"; cat > "$T/ck/change.sh" <<STUB
#!/bin/sh
C=$T/ch; L=.vid/tw/changes/log; echo "\$*" >> "\$C/calls"; mkdir -p .vid/tw/changes; true >> "\$L"
lg() { echo "\$1 #\$2 \$3 at=2026-12-20T10:00:00Z\${4:-}" >> "\$L"; }
st() { awk -v n="#\$1" '\$2 == n { s = \$1 " " \$3 } END { print s }' "\$L"; }
run() { kill -0 "\$(cat "\$C/running" 2>/dev/null || echo x)" 2>/dev/null; }   # one check at a time is all the cases run
hd() { awk -v n="\$1" '\$1 == n { h = \$2 } END { print h }' "\$C/open"; }
STUB
cat >> "$T/ck/change.sh" <<'STUB'
case $1 in
  read) [ ! -f "$C/crash" ] || { echo 'the stand-in died' >&2; exit 9; }
    [ ! -f "$C/fail" ] || { echo "changes unread — $(cat "$C/fail")"; exit 0; }
    [ ! -f "$C/more" ] || { cat "$C/more"; rm "$C/more"; }; [ ! -f "$C/lines" ] || cat "$C/lines"
    [ ! -f "$C/open" ] || while read -r n h; do case $(st "$n") in "asked $h"|"back $h"|"no $h"|"landed $h"|"in $h") ;; "yes $h") echo "change-yes $n" ;; "review $h") echo "change-review $n .vid/tw/changes/$n/$h" ;;
      "seen $h") run || echo "change-due $n" ;; *) lg seen "$n" "$h"; echo "change-due $n" ;; esac; done < "$C/open" ;;
  check) h=$(hd "$2"); echo $$ > "$C/running"; while [ -f "$C/hold" ]; do sleep 0.2; done; rm -f "$C/running"; mkdir -p ".vid/tw/changes/$2/$h"; cat "$C/ask" > ".vid/tw/changes/$2/$h/question"; lg asked "$2" "$h"; echo "asked $2" ;;
  land) h=$(hd "$2"); if [ -f "$C/land" ]; then lg yes "$2" "$h"; echo 'the stand-in: not landed, the yes stands'; exit "$(cat "$C/land")"; fi; lg landed "$2" "$h"; echo 'landed 1 at 0123456789ab'; echo "change-in $2 0123456789ab" ;;
  no) lg no "$2" "$(hd "$2")"; echo "change-gone $2" ;;
esac
STUB
CHECKS=$T/ck; export CHECKS; }
ch_calls() { cat "$T/ch/calls" 2>/dev/null | grep -c -- "$1" || :; }
ch_open() { { grep -v "^$1 " "$T/ch/open" 2>/dev/null || :; echo "$1 $2"; } > "$T/ch/o"; mv "$T/ch/o" "$T/ch/open"; }
ch_state() { echo "$1 #$2 $3 at=$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/tw/changes/log; }
