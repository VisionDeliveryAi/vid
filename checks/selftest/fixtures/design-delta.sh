# Purpose: selftest fixture — a ratified design and a design delta for the design-delta cases (BL-B3 R7). Sourced in an empty
# scratch directory. dd_ratified makes a git repository holding DESIGN-BRIEF.md (grammar 0.9.2; manifest P01 default and empty,
# P02 form and done, C00 field and button), design/screens/ in the per-screen layout (`P01 Home.dc.html`, `P02 Apply now.dc.html`,
# C00-forms.dc.html, C00-buttons.dc.html, tokens.css, index.json) and INVENTORY.md (P02/done's two surface rows, one per auth state,
# a behaviour row on the same marker, no surface row for P01/empty), with .vid/ ignored, and commits them. dd_delta <name> makes
# .vid/design-delta/<name>/ ($DD): a brief adding P02/questions and replacing P02/done (ROW-003,ROW-004), and pack/ holding P02's
# file returned whole (its form state copied, done drawn again, questions after it) and index.json. dd_block <block> <text>: the
# delta brief's block replaced. dd <args>: the script, its output in $T/out, its exit in DR. dd_snap: a sum of every file outside
# .git, to show nothing was written. Every section's first element carries data-element or no style.
DD_HEAD='<!doctype html>
<html><head><meta charset="utf-8"><link rel="stylesheet" href="tokens.css"></head>
<body>'
DD_FORM='<!-- @screen P02 state=form reqs=REQ-002 -->
<section data-element="form" style="padding: 8px">
  <input data-element="name" style="width: 10em">
</section>'
DD_DONE='<!-- @screen P02 state=done reqs=REQ-002 -->
<section data-element="thanks" style="color: green">Thanks</section>'
DD_DONE2='<!-- @screen P02 state=done reqs=REQ-002 -->
<section data-element="thanks" style="color: green">Thanks. <a data-element="home" style="color: blue" href="#">Home</a></section>'
DD_QUEST='<!-- @screen P02 state=questions reqs=REQ-003 -->
<section data-element="questions" style="margin: 4px">
  <label data-element="q1" style="font-weight: bold">One?</label>
</section>'
DD_TAIL='</body>
</html>'
dd_ratified() {
  git init -q .
  printf '# Toy — design brief\ngrammar: 0.9.2\n\nThe screens, as derived.\n\n```vid-design-manifest\nP01 | default | REQ-001 | pins: the list\nP01 | empty | REQ-001 | pins: the empty note\nP02 | form | REQ-002 | pins: the fields\nP02 | done | REQ-002 | pins: the thanks note\nC00 | field | REQ-001 | pins: the field\nC00 | button | REQ-002 | pins: the button\n```\n\nWhat is not drawn: nothing.\n' > DESIGN-BRIEF.md
  mkdir -p design/screens
  printf '%s\n<!-- @screen P01 state=default reqs=REQ-001 -->\n<ul data-element="list">the list</ul>\n<!-- @screen P01 state=empty reqs=REQ-001 -->\n<p data-element="empty">nothing yet</p>\n%s\n' "$DD_HEAD" "$DD_TAIL" > "design/screens/P01 Home.dc.html"
  printf '%s\n%s\n%s\n%s\n' "$DD_HEAD" "$DD_FORM" "$DD_DONE" "$DD_TAIL" > "design/screens/P02 Apply now.dc.html"
  printf '<!-- @screen C00 state=field reqs=REQ-001 -->\n<input data-element="field">\n' > design/screens/C00-forms.dc.html
  printf '<!-- @screen C00 state=button reqs=REQ-002 -->\n<button data-element="button">Go</button>\n' > design/screens/C00-buttons.dc.html
  printf ':root { --ink: #222; }\n' > design/screens/tokens.css
  printf '{\n  "layout": "per-screen",\n  "files": ["P01 Home.dc.html", "P02 Apply now.dc.html", "C00-forms.dc.html", "C00-buttons.dc.html"],\n  "components": {"P01": ["C00-forms.dc.html"], "P02": ["C00-forms.dc.html"]}\n}\n' > design/screens/index.json
  printf '# Toy — inventory\n\n```vid-inventory\nROW-001 | surface | /home | anonymous | P01/default | the list | REQ-001 | tests/t.sh\nROW-002 | surface | /apply | anonymous | P02/form | the fields | REQ-002 | tests/t.sh\nROW-003 | surface | /apply | anonymous | P02/done | the thanks note | REQ-002 | tests/t.sh\nROW-004 | surface | /apply | signed-in | P02/done | the thanks note | REQ-002 | tests/t.sh\nROW-005 | behaviour | apply | anonymous | P02/done | a sent form shows the thanks note | REQ-002 | tests/t.sh\n```\n' > INVENTORY.md
  printf '.vid/\n' > .gitignore
  git add -A && git -c user.name=selftest -c user.email=selftest@example.invalid commit -qm 'the ratified design'
}
dd_delta() {
  DD=.vid/design-delta/$1; rm -rf "$DD"; mkdir -p "$DD/pack"
  printf '# Toy — design delta brief\n\ngrammar: 0.9.2\n\nRules 1 to 8, as the brief states them.\n\n```vid-design-manifest\nP02 | questions | REQ-003 | pins: three questions\nP02 | done | REQ-002 | pins: the thanks note and a link home\n```\n\n```vid-design-delta\nreplaces | P02/done | ROW-003,ROW-004\n```\n' > "$DD/DESIGN-DELTA-BRIEF.md"
  printf '%s\n%s\n%s\n%s\n%s\n' "$DD_HEAD" "$DD_FORM" "$DD_DONE2" "$DD_QUEST" "$DD_TAIL" > "$DD/pack/P02 Apply now.dc.html"
  printf '{"layout": "per-screen", "files": ["P02 Apply now.dc.html"], "components": {"P02": ["C00-forms.dc.html", "C00-buttons.dc.html"]}}\n' > "$DD/pack/index.json"
}
dd_block() { DDT=$2 awk -v b="$1" '$0 == "```" b { print; print ENVIRON["DDT"]; skip = 1; next } skip && $0 == "```" { skip = 0 } !skip { print }' "$DD/DESIGN-DELTA-BRIEF.md" > "$DD/b.tmp" && mv "$DD/b.tmp" "$DD/DESIGN-DELTA-BRIEF.md"; }
dd() { DR=0; sh "$CHECKS/design-delta.sh" "$@" > "$T/out" 2>&1 || DR=$?; }
dd_snap() { find . -name .git -prune -o -type f -exec cksum {} + | sort; }
