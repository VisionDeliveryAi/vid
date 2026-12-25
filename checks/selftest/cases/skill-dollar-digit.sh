#!/bin/sh
# Purpose: selftest case — a skill's text reaches the model as it is written, however the skill is started. When a skill is started with words, the
# host puts them in place of each dollar sign followed by a digit, and of the name ARGUMENTS after one, in its SKILL.md: a field of a command's awk
# becomes a word, and the command gives nothing, without an error. So no SKILL.md holds either; a field is written with brackets, `$(2)`, which awk
# reads the same and the host leaves alone. The files a skill only reads, and agents/, are not touched by the host. A planted line of each kind is
# found, and the bracketed one is not. Reads skills/: skipped in a project's layout. Env: CHECKS.
# selftest-reads: the whole tree — every skill's SKILL.md
set -eu
S=$CHECKS/../skills; [ -d "$S/vid-help" ] || { echo 'skill-dollar-digit: no skills/ beside checks/ (a project layout)'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "skill-dollar-digit: $*" >&2; exit 1; }
court() { ( cd "$1" && grep -nE '\$([0-9]|ARGUMENTS)' ./*/SKILL.md ) || :; }
mkdir -p "$T/s/a"
for l in "awk '\$2 == \"x\"'" 'print $0' 'it costs $5' 'an escaped \$1' 'the words: $ARGUMENTS'; do printf '%s\n' "$l" > "$T/s/a/SKILL.md"; [ -n "$(court "$T/s")" ] || fail "a planted line is not found: $l"; done
printf '%s\n' "awk '\$(2) == \"x\" { print \$(0), \$NF }' \"\$f\" \"\${CLAUDE_PLUGIN_ROOT}\"; /[0-9]+\$/" > "$T/s/a/SKILL.md"; [ -z "$(court "$T/s")" ] || fail "a line the host leaves alone is refused: $(court "$T/s")"
[ "$(printf 'a b\n' | awk '$(2) == "b" { print $(0) }')" = 'a b' ] || fail 'awk does not read a field in brackets'
court "$S" > "$T/out"; [ ! -s "$T/out" ] || fail "the host would put the words a skill is started with in place of these: $(cut -c1-160 "$T/out")"
echo 'skill-dollar-digit: ok'
