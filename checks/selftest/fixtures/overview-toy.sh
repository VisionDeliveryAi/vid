# Purpose: selftest fixture — a small product with an overview, for the overview-* cases (docs/specs/INIT-PHASES-SPEC.md). Sourced (Env: CHECKS, T).
# ov_toy <dir>: the stage cases' toy product (fixtures/stages.sh: five requirements, REQ-005 later, INVENTORY.md, STAGES.md of two stages) as a
# repository, past its init, with an answer ledger, a final ratification of 2026-03-01 and four changes since. The whole earlier file stands as
# PRD-HISTORY-2026-03-10.md: `2026-03-02 (the notes)` changes REQ-002, `2026-03-05 (more of the notes)` changes REQ-003 and adds REQ-006, and
# `2026-03-08 (answers only)` holds no requirement. PRD.md was then tidied (their wording in its base, the questions gone from its ledger) and
# holds two appends of one heading, `2026-03-12 (a fix)`: the first changes REQ-001, the second REQ-006. ARCHITECTURE.md, DECISIONS.md, a design
# brief of two screens and one drawing of two states go with it, and OVERVIEW.md, in which no version names the first of the two fixes.
# Beside checks/ alone, the page's three files stand in .vid/pages/overview/ already, as the plugin's copy leaves them. ov_fill: each `of:` line without a hash gets the one `overview.sh owed` names. ov <args>: overview.sh, its output in $T/out, its errors in
# $T/err, its exit in RC. ov_flat: data.js of the page as `path=value` lines (parts.0.req.REQ-001.rule=…). ov_get <path>: that value.
. "$CHECKS/selftest/fixtures/stages.sh"
ov() { RC=0; sh "$CHECKS/overview.sh" "$@" > "$T/out" 2> "$T/err" || RC=$?; }
ov_base() { cat <<EOF2
# Toy — PRD
grammar: 0.9.4

\`\`\`vid-prd-features
FEAT-01 | G1 | signing in
FEAT-02 | G1 | notes
FEAT-03 | G2 | sharing
\`\`\`

\`\`\`vid-prd
REQ-001 | functional | T0 | a person signs in | fail-if: a wrong password signs in | plain: You sign in with your password. | serves: access | phase: pilot | feature: FEAT-01
REQ-002 | functional | T1 | $1 | fail-if: a saved note is lost | plain: Your notes stay. | serves: notes | phase: pilot | feature: FEAT-02
REQ-003 | functional | T1 | $2 | fail-if: a tag is lost | plain: You tag a note. | serves: notes | phase: pilot | feature: FEAT-02
REQ-004 | functional | T0 | a person shares a note with <one> "friend" \\ & no other | fail-if: a stranger reads it; the link outlives the note | table: a friend asks -> shown; a stranger asks -> refused | plain: You share a note. | serves: sharing | phase: pilot | feature: FEAT-03
REQ-005 | functional | T1 | a person shares to a group | fail-if: a group member misses it | plain: You share with a group. | serves: sharing | phase: later | feature: FEAT-03
$3\`\`\`
EOF2
}
ov_ledger() { printf '\n## Answer ledger\n\n```vid-prd-answers\n'
  printf 'A-001 | human | 2026-02-20 | %sA: with a password, and nothing else | settles: REQ-001\n' "${1:+Q: how do people sign in? | }"
  printf 'A-002 | model_proposed | 2026-02-21 | %sA: notes are plain text | settles: REQ-002\n' "${1:+Q: what is a note? | }"; [ -n "${1:-}" ] || printf 'A-003 | human | 2026-03-02 | A: yes, keep the old ones | settles: REQ-002 | delegated: yes\nA-004 | human | 2026-03-05 | A: up to three tags | settles: REQ-003\nA-005 | model_proposed | 2026-03-08 | A: no | settles: contract\n'
  printf '```\n\n## Open decisions\n\nVID-QUESTION: (OQ-1) How long is a note kept?\n\nRESOLVED: (OQ-2) A-001 — May anybody read without signing in?\n\n## Ratifications\n\n- 2026-02-20 — thesis+contract — 1111111\n- 2026-03-01 — final — 3333333\n\n## Appends\n'; }
ov_prd() {
  { ov_base 'a person writes a note' 'a person tags a note' ''; ov_ledger q
    cat <<'EOF2'

### 2026-03-02 (the notes)

```vid-prd-answers
A-003 | human | 2026-03-02 | Q: do old notes stay after a change? | A: yes, keep the old ones | settles: REQ-002 | delegated: yes
```

```vid-prd
REQ-002 AMENDED | functional | T1 | a person writes a note, and the older text stays | fail-if: a saved note is lost | plain: Your notes stay. | serves: notes | phase: pilot | feature: FEAT-02
```

### 2026-03-05 (more of the notes)

```vid-prd-answers
A-004 | human | 2026-03-05 | Q: how many tags has a note? | A: up to three tags | settles: REQ-003
```

```vid-prd
REQ-003 AMENDED | functional | T1 | a person gives a note up to three tags | fail-if: a tag is lost | plain: You tag a note. | serves: notes | phase: pilot | feature: FEAT-02
REQ-006 | functional | T1 | a person deletes a note | fail-if: a deleted note is shown | plain: You delete a note. | serves: notes | phase: pilot | feature: FEAT-02
```

### 2026-03-08 (answers only)

```vid-prd-answers
A-005 | model_proposed | 2026-03-08 | Q: is a note ever sent by mail? | A: no | settles: contract
```
EOF2
  } > PRD-HISTORY-2026-03-10.md
  { ov_base 'a person writes a note, and the older text stays' 'a person gives a note up to three tags' 'REQ-006 | functional | T1 | a person deletes a note | fail-if: a deleted note is shown | plain: You delete a note. | serves: notes | phase: pilot | feature: FEAT-02
'; ov_ledger
    cat <<'EOF2'

### 2026-03-12 (a fix)

```vid-prd
REQ-001 AMENDED | functional | T0 | a person signs in with a password of twelve signs or more | fail-if: a wrong password signs in | plain: You sign in with your password. | serves: access | phase: pilot | feature: FEAT-01
```

### 2026-03-12 (a fix)

```vid-prd
REQ-006 AMENDED | functional | T1 | a person deletes a note for good | fail-if: a deleted note is shown | plain: You delete a note. | serves: notes | phase: pilot | feature: FEAT-02
```
EOF2
  } > PRD.md
}
ov_text() { cat <<'EOF2'
# Toy — the texts for people

## product
name: Toy Notes
line: You keep notes and share one with a friend.

## decision D1
question: How do people sign in?
short: With a password
planned: One password for each person.
gives: Signing in with another account.
other: A link by mail.
better: Nobody has to remember anything.
shapes: What a stranger could try.
of: A-001

## decision D2
question: Do older texts stay?
short: Yes
planned: Every older text of a note stays.
gives: Some room.
other: Only the last text.
better: Less to keep.
shapes: How large the notes grow.
of: A-003

## feature F1
name: Your account
says: You come in, and nobody else does.
screen: S01 / default
note: The first thing you see.
of: FEAT-01
of: S01 / default

## feature F2
name: Notes
says: You write, tag and share.
of: FEAT-02
of: FEAT-03

## choice REQ-001
kind: trade
question: How long must a password be?
planned: Long enough to be hard to guess.
gives: A quick start.
other: Any length.
better: Faster to type.
wrong: Somebody reads your notes.
harm: serious
undo: no
often: daily
readers: both
of: REQ-001

## choice REQ-002
kind: clear
of: REQ-002

## choice REQ-003
kind: trade
question: How many tags?
planned: A few.
gives: Fine sorting.
other: As many as you like.
better: Everything has its place.
wrong: You sort by hand.
harm: small
undo: easy
often: daily
readers: one
of: REQ-003

## choice REQ-003 #2
kind: trade
question: May a tag be renamed?
planned: Yes.
gives: Old links to it.
other: Never.
better: Links stay.
wrong: A link breaks.
harm: annoying
undo: hard
often: monthly
readers: one
of: REQ-003

## choice REQ-004
kind: clear
of: REQ-004

## choice REQ-006
kind: clear
of: REQ-006

## system
layer: What you see | each request
box: The pages | Show the notes | T1 | rows: app/pages
box: The way in | Asks for the password | rows: app/auth
layer: What decides | what is allowed
box: Rules | Who may read | rows: app/rules
box: Sharing | One friend at a time | rows: app/share
layer: What is kept
box: Notes | Every text | rows: app/store
box: People | Names and passwords | rows: app/auth
outside: Mail | Carries a link | rows: app/share
of: app/pages
of: app/auth
of: app/rules
of: app/share
of: app/store

## technical T1
question: Where are the pages made?
planned: On the server.
other: In the browser.
why: It opens faster.
of: D-001

## walk 1
part: The first day
says: You come in and write.
name: The way in
text: You type your password.
screen: S01 / default
press: Sign in
of: S01 / default

## walk 2
name: Your notes
text: Everything you wrote.
screen: S01 / notes
of: S01 / notes

## stage-group 1
name: For yourself
of: STAGE-1

## stage-decision one
question: Why your own notes first?
planned: They stand alone.
other: Sharing first.
why: Nobody shares an empty page.
of: STAGE-1
of: STAGE-2

## gap 1
says: A letter that a real mail service loses.
of: DIF-001

## order 1
name: Sharing first
gains: Friends sooner.
loses: Your own notes come later.
why: Nobody shares what is not written yet.
stage: stage 1 requirements=1 rows=2 journeys=0 | sharing
stage: stage 2 requirements=4 rows=7 journeys=1 | the basics

## version 2
date: 2026-03-02
name: Older texts stay
says: A change no longer loses the older text.
came: a question of yours
answers: A-003
yes: for you
appends: 2026-03-02 (the notes) #1

## version 3
date: 2026-03-05
name: Tags and deleting
says: A note has up to three tags.
says: You can delete a note.
answers: A-004
yes: you
appends: 2026-03-05 (more of the notes) #1
phases: design

## version 4
date: 2026-03-12
name: Deleted is deleted
says: A deleted note is gone for good.
yes: by the spec
appends: 2026-03-12 (a fix) #2
EOF2
}
ov_fill() { ov owed; sed -n 's/.* | of: \(.*\) \([0-9a-f]\{12\}\)$/\1	\2/p' "$T/out" | sort -u > "$T/of"
  awk -F'\t' 'NR == FNR { h[$1] = $2; next } /^of: / { x = substr($0, 5); y = x; sub(/ [0-9a-f]+$/, "", y); if (x in h) { print "of: " x " " h[x]; next } if (y in h) { print "of: " y " " h[y]; next } } { print }' "$T/of" OVERVIEW.md > "$T/ov.new"; cat "$T/ov.new" > OVERVIEW.md; }
ov_files() { [ -d "$CHECKS/../templates/overview-page" ] || { mkdir -p .vid/pages/overview; for f in index.html app.js app.css; do echo page > .vid/pages/overview/$f; done; }; }   # where checks/ is alone, the files the plugin left
ov_toy() { mkdir -p "$1/.vid"; cd "$1"; git init -q; printf '.vid/\n' > .gitignore; st_inv; st_cut; ov_prd
  sed 's/^grammar: 0.9.3$/&\ndifference | DIF-001 | mail | a mailbox of ours | the real mail service | the text is the same/' INVENTORY.md > i.x; awk '{ gsub(/\\n/, "\n"); print }' i.x > INVENTORY.md; rm -f i.x
  printf '\n## Stage 1 — the basics\n\n- **Outcome:** You write and find\n  your notes.\n- **Demo:** Write one, close, come back.\n- **Effort:** S\n' >> STAGES.md
  printf '# Toy — ARCHITECTURE\n\n## Modules\n\n| Module | Responsibility |\n|---|---|\n| `app/pages` | what is shown |\n| `app/auth` | who it is |\n| `app/rules` | who may |\n| `app/share` | one friend |\n| `app/store` | the notes |\n' > ARCHITECTURE.md
  printf '# Toy — DECISIONS\n\n## Log\n\n- **D-001** the pages are made on the server | why: speed | enforced: convention\n' > DECISIONS.md
  printf '# Toy — DESIGN BRIEF\n\n```vid-design-manifest\nC00 | default | REQ-001 | pins: the frame\nS01 | default | REQ-001 | pins: the password\nS01 | notes | REQ-002 | pins: the list\n```\n' > DESIGN-BRIEF.md
  mkdir -p design/screens; printf '<section data-state="default">in</section><section data-state="notes">list</section>\n' > 'design/screens/S01 Home.dc.html'
  ov_files
  g add -A; g commit -qm 'the toy product'; ov_text > OVERVIEW.md; ov_fill; g add OVERVIEW.md; g commit -qm 'texts for people'; }
ov_flat() { sed -e 's/^window\.OVERVIEW=//' -e 's/;$//' "${1:-.vid/pages/overview/data.js}" | awk 'function str(   o, c) { i++; o = ""; while ((c = substr(s, i, 1)) != "\"") { if (c == "") { print "BAD"; exit 1 } if (c == "\\") { i++; c = substr(s, i, 1); if (c == "u") { if (substr(s, i + 1, 4) != "003c") { print "BAD"; exit 1 } c = "<"; i += 4 } } o = o c; i++ } i++; return o }
    function val(p,   c, k, n, st) { c = substr(s, i, 1); if (c == "{") { i++; if (substr(s, i, 1) == "}") { i++; print p "={}"; return } for (;;) { if (substr(s, i, 1) != "\"") { print "BAD " p; exit 1 } k = str(); i++; val(p (p == "" ? "" : ".") k); c = substr(s, i++, 1); if (c == "}") return; if (c != ",") { print "BAD " p; exit 1 } } }
      if (c == "[") { i++; if (substr(s, i, 1) == "]") { i++; print p "=[]"; return } for (n = 0; ; n++) { val(p "." n); c = substr(s, i++, 1); if (c == "]") return; if (c != ",") { print "BAD " p; exit 1 } } }
      if (c == "\"") { print p "=" str(); return } st = i; while (substr(s, i, 1) ~ /[-0-9.]/) i++; if (i == st) { print "BAD " p; exit 1 } print p "=" substr(s, st, i - st) }
    { s = s $0 } END { i = 1; val(""); if (i <= length(s)) print "BAD after " i }' > "$T/flat"; ! grep -q '^BAD' "$T/flat" || { echo 'data.js is no whole object:' >&2; grep '^BAD' "$T/flat" >&2; return 1; }; }
ov_get() { awk -v p="$1=" 'index($0, p) == 1 { print substr($0, length(p) + 1); exit }' "$T/flat"; }
# the page's own script, for a case that draws it (ov_draw <place>, into $T/html; JS empty: nothing here runs it): run by node, or by the Mac's own jsc, on a stand-in for the browser
JS=/System/Library/Frameworks/JavaScriptCore.framework/Versions/Current/Helpers/jsc; ! command -v node > /dev/null 2>&1 || JS=node; [ "$JS" = node ] || [ -x "$JS" ] || JS=''; [ -f "$CHECKS/../templates/overview-page/app.js" ] || JS=''
ov_dom() { cat > "$T/dom.js" <<'J'
const el = () => ({ querySelector: () => null, querySelectorAll: () => [], addEventListener() {}, setAttribute() {}, removeAttribute() {}, classList: { add() {}, remove() {}, toggle() {} }, focus() {}, append() {}, appendChild(x) { return x }, remove() {}, style: {}, dataset: {} })
const APP = el(); APP.querySelector = el; let out = ''; Object.defineProperty(APP, 'innerHTML', { set(v) { out = v }, get() { return out } })
var window = globalThis, document = { getElementById: () => APP, createElement: el, addEventListener() {}, querySelector: () => null, querySelectorAll: () => [], head: el(), body: el(), documentElement: el(), visibilityState: 'visible' }
var addEventListener = () => {}, setInterval = () => 0, setTimeout = () => 0, clearTimeout = () => {}, scrollTo = () => {}, requestAnimationFrame = () => 0, location = { hash: '#' + PLACE, protocol: 'file:' }, history = { replaceState() {}, pushState() {} }, localStorage = { getItem: () => null, setItem() {} }, matchMedia = () => ({ matches: false, addEventListener() {} })
J
}
ov_draw() { [ -f "$T/dom.js" ] || ov_dom; _o=.vid/pages/overview; { echo "const PLACE = '$1';"; cat "$T/dom.js" $_o/data.js $_o/app.js; echo ';(typeof print === "function" ? print : console.log)(out)'; } > "$T/a.js"; "$JS" "$T/a.js" > "$T/html" 2> "$T/err" && ! grep -q '^Exception' "$T/html" && [ -s "$T/html" ] || fail "the page does not draw at '$1'"; }
