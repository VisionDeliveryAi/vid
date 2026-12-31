#!/bin/sh
# Purpose: selftest case — a message into a running answer (PA3-FIXES D1, DELIVERY-RUN-SPEC E4), on both stand-in programs, in ViD's app: it goes in while a command runs and stands in the chat once the program has taken it in; refused or missed it waits, goes in after the next command,
# else goes out once the answer has ended; it never goes behind a question or a permission it was written before; with a sitting shown meanwhile it stands in the field again and never reaches the program; taken back, at Stop and when the program ends it is back in the field, once. Never twice, never lost. Then the adapter for Claude Code alone, and the
# sentence on ViD's app (E3) in its three places. What it says in the middle of its work comes as thinking that the line itself marks as said (PLANNER-BUGS-SPEC P2): passed on once, in its order, before the end, also beside a message taken in, and nothing without a sound mark, nor a helper's. Env: CHECKS.
# selftest-reads: the files app/vid-app.py, app/claude.py, app/codex.py, skills/vid-run/SKILL.md, skills/vid-connect/SKILL.md, skills/vid-plan/SKILL.md — the app itself, run, and three sentences
set -eu
NAME=app-into-turn; . "$CHECKS/selftest/fixtures/app.sh"
app_case <<'P'
def went(who): return [m['raw']['message']['content'] for m in got('message', who)] if who == 'claude' else [c['raw']['params']['input'][0]['text'] for c in got('call', who) if c['raw']['method'] in ('turn/start', 'turn/steer')]
def busy(w='it runs a command'): P.see(w, lambda: P.st['busy'] and P.st['busy']['step'] in ('Sing', 'Running a command'))
def empty(): P.call('/api/field', id=P.id, to='', text='', n=P.look()['n'])
W, SIT = ['work', 'Sing', 1.2], ['sit', {'sitting': 'interview', 'title': 'The interview', 'send': 'x', 'closing': '', 'sections': []}]
start()
for who in ('claude', 'codex'):
    P.call('/api/set', k='spec', v=who); forget(); state()
    plan(plain=[W, ['text', 'I sang.'], ['wait', .4]], sitting=[W, ['write', '.vid/RUN', ''], SIT, W, ['text', 'Ten questions.'], ['wait', .4]], long=[['work', 'Sing', 4]], dies=[W + ['keeps'], ['die', 'gone']])
    P.new('A page for the choir ' + who)
    P.say('plain'); busy(); P.say('a cat'); P.say('a dog'); P.look(); n = (P.st['held'], P.st['into']); who == 'claude' and eq('on its way, and not taken in', n, (['a cat', 'a dog'], [True, True])); P.idle()
    eq(who + ': both arrived', [(x['t'], x.get('into')) for x in P.items if x['k'] == 'me'][1:], [('plain', None), ('a cat', True), ('a dog', True)]); eq(who + ': and ViD had them before it wrote', [x['t'] for x in P.items][-3:], ['a cat', 'a dog', 'I sang.']); eq(who + ': each once', went(who)[1:], ['plain', 'a cat', 'a dog']); eq(who + ': one answer', P.st['ended'], 2)
    P.say('plain'); busy(); P.say('%svid:vid-help' % ('/' if who == 'claude' else '$')); P.say('after it'); P.look(); eq(who + ': a word to a command of ViD’s waits, and what follows it', (P.st['into'], P.texts('me')[-1]), ([False, False], 'plain')); P.idle(); P.idle(); eq('they went after', went(who)[-3:], ['plain', '%svid:vid-help' % ('/' if who == 'claude' else '$'), 'after it'])
    if who == 'claude':   # answered in a marked block: both stand in the chat, the message first
        plan(marked=[W, ['raw', {'type': 'assistant', 'message': {'content': [{'type': 'thinking', 'thinking': 'Two of five.\n\n', 'signature': 'c2ln'}]}, 'parent_tool_use_id': None, 'uuid': 'u1', 'narration_block_indexes': [0]}], ['text', 'I sang.'], ['wait', .4]])
        P.say('marked'); busy(); P.say('how far?'); P.idle(); eq('the question, what ViD says to it, and the rest', [x['t'] for x in P.items if x['k'] in ('me', 'vid')][-4:], ['marked', 'how far?', 'Two of five.', 'I sang.'])
    # refused, or missed: it waits for the next command; with none it goes out after the answer
    if who == 'claude': plan(plain=[W + ['misses'], ['text', 'I sang.'], ['wait', .4]], twice=[W + ['misses'], ['wait', .3], W, ['text', 'Twice.']])
    else: state(codex={'unsteered': 1}); kill(); start(); P.open(P.id); P.see('all is there', lambda: P.items)
    forget(); P.say('plain'); busy(); P.say('refused'); P.idle(); P.idle(); m = [x for x in P.items if x['k'] == 'me'][-1]; eq(who + ': it went out after the answer', (m['t'], m.get('into'), P.texts()[-2:]), ('refused', None, ['I sang.', 'Fine.'])); who == 'claude' and eq('it was withdrawn', len(got('unsay')), 1)
    if who == 'claude': P.say('twice'); busy(); P.say('at the second'); P.idle(); m = [x for x in P.items if x['k'] == 'me'][-1]; eq('it went in after the second', (m['t'], m.get('into'), P.last()['t']), ('at the second', True, 'Twice.')); plan(sitting=[W, ['write', '.vid/RUN', ''], SIT, W, ['text', 'Ten questions.'], ['wait', .4]], long=[['work', 'Sing', 4]], dies=[W + ['keeps'], ['die', 'gone']], late=[W + ['keeps'], ['write', '.vid/RUN', ''], SIT, ['text', 'Ten questions.']])
    else: state(); kill(); start(); P.open(P.id); P.see('all is there', lambda: P.items)
    # it waited, and then something is asked: it does not reach the program behind the question, but after the next command or the answer
    plan(asks=[['wait', 1.2], *([['ask', [{'question': 'Which song?', 'options': [{'label': 'One'}, {'label': 'Two'}]}]]] if who == 'claude' else []), ['run', 'touch x', 'Make a file'], ['text', 'Asked.'], ['wait', .3]], big=[W, ['text', 'I sang.'], ['wait', .4]], fine=[['text', 'Fine.']])
    forget(); P.say('asks'); P.see('it began', lambda: P.st['busy'] and not P.st['busy']['step'].startswith('Starting')); P.say('yes, do that')
    if who == 'claude': P.asks(); eq('not behind the question', (went(who), P.st['into']), (['asks'], [False])); P.say('One')
    P.see('the permission', lambda: P.st['open'] is not None and P.items[P.st['open']]['ask'] == 'permission'); P.see('nor behind the permission', lambda: P.st['into'] == [False]); P.press('no'); P.idle(); P.idle(); eq(who + ': once in the chat', P.texts('me').count('yes, do that'), 1)
    if who == 'claude': eq('it was withdrawn', len(got('unsay')), 1)
    P.say('big'); busy(); P.say('long words ' * 900); P.look(); eq(who + ': a very long one waits', P.st['into'], [False]); P.idle(); P.idle(); plan(sitting=[W, ['write', '.vid/RUN', ''], SIT, W, ['text', 'Ten questions.'], ['wait', .4]], long=[['work', 'Sing', 4]], dies=[W + ['keeps'], ['die', 'gone']], late=[W + ['keeps'], ['write', '.vid/RUN', ''], SIT, ['text', 'Ten questions.']])
    # ViD asks something in this answer: what is written after it, before the person has seen it, is not for it
    forget(); P.say('sitting'); P.see('it is asked', lambda: os.path.exists(P.st['folder'] + '/.vid/face/sitting.json')); busy(); P.say('yes, good'); P.look(); eq(who + ': it waits', (P.st['held'], P.st['into']), (['yes, good'], [False])); P.idle()
    eq(who + ': back in the field', (P.st['fields'], P.st['held'], went(who), P.st['now']['title']), ({'': 'yes, good'}, [], ['sitting'], 'Your turn')); ok(who + ': the sitting waits', P.st['guard'].startswith('s')); empty()
    if who == 'claude':   # the last resort: it was neither withdrawn nor taken in, and begins an answer of its own just after the sitting: that answer is stopped
        shutil.rmtree(P.st['folder'] + '/.vid'); P.say('late'); busy(); P.say('no'); P.see('it is stopped', lambda: P.st['now']['title'] == 'Stopped'); eq('it stands in the chat, and not in the field', ([x['t'] for x in P.items if x['k'] == 'me'][-2:], P.st['fields'], P.st['held']), (['late', 'no'], {}, [])); ok('nothing was answered to it', got('stopped'))
    shutil.rmtree(P.st['folder'] + '/.vid')
    # Stop, taken back, the program's end: back in the field, once
    if who == 'claude':
        forget(); P.say('long'); busy(); P.say('mine'); P.call('/api/take', id=P.id, n=P.look()['heldn'][0]); P.see('taken back', lambda: P.st['fields'] == {'': 'mine'} and not P.st['held']); eq('and it goes on', bool(P.st['busy']), True); empty()
        P.say('and this'); P.call('/api/stop', id=P.id); P.see('stopped', lambda: P.st['fields'] == {'': 'and this'} and not P.st['held'] and P.st['turn']); eq('neither went in', went(who), ['long']); empty()
        P.say('dies'); busy(); P.say('kept'); P.see('it ended', lambda: P.st['fields'].get('') == 'kept' and not P.st['held']); eq('not twice', went(who)[-1], 'dies'); empty()
        P.say('long'); busy(); P.say('then the app is gone'); P.see('on its way', lambda: P.st['into'] == [True]); kill(); start(); P.open(P.id); P.see('all is there', lambda: P.items); x = [x for x in P.items if x['k'] == 'me'][-1]; eq('it says what is not known', (x['t'], 'not certain' in x.get('note', ''), P.st['fields'], P.st['held']), ('then the app is gone', True, {}, []))
sys.path.insert(0, ROOT + '/app'); import claude
E, F, U = [], T + '/product', '00000000-0000-4000-8000-00000000000%d'; os.makedirs(F); os.makedirs(T + '/keep')
t = claude.Talk(F, None, {}, {'HOME': H, 'PATH': BIN + ':/usr/bin:/bin'}, T + '/keep', lambda k, **f: E.append((k, f)))
def ends_(n=1): until('its end', lambda: sum(k == 'end' for k, _ in E) >= n); return [f['how'] for k, f in E if k == 'end']
def works(): until('a command', lambda: any(k == 'step' and f.get('words') == 'Sing' for k, f in E))
def told(w): return [f[w] for k, f in E if w in f]
forget(); plan(long=[['text', 'One moment.'], ['work', 'Sing', .5], ['raw', {'type': 'user', 'message': {'role': 'user', 'content': 'a helper’s report'}, 'uuid': 'not-ours', 'isReplay': True}], ['text', 'Yes, that too.']])
eq('with none started nothing goes in', t.into('x', U % 9), False); t.send('long one', t.stops); works(); ok('it goes in', t.into('and this', U % 1)); eq('not taken in yet', told('arrived'), []); eq('one answer', ends_(), ['done']); eq('it arrived, and nothing else', (told('arrived'), told('back')), ([U % 1], []))
eq('no new start', sum(k == 'conversation' for k, _ in E), 1); eq('what went out', [m['raw'] for m in got('message')], [{'type': 'user', 'message': {'role': 'user', 'content': 'long one'}}, {'type': 'user', 'message': {'role': 'user', 'content': 'and this'}, 'uuid': U % 1}]); eq('with no command it does not go', t.into('late', U % 2), False)
# a real line of the program's, its words and ids replaced, once with the mark and once as each thing that is none
def line(n, words, helper=None, **k): return ['raw', {'type': 'assistant', 'message': {'model': 'claude-opus-5-6', 'id': 'msg_01', 'type': 'message', 'role': 'assistant', 'content': [{'type': 'thinking', 'thinking': words, 'signature': 'c2ln'}], **k.pop('inside', {}), 'stop_reason': None}, 'parent_tool_use_id': helper, 'session_id': 's', 'uuid': 'u%d' % n, 'timestamp': '2026-12-29T12:14:12.296Z', 'request_id': 'req_01', 'thinking_duration_ms': 1, 'thinking_display': 'updates', **k}]
ev = lambda **e: ['raw', {'type': 'stream_event', 'event': e, 'parent_tool_use_id': None, 'uuid': 'e'}]
begins = lambda i, kind: ev(type='content_block_start', index=i, content_block={'type': kind, kind: ''})
piece = lambda i, w: ev(type='content_block_delta', index=i, delta={'type': 'text_delta', 'text': w})
own = lambda n, w: ['raw', {'type': 'assistant', 'message': {'content': [{'type': 'text', 'text': w}]}, 'parent_tool_use_id': None, 'uuid': 'u%d' % n}]
M = {'narration_block_indexes': [0]}; two = line(11, 'Both of them.', narration_block_indexes=[0, 1]); two[1]['message']['content'] *= 2
none = [line(20, 'no mark'), line(21, 'inside the message', inside=M)] + [line(22 + i, 'no sound mark %r' % (x,), narration_block_indexes=x) for i, x in enumerate(([False], [1], [-1], [0, 1], ['0'], 0, []))] + [line(30, '\n\n', **M), line(31, 'a helper’s', helper='toolu_1', **M)]
def rows(): return [(f['id'], f['text']) for k, f in E if k == 'text']
plan(asks=[['text', 'One moment.'], ['work', 'Sing', .5], line(10, 'Two of five are done.\n\n', **M), line(10, 'Two of five are done.\n\n', **M), two, *none, ['text', 'Done.']],
     streams=[begins(0, 'thinking'), begins(1, 'thinking'), begins(2, 'text'), piece(2, 'Then '), line(40, '', **{}), piece(2, 'the '), line(41, 'First this.\n\n', **M), begins(3, 'thinking'), line(41, 'First this.\n\n', **M), piece(2, 'rest.'), own(42, 'Then the rest.'), begins(0, 'thinking'), begins(1, 'text'), piece(1, 'Late'), own(43, 'Late.'), begins(0, 'text'), piece(0, 'Free'), own(44, 'Free.')])
E.clear(); t.send('asks', t.stops); works(); ok('the question goes in', t.into('how far are you?', U % 5)); eq('one answer, with the question in it', ends_(), ['done']); eq('it was taken in', (told('arrived'), told('back')), ([U % 5], []))
at = lambda f: next(i for i, x in enumerate(E) if f(*x)); ok('the question, then the answer to it', at(lambda k, f: f.get('arrived') == U % 5) < at(lambda k, f: f.get('text') == 'Two of five are done.'))
eq('what it said, each once', [w for _, w in rows()], ['One moment.', 'Two of five are done.', 'Both of them.', 'Both of them.', 'Done.']); eq('by the line and the place', [i for i, _ in rows()][1:4], ['u10:0', 'u11:0', 'u11:1']); ok('before the end', at(lambda k, f: f.get('text') == 'Two of five are done.') < at(lambda k, f: k == 'end'))
E.clear(); t.send('streams', t.stops); eq('its end', ends_(), ['done']); c = [(k, f['text']) for k, f in E if k in ('piece', 'text')]
eq('the marked words first, then the text, whole', c, [('text', 'First this.'), ('piece', 'Then '), ('piece', 'the '), ('text', 'Then the rest.'), ('text', 'Late.'), ('piece', 'Free'), ('text', 'Free.')]); ok('a row for each text', len({f['id'] for k, f in E if k in ('piece', 'text')}) == 4); t.close()
for n, w in (('run', 'though it runs `claude -p`: there `echo "$VID_APP"` prints `1`, and the wait is in the background as above. **In a run nobody can write to** (`claude -p`, where `VID_APP` is not `1`)'), ('connect', 'say them at once instead. In ViD\'s app, where `VID_APP` is `1`, a person can write, so this is no such run'), ('plan', 'in ViD\'s app, where `VID_APP` is `1`, a person can write, so this is no such run) puts')):
    ok('vid-%s says that in the app a person can write' % n, w in ' '.join(open(ROOT + '/skills/vid-%s/SKILL.md' % n, encoding='utf-8').read().split()))
P
echo 'app-into-turn: ok'
