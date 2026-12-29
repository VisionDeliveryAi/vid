#!/bin/sh
# Purpose: selftest case — the spec model's keep (call-cost design §4.2, §10.1, part 5): lib.sh model keeps each part once per key in
# the project's git folder (<git dir>/vid-cache/spec-model/<part>/, nothing under .vid/), each version a script reads its own entry (the working
# tree's PRD.md, HEAD's, a copy of the same content under another name one entry, another content another), and a count line (VID_COUNT_D,
# `model <part> <key>`) for each part worked out, none for a kept one. On the planner's toy (fixtures/planner-toy.sh): a planner run's
# stage loads are 1 cold and 0 warm, its PRD reads 1 and 0, and stages.sh scope run for three stages loads the table once; a change to
# a deriving script (a copy of checks/, a line added to stages.sh, then planner.sh, then prd.sh) works the parts it derives out again;
# a refusal is never kept, and a CR LF STAGES.md is never served the table kept for its LF copy (the toy marks *.md eol=lf, which
# git hash-object applies unless told not to). A keep that is there and cannot be written changes nothing of what is printed, nor the exit
# (INIT-FIXES-5 F5). Env: CHECKS.
# selftest-reads: the files checks/lib.sh, checks/stages.sh, checks/planner.sh, checks/prd.sh — the scripts it copies and changes
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
unset VIDM_DIR VIDM_OFF VID_COUNT_D 2>/dev/null || :
. "$CHECKS/selftest/fixtures/planner-toy.sh"
fail() { echo "spec-model-keep: $*" >&2; exit 1; }
cm() { git -c user.email=vid@selftest -c user.name=vid add -A && git -c user.email=vid@selftest -c user.name=vid commit -qm "$1"; }
mkdir -p "$T/ck"; cp -R "$CHECKS"/. "$T/ck/"; C=$T/ck
pt_toy "$T/toy"; git init -q; printf '.vid/\n' > .gitignore; printf '*.md text eol=lf\n' > .gitattributes; cm 'the spec'
K=$(cd "$(git rev-parse --git-dir)" && pwd -P)/vid-cache/spec-model
# n <part> <count file>: the count file's lines for the part
n() { grep -c "^model $1 " "$2" 2>/dev/null || :; }
ents() { ls "$K/$1" 2>/dev/null | grep -vc '^\.w\.' || :; }
# the planner: 1 stage load and 1 PRD read cold, none warm
: > "$T/c1"; VID_COUNT_D=$T/c1 sh "$C/planner.sh" check > /dev/null 2>&1 || :
[ "$(n stages "$T/c1")" = 1 ] || fail "a cold planner check loaded the stage table $(n stages "$T/c1") times, not once ($(paste -sd ';' - < "$T/c1"))"
[ "$(n prd "$T/c1")" = 1 ] || fail "a cold planner check read the PRD $(n prd "$T/c1") times, not once"
[ "$(n plan "$T/c1")" = 1 ] && [ "$(n inventory "$T/c1")" = 1 ] || fail "a cold planner check worked the pass out $(n plan "$T/c1") and the inventory $(n inventory "$T/c1") times"
: > "$T/c2"; VID_COUNT_D=$T/c2 sh "$C/planner.sh" check > /dev/null 2>&1 || :
[ ! -s "$T/c2" ] || fail "a warm planner check worked out $(paste -sd ';' - < "$T/c2")"
: > "$T/c3"; VID_COUNT_D=$T/c3 sh "$C/planner.sh" steps > /dev/null 2>&1 || :
[ "$(n stages "$T/c3")" = 0 ] && [ "$(n prd "$T/c3")" = 0 ] || fail "planner steps after check loaded the stage table or the PRD again ($(paste -sd ';' - < "$T/c3"))"
[ ! -d .vid/vid-cache ] && [ ! -d .vid/spec-model ] && [ -d "$K/stages" ] && [ -d "$K/plan" ] || fail "the keep is not in the git folder alone ($K)"
# stages.sh: three scopes, one table
rm -rf "$K/stages"; : > "$T/c4"; for k in 0 1 2; do VID_COUNT_D=$T/c4 sh "$C/stages.sh" scope --upto "$k" --reqs > /dev/null; done
[ "$(n stages "$T/c4")" = 1 ] || fail "three scopes loaded the stage table $(n stages "$T/c4") times"
# each version its own entry; one content under two names one entry
rm -rf "$K/prd"; sh "$C/lib.sh" model prd > /dev/null; sh "$C/lib.sh" model prd HEAD > /dev/null
[ "$(ents prd)" = 2 ] || fail "the working tree's PRD.md and HEAD's are $(ents prd) entries, not 2 (the working tree's has a staged copy, HEAD's none)"
cp PRD.md "$T/same.md"; : > "$T/c5"; VID_COUNT_D=$T/c5 sh "$C/lib.sh" model prd "$T/same.md" > /dev/null
[ ! -s "$T/c5" ] || fail 'a copy outside the project of HEAD'"'"'s content (no staged copy either) was worked out again: a key holds a name'
echo '<!-- other -->' >> "$T/same.md"; sh "$C/lib.sh" model prd "$T/same.md" > /dev/null; [ "$(ents prd)" = 3 ] || fail "another content is not an entry of its own ($(ents prd))"
sed -i.bak 's/^\(REQ-001 .*\)fail-if:/\1fail-if: (v2)/' PRD.md; rm -f PRD.md.bak; cm v2; sh "$C/lib.sh" model prd HEAD~1 > /dev/null
[ "$(ents prd)" = 3 ] || fail "HEAD~1, read before as HEAD, is a new entry ($(ents prd))"
sh "$C/lib.sh" model prd HEAD > /dev/null; [ "$(ents prd)" = 4 ] || fail "the new HEAD's PRD.md has no entry of its own ($(ents prd))"
# a code change works the parts it derives out again
for s in stages planner prd; do echo "# a change to $s.sh" >> "$C/$s.sh"; : > "$T/c7"; VID_COUNT_D=$T/c7 sh "$C/planner.sh" check > /dev/null 2>&1 || :
  case $s in stages) w='stages plan' ;; planner) w='plan inventory' ;; prd) w='prd stages plan' ;; esac
  for p in $w; do [ "$(n "$p" "$T/c7")" -ge 1 ] || fail "a change to $s.sh did not work $p out again ($(paste -sd ';' - < "$T/c7"))"; done; done
# a refusal is never kept: a CRLF STAGES.md is refused each time, then a fixed one is read
cp STAGES.md "$T/st"; sed 's/$/\r/' "$T/st" > STAGES.md; e=$(ents stages)
r1=0; sh "$C/stages.sh" scope --upto 1 > /dev/null 2> "$T/e1" || r1=$?; r2=0; sh "$C/stages.sh" scope --upto 1 > /dev/null 2> "$T/e2" || r2=$?
[ "$r1" != 0 ] && [ "$r1" = "$r2" ] && cmp -s "$T/e1" "$T/e2" && [ -s "$T/e1" ] || fail "a CRLF STAGES.md was not refused alike twice ($r1, $r2)"
[ "$(ents stages)" = "$e" ] || fail 'a refused stage table was kept'
cp "$T/st" STAGES.md; sh "$C/stages.sh" scope --upto 1 > /dev/null || fail 'the fixed STAGES.md is still refused'
# INIT-FIXES-5 F5: a keep that is there and cannot be written, as in a tool's sandbox: the same words, the same exit, and a scorecard that is true
if [ "$(id -u)" != 0 ]; then
  echo '<!-- not kept yet -->' >> PRD.md; VIDM_OFF=1 sh "$C/lib.sh" model prd > "$T/w1" 2>&1; [ -s "$T/w1" ] || fail 'the model prints nothing with no keep'
  (cd "$T" && rm -rf bare && mkdir bare && cp toy/PRD.md bare/ && cd bare && sh "$C/scorecard.sh" PRD.md) > "$T/s1" 2>&1
  chmod -R a-w "$K"; r=0; sh "$C/lib.sh" model prd > "$T/w2" 2>/dev/null || r=$?; r2=0; sh "$C/scorecard.sh" PRD.md > "$T/s2" 2>/dev/null || r2=$?
  r3=0; sh "$C/stages.sh" table > "$T/t2" 2>/dev/null || r3=$?; chmod -R u+w "$K"; r4=0; sh "$C/stages.sh" table > "$T/t1" 2>/dev/null || r4=$?
  [ "$r" = 0 ] && cmp -s "$T/w1" "$T/w2" || fail "a keep that cannot be written changes what the model prints (exit $r, $(wc -c < "$T/w2") bytes, not $(wc -c < "$T/w1"))"
  [ "$r2" = 0 ] && cmp -s "$T/s1" "$T/s2" && ! grep -q 'requirements=0 ' "$T/s2" || fail "the scorecard beside such a keep (exit $r2): $(grep 'requirements=' "$T/s2")"
  [ "$r3" = "$r4" ] && cmp -s "$T/t1" "$T/t2" || fail "the stage table beside such a keep: exit $r3, not $r4"
fi
echo 'spec-model-keep: ok'
