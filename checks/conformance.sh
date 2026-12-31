#!/bin/sh
# Purpose: ViD court — staged changes must conform to BASELINE.md's machine
# blocks: no new file extension outside ```vid-allowed-extensions, no staged
# added line (outside *.md) mentioning a ```vid-forbidden term, as a whole name (N-8: the
# character before and after it, where there is one, neither a letter, a digit, `_` nor `-`;
# case ignored). Fails closed.
# 0.26.10.29.3 (R7, F32): both read the project's own files only — checks/, ViD's installed courts, fixtures and self-test,
# is skipped, as checks/placement.sh skips it; a forbidden term in ViD's own files is never a reason to narrow the block.
# FIX-BATCH-T3 (B-15): so is .claude/settings.json, the host settings building writes on the owner's yes (other plugins' names),
# in the extension and forbidden-term scans; that one path alone, as checks/placement.sh skips it. Lockfiles are still read.
# serves: both (0.26.10.28.4, M9)
set -eu
IFS='
'

[ -f BASELINE.md ] || { echo 'ViD conformance: BASELINE.md missing — failing closed.' >&2; exit 1; }

block() {
  sed -n '/^```vid-'"$1"'/,/^```$/p' BASELINE.md | sed '1d;$d' | grep -v '^[[:space:]]*$' || true
}

ALLOWED=$(block allowed-extensions | tr ' ' '\n' | grep -v '^$' || true)
FORBIDDEN=$(block forbidden)
if [ -z "$ALLOWED" ]; then
  echo 'ViD conformance: no ```vid-allowed-extensions block in BASELINE.md — failing closed.' >&2
  exit 1
fi

FAIL=0

# 1. New files may not introduce an extension outside the allowed list.
for f in $(git diff --cached --name-only --diff-filter=A -- . ':(exclude)checks/' ':(exclude).claude/settings.json'); do
  base=${f##*/}
  case "$base" in .*) continue ;; esac
  case "$base" in *.*) ext=".${base##*.}" ;; *) continue ;; esac
  OK=0
  for a in $ALLOWED; do
    [ "$ext" = "$a" ] && OK=1
  done
  if [ "$OK" -eq 0 ]; then
    echo "ViD conformance: rejected — '$f' introduces extension '$ext' outside BASELINE.md's allowed list." >&2
    FAIL=1
  fi
done

# 2. Staged added lines (outside *.md) may not mention a forbidden term.
for t in $FORBIDDEN; do
  # N-8: a term matches only as a whole name, case ignored: the character before it and the one after it, where there is one, is
  # neither a letter, a digit, `_` nor `-` (so `redis` is not found in `ioredis`, nor `express` in `expression`)
  HITS=$(git diff --cached -U0 -- . ':(exclude)*.md' ':(exclude)checks/' ':(exclude).claude/settings.json' | grep '^+' | grep -v '^+++' | sed 's/^+//' |
    VID_T=$t awk 'function nm(c) { return c ~ /[A-Za-z0-9_-]/ } BEGIN { t = tolower(ENVIRON["VID_T"]); n = length(t) }
      { l = tolower($0); s = 0; while ((i = index(substr(l, s + 1), t)) > 0) { p = s + i
          if ((p == 1 || !nm(substr(l, p - 1, 1))) && (p + n > length(l) || !nm(substr(l, p + n, 1)))) { print "+" $0; next }; s = p } }' || true)
  if [ -n "$HITS" ]; then
    echo "ViD conformance: rejected — staged additions mention forbidden term '$t' (BASELINE.md):" >&2
    printf '%s\n' "$HITS" | head -n 5 | sed 's/^/    /' >&2
    FAIL=1
  fi
done

# 3. Design token court — active only when the project has a ratified design
# (design/ is optional, so absence skips this; the other courts fail closed).
# It polices APP SOURCE: colors enter the product through the ratified design
# and are referenced as tokens, so new raw hex colors outside design/ are
# rejected. Exempt: design/ (imported verbatim from the owner — spec, not
# source), checks/ (courts, not app source), *.md, *.svg, and — v0.9.7.3
# (3.9, R9) — the ledger tests (tests/invariants/): a test's expected colour
# value is data, not app source. Hex lengths 3/4/6/8 with a boundary; anchors
# whose names are hex-shaped can rarely false-positive. A line that is one of design/tokens.css as staged, the spaces at its ends
# apart, is the design's own, copied: a product of one file has nowhere else to hold it (docs/specs/FINISHED-22-SPEC.md).
if [ -f design/tokens.css ]; then
  HEX=$({ git show :./design/tokens.css 2> /dev/null | awk '{ print "=" $0 }'; git diff --cached -U0 -- . ':(exclude)*.md' ':(exclude)*.svg' ':(exclude)design/' ':(exclude)checks/' ':(exclude)tests/invariants/' | grep '^+' | grep -v '^+++' | grep -E '#([0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{3,4})($|[^0-9a-zA-Z])'; } |
    LC_ALL=C awk '{ t = substr($0, 2); gsub(/^[ \t\r]+|[ \t\r]+$/, "", t) } /^=/ { K[t] = 1; next } !(t in K)' || true)
  if [ -n "$HEX" ]; then
    echo 'ViD conformance: rejected — raw hex color in staged additions outside design/:' >&2
    printf '%s\n' "$HEX" | head -n 5 | sed 's/^/    /' >&2
    echo 'The design is law (CLAUDE.md): add a token to design/tokens.css and reference it.' >&2
    FAIL=1
  fi
fi

exit $FAIL
