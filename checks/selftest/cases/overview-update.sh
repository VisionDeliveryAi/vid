#!/bin/sh
# Purpose: selftest case — what is newer comes into the open page by itself and the reader keeps their place (LOCAL-APP-SPEC R5, R6, case 14): far down on a page, with texts unfolded, with the focus on
# one of them, with the menu open, with a picture enlarged; an entry put in before theirs, or their own taken out; a page nothing changed on is not drawn again. The menu folds, Spec and Delivery, one at a time;
# inside the app the names are left out and the menu stays on the left down to 740 pixels. No sign to press for something newer; one line where it cannot be loaded. Env: CHECKS.
# selftest-reads: the files templates/overview-page/app.js — the page's own script, run on a stand-in for a browser
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "overview-update: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
for f in overview-toy overview-live; do . "$CHECKS/selftest/fixtures/$f.sh"; done; [ -n "$JS" ] || { echo 'overview-update: nothing here runs the page' >&2; exit 77; }
ov_toy "$T/toy"; O=.vid/pages/overview; ov page; [ "$RC" = 0 ] || fail 'the page'; sed 's/"screen":{"name":"S01 \/ default"/&,"img":"img\/x.png"/g' $O/data.js > "$T/x"; cat "$T/x" > $O/data.js
# next(change): the data as it is, changed, with a newer stamp, there to be found. line(): what stands first in the window, and how high
U='let S0 = OVERVIEW.made.stamp; const next = f => { const o = JSON.parse(JSON.stringify(DATA || OVERVIEW)); f(o.parts[0], o); o.made.stamp = ++S0; DATA = o; }, long = "Something that ViD has just written, and it takes some lines. ".repeat(6);
const line = () => { const x = $$(".pg p,.pg h2,.pg h3,.pg li,.pg summary,.pg button").filter(x => !x.closest(".path") && !(x.tagName === "SUMMARY" ? x.parentElement.parentElement : x).closest("details:not([open])")).find(x => { const r = x.getBoundingClientRect(); return r.height && r.top >= 0; }); return [x.textContent, x.getBoundingClientRect().top]; };'
ov_live "$U
\$\$('.pg summary').forEach(x => press(x)); eq('unfolded', \$\$('details').map(x => x.open), [true, true]); \$('.view').scrollTop = 160; const at = line(), view = \$('.view'); eq('far down', \$('.view').scrollTop, 160); \$\$('.pg summary')[1].focus();
next(p => { p.features[1].says = long; p.req['REQ-003'].rule += ', and more'; }); front(); eq('it is drawn', [\$('.view') === view, \$('.sub').textContent], [false, long]);
eq('the line', line(), at); eq('still unfolded', \$\$('details').map(x => x.open), [true, true]); eq('the focus', document.activeElement === \$\$('.pg summary')[1], true);
eq('the sign', \$\$('.rail .just').map(x => x.parentElement.dataset.go), ['features']); const v = \$('.view'); next(p => { p.decisions[0].now += ' x'; }); front(); eq('nothing changed here', \$('.view') === v, true); eq('its sign', \$\$('.rail .just').map(x => x.parentElement.dataset.go), ['decisions', 'features']);
const now = Date.now; Date.now = () => now() + 61000; later(); eq('after a minute', \$\$('.just').length, 0); eq('still the page', \$('.view') === v, true);
press('.tb [data-menu]'); next(p => { p.technical[0].why += ' x'; }); front(); eq('the menu stays open', \$('.tb').className, 'tb open');
press('.tb [data-part=delivery]'); eq('one part at a time', \$\$('.tb [data-part]').map(x => x.getAttribute('aria-expanded')), ['false', 'true']); eq('Delivery', \$('.drop .menu p').textContent, 'Delivery’s pages open in ViD’s app. In Claude Code the panel shows the same.'); eq('its menu stays open', \$('.tb').className, 'tb open');
eq('nothing to press for it', \$\$('[data-refresh]').length, 0); DATA = {...DATA, made: {...DATA.made, stamp: ++S0}}; const RUN0 = JSON.parse, o0 = DATA; next(() => {}); const h = o => { JSON.parse = o; }; h(() => ({made: {stamp: 0}})); front(); h(RUN0); eq('it cannot be loaded', \$\$('.late').map(x => x.textContent), ['Reload the page', 'Reload the page']); front(); eq('then it can', \$\$('.late').length, 0);" '#features/1'
# a text that is folded shut takes no room: what comes in there moves nobody, and it is never the reader's line
ov_live "$U
press(\$\$('.pg summary')[1]); \$('.view').scrollTop = \$('.pg summary').getBoundingClientRect().top + 20; const at = line(), s = \$('.view').scrollTop; eq('scrolled', s > 0, true); next(p => { p.features[1].trade.unshift({...p.features[1].trade[0], q: 'One more?'}); }); front(); eq('it came in', \$('details').textContent.includes('One more?'), true); eq('nobody is moved', [line(), \$('.view').scrollTop], [at, s]);" '#features/1'
# the history of a requirement is written when it is opened: far down in it the reader stays too
ov_live "$U
\$\$('.pg summary').forEach(x => press(x)); \$('.view').scrollTop = 9999; const at = line(), s = \$('.view').scrollTop; eq('there is a history', \$('[data-hist] .t').textContent.length > 20, true); next(p => { p.features[0].trade[0].wrong = 'Short.'; }); front(); eq('drawn', \$('.info').textContent.includes('Short.'), true); eq('the line in the history', line(), at);" '#features/0/0'
ov_live "$U
const h = \$('h1').textContent; next(p => { p.features.unshift({name: 'A new one', says: 'x', trade: [], clear: [], again: []}); p.features[2].trade.reverse(); }); front(); eq('one put in before', [location.hash.slice(0, 11), \$('h1').textContent], ['#features/2', h]);
next(p => { p.features[2].name = 'Another name'; }); front(); eq('renamed', \$('h1').textContent, h); next(p => { p.features.pop(); }); front(); eq('taken out: the page above', [location.hash, \$('h1').textContent.slice(0, 16)], ['#features', 'Product features']);" '#features/1/1'
ov_live "$U
press('[data-zoom]'); next(p => { p.walk[0].list[0].text = 'Another text.'; }); front(); eq('a picture is enlarged', [\$('dialog').open, document.body.textContent.includes('Another text.')], [true, false]); press('[data-close]'); eq('closed', [\$('dialog').open, \$('.sub').textContent], [false, 'Another text.']);" '#design/walk/0'
# the points of a sitting are replaced by those of a second one of the same name (APP-SAYS 4); the app's word for what is asked leads to its phase, or Home where nothing waits (APP-SAYS 5)
ov_live "$U
const pt = t => ({id: 'x', text: t, detail: [], recommend: ''}), asks_ = l => next(p => { p.phases = ['done', 'done', 'asks', 'coming', 'coming', 'coming']; p.ask = {title: 'The lines', count: l.length, phase: 3, points: [{title: 'The lines', empty: false, items: l.map(pt)}]}; });
asks_(['One', 'Two']); front(); eq('the points', \$\$('.qa').map(x => x.textContent), ['One', 'Two']); asks_(['Three']); front(); eq('the second sitting', \$\$('.qa').map(x => x.textContent), ['Three']); next(p => { p.phases = Array(6).fill('done'); delete p.ask; }); front(); eq('ended', \$\$('.qa').length, 0);" '#design'
ov_live "$U
next(p => { p.phases = ['done', 'done', 'asks', 'coming', 'coming', 'coming']; p.ask = {title: 'The lines', count: 1, phase: 3, points: [{title: 'The lines', empty: false, items: [{text: 'One', detail: [], recommend: ''}]}]}; }); send({vid: 'look'}); send({vid: 'go', place: 'asked'}); eq('what is asked', location.hash, '#design'); send({vid: 'now', is: 'still'}); eq('the chat is still', [\$('.step').textContent, \$\$('.qa').map(x => x.textContent)], ['ViD is not working now. The chat says why.', ['One']]); next(p => { p.phases = Array(6).fill('done'); delete p.ask; }); send({vid: 'look'}); send({vid: 'go', place: 'asked'}); eq('nothing waits', location.hash, '');" '?app#features'
ov_live "eq('the names', [\$\$('.logo').length, \$\$('.nm').length, MEDIA[0]], [1, 1, '(max-width:899px)']); press('.rail [data-part=delivery]'); eq('open', \$\$('.rail li').length, 0); press('.rail [data-part=spec]'); eq('open again', \$\$('.rail li').length, 7);"
ov_live "eq('the names, in the app', [\$\$('.logo').length, \$\$('.nm').length, MEDIA[0]], [0, 0, '(max-width:739px)']); front(); eq('no look of its own', GOT, []);" '?app'
exit 0
