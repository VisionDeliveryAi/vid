#!/bin/sh
# Purpose: selftest case — every message between the spec side and the planner is in contract/spec, and its words are in the scripts that write it.
# The number is one in checks/lib.sh and the contract's first line. `check.sh -C contract/spec words` finds nothing in checks/change.sh, checks/ask.sh,
# checks/spec-review.sh and the lines of checks/github.sh that make the file in-charge; a script that is not there yet is stood in for by the contract's
# own samples, and named. In a copy, a text with no line, words a side writes no more, and words changed in the table are each found by name. The
# other contract's not-messages names the words of every message here and nothing else as this contract's. Skips where neither contract/ nor
# devagent/ is beside checks/ (a project's layout); fails where devagent/ is and the contract is not. Env: CHECKS.
# selftest-reads: the whole tree — every file of contract/, checks/lib.sh, checks/github.sh, checks/change.sh, checks/ask.sh and checks/spec-review.sh
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
fail() { echo "spec-contract-words: $*" >&2; exit 1; }
R=$(cd "$CHECKS/.." && pwd -P); [ -d "$R/contract" ] || [ -d "$R/devagent" ] || { echo 'needs contract/'; exit 77; }
C=$R/contract/check.sh; K=$R/contract/spec; [ -f "$C" ] && [ -f "$K/CONTRACT.md" ] || fail 'no contract/check.sh or no contract/spec/CONTRACT.md'
# one number
N=$(sed -n '1s/^# ViD spec contract \([0-9][0-9]*\)$/\1/p' "$K/CONTRACT.md"); [ -n "$N" ] || fail "the contract's first line names no number"
[ "$(grep '^[[:space:]]*SPECCONTRACT=' "$CHECKS/lib.sh")" = "SPECCONTRACT=$N" ] || fail "checks/lib.sh does not say SPECCONTRACT=$N, once"
# the writers' scripts
mkdir "$T/s"; ex() { for x in "$@"; do cat "$K/examples/$x/message"; done; }
if [ -f "$CHECKS/change.sh" ]; then cp "$CHECKS/change.sh" "$T/s"; else echo 'stood in for: checks/change.sh'; ex S-4-change S-5-yes S-6-back S-7-no S-8-in S-13-question S-13-nothing > "$T/s/change.sh"; fi
if [ -f "$CHECKS/spec-review.sh" ]; then cp "$CHECKS/spec-review.sh" "$T/s"; else echo 'stood in for: checks/spec-review.sh'; ex S-10-review S-11-answered > "$T/s/spec-review.sh"; fi
if [ -f "$CHECKS/ask.sh" ]; then cp "$CHECKS/ask.sh" "$T/s"; else echo 'stood in for: checks/ask.sh'; ex S-12-wanted > "$T/s/ask.sh"; fi
grep -E '^h(key|who)\(\)' "$CHECKS/github.sh" > "$T/s/in-charge.sh" || fail 'checks/github.sh has no hkey and no hwho'
w() { RC=0; sh "$C" -C "$1" words "$2" "$3" > "$T/o" 2>&1 || RC=$?; }
want() { [ "$RC" = 1 ] && grep -qF -- "$1" "$T/o" || fail "$2: rc $RC, $(head -n 3 "$T/o")"; }
for s in spec plan; do w "$K" $s "$T/s"; [ "$RC" = 0 ] || fail "the side $s: $(cat "$T/o")"; done
# a text with no line, words written no more, words changed in the table
cp -R "$T/s" "$T/c"; printf 'x\nprintf "vid: yes, or vid: mumbled %%s"\n' >> "$T/c/change.sh"; w "$K" spec "$T/c"; want "no line for: vid: mumbled, $T/c/change.sh:$(grep -c '' "$T/c/change.sh")" 'a text in no table line'
rm "$T/c/change.sh"; cp "$T/s/change.sh" "$T/c"; echo 'vid: glanced' >> "$T/c/spec-review.sh"; w "$K" plan "$T/c"; want 'no line for: vid: glanced, ' 'a text of the review in no table line'
sed 's/vid: back/vid: sent/g' "$T/s/change.sh" > "$T/c/change.sh"; w "$K" plan "$T/c"; want 'S-6: its words are in no file of plan: vid: back ' 'words the planner writes no more'
rm "$T/c/ask.sh"; sed 's/ of the spec at / of it at /g' "$T/s/spec-review.sh" > "$T/c/spec-review.sh"; w "$K" spec "$T/c"; want 'S-10: its words are in no file of spec:  of the spec at ' 'words the review writes no more'
mkdir "$T/k"; cp "$K/sides" "$K/not-messages" "$T/k"; TB=$(printf '\t'); sed "s/${TB}vid: in at ${TB}/${TB}vid: now at ${TB}/" "$K/CONTRACT.md" > "$T/k/CONTRACT.md"; w "$T/k" plan "$T/s"; want 'S-8: its words are in no file of plan: vid: now at ' 'words changed in the table'
for f in ask change; do sed 's/vid: wanted/vid: desired/g' "$T/s/$f.sh" > "$T/c/$f.sh"; done; w "$K" plan "$T/c"; want 'S-12: its words are in no file of plan: vid: wanted ' 'words of a request the planner writes no more'
# the other contract's exceptions: the first two words of each message here that begins `vid: `, no more; the review's two come with its own scripts
awk -F'\t' 'NF == 11 && match($6, /^\^vid: [a-z]+/) { print substr($6, 2, RLENGTH - 1) }' "$K/CONTRACT.md" | sort > "$T/m"; [ "$(grep -c '' "$T/m")" = 9 ] || fail "not nine messages that begin vid: — $(cat "$T/m")"
awk -F'\t' '$2 == "a message of contract/spec" { print $1 }' "$R/contract/not-messages" | sort > "$T/n"
[ -f "$CHECKS/spec-review.sh" ] || { grep -vxE 'vid: (review|answered)' "$T/m" > "$T/m2"; mv "$T/m2" "$T/m"; grep -vxE 'vid: (review|answered)' "$T/n" > "$T/n2"; mv "$T/n2" "$T/n"; }
cmp -s "$T/m" "$T/n" || fail "contract/not-messages does not name them one for one: $(diff "$T/m" "$T/n")"
exit 0
