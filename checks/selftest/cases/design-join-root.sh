#!/bin/sh
# Purpose: selftest case — the section root needs no identifier (BL-B3 §11, B3-ROOT, R9).
# vid-design's rule says a section's root is mapped by its marker, and the
# instrument measures it as identifier `root`; the join's identifier check
# agrees. Under a `grammar: 0.9.2` brief, a section whose styled root carries
# no data-element and whose styled children all carry one joins clean (exit 0,
# `without identifier=0`); the same section with a styled child lacking one
# still prints `no identifier` for that child, never for the root, and exits 1.
# Text inside a comment is never an element: a comment between the
# marker and the root holding tag-like text (`<main>`) leaves the root its
# exemption, and a comment inside the section holding a styled tag adds no
# styled element (clean, `styled elements=5 without identifier=0`).
# An opening tag broken by CR LF (`<section` CR LF ` style=…`) is read as
# a tag: it is the root, and the styled child after it without an
# identifier is convicted.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cd "$T"
mkdir -p design/screens
printf '# brief\ngrammar: 0.9.2\n\n```vid-design-manifest\nP01 | default | REQ-001 | pins: the heading text; one call to action\nC00 | shell-anonymous | REQ-001 | pins: one primary nav\n```\n' > DESIGN-BRIEF.md
cat > design/screens/pack.html <<'HTML'
<!-- @screen P01 state=default reqs=REQ-001 -->
<!-- the home screen, drawn by the rule: the root is mapped by its marker -->
<main style="padding: 24px; display: flex; flex-direction: column">
  <h1 data-element="page-title" style="font-size: 32px">{{ title }}</h1>
  <a data-element="primary-action" style="color: #0a5; padding: 8px 16px" href="#">Start</a>
</main>
<!-- @screen C00 state=shell-anonymous reqs=REQ-001 -->
<header style="background: #fff"><nav data-element="primary-nav" style="display: flex">{{ nav }}</nav></header>
HTML
OUT=$(sh "$CHECKS/design-join.sh" DESIGN-BRIEF.md design/screens 2>&1) || { printf '%s\n' "$OUT" >&2; echo 'design-join-root: a styled section root without data-element convicted the join; the rule says its marker maps it' >&2; exit 1; }
printf '%s\n' "$OUT" | grep -q 'without identifier=0 duplicates=0' || { printf '%s\n' "$OUT" >&2; echo 'design-join-root: a styled section root was counted as without identifier' >&2; exit 1; }
printf '%s\n' "$OUT" | grep -q 'no identifier' && { printf '%s\n' "$OUT" >&2; echo 'design-join-root: the clean join still names a no identifier delta' >&2; exit 1; }
# a styled child without an identifier is still convicted, by itself, never the root
sed -i.bak 's/<h1 data-element="page-title" style=/<h1 style=/' design/screens/pack.html && rm design/screens/pack.html.bak
if OUT=$(sh "$CHECKS/design-join.sh" DESIGN-BRIEF.md design/screens 2>&1); then printf '%s\n' "$OUT" >&2; echo 'design-join-root: a styled child without data-element passed the join' >&2; exit 1; fi
printf '%s\n' "$OUT" | grep -q 'no identifier .*P01/default .*<h1> at pack.html:4' || { printf '%s\n' "$OUT" >&2; echo 'design-join-root: the unidentified child is not named as no identifier' >&2; exit 1; }
printf '%s\n' "$OUT" | grep -q 'without identifier=1 ' || { printf '%s\n' "$OUT" >&2; echo 'design-join-root: the count of elements without identifier is not 1' >&2; exit 1; }
printf '%s\n' "$OUT" | grep -qE '<(main|header)> at' && { printf '%s\n' "$OUT" >&2; echo 'design-join-root: a section root was named as no identifier' >&2; exit 1; }
# text inside comments is never an element: neither the root nor a counted one
cat > design/screens/pack.html <<'HTML'
<!-- @screen P01 state=default reqs=REQ-001 -->
<!-- root uses <main> below -->
<main style="padding: 24px; display: flex; flex-direction: column">
  <h1 data-element="page-title" style="font-size: 32px">{{ title }}</h1>
  <!-- was: <span style="color: red">Go</span>,
       then <b style="font-weight: 900">Go</b> -->
  <a data-element="primary-action" style="color: #0a5; padding: 8px 16px" href="#">Start</a>
</main>
<!-- @screen C00 state=shell-anonymous reqs=REQ-001 -->
<header style="background: #fff"><nav data-element="primary-nav" style="display: flex">{{ nav }}</nav></header>
HTML
OUT=$(sh "$CHECKS/design-join.sh" DESIGN-BRIEF.md design/screens 2>&1) || { printf '%s\n' "$OUT" >&2; echo 'design-join-root: tag-like text inside a comment was taken for the section root or an element, and the join was refused' >&2; exit 1; }
printf '%s\n' "$OUT" | grep -q 'styled elements=5 without identifier=0 duplicates=0' || { printf '%s\n' "$OUT" >&2; echo 'design-join-root: text inside a comment was counted as an element' >&2; exit 1; }
# a root whose opening tag is broken by CR LF is still the root: the styled child after it without an identifier is convicted
printf '%s\r\n' '<!-- @screen P01 state=default reqs=REQ-001 -->' '<section' ' style="padding: 24px">' '  <h1 style="font-size: 32px">{{ title }}</h1>' '</section>' \
  '<!-- @screen C00 state=shell-anonymous reqs=REQ-001 -->' '<header style="background: #fff"><nav data-element="primary-nav" style="display: flex">{{ nav }}</nav></header>' > design/screens/pack.html
if OUT=$(sh "$CHECKS/design-join.sh" DESIGN-BRIEF.md design/screens 2>&1); then printf '%s\n' "$OUT" >&2; echo 'design-join-root: a root broken by CR LF was not recognised, and the styled child after it took the root exemption' >&2; exit 1; fi
printf '%s\n' "$OUT" | grep -q 'no identifier .*P01/default .*<h1> at pack.html:4' || { printf '%s\n' "$OUT" >&2; echo 'design-join-root: the child after a CR LF root is not named as no identifier' >&2; exit 1; }
printf '%s\n' "$OUT" | grep -q 'styled elements=4 without identifier=1 ' || { printf '%s\n' "$OUT" >&2; echo 'design-join-root: the CR LF root and its child were not counted as two styled elements, one without identifier' >&2; exit 1; }
printf '%s\n' "$OUT" | grep -qE '<(section|header)' && { printf '%s\n' "$OUT" >&2; echo 'design-join-root: a section root was named as no identifier' >&2; exit 1; }
exit 0
