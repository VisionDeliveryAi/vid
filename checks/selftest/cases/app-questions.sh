#!/bin/sh
# Purpose: selftest case — a program's own question tool in ViD's app (LOCAL-APP-SPEC section 5; section 9, 6), on both stand-in programs: the questions with their choices, one or two at once, in each form; the one message goes back whole and as typed, and
# only once; stopped; still there after a reload, closed after a restart; put back into the field when it no longer reaches the program. Env: CHECKS.
# selftest-reads: the files app/vid-app.py, app/claude.py, app/codex.py — the app itself, run
set -eu
NAME=app-questions; . "$CHECKS/selftest/fixtures/app.sh"
app_case <<'P'
start(); O = lambda *l: [{'label': a, 'description': 'about ' + a} for a in l]; TWO = [{'question': 'Who sings?', 'header': 'A', 'multiSelect': True, 'options': O('Adults', 'Children')}, {'question': 'How often?', 'header': 'B', 'multiSelect': False, 'options': O('Weekly', 'Monthly')}]
FORM = [{'id': 'a', 'header': 'A', 'question': 'Who sings?', 'options': O('Adults', 'Children')}, {'id': 'b', 'header': 'B', 'question': 'How often?', 'options': None}]
plan(one=[['ask', TWO[:1]], ['text', 'Thank you.']], two=[['ask', TWO], ['text', 'Thank you.']], form=[['input', FORM], ['text', 'Thank you.']], twice=[['ask', TWO[:1]], ['run', 'touch x', 'Then this']], dies=[['ask', TWO[:1]]])
W = '1 and 2 — also “guests”\n2'
def back(who, form=False):
    if form: return got('answer')[-1]['answer']
    return got('answer')[-1]['answer']['updatedInput']['response'] if who == 'claude' else [c['raw']['params']['input'][0]['text'] for c in got('call') if c['raw']['method'] == 'turn/steer'][-1]
for who in ('claude', 'codex'):
    P.call('/api/set', k='spec', v=who); P.new('Questions with ' + who); C = who == 'claude'; a = 'about Adults' if C else ''
    for w, n in (('one', 1), ('two', 2)):
        x = P.asked(w + ' please'); i = P.st['open']; eq(who + ': the questions', (x['ask'], [q['q'] for q in x['questions']], [len(q['choices']) for q in x['questions']], x['questions'][0]['choices'][0]), ('question', ['Who sings?', 'How often?'][:n], [2, 2][:n], ['Adults', a])); eq(who + ': several may be chosen', x['questions'][0]['many'], C)
        eq(who + ': a button is none', 'no' in P.press('yes'), True); P.open(P.id); eq(who + ': there after a reload', (P.st['open'], P.items[i]['open']), (i, True)); P.say(W); ok(who + ': not twice', 'no' in P.say('again', to='r%d' % i)); P.idle(); eq(who + ': whole and as typed', back(who), W); eq('and it goes on', (P.last()['t'], P.items[i]['done']), ('Thank you.', 'Answered'))
        if C: eq('the questions go back as they came, with no answer made up', (got('answer')[-1]['answer']['updatedInput']['questions'], got('answer')[-1]['answer']['updatedInput']['answers']), (TWO[:n], {}))
    P.asked('one more'); i = P.st['open']; n = len(got('answer')); P.call('/api/stop', id=P.id); P.idle(); eq(who + ': stopped', (P.items[i]['done'], P.st['open'], len(got('answer')) - n if C else 0), ('Stopped: nothing was run.', None, 0)); ok('its answer is not taken', 'no' in P.say('1', to='r%d' % i))
    P.asked('one again'); i, id = P.st['open'], P.id; kill(); start(); P.open(id); eq(who + ': after a restart', (P.items[i]['open'], P.items[i]['done'], [q['q'] for q in P.items[i]['questions']], P.st['open']), (False, 'Closed when the app was closed: nothing was run.', ['Who sings?'], None))
    # the program is gone when the answer comes
    P.asked('dies'); i = P.st['open']; os.kill([g for g in got(None, who) if g['kind'] == 'message' or g['kind'] == 'call' and g['raw']['method'] == 'turn/start'][-1]['pid'], signal.SIGKILL); r = P.say('my long answer'); P.see('it is over', lambda: P.st['turn'] and not P.st['busy']); time.sleep(.3); P.look(); ok(who + ': the words are not lost: %r' % P.st['fields'], 'no' in r or P.st['fields'].get('') == 'my long answer'); eq('it ended by itself', P.st['state']['k'], 'gone'); P.call('/api/field', id=P.id, to='', text='', n=P.st['n'])
x = P.asked('form'); eq('the form of the documentation', [(q['q'], len(q['choices'])) for q in x['questions']], [('Who sings?', 2), ('How often?', 0)]); P.say(W); P.idle(); eq('whole to the first, none made up', back('codex', True), {'answers': {'a': {'answers': [W]}, 'b': {'answers': []}}})
M = 'Is **this** <b>right</b>? See .vid/face/page.html.'; plan(mark=[['ask', [{'question': M, 'header': 'A', 'multiSelect': False, 'options': [{'label': '**Yes**', 'description': ''}]}]], ['text', 'Thank you.']])
for who in ('claude', 'codex'): P.call('/api/set', k='spec', v=who); P.new('Marks with ' + who); x = P.asked('mark'); eq(who + ': its words reach the page as they are', (x['questions'][0]['q'], x['questions'][0]['choices'][0][0]), (M, '**Yes**')); P.say('**Yes**'); P.idle(); eq(who + ': and so does the answer', back(who), '**Yes**')
sys.path.insert(0, ROOT + '/app'); import codex; t = codex.Talk('/', 'c', {}, {}, None, lambda *a, **k: None); C = []; t.call = lambda m, **k: C.append(k) or {'result': {}}
t.asks = {'x': {'method': 'message', 'turn': 'A'}, 'y': {'method': 'message', 'turn': 'B'}}; t.turn = 'B'; eq('an answer goes to the answer that asked, and to no later one', (t.answer('x', 'reply', 'late'), t.answer('y', 'reply', 'in time'), [k['expectedTurnId'] for k in C]), (False, True, ['B']))
P
echo 'app-questions: ok'
