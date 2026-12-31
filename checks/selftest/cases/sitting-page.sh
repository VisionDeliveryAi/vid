#!/bin/sh
# Purpose: selftest case — the sitting as one page on Codex (SPEC-ON-CODEX R11). In Codex `face.sh write` and `end` write .vid/face/page.html
# and print its full path; in Claude Code and with no tool nothing of it is written. The page holds the sitting and the map as data, equal
# to the two files, and words with markup in them stay data; it fetches nothing. Where node is there (else the last line says that it was not) its script is run on a small stand-in
# for a browser: the answer names each item by id with the choice, ViD's recommendation marked, an item asked on its own never, what is not
# answered listed so and the closing sentence held back until all is answered; after the end nothing is asked. Env: CHECKS.
# selftest-reads: the whole tree — copies checks/ into its scratch folder; reads checks/face.sh and templates/SITTING.html by name
set -eu
unset CODEX_THREAD_ID CLAUDECODE CLAUDE_CODE_SESSION_ID 2>/dev/null || true
H=$(cd "$CHECKS/.." && pwd -P)/templates/SITTING.html; [ -f "$H" ] || { echo 'needs templates/SITTING.html'; exit 77; }
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; cd "$T"
fail() { echo "sitting-page: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/face.sh"
cx() { CODEX_THREAD_ID=th1 sh "$CHECKS/face.sh" "$@" > out 2>&1 || fail "$1 $2 failed"; }
P=.vid/face/page.html
fc_run write interview lines.interview; [ ! -e $P ] || fail 'a page with no tool'; ( CLAUDECODE=1; CODEX_THREAD_ID=th1; export CLAUDECODE CODEX_THREAD_ID; fc_run write interview lines.interview ); CLAUDECODE=1 CLAUDE_CODE_SESSION_ID=s sh "$CHECKS/face.sh" write interview lines.interview > out 2>&1; [ ! -e $P ] || fail 'a page in Claude Code'
cat > l <<'L'
empty big | the description answers every one
section questions
item Q1 | Who is </script><img src=x onerror=alert(1)> it for?
recommend | Job seekers
choice | Job seekers
choice | Recruiters & "others"
item Q2 | How often?
choice | Daily
choice | Weekly
item Q3 | May it send mail?
recommend | Yes
choice | Yes
alone
section challenge
item C1 | Synonym-aware search
recommend | Cut
L
cx write interview l; grep -qx "the sitting's page: $T/$P" out || fail 'the full path is not printed'
[ "$(grep -c '</script>' $P)" = "$(grep -c '</script>' "$H")" ] && ! grep -q '<img' $P || fail 'words of an item became markup'
! grep -qE 'https?:|src=.http|fetch\(|innerHTML' $P || fail 'the page fetches something, or writes markup'
data() { python3 -c 'import json,re,sys; t=open(sys.argv[1]).read(); d=[json.loads(x) for x in re.findall(r"<script type=\"application/json\"[^>]*>(.*?)</script>", t, re.S)]; assert d == [json.load(open(".vid/face/sitting.json")), json.load(open(".vid/face/standing.json"))]' $P 2> out || fail 'the page does not hold the sitting and the map'; }
data
cat > dom.js <<'J'
// a stand-in for a browser: elements that hold text and children, no more
const fs = require('fs'), html = fs.readFileSync('.vid/face/page.html', 'utf8'), ids = {}
class E { constructor(t) { this.tag = t; this.kids = []; this.at = {}; this.textContent = ''; this.value = '' } append(...k) { this.kids.push(...k) } setAttribute(k, v) { this.at[k] = v } focus() {} select() { this.selected = true } }
for (const m of html.matchAll(/<script type="application\/json" id="(\w+)">([\s\S]*?)<\/script>/g)) { ids[m[1]] = new E('script'); ids[m[1]].textContent = m[2] }
ids.map = new E('ol'); ids.main = new E('main')
globalThis.document = { getElementById: i => ids[i], createElement: t => new E(t), title: '' }
Object.defineProperty(globalThis, 'navigator', { value: { clipboard: { writeText: async () => { throw new Error('refused') } } }, configurable: true })
const code = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].pop()[1]
const all = (e, f, o = []) => { if (f(e)) o.push(e); e.kids.forEach(k => k.kids && all(k, f, o)); return o }
new Function(code)()
const out = () => all(ids.main, e => e.id === 'out')[0], press = l => all(ids.main, e => e.tag === 'button' && e.textContent === l)[0].onclick()
const say = n => console.log('== ' + n + '\n' + (out() ? out().value : ids.main.kids.map(k => k.textContent).join('\n')))
const main = async () => { say('first'); if (!out()) return; press('Weekly'); press('Yes'); press('Keep'); say('all'); press('Weekly'); say('undone'); await press('Copy'); console.log(out().selected ? 'selected' : 'not selected') }
main()
J
if command -v node > /dev/null 2>&1; then
  node dom.js > got 2> out || fail 'the script of the page failed'; cat > want <<'W'
== first
The interview
Q1 — Who is </script><img src=x onerror=alert(1)> it for?
  Job seekers (as ViD recommends)
C1 — Synonym-aware search
  Cut (as ViD recommends)
Not answered:
  Q2 — How often?
  Q3 — May it send mail?
== all
The interview
Q1 — Who is </script><img src=x onerror=alert(1)> it for?
  Job seekers (as ViD recommends)
Q2 — How often?
  Weekly
Q3 — May it send mail?
  Yes
C1 — Synonym-aware search
  Keep
== undone
The interview
Q1 — Who is </script><img src=x onerror=alert(1)> it for?
  Job seekers (as ViD recommends)
Q3 — May it send mail?
  Yes
C1 — Synonym-aware search
  Keep
Not answered:
  Q2 — How often?
selected
W
  cmp -s want got || { diff want got > out || :; fail 'the answer is not as expected'; }
  # a decision left alone is left as decided; one marked to change with no words yet is not answered
  cp $P p0; sed 's/"kind":"list"/"kind":"decided"/; s/"preset":"cut"/"preset":""/; s/"label":"Cut","words":false/"label":"Cut","words":true/' p0 > $P
  sed "s/^const main = .*/const main = async () => { say('left'); press('Cut'); say('marked') }/" dom.js > d2.js; node d2.js > got; [ "$(grep -c '^Left as decided: C1$' got)" = 1 ] && [ "$(grep -c '^  C1 — ' got)" = 1 ] || { cat got > out; fail 'a decision marked to change, with no words, is said to be left as decided'; }; cat p0 > $P
  # with every item answered the closing sentence stands, and goes when one answer is taken back
  cx write pause-1 lines.pause-1; sed "s/^const main = .*/const main = async () => { say('ready'); press('Needs it'); say('open') }/" dom.js > d3.js; node d3.js > got 2> out || fail 'the script of the page failed at a pause'
  C=$(python3 -c 'import json; print(json.load(open(".vid/face/sitting.json"))["closing"])'); [ -n "$C" ] && awk -v c="$C" '/^== / { p = $2; next } $0 == c { n[p]++ } /^Not answered:/ { o[p]++ } END { exit !(n["ready"] == 1 && !o["ready"] && !n["open"] && o["open"] == 1) }' got || { cat got > out; fail 'the closing sentence is not held back until all is answered'; }; cx end pause-1
else cx end interview; N=' (no node here: the script of the page was not run)'; fi
data; grep -q '"state":"ended"' $P || fail 'after the end the page still asks'
[ ! -f got ] || { node dom.js > got; grep -qx 'Nothing is asked now' got || fail 'after the end the page does not say that nothing is asked'; }
# PA3-FIXES R5: in an open init the project's copy, with no skills beside it, takes the old page away and names the plugin's calls; those bring the page and the steps
mkdir -p proj/checks/lib; cp "$CHECKS"/*.sh proj/checks/; cp "$CHECKS"/lib/* proj/checks/lib/
own() { CODEX_THREAD_ID=th1 sh proj/checks/face.sh "$@" > out 2>&1 || fail "the copy: $1 $2 failed"; }
C="this is the project's copy, which makes no page and prints no steps. Run the plugin's: "
rm -rf .vid; mkdir .vid; cx write interview l; own write interview l; [ -f $P ] && ! grep -qF "$C" out || fail 'outside init the copy takes the page away, or speaks'
echo 'stage name=init state=start session=x at=2026-01-01T00:00:00Z' > .vid/metrics-events; own draft interview l; [ -f $P ] && ! grep -qF "$C" out || fail 'a draft takes the page away'
own write interview l; [ ! -e $P ] && grep -qF "$C\`face.sh write interview l\`, then \`face.sh steps own:interview\`" out || fail 'the copy leaves the old page, or does not name the two calls'
cx write interview l; [ -f $P ] || fail 'the plugin makes no page after it'; data; CODEX_THREAD_ID=th1 sh "$CHECKS/face.sh" steps own:interview > out 2>&1; grep -qF '**Every pause, ' out || fail 'and no steps'
own end interview; [ ! -e $P ] && grep -qF "$C\`face.sh steps interview\`" out || fail 'after the end the copy does not name the call for what follows'
echo 'stage name=init state=end session=x at=2026-01-02T00:00:00Z' >> .vid/metrics-events; cx end interview; own end interview; ! grep -qF "$C" out || fail 'after init the copy speaks'
echo "sitting-page: ok${N:-}"
