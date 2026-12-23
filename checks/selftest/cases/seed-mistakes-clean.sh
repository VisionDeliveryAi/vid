#!/bin/sh
# Purpose: selftest case — the list of real faults names nothing and nobody (part J). seed/mistakes.md holds at least 20 faults, each a
# line of its own, and in their text no name: no word with a capital past the start of a sentence (a project's, a person's, a tool's or a
# product's name would be one), none of a list of common stack words, no address, no id and no version number, and, where the release names its
# projects in the file VID_RELEASE_NAMES points to, none of those. Each ground is run against planted lines, which must be convicted, and the
# words a stack could share with plain speech are left alone. Read in every mode. Plugin repository only. Env: CHECKS.
# selftest-reads: the files seed/mistakes.md — the list itself
set -eu
R=$(cd "$CHECKS/.." && pwd); [ -d "$R/seed" ] && [ -d "$R/skills" ] || { echo 'needs seed/'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "seed-mistakes-clean: $*" >&2; exit 1; }
M=$R/seed/mistakes.md; [ -f "$M" ] || fail 'there is no seed/mistakes.md'
# faults <file>: each fault, one a line
faults() { awk '/^- / { if (l != "") print l; l = substr($0, 3); next } /^  [^ ]/ && l != "" { sub(/^ +/, ""); l = l " " $0; next } { if (l != "") print l; l = "" } END { if (l != "") print l }' "$1"; }
SW='react|angular|django|rails|laravel|postgres|postgresql|mysql|mongodb|redis|kafka|docker|kubernetes|nginx|node|npm|python|typescript|javascript|java|golang|aws|azure|playwright|selenium|cypress|chrome|firefox|safari|android|ios|linux|windows|macos|github|slack|stripe|s3|sql|graphql'
bad() { faults "$1" > "$T/f"
  awk '{ n = split($0, w, " "); for (i = 2; i <= n; i++) if (w[i] ~ /[A-Z]/ && w[i - 1] !~ /[.:?!]$/) { print "a name: " w[i] " in: " $0; next } if (w[1] ~ /^.+[A-Z]/) print "a name: " w[1] " in: " $0 }' "$T/f"
  grep -niwE "$SW" "$T/f" | sed 's/^/a stack word: /' || :
  grep -nE 'https?:|www\.|@|[0-9]+\.[0-9]|(^|[^a-z])[a-z]+-[0-9]|#[0-9]|/' "$T/f" | sed 's/^/an address, an id or a version: /' || :
  [ -z "${VID_RELEASE_NAMES:-}" ] || grep -niFf "$VID_RELEASE_NAMES" "$1" | sed 's/^/a named project: /' || :; }
N=$(faults "$M" | grep -c .) || :; [ "$N" -ge 20 ] || fail "seed/mistakes.md holds $N faults, under 20"
B=$(bad "$M"); [ -z "$B" ] || fail "$B"
plant() { { cat "$M"; printf -- '\n- %s\n' "$2"; } > "$T/p"; [ -n "$(bad "$T/p")" ] || fail "not convicted: $1"; }
plant 'a name within a sentence' 'A file was checked by Vigil and another took its place.'
plant 'a name that opens one, in capitals' 'JobDigest sent two mails for one search.'
plant 'a stack word' 'A row stayed in redis after the account was gone.'
plant 'an address' 'The page at www.example.com stayed open.'
plant 'an id' 'The fault row-12 came back.'
plant 'a version' 'A pass for 2.14 let in a later one.'
printf 'harbour\n' > "$T/names"; { cat "$M"; printf -- '\n- The harbour list was lost.\n'; } > "$T/p"; [ -n "$(VID_RELEASE_NAMES=$T/names; bad "$T/p")" ] || fail 'a project of the release list is not convicted'
echo "seed-mistakes-clean: ok ($N faults)"
