#!/bin/sh
# Purpose: selftest case — design-join.sh must fail closed on a manifest row
# with no marker in the returned pack, and pass a drawing whose marks carry their examples, of which conformance.sh reads the words too (PA3-FIXES D4).
# Exits 0 only if so.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cd "$T"
printf '# brief\n```vid-design-manifest\nP01 | default | REQ-001\n```\n' > DESIGN-BRIEF.md
mkdir -p design/screens
printf '<html><body>no markers</body></html>\n' > design/screens/p01.html
if sh "$CHECKS/design-join.sh" DESIGN-BRIEF.md design/screens >/dev/null 2>&1; then exit 1; fi
printf '# brief\ngrammar: 0.9.2\n\n```vid-design-manifest\nP01 | default | REQ-001 | pins: the title\nC00 | card | REQ-001 | pins: the title\n```\n' > DESIGN-BRIEF.md
E='<style>[data-example]::before{content:attr(data-example)}</style>'; M='<p data-element="title" style="color:#222"><span data-example="Blue bicycle"><i hidden>{{ title }}</i></span></p>'
printf '<!-- @screen P01 state=default reqs=REQ-001 -->\n<section>%s</section>\n' "$M" > design/screens/p01.html; printf '<!-- @screen C00 state=card reqs=REQ-001 -->\n<article>%s</article>\n' "$M" > design/screens/c00.html
for f in p01 c00; do printf '%s\n' "$E" | cat - design/screens/$f.html > x; mv x design/screens/$f.html; done
sh "$CHECKS/design-join.sh" DESIGN-BRIEF.md design/screens > out 2>&1 || { cat out >&2; exit 1; }
grep -q 'unresolved deltas: 0' out && grep -q 'without identifier=0' out || { cat out >&2; exit 1; }
git init -q .; printf '```vid-allowed-extensions\n.html .md\n```\n```vid-forbidden\nmongo\n```\n' > BASELINE.md; rm out; git add -A; sh "$CHECKS/conformance.sh" > /dev/null 2>&1 || { echo 'design-join: conformance refuses a drawing with examples' >&2; exit 1; }
sed 's/Blue bicycle/Mongo/' design/screens/p01.html > x; mv x design/screens/p01.html; git add -A; ! sh "$CHECKS/conformance.sh" > /dev/null 2>&1 || { echo 'design-join: a forbidden name passes as an example' >&2; exit 1; }
exit 0
