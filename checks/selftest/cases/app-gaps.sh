#!/bin/sh
# Purpose: selftest case — where one message of the chat of ViD's app ends and the next begins, in a real browser without a window (APP-CHAT-GAPS-SPEC 1 to 5), at two widths, light and dark: a line before each message but a note on work,
# before each question in it but not right under a heading, a link or the mark; "Your turn" on what waits for the person while the box says so, and nowhere else; what is read stays where it is when something above it changes; a note can
# be read. Env: CHECKS, and what app-chrome.py names.
# selftest-reads: the files app/vid-app.py, app/page.js, app/page.css — the app itself, run
set -eu
NAME=app-gaps; . "$CHECKS/selftest/fixtures/app.sh"
app_page <<'P'
TWO = (1280, 390); raw_ = lambda e: ['raw', {'type': 'stream_event', 'event': e, 'parent_tool_use_id': None}]
slow = lambda t: [raw_({'type': 'content_block_start', 'index': 0, 'content_block': {'type': 'text', 'text': ''}}), raw_({'type': 'content_block_delta', 'index': 0, 'delta': {'type': 'text_delta', 'text': t}}), ['wait', 3], ['raw', {'type': 'assistant', 'message': {'id': 'm', 'role': 'assistant', 'content': [{'type': 'text', 'text': t}]}, 'parent_tool_use_id': None}], raw_({'type': 'content_block_stop', 'index': 0})]
def tell(w): n = c.js("document.querySelectorAll('#log .me').length"); say(w); c.sees('it went out: ' + w, "document.querySelectorAll('#log > .me').length > %d" % n)   # the box may still say what it said before
def looks(name, f):
    """The same at both widths, light and dark; then the box and the field stand where they stood."""
    for w in TWO:
        for d in (False, True): c.size(w, dark=d); c.js(GEO); f('%s, at %d, %s' % (name, w, 'dark' if d else 'light'))
    same(name, own=False, wide=TWO)
TOP = "const top = (x, a) => { const s = getComputedStyle(x, a); return s.borderTopStyle === 'none' || s.display === 'none' ? 0 : parseFloat(s.borderTopWidth); };"
def lines(first, want):
    """The first words of each heading, paragraph and point of the message that begins so, and whether a line stands over it."""
    def f(name): got_ = c.js("(() => { %s const m = [...document.querySelectorAll('#log > .vid')].filter(x => x.textContent.replace('▸ Your turn', '').startsWith(%s)).at(-1); return [...m.querySelectorAll(':scope > :is(p, h3, h4):not(.yt), :scope > :is(ul, ol) > li')].map(x => [x.textContent.slice(0, 2), top(x)]); })()" % (TOP, json.dumps(first))); eq(name, got_, [list(x) for x in want])
    looks('the lines of ' + first, f)
def begins(name):
    """Each message begins with a line, or is a note; the one with the mark has the thick line."""
    r = c.js("(() => { %s return [...document.querySelectorAll('#log > .vid')].map(x => [x.textContent.slice(0, 40), x.classList.contains('note'), top(x) || (x.firstElementChild.matches('.at') ? top(x.firstElementChild, '::after') : 0), !!x.querySelector(':scope > .yt'), x.classList.contains('ask'), x.textContent.replace('▸ Your turn', '').includes('?')]); })()" % TOP)
    ok(name + ': there are messages', r)
    for t, note, w, turn, ask, q in r: eq('%s: the line over “%s”' % (name, t), w, 0 if note else 3 if turn else 1); ok('%s: a note asks something: %s' % (name, t), not (note and q)); ok('%s: the mark on what asks nothing: %s' % (name, t), not turn or q or ask)
def mark(name, words):
    """The mark stands on this message alone, or on none, and says what the box says."""
    r = c.js("[...document.querySelectorAll('.yt')].map(x => [x.textContent, x.parentNode.textContent.slice(x.textContent.length)])"); eq(name + ': marks', len(r), 1 if words else 0); words and (eq(name + ': its words', r[0][0], '▸ Your turn'), ok('%s: it stands on %s' % (name, r[0][1][:80]), r[0][1].startswith(words)), eq(name + ': the box', c.js("document.querySelector('#now .r1 b').textContent"), Y)); begins(name)
def marked(name, words): looks(name, lambda n: mark(n, words))
start_(F); box('Ready'); same('ready', wide=TWO); P.port = int(c.js('location.port')); P.key = c.js("sessionStorage.getItem('vid-key')"); P.open(json.load(open(KEEP + '/projects.json'))[0]['id'])
# the questions of one answer, after notes, a longer text and a question in the middle of the work
QS = 'Your questions are ready.\n\n### The big ones\n\n**B1. One?**\n\n- **One (recommended):** x\n- **2. Many:** y\n\n**B2. Two?**\n\nWords.\n\n#### Small\n\n**B3. Three?**\n\n## Q4. Four?\n\n## Q5. Five?\n\n- **Q6.** Six\n\nBetween.\n\n- **Q7.** Seven\n\nAgain.\n\n- **Q8.** Eight\n\nThen.\n\n- #### Inside\n\n  - **Q9.** Nine'
plan(ask8=[['text', 'The check passes. Now the commit.'], tool('a', 'Read', file_path=F + '/Choir brief.md'), ['text', 'That is saved.'], tool('b', 'Read', file_path=F + '/Choir brief.md'), ['text', 'May ViD put this page on a private address?'], tool('d', 'Read', file_path=F + '/Choir brief.md'), ['text', 'One part.\n\nAnother part.'], tool('e', 'Read', file_path=F + '/Choir brief.md'), ['text', QS]],
     first=[['text', '**B1. One?**\n\n**B2.** Two']], points=[['text', '- **B1.** One?\n- **B2.** Two']], late=[['text', 'And now?'], ['wait', 1], ['self', 'The page is ready too.']], stops=[['text', 'Shall it go on?'], tool('f', 'Read', file_path=F + '/Choir brief.md'), ['text', 'It begins.'], ['wait', 60]],
     may=[['run', 'mkdir -p songs', 'Put the list of songs in its folder']], choose=[['ask', [{'question': 'Who sings along?', 'options': [{'label': 'Adults'}, {'label': 'Children?'}]}, {'question': 'And who listens?', 'options': [{'label': 'Guests'}]}]]])
tell('ask8'); box(Y); L = 'Your questions'; lines(L, [('Yo', 0), ('Th', 0), ('B1', 0), ('On', 0), ('2.', 0), ('B2', 1), ('Wo', 0), ('Sm', 0), ('B3', 0), ('Q4', 1), ('Q5', 1), ('Q6', 0), ('Be', 0), ('Q7', 1), ('Ag', 0), ('Q8', 1), ('Th', 0), ('In', 0)]); marked('questions', L)
eq('right under a heading in a point', c.js("getComputedStyle([...document.querySelectorAll('.vid li li.qu')].at(-1)).borderTopWidth"), '0px'); eq('the notes on work', c.js("[...document.querySelectorAll('.note')].map(x => x.textContent)"), ['The check passes. Now the commit.', 'That is saved.'])
def light(name):
    r = c.js("(() => { const n = x => x.match(/[\\d.]+/g).map(Number), lum = c => { const [r, g, b] = c.map(v => (v /= 255) <= .04045 ? v / 12.92 : ((v + .055) / 1.055) ** 2.4); return .2126 * r + .7152 * g + .0722 * b; }; const x = document.querySelector('.note p'); let y = x; while (y && n(getComputedStyle(y).backgroundColor)[3] === 0) y = y.parentElement; const a = lum(n(getComputedStyle(x).color)), b = lum(n(getComputedStyle(y).backgroundColor).slice(0, 3)); return [(Math.max(a, b) + .05) / (Math.min(a, b) + .05), getComputedStyle(x).fontSize]; })()"); ok('%s: %r' % (name, r), r[0] >= 4.5 and r[1] == '13px')
looks('the contrast of a note', light); big = c.js("['B2. Two?', 'Q4. Four?', 'Q7.', 'Words.'].map(t => { const x = [...document.querySelectorAll('.vid :is(p, h3, h4, b)')].filter(x => x.textContent === t).at(-1); return parseFloat(getComputedStyle(x).fontSize); })"); ok('a question’s words are larger: %r' % big, min(big[:3]) > big[3])
# a report has no mark; a question at the very beginning has no line, a link's own line begins its message
left(); tell('fine'); box(Y); marked('a report', None); left(); tell('first'); box(Y); lines('B1. One', [('B1', 0), ('B2', 1)]); left(); tell('points'); box(Y); lines('B1. One', [('B1', 0), ('B2', 1)])
P.look(); P.call('/api/place', id=P.id, answer=P.last()['answer'], place='scope', words='What is in', updated=True); c.sees('the link', "document.querySelector('.vid > .at')"); marked('a link and the mark', 'What is in'); lines('What is in', [('B1', 0), ('B2', 1)]); left(); tell('fine'); box(Y); marked('a link without the mark', None)
# a remark that came by itself takes the mark from no question; a request has it while it is open; a stopped answer is no note
left(); tell('late'); c.sees('the remark', "[...document.querySelectorAll('.vid')].at(-1).textContent.includes('ready too')"); box(Y); marked('after a remark', 'And now?')
left(); tell('may'); box(Y, 'Allow what'); marked('a permission', 'Claude Code asks'); left(); c.press('.ask .b', 'No'); box(Y, 'ViD has'); marked('a permission, answered', None)
left(); tell('choose'); box(Y, 'Answer the question'); marked('a question of the program’s', '1. Who sings'); lines('1. Who', [('1.', 0), ('Ad', 0), ('Ch', 0), ('2.', 1), ('Gu', 0), ('An', 0)]); left(); tell('1, 1'); box(Y, 'ViD has'); marked('the question, answered', None)
left(); tell('stops'); box(W); c.sees('it runs', "document.querySelector('#log > .vid:last-of-type').textContent.includes('It begins.') || [...document.querySelectorAll('.vid')].at(-1).textContent.includes('It begins.')"); mark('at work', None); eq('a short text of a running answer is a note', c.js("[...document.querySelectorAll('.vid')].at(-1).classList.contains('note')"), True); c.press('#now .stop .lk'); box(S); marked('stopped', None); eq('a stopped text is none', c.js("[[...document.querySelectorAll('.vid')].at(-1)].map(x => [x.classList.contains('note'), x.textContent])[0]"), [False, 'It begins.Stopped'])
# what is read, here the last paragraph of a long point, stays where it is: as the mark comes over a long message, and as paths in it become shorter links; at the end it goes to the end
LONG_ = lambda w: '\n\n'.join({18: '- ', 19: '  ', 20: '  '}.get(i, '') + 'Paragraph %d. ' % i + ('See %s/.vid/design/rounds/%d/a-drawing-with-a-very-long-name-that-fills-a-line-of-its-own.html here. ' % (F, w) if i % 3 == 0 else 'Words that fill the line and the next one as well, so that it is long. ') * 2 for i in range(40)) + '\n\nIs it so?'
SPOT = "(() => { const l = document.querySelector('#log'), p = [...document.querySelectorAll('.vid')].at(-1).querySelectorAll('p:not(.yt)')[20]; return [p.textContent.slice(0, 13), p.getBoundingClientRect().top - l.getBoundingClientRect().top]; })()"
READ = "(() => { const l = document.querySelector('#log'), p = [...document.querySelectorAll('.vid')].at(-1).querySelectorAll('p:not(.yt)')[20]; l.scrollTop += p.getBoundingClientRect().top - l.getBoundingClientRect().top - 9; })()"
END = "(() => { const l = document.querySelector('#log'); return l.scrollHeight - l.scrollTop - l.clientHeight; })()"
def stays(name, was): r = c.js(SPOT); ok('%s: %r, before %r' % (name, r, was), r[0] == was[0] and abs(r[1] - was[1]) <= 1)
for w in TWO:
    write(F + '/.vid/design/rounds/%d/a-drawing-with-a-very-long-name-that-fills-a-line-of-its-own.html' % w, 'x'); plan(reads=[*slow(LONG_(w)), ['wait', 3]]); c.size(w); left(); tell('reads'); c.sees('the long text', "[...document.querySelectorAll('.vid')].at(-1)?.textContent.includes('Paragraph 35')"); c.js(READ); a = c.js(SPOT); high = c.js("[...document.querySelectorAll('.vid')].at(-1).offsetHeight")
    c.sees('the links', "[...document.querySelectorAll('.vid')].at(-1)?.querySelectorAll('span.lk').length > 20", 8); c.js(GEO); ok('the text above it became shorter', c.js("[...document.querySelectorAll('.vid')].at(-1).offsetHeight") < high - 100); stays('at %d, as the links came' % w, a); c.js(READ); a = c.js(SPOT); eq('no mark yet', c.js("document.querySelectorAll('.yt').length"), 0); box(Y); c.js(GEO); eq('the mark', c.js("[...document.querySelectorAll('.vid')].at(-1).querySelectorAll('.yt').length"), 1); stays('at %d, as the mark came' % w, a); same('a long message, at %d' % w, own=False, wide=(w,)); c.size(w)
    c.js("document.querySelector('#log').scrollTop = 1e6"); left(); tell('fine'); box(Y); ok('at the end it goes to the end', c.js(END) < 2)
# a folder that brings settings, opened again: the box says "Your turn", and no message has the mark
plan(first=[['text', '**B1. One?**']]); c.size(1280); left(); tell('first'); box(Y); mark('before', 'B1'); write(F + '/.claude/settings.json', '{"hooks":{"Stop":[]}}'); c.press('.all'); c.sees('the list', "document.querySelector('.pr')"); c.press('.pr'); box(Y, 'Look at'); marked('a folder that brings settings', None)
P
echo 'app-gaps: ok'
