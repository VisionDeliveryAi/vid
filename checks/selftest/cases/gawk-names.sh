#!/bin/sh
# Purpose: selftest case — no awk program ViD ships uses one of GNU awk's own variable names as its own (BL-B6 §1, B-18).
# GNU awk sets RT on every read and refuses it as an array; mawk and the BSD awk have no RT, so ViD's own runs never saw
# it. There is no GNU awk here, so the case proves the cause by a scan: every shell file under checks/ (its cases and
# fixtures excepted), devagent/, hooks/ and viewer/, for a reserved name used as an array (NAME[), passed in (-v NAME=),
# as a redirection's file (> NAME, < NAME) or assigned in awk's spaced form (NAME = ). A shell variable ($NAME, NAME=)
# is not matched. The parts over devagent/, hooks/ and viewer/ skip where those folders are absent (a project's
# checks/ alone). The scan proves itself on planted files first. Env: CHECKS.
# selftest-reads: the whole tree — every shell file of checks/, devagent/, hooks/ and viewer/
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "gawk-names: $*" >&2; exit 1; }
N='RT|FPAT|PROCINFO|IGNORECASE|ERRNO|FIELDWIDTHS|SYMTAB|FUNCTAB|ARGIND|BINMODE|LINT|PREC|ROUNDMODE|TEXTDOMAIN'
P="(^|[^\$A-Za-z0-9_{])($N)(\\[| = )|-v +($N)=|[<>] *($N)([^A-Za-z0-9_]|\$)"
# scan <file>: each hit as <file>:<line>:<text>, for a shell file (a .sh name or a #! line naming a shell)
scan() { case $1 in *.sh) ;; *) head -n 1 "$1" 2>/dev/null | grep -q '^#!.*sh' || return 0 ;; esac
  grep -nE "$P" "$1" | sed "s|^|$1:|" || true; }
# 1. the scan finds each form planted, and no shell variable
cat > "$T/plant.sh" <<'EOF'
#!/bin/sh
RT=$(date); [ -n "$RT" ] && [ $RT = x ] || echo "${RT:+x}" > "$RT.out"
awk '{ A[$1] = 1 }'
EOF
[ -z "$(scan "$T/plant.sh")" ] || { scan "$T/plant.sh" >&2; fail 'a shell variable named RT was matched'; }
for prog in '{ RT[$1] = 1 }' '{ print > RT }' 'BEGIN { while ((getline l < RT) > 0) n++ }' 'END { PREC = 3 }'; do
  printf '#!/bin/sh\nawk %s\n' "'$prog'" > "$T/one.sh"
  [ -n "$(scan "$T/one.sh")" ] || fail "a planted use was not found: $prog"; done
printf '#!/bin/sh\nawk -v RT=x %s\n' "'{ n++ }'" > "$T/one.sh"; [ -n "$(scan "$T/one.sh")" ] || fail 'a planted -v RT= was not found'
printf '{ RT[$1] = 1 }\n' > "$T/notes.md"; [ -z "$(scan "$T/notes.md")" ] || fail 'a file that is not a shell file was scanned'
# 2. ViD's own files hold none
C=$(cd "$CHECKS" && pwd -P); R=$(cd "$C/.." && pwd -P)
find "$C" -type f ! -path "$C/selftest/cases/*" ! -path "$C/selftest/fixtures/*" > "$T/files"
for d in devagent hooks viewer; do [ -d "$R/$d" ] || { echo "no $d/ beside checks/: its part skips"; continue; }; find "$R/$d" -type f >> "$T/files"; done
[ -s "$T/files" ] || fail 'no files to scan'
: > "$T/found"; while IFS= read -r f; do scan "$f" >> "$T/found"; done < "$T/files"
if [ -s "$T/found" ]; then cut -c1-160 "$T/found" >&2
  fail "GNU awk's reserved names used as a program's own, in: $(sed 's|:.*||' "$T/found" | sort -u | sed "s|^$R/||" | tr '\n' ' ')"; fi
exit 0
