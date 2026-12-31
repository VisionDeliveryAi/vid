#!/bin/sh
# Purpose: selftest case — the scripts ViD's app shows can be read by the web view of macOS 13.0 to 13.2 (APP-CHAT-GAPS-SPEC 6): no lookbehind and no pattern with the letter v in them, since one of either stops the whole script; and what
# is written without gives the same as the patterns before it, on the texts of the cases app-page and overview-page and on made-up ones. Env: CHECKS.
# selftest-reads: the whole tree — every script of app/ and templates/overview-page/; of the selftest app-page.sh, overview-page.sh and overview-toy.sh
set -eu
NAME=app-old-webkit; . "$CHECKS/selftest/fixtures/app.sh"; R=$CHECKS/..
new() { grep -nE '\(\?<[=!]|[^ '"'"'"`(]/[dgimsuy]*v[dgimsuy]*([],;.) ]|$)|RegExp\(.*, *.[dgimsuy]*v[dgimsuy]*.\)' "$@" | cut -c1-200; }
printf '%s\n' 'x = /(?<=a)b/;' 'x = /(?<!a)b/g;' 'x = /[a--b]/v;' 'x = s.split(/a/gv).at(0)' "x = new RegExp('a', 'v')" > "$T/plant"; [ "$(new "$T/plant" | grep -c .)" = 5 ] || { echo "FAIL $NAME: a planted pattern is not seen"; exit 1; }
new "$R"/app/*.js "$R"/templates/overview-page/*.js > "$T/found" || :; [ ! -s "$T/found" ] || { cat "$T/found"; echo "FAIL $NAME: a pattern the web view of macOS 13.0 to 13.2 can't read"; exit 1; }
JS=/System/Library/Frameworks/JavaScriptCore.framework/Versions/Current/Helpers/jsc; ! command -v node > /dev/null 2>&1 || JS=node; [ "$JS" = node ] || [ -x "$JS" ] || { echo "$NAME: needs node, or macOS's own jsc"; exit 77; }
{ sed -n '/^const TOKENS = /,/^const PAGE = /p; /^const cells = /p' "$R/app/page.js"; sed -n '/^const sent = /p' "$R/templates/overview-page/app.js"
  printf 'const FILES = ["%s", "%s", "%s"];\n' "$CHECKS/selftest/cases/app-page.sh" "$CHECKS/selftest/cases/overview-page.sh" "$CHECKS/selftest/fixtures/overview-toy.sh"; cat <<'J'; } > "$T/a.js"
const SAY = typeof print === 'function' ? print : console.log, READ = typeof readFile === 'function' ? readFile : f => require('fs').readFileSync(f, 'utf8');
// as they were written before, with the texts of PA3-FIXES R4
const TOKEN = /`([^`\n]+)`|\*\*(\S(?:[^\n]*?\S)?)\*\*|\[([^\]\n]+)\]\((<[^>\n]+>|[^()\s]*(?:\([^()\s]*\)[^()\s]*)*|[^()<>\n]+\.(?:html|svg|png|jpe?g|webp|gif|md|txt|diff)(?:#[\w/-]*|(?::\d+(?:-\d+)?)+)?)\)|(https?:\/\/[^\s<>"'`)\]]*[^\s<>"'`)\].,;:!?])|((?<![^\s`"'()<>*:])(?!_)(?:file:\/\/)?[^\s`"'()<>*:]+\.(?:html|svg|png|jpe?g|webp|gif|md|txt|diff)(?!\w)(?:#[\w/-]*)?)|(?<![\p{L}\p{N}_*/\\.])\*(?=[^\s*./,])((?:`[^`\n]+`|\*\*[^*\n]+\*\*|[^*\n`])+)(?<!\s)\*(?![\p{L}\p{N}_*/])|(?<![\p{L}\p{N}_*/\\.-])_(?=[^\s_])((?:`[^`\n]+`|[^_\n`])+)(?<!\s)_(?![\p{L}\p{N}_*/])/gu;
const cellsWas = l => l.trim().replace(/^\||\|$/g, '').split(/(?<!\\)\|/).map(x => x.trim().replace(/\\\|/g, '|'));
const sentWas = t => t.split(/(?<=[.;?!])\s+(?=[A-Z("“])|(?=\(\d{1,2}\) )/).map(x => x.trim().replace(/^\(\d{1,2}\) /, '').replace(/[;.]+$/, '')).filter(Boolean);
const was = s => [...s.matchAll(TOKEN)].map(m => m[7] || m[8] ? [m.index, m[0], 'em', m[7] || m[8]] : [m.index, m[0], m[1], m[2], m[3], m[4]]), is = s => [...tokens(s)].map(([m, em]) => em ? [m.index, m[0], 'em', m[1]] : [m.index, m[0], m[1], m[2], m[3], m[4]]);
let bad = 0, n = 0, found = 0; const same = t => { n++; for (const [w, a, b] of [['the marks', was, is], ['a row', cellsWas, cells], ['the sentences', sentWas, sent]]) { const x = JSON.stringify(a(t)), y = JSON.stringify(b(t)); if (w === 'the marks' && x !== '[]') found++; if (x !== y && bad++ < 5) SAY(`${w}: ${JSON.stringify(t)}: ${y}, not ${x}`); } };
// the texts of the two cases: each line, and each piece between quotation marks with its line ends
for (const f of FILES) for (const l of READ(f).split('\n')) { same(l); for (const p of l.match(/'(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*"/g) || []) same(p.slice(1, -1).replace(/\\n/g, '\n')); }
const PIECE = ['a', 'B', 'ü', '1', '😀', ' ', ' ', '\n', '*', '*', '**', '_', '_', '`', '|', '\\', '.', '. ', '; ', '? ', '(2) ', '“', '"', "'", '(', ')', '[', ']', '](', '<', '>', ':', '/', '-', ',', '.html', 'x.png', 'x.md', ':12', 'd/a.svg#b', 'https://e.com/a', 'file:///p.gif'];
let r = 7; const next = k => (r = r * 48271 % 2147483647) % k; for (let i = 0; i < 30000; i++) { let t = ''; for (let k = 1 + next(16); k; k--) t += PIECE[next(PIECE.length)]; same(t); }
SAY(bad ? 'BAD ' + bad : n > 30500 && found > 5000 ? 'all as it should be' : `BAD too little looked at: ${n}, ${found}`);
J
"$JS" "$T/a.js" > "$T/out" 2>&1 || true
[ "$(tail -n 1 "$T/out")" = 'all as it should be' ] || { cat "$T/out"; echo "FAIL $NAME"; exit 1; }
echo "$NAME: ok"
