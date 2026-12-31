#!/bin/sh
# Purpose: selftest case — the chat of ViD's app (LOCAL-APP-SPEC R8, R9, R10, R11; section 9, 1 to 3), on both stand-in programs: an answer in pieces and its end, one that begins by itself; a message written while an answer runs waits, is taken back, goes
# out at the end, or stands in the field again when a sitting waits or at Stop; Stop in the middle and with a request open; the app killed in the middle of an answer, with a request open, a message waiting and a text begun: all is there again,
# what was open is closed, the program that outlived it is ended, and nothing is sent again. Env: CHECKS.
# selftest-reads: the files app/vid-app.py, app/claude.py, app/codex.py — the app itself, run
set -eu
NAME=app-chat; . "$CHECKS/selftest/fixtures/app.sh"
app_case <<'P'
import re
start()
for who in ('claude', 'codex'):
    P.call('/api/set', k='spec', v=who); forget()
    plan(slow=[['text', 'One moment.'], ['wait', 1.5], ['text', 'That was **slow**.']], long=[['half', 'I begin and never'], ['wait', 60]], open=[['run', 'touch x', 'Make a file']], later=[['text', 'Later.'], ['self', 'The work in the background has ended.']],
         sit=[['wait', 1], ['write', '.vid/face/sitting.json', '{"format":2,"sitting":"interview","state":"waiting","session":"x","title":"The interview","send":"x","closing":"","sections":[]}'], ['write', '.vid/RUN', ''], ['text', 'Ten questions.']])
    P.new('A page for the choir ' + who); eq(who + ': the first answer', P.texts(), ['Fine.']); ok(who + ': it has ended', P.last()['answer'] == 1 and not P.last()['live'])
    P.say('slow one'); P.see('it works', lambda: P.st['busy'] and 'One moment.' in P.texts()); ok(who + ': not the turn of the person', not P.st['turn'])
    eq(who + ': a message waits', (P.say('second'), P.say('third'), P.look()['held']), ({}, {}, ['second', 'third'])); P.call('/api/take', id=P.id, n=P.st['heldn'][1]); P.look(); eq(who + ': taken back', (P.st['held'], P.st['fields']), (['second'], {'': 'third'}))
    P.idle(); L = [json.loads(l) for l in open(KEEP + '/chats/' + P.id + '.jsonl')]; me = max(k for k, l in enumerate(L) if l.get('is', {}).get('t') == 'second'); off = max(k for k, l in enumerate(L) if 'held' in l.get('set', {}) and l['set']['held'] == []); ok(who + ': what waited is written in the chat before it leaves the row', me < off)
    P.idle(); eq(who + ': what goes out', P.texts('me')[1:], ['slow one', 'second']); eq(who + ': whole', P.texts()[1:], ['One moment.', 'That was **slow**.', 'Fine.']); eq(who + ': the text begun', P.st['fields'], {'': 'third'})
    P.say('sit down'); P.see('it works', lambda: P.st['busy']); P.say('written before it was asked'); P.idle(); eq(who + ': a sitting waits', (P.st['held'], P.st['fields'], P.texts('me')[-1]), ([], {'': 'written before it was asked'}, 'sit down')); ok(who + ': the two seconds are asked for', P.st['guard'].startswith('s'))
    shutil.rmtree(P.st['folder'] + '/.vid'); P.call('/api/field', id=P.id, to='', text='', n=P.st['n'])
    if who == 'claude': P.say('later please'); P.see('by itself', lambda: 'The work in the background has ended.' in P.texts()); P.idle()
    # what it is doing is said in plain words, never by an inner name
    for x in ((('Skill', {'skill': 'vid:vid-inner'}), ('TodoWrite', {'todos': []}), ('AnInnerName', {}), ('SubagentHandback', {'message': 'inner words'}), ('mcp__inner__tool', {}), ('Bash', {'command': 'ls songs'})) if who == 'claude' else (('subAgentActivity', {}), ('contextCompaction', {}), ('collabAgentToolCall', {'tool': 'wait'}), ('mcpToolCall', {'tool': 'inner_tool', 'server': 'inner'}), ('anInnerName', {'tool': 'inner'}), ('commandExecution', {'command': 'ls songs'}))),:
        for k, f in x:
            plan(doing=[['raw', {'type': 'assistant', 'message': {'content': [{'type': 'tool_use', 'id': 't', 'name': k, 'input': f}]}} if who == 'claude' else {'method': 'item/started', 'params': {'item': {'type': k, 'id': 'i', **f}}}], ['wait', 1.2]]); P.say('doing'); P.see('it says what it does', lambda: P.st['busy'] and P.st['busy']['step'] and not P.st['busy']['step'].startswith(('Starting', 'Thinking'))); t = P.st['busy']['step']; P.idle()
            ok('%s: %s says “%s”' % (who, k, t), t == 'Running a command' if 'command' in f else ' ' in t and not re.search(r'inner|[a-z][A-Z]|^wait$|_|:', t) or t == 'Working')
    plan(long=[['half', 'I begin and never'], ['wait', 60]], open=[['run', 'touch x', 'Make a file']], slow=[['text', 'One moment.'], ['wait', 1.5], ['text', 'That was **slow**.']])
    # Stop, in the middle and with a request open
    P.say('long one'); P.see('it began', lambda: any(t.startswith('I begin and') for t in P.texts())); P.say('waits'); P.call('/api/stop', id=P.id); P.idle('it stopped'); eq(who + ': stopped', (P.last()['t'], P.last()['stopped'], P.st['held'], P.st['fields']), ('I begin and never', True, [], {'': 'waits'})); P.call('/api/field', id=P.id, to='', text='', n=P.st['n'])
    P.say('open it'); i = P.asks()['k'] and P.st['open']; P.call('/api/stop', id=P.id); P.idle('it stopped'); eq(who + ': the request is closed', (P.items[i]['open'], P.items[i]['done'], P.st['open']), (False, 'Stopped: nothing was run.', None)); eq(who + ': stopped before it wrote', P.texts('line')[-1:], ['Stopped'])
    n = P.texts().count('One moment.'); P.say('slow, but stopped'); P.see('its first text', lambda: P.texts().count('One moment.') > n); time.sleep(.3); P.call('/api/stop', id=P.id); P.idle('it stopped'); eq(who + ': stopped between two texts', (P.last()['t'], P.last().get('stopped')), ('One moment.', True))
    ok(who + ': and an old button does nothing', 'no' in P.press('yes', i))
    P.say('and on'); P.idle(); ok(who + ': no yes went out', not [a for a in got('answer', who) if 'allow' in str(a['answer']) or 'accept' in str(a['answer'])]); names = {json.dumps(m.get('conv') or m['raw']['params'].get('threadId')) for m in got('message', who) + [c for c in got('call', who) if c['raw']['method'] == 'turn/start']}; eq(who + ': one conversation', len(names), 1)
    # the app is killed: with a text half written and a message that waits; then with a request open and an answer begun for it
    for w, words in (('long', 'long again'), ('open', 'open again')):
        P.say(words); P.see('it works', lambda: P.st['open'] is not None if w == 'open' else P.last()['t'] == 'I begin and '); w == 'long' and P.say('a message that waits', n=None); P.call('/api/field', id=P.id, to='' if w == 'long' else 'r%s' % P.st['open'], text='a text begun', n=P.st['n'])
        before, i, n = P.items, P.st['open'], len(got('message')) + len(got('call')); run = got('start', who)[-1]['pid']; kill(); id = P.id; start(); P.open(id); P.see('all is there', lambda: len(P.items) >= len(before))
        eq(who + ': what was written stands', [x['t'] for x in P.items if x['k'] in ('me', 'vid')], [x['t'] for x in before if x['k'] in ('me', 'vid')]); ok(who + ': the program is ended', not alive(run))
        if w == 'long': ok('it says where it broke off', P.last()['cut'] and not P.last()['live']); eq('both texts are in the field', P.st['fields'], {'': 'a message that waits\na text begun'})
        else: eq(who + ': closed', (P.items[i]['open'], P.items[i]['done'], P.st['open'], 'a text begun' in P.st['fields']['']), (False, 'Closed when the app was closed: nothing was run.', None, True))
        time.sleep(.5); ok(who + ': nothing is sent again', len([m for m in got('message') if words in str(m)] + [c for c in got('call') if c['raw']['method'] == 'turn/start' and words in str(c)]) == 1); P.call('/api/field', id=P.id, to='', text='', n=P.st['n'])
    P.say('still there?'); P.idle(); eq(who + ': it goes on', P.last()['t'], 'Fine.')
    # LAST-FIXES-22, 3: the person quits in the middle of an answer: no failure, also where the program calls the broken answer an error; an answer that ends whole while the app closes is kept; an error with no quit is still told
    def quits(): P.say('long, then the end'); P.see('it began', lambda: P.last()['t'].startswith('I begin and')); id = P.id; P.call('/api/quit', sure=True); until('the app has ended', lambda: not pid()); start(); P.open(id); P.look(); return (P.st['state'] or {}).get('k'), P.st['now']['title'], P.st['now']['words']
    eq(who + ': the person quit', quits(), (None, 'Stopped', 'ViD was closed. Your next message goes on.')); eq(who + ': where it broke off', P.last()['cut'], 'The app was closed here. This is how far the answer had come.')
    if who == 'claude': src = open(BIN + '/claude').read(); new = src.replace("'is_error': True, 'errors': ['aborted']", "'is_error': False, 'num_turns': 1"); ok('the stand-in ends whole', new != src); write(BIN + '/claude', new, 0o755); P.say('and on'); P.idle(); eq('it ended whole while the app closed', quits(), (None, 'Your turn', 'ViD has answered and waits for you.')); write(BIN + '/claude', src, 0o755)
    plan(wrong=[['fail', 'API Error: 529 overloaded']]); P.say('wrong'); P.idle(); eq(who + ': an error is still told', (P.st['state']['k'], P.st['now']['title']), ('failed', 'Something went wrong'))
P
echo 'app-chat: ok'
