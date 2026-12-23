#!/bin/sh
# Purpose: selftest case — every message of either side is in the contract, and every message of the contract is in its side's files
# (contract/check.sh words): ViD's scripts, skills and texts, and DevAgent's. A line planted in a copy of each side that opens like a
# message and is none, words taken out of a side's files, and words changed in the table are each found by name; two occurrences on one
# line are both read; a self-test, a tests folder and the exceptions of contract/not-messages are not. Skips where neither contract/
# nor devagent/ is beside checks/ (a project's layout); fails where devagent/ is and the contract is not. Env: CHECKS.
# selftest-reads: the whole tree — every file of checks/, skills/, agents/, hooks/, templates/, seed/, viewer/ and devagent/
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "contract-words: $*" >&2; exit 1; }
R=$(cd "$CHECKS/.." && pwd -P); [ -d "$R/contract" ] || [ -d "$R/devagent" ] || { echo 'needs contract/'; exit 77; }
[ -f "$R/contract/check.sh" ] || fail 'no contract/check.sh'
w() { RC=0; sh "$K/check.sh" words "$@" > "$T/o" 2>&1 || RC=$?; }
want() { [ "$RC" = 1 ] && grep -qF -- "$1" "$T/o" || fail "$2: rc $RC, $(head -n 3 "$T/o")"; }
K=$R/contract; cd "$R"
w vid checks skills agents hooks templates seed viewer; [ "$RC" = 0 ] || fail "ViD's side: $(cat "$T/o")"
w dev devagent skills/vid-devagent; [ "$RC" = 0 ] || fail "the dev side: $(cat "$T/o")"
# a line planted in a copy of each side
mkdir -p "$T/v/checks" "$T/v/tests"; cp "$R"/checks/*.sh "$T/v/checks"; cp -R "$R/devagent" "$T/d"
printf 'x\nprintf "vid: claimed, or vid: mumbled %%s" "$n"\n' >> "$T/v/checks/round.sh"; echo 'okay: later' > "$T/v/tests/x"; echo 'grade: maybe' > "$T/v/checks/x.test.sh"
w vid "$T/v"; want 'no line for: vid: mumbled, ' 'a message of ViD in no table line'; grep 'mumbled' "$T/o" | grep -q "checks/round.sh:$(grep -c '' "$T/v/checks/round.sh")\$" || fail "the planted line is not named by its place: $(cat "$T/o")"
! grep -qE 'okay: later|grade: maybe|vid: claimed' "$T/o" || fail "a test, or a message with a line, is found: $(cat "$T/o")"
echo 'then a comment `DM: sulks`' >> "$T/d/agents/dev-manager.md"; w dev "$T/d" skills/vid-devagent; want 'no line for: DM: sulks, ' 'a message of the dev side in no table line'
# words that stand in no file of their side: taken out of the side, and changed in the table
rm -rf "$T/d"; cp -R "$R/devagent" "$T/d"; sed 's/DM: awake/DM: up/g' "$R/devagent/agents/dev-manager.md" > "$T/d/agents/dev-manager.md"; w dev "$T/d"
want 'M-58: its words are in no file of dev: DM: awake' 'words the dev side writes no more'
mkdir "$T/k"; cp "$R/contract/check.sh" "$R/contract/not-messages" "$T/k"; K=$T/k; TB=$(printf '\t')
sed "s/${TB}vid: quiet${TB}/${TB}vid: hush${TB}/" "$R/contract/CONTRACT.md" > "$T/k/CONTRACT.md"; w vid checks skills agents hooks templates seed viewer; want 'M-48: its words are in no file of vid: vid: hush' 'words changed in the table'
# a retired line's words need stand nowhere, and an exception taken away is found
awk -F'\t' -v OFS='\t' '$1 == "M-48" && NF == 11 { $8 = "vid: hush"; $11 = 2 } { print }' "$R/contract/CONTRACT.md" > "$T/k/CONTRACT.md"; w vid checks skills agents hooks templates seed viewer; [ "$RC" = 0 ] || fail "a retired line's words are looked for: $(cat "$T/o")"
cp "$R/contract/CONTRACT.md" "$T/k"; grep -v '^okay: the' "$R/contract/not-messages" > "$T/k/not-messages"; w dev devagent; want 'no line for: okay: the, devagent/agents/deployer.md:' 'an exception not listed'
w team devagent; [ "$RC" = 2 ] || fail "words takes a side that is none: rc $RC"; w dev; [ "$RC" = 2 ] || fail "words takes no folder: rc $RC"
exit 0
