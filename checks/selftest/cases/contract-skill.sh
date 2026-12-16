#!/bin/sh
# Purpose: selftest case — the contract-writing skill's own commands (CONTRACT-SKILL-SPEC §8). vid-contract ships no script: its rules
# that a machine can decide are fenced commands, each opening with its name as a comment, so this case takes each out of the skill by
# that name and runs it in made-up projects. The mode: refused in develop and with no record, nothing written; held in GitHub auto and
# GitHub manual. The versions: read from the commit, never the working tree, `written` or `owed`, a consumed copy left out. The spec and
# the hub's side: the committed files, the hub's file of each version that has one (the last line of `set` with no line end too), the
# conventions decision, the newest so titled, never one that cites it; the mirror fetched only when there is none, a failed fetch ending the command. The form: the court over the
# committed block. The count: critical and high, those dropped and those that repeat left out, a file out of form not counted. The
# rule: again, clean or stopped. The folder: with W unset or empty, a command that writes there refuses, and writes nothing.
# Reads skills/: skipped in a project's layout. Env: CHECKS.
# selftest-reads: the files skills/vid-contract/SKILL.md — the skill whose commands it runs
set -eu
S=$CHECKS/../skills; [ -d "$S" ] || { echo 'contract-skill: no skills/ beside checks/ (a project layout)'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "contract-skill: $*" >&2; [ ! -s "$T/out" ] || sed 's/^/    /' "$T/out" >&2; exit 1; }
: > "$T/out"; K=$S/vid-contract/SKILL.md; [ -f "$K" ] || fail 'there is no skills/vid-contract/SKILL.md'
# cmd <name>: the fenced command whose first line is `# <name>`, its indentation taken off, into $T/cmd/<name, - for a blank>
mkdir "$T/cmd"
cmd() { awk -v n="$1" '!f && /^ *```sh$/ { f = 1; i = index($0, "`") - 1; k = 0; next } f && /^ *```$/ { f = 0; if (on) exit; next }
    f { l = substr($0, i + 1); if (!k++) on = (l == "# " n); if (on) print l }' "$K" > "$T/cmd/$(echo "$1" | tr ' ' -)"; [ -s "$T/cmd/$(echo "$1" | tr ' ' -)" ] || fail "the skill holds no command \`# $1\`"; }
for n in 'the mode' 'the versions' 'the spec' 'the hub' 'the form' 'the count' 'the rule'; do cmd "$n"; done
g() { git -c user.email=vid@selftest -c user.name=vid "$@"; }
# snap: every path of the project with its content's sum, and git's own view of it
snap() { { find . -path ./.git -prune -o -type f -print | LC_ALL=C sort | while IFS= read -r f; do cksum "$f"; done; find . -path ./.git -prune -o -type d -print | LC_ALL=C sort; git status --porcelain; } 2>/dev/null; }
run() { sh "$T/cmd/$1" > "$T/out" 2>&1; }

# --- the mode
for m in none develop auto manual; do mkdir "$T/$m"; cd "$T/$m"; git init -q; echo x > README; [ "$m" = none ] || mkdir -p .vid/plan
  case $m in develop) printf 'run: active\nnote: mode: tickets\n' > .vid/RUN-STATE.md ;; auto|manual) printf 'mode: tickets\nrun: active\n' > .vid/RUN-STATE.md; printf 'setup-answered key=github-mode value="%s" words="so" at=2026-11-20T09:00:00Z\n' "$m" > .vid/plan/setup ;; esac
  g add -A; g commit -qm one; snap > "$T/s0"; rc=0; run the-mode || rc=$?; snap > "$T/s1"
  case $m in none|develop) [ "$rc" != 0 ] || fail "the mode: held in a project with $m" ;; *) [ "$rc" = 0 ] || fail "the mode: refused in GitHub $m" ;; esac
  cmp -s "$T/s0" "$T/s1" || fail "the mode: wrote in a project with $m"; done

# --- the project the rest runs in: two versions provided, one with its block, and a copy of one it consumes
P=$T/p; mkdir -p "$P/checks" "$P/.vid"; cd "$P"; git init -q; printf 'mode: tickets\n' > .vid/RUN-STATE.md; echo '.vid/' > .gitignore
for s in ecosystem prd; do printf '#!/bin/sh\nexec sh "%s/%s.sh" "$@"\n' "$CHECKS" "$s" > "checks/$s.sh"; done
printf '#!/bin/sh\necho "$*" >> "%s/gh"; exit 1\n' "$T" > checks/github.sh
H=0123456789abcdef0123456789abcdef01234567
eco() { printf '```vid-ecosystem\necosystem: acme-eco/hub\nsystem: shop\nprovides: I-12 v1 — REQ-001\nprovides: I-07 v2 — REQ-002\nconsumes: I-20 v1 via SEAM-001 — https://github.com/acme-eco/hub/blob/%s/interfaces/I-20/interface.md\n```\n' "$H"; }
blk() { printf '```vid-contract\ninterface: %s\noperation get-receipt — returns a receipt\n  in: an order number; out: its receipt\nexample EX-1 | get-receipt\n  in: N-1; out: the receipt of N-1\n```\n' "$1"; }
{ printf '# Shop — ARCHITECTURE\n\n'; eco; echo; blk 'I-12 v1'; echo; blk 'I-20 v1'; } > ARCHITECTURE.md
printf '# Shop — PRD\n\n```vid-prd\nREQ-001 | functional | T1 | a buyer gets a receipt | fail-if: a paid order has no receipt | serves: trust | phase: pilot | feature: FEAT-01\nREQ-002 | functional | T1 | another system reads a receipt | fail-if: a receipt read differs from the kept one | serves: trust | phase: pilot | feature: FEAT-01\n```\n' > PRD.md
printf '# Decisions\n\n- **D-001** — one.\n' > DECISIONS.md; g add -A; g commit -qm one
printf 'provides: I-99 v1 — REQ-001\n' > "$T/l"; sed "/^system: shop\$/r $T/l" ARCHITECTURE.md > "$T/a" && cp "$T/a" ARCHITECTURE.md; echo 'not committed' >> PRD.md; echo 'not committed' >> DECISIONS.md
run the-versions || fail 'the versions: failed'
printf 'I-07 v2 owed\nI-12 v1 written\n' | cmp -s - "$T/out" || fail 'the versions: not the two it provides, as the commit holds them'
git show HEAD:ARCHITECTURE.md | sed '/^```vid-ecosystem/,/^```$/d; /^```vid-contract/,/^```$/d' > "$T/a"; mkdir "$T/q"; cp -R checks "$T/q/checks"; ( cd "$T/q"; git init -q; cp "$T/a" ARCHITECTURE.md; g add -A; g commit -qm one; sh "$T/cmd/the-versions" ) > "$T/out" 2>&1 || fail 'the versions: failed with no block'
[ ! -s "$T/out" ] || fail 'the versions: a system in no ecosystem has one'

# --- the folder: W unset, then empty; each command that writes there refuses for that reason, and the project is as it was
W=.vid/next/contract/I-07-v2; export W; mkdir -p "$W"; printf 'I-07 v2\nI-12 v1' > "$W/set"
awk '/^ *```sh$/ { f = 1; b = ""; next } f && /^ *```$/ { if (b ~ /(> *|mkdir[^\n]*|rm [^\n]*)"\$W/ && b !~ /\$\{W:\?/) print b; f = 0; next } f { b = b $0 "\n" }' "$K" > "$T/out"; [ ! -s "$T/out" ] || fail 'a command writes to $W and does not refuse an empty one'
for s in the-spec the-hub the-form; do for e in unset empty; do snap > "$T/s0"
    if ( if [ $e = unset ]; then unset W; else W=; fi; K=1 sh "$T/cmd/$s" ) > "$T/out" 2>&1; then fail "$s: ran with W $e"; fi
    grep -q 'W: .*work folder' "$T/out" || fail "$s: with W $e it does not say why"
    snap > "$T/s1"; cmp -s "$T/s0" "$T/s1" || fail "$s: wrote with W $e"; done; done

# --- the spec, as committed
run the-spec || fail 'the spec: failed'
[ "$(cat "$W/base")" = "$(git rev-parse HEAD)" ] || fail 'the spec: base is not the commit'
for f in PRD.md ARCHITECTURE.md DECISIONS.md; do git show "HEAD:$f" | cmp -s - "$W/spec/$f" || fail "the spec: $f is not the committed one"; done
grep -q '^REQ-002 |' "$W/effective.txt" && ! grep -q 'not committed' "$W/effective.txt" || fail 'the spec: effective.txt does not hold the requirements in force'

# --- the hub: no mirror is fetched, and a failed fetch ends it; with one, no fetch
run the-hub && fail 'the hub: went on with no mirror and a failed fetch'
[ "$(cat "$T/gh")" = hub-fetch ] || fail 'the hub: did not ask for the fetch'
HB=$T/hub; mkdir -p "$HB/interfaces/I-12" "$HB/decisions"; ( cd "$HB"; git init -q; printf 'provider: shop\nv1 | drafted\n' > interfaces/I-12/interface.md; printf '# E-001: one\n' > decisions/E-001.md
  printf '# E-002: House conventions for interfaces\n\n1. One.\n' > decisions/E-002.md; printf '# E-003: one interface departs\n\nHouse conventions for interfaces (E-002) stand, but for I-07.\n' > decisions/E-003.md; g add -A; g commit -qm one )
git init -q --bare .vid/hub.git; git --git-dir=.vid/hub.git fetch -q "$HB" HEAD:refs/hub/main; mkdir -p "$W/spec/hub"; echo old > "$W/spec/hub/I-07.md"
run the-hub || fail 'the hub: failed'; [ "$(cat "$T/gh")" = hub-fetch ] || fail 'the hub: fetched with a mirror there'
cmp -s "$HB/interfaces/I-12/interface.md" "$W/spec/hub/I-12.md" || fail 'the hub: the last version'"'"'s interface file is not beside the spec'
cmp -s "$HB/decisions/E-002.md" "$W/spec/hub/conventions.md" || fail 'the hub: the conventions are not the decision so titled (a later one only cites it)'
[ ! -e "$W/spec/hub/I-07.md" ] || fail 'the hub: a version the hub lacks left a file'
( cd "$HB"; printf '# E-004: House conventions for interfaces\n\n1. Two.\n' > decisions/E-004.md; g add -A; g commit -qm four ); git --git-dir=.vid/hub.git fetch -q "$HB" +HEAD:refs/hub/main; run the-hub || fail 'the hub: failed with two conventions decisions'; cmp -s "$HB/decisions/E-004.md" "$W/spec/hub/conventions.md" || fail 'the hub: the conventions are not the newest decision so titled'
( cd "$HB"; git rm -q decisions/E-002.md decisions/E-004.md; g commit -qm two ); git --git-dir=.vid/hub.git fetch -q "$HB" +HEAD:refs/hub/main; run the-hub || fail 'the hub: failed with no conventions decision'; [ ! -e "$W/spec/hub/conventions.md" ] || fail 'the hub: conventions with no decision'

# --- the form: the committed block's versions (the working tree's is broken here, and not read)
echo 'no block' > ARCHITECTURE.md; K=3; export K; blk 'I-07 v2' > "$W/blocks-3.md"; run the-form || fail 'the form: a good block was refused'
blk 'I-07 v2' | sed 's/^example EX-1.*/operation cancel — cancels one/' > "$W/blocks-3.md"; run the-form && fail 'the form: an operation with no example passed'
grep -q 'has no example' "$T/out" || fail 'the form: refused for another reason'
blk 'I-99 v1' > "$W/blocks-3.md"; run the-form && fail 'the form: a version the commit does not provide passed'

# --- the count
K=4; export K; M=$W/round4; mkdir "$M"
merged() { printf '%s\n' 'M4-1 | critical | record | I-07 v2 | get-receipt | one | F1 | fixed' 'M4-2 | high | owner | I-07 v2 | block | two | C1 | asked' '' 'M4-3 | high | team | I-07 v2 | block | three | A1 | Desk' 'M4-4 | critical | dropped | I-07 v2 | block | four | A2 | not so' \
  'M4-5 | high | open | I-07 v2 | block | five | C2 | M3-1' 'M4-6 | medium | record | I-07 v2 | block | six | F2 | fixed' 'M4-7 | low | record | I-07 v2 | block | seven | F3 | fixed' 'end 7'; }
merged > "$M/merged.md"; run the-count || fail 'the count: refused a good file'; [ "$(cat "$T/out")" = 'round 4 3' ] || fail 'the count: not 3 of the seven'
echo 'end 0' > "$M/merged.md"; run the-count || fail 'the count: refused a round with no finding'; [ "$(cat "$T/out")" = 'round 4 0' ] || fail 'the count: a round with no finding is not 0'
no() { if run the-count; then fail "the count: $1 was counted"; fi; ! grep -q '^round ' "$T/out" || fail "the count: $1 gave a number"; }
merged | sed 's/^M4-2 | high/M4-2 | severe/' > "$M/merged.md"; no 'a rank of its own'
merged | sed 's/^M4-3 | high | team/M4-3 | high | someone/' > "$M/merged.md"; no 'a class of its own'
{ echo '# Round 4'; merged; } > "$M/merged.md"; no 'a file with a heading'
merged | sed '$d' > "$M/merged.md"; no 'a file with no end line'
merged | sed '$s/7/8/' > "$M/merged.md"; no 'a wrong end number'
printf 'end 1\nend 0\n' > "$M/merged.md"; no 'a file with two end lines'
{ merged; echo 'M4-8 | high | record | I-07 v2 | block | eight | F4 | fixed'; } > "$M/merged.md"; no 'a file with a line after its end'
printf 'M4-1 | critical | record\nend 1\n' > "$M/merged.md"; no 'a line cut short'
rm "$M/merged.md"; no 'no file'

# --- the rule
rule() { w=$1; shift; i=0; : > "$W/rounds"; for c in "$@"; do i=$((i + 1)); echo "round $i $c" >> "$W/rounds"; done; run the-rule || fail "the rule: failed on $*"; [ "$(cat "$T/out")" = "$w" ] || fail "the rule: $* is not $w"; }
rule again 5; rule again 36 22; rule again 36 22 17; rule again 36 22 17 12; rule stopped 23 17 17; rule stopped 5 3 4; rule clean 2 0; rule clean 0; rule clean 0 0
: > "$W/rounds"; run the-rule && fail 'the rule: ruled with no round'
echo 'contract-skill: ok'
