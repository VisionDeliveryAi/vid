#!/bin/sh
# Purpose: selftest case — a product of one file may hold the design's own colours (docs/specs/FINISHED-22-SPEC.md, 7). A page whose line is a line of design/tokens.css as staged, the spaces at its ends
# apart, is taken; the same line with one digit changed is refused, and so is it when the page alone holds it, a token's colour in a line of another form, and a raw colour beside a byte that is no UTF-8. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"; git init -q
printf '```vid-allowed-extensions\n.html .css .md\n```\n```vid-forbidden\nforbidden_dep_xyz\n```\n' > BASELINE.md; mkdir design
printf ':root {\n  --ink: #1a2b3c;\n\t--paper: #fff;\n}\n' > design/tokens.css
page() { printf '<!-- Purpose: the page -->\n<style>\n:root {\n%s\n}\n</style>\n' "$1" > index.html; git add -A; }
refused() { if sh "$CHECKS/conformance.sh" > out 2>&1; then echo "conformance-tokens: taken: $1" >&2; exit 1; fi; grep -q 'raw hex color' out || { cat out >&2; exit 1; }; }
page "      --ink: #1a2b3c; 
--paper: #fff;"; sh "$CHECKS/conformance.sh" > out 2>&1 || { echo 'conformance-tokens: the lines of the tokens were refused' >&2; cat out >&2; exit 1; }
page '  --ink: #1a2b3d;'; refused 'one digit changed'
page '  p { color: #1a2b3c; }'; refused 'the colour in a line of its own'
for l in C en_US.UTF-8; do printf 'p { color: #1a2b3d; } /* caf\351 */\n' > a.css; git add -A; LC_ALL=$l; export LC_ALL; refused "a byte that is no UTF-8, in $l"; done; unset LC_ALL; rm a.css
page '  --ink: #1a2b3c;'; git rm -q --cached design/tokens.css; refused 'no tokens staged'
exit 0
