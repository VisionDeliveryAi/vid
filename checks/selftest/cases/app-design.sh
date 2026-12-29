#!/bin/sh
# Purpose: selftest case — ViD's design round in the app, and the fine link before a message (LOCAL-APP-SPEC R8, R7; section 9, 10), on both stand-in programs: each line of R8's table, a line in the chat at each change of hands, never a third conversation,
# also after a restart; both conversations asking at once, each answer to its own; the place the plan's page names, kept with its answer and shown only where it differs from the last. Env: CHECKS.
# selftest-reads: the file app/vid-app.py — the app itself, run
set -eu
NAME=app-design; . "$CHECKS/selftest/fixtures/app.sh"
app_case <<'P'
start()
def sent(who): return [(o['raw']['message']['content'], o['conv']) for o in got('message', who)] if who == 'claude' else [(c['raw']['params']['input'][0]['text'], c['raw']['params']['threadId']) for c in got('call', who) if c['raw']['method'] == 'turn/start']
for who in ('claude', 'codex'):
    V = {'claude': '/', 'codex': '$'}[who]; P.call('/api/set', k='spec', v=who); P.new('Design with ' + who); spec = sent(who)[-1][1]; draw = V + 'vid:vid-design draw'
    P.say('redraw'); P.look(); eq(who + ': redraw with none', (P.texts('line')[-1], P.st['fields'], len(sent(who))), ('There is no design conversation here. Type `%s`' % draw, {'': 'redraw'}, len(sent(who)))); eq('to ViD still', P.st['to'], 'spec'); P.say('go on'); P.idle(); eq(who + ': to ViD', sent(who)[-1], ('go on', spec))
    P.say(draw); P.idle(); design = sent(who)[-1][1]; ok(who + ': a conversation of its own', design != spec and sent(who)[-1][0] == draw); eq(who + ': said', (P.texts('line')[-1], P.st['to']), ('The design round', 'design'))
    for w, c in (('make it green, reconcile it', design), ('reconcile the two greens', design), ('reconcile-able?', design), ('reconcile.the file', design), ('reconcile', spec), (draw, design), ('reconcile. The drawings are lovely now, both are right.', spec),
            ('redraw', design), ('Reconcile, both are right', spec), ('redraw', design), ('reconcile: yes', spec), ('redraw', design), ('reconcile – and thank you', spec), ('redraw', design), ('reconcile - fine', spec), ('redraw', design), ('reconcile \nThey are right.', spec), ('redraw', design), ('reconcile!', spec), ('and now', spec), ('redraw', design), ('done', design), (draw, design)): P.say(w); P.idle(); eq('%s: “%s”' % (who, w), sent(who)[-1], (w, c))
    eq(who + ': each change of hands', [t for t in P.texts('line') if t in ('The design round', 'Back to ViD')], ['The design round', 'Back to ViD'] * 8 + ['The design round']); P.call('/api/spec', id=P.id); P.say('to ViD instead'); P.idle(); eq(who + ': at a press', (sent(who)[-1], P.st['to']), (('to ViD instead', spec), 'spec'))
    id = P.id; kill(); start(); P.open(id); P.say('redraw'); P.idle(); eq(who + ': after a restart', sent(who)[-1], ('redraw', design)); eq(who + ': never a third', len({c for _, c in sent(who)}), 2); P.say('reconcile'); P.idle()
    # one works: the other one's message waits
    plan(slow=[['wait', 1], ['text', 'Slow.']]); P.say('slow'); P.see('it works', lambda: P.st['busy']); P.say(draw); eq(who + ': only when neither works', P.look()['held'], [draw]); P.idle(); eq('then it goes', sent(who)[-1], (draw, design)); P.say('slow one'); P.see('it works', lambda: P.st['busy']); P.say('make it larger'); P.call('/api/spec', id=P.id); P.idle(); P.idle(); eq(who + ': what waited goes where the line said', sent(who)[-1], ('make it larger', design)); P.say('reconcile'); P.idle(); plan()
P.call('/api/set', k='spec', v='claude'); P.new('Both at once'); D = '/vid:vid-design draw'; plan(later=[['text', 'Later.'], ['self', [['run', 'touch spec', 'ViD asks']]]], draw=[['wait', 1.5], ['run', 'touch design', 'The round asks'], ['text', 'Drawn.']]); P.say('later'); P.see('ended', lambda: P.st['turn']); P.say(D); P.see('both ask', lambda: P.st['more'] == 1)
eq('one at a time, in the order they came', P.items[P.st['open']]['text'], 'touch spec'); P.press('no'); P.see('the other', lambda: P.st['more'] == 0 and P.st['open'] is not None); eq('the design’s', P.items[P.st['open']]['text'], 'touch design'); P.press('yes'); P.idle(); eq('each its own', [(a['to']['command'], a['answer']['behavior']) for a in got('answer')[-2:]], [('touch spec', 'deny'), ('touch design', 'allow')])
# the place of a change
place = lambda n, p, w='Design › The invitation', **k: (P.call('/api/place', id=P.id, answer=n, place=p, words=w, **k), P.look())[0]; at = lambda n: next(x for x in P.items if x.get('answer') == n).get('at'); n = P.st['ended']
place(n, 'design/walk/1', updated=True); eq('it stands with its answer', at(n), {'place': 'design/walk/1', 'words': 'Design › The invitation', 'updated': True}); place(n, 'tests'); eq('once', at(n)['place'], 'design/walk/1'); P.say('more'); P.idle(); m = P.st['ended']; place(m, 'design/walk/1'); eq('the same place again has none', at(m), None); place(m, None); eq('nothing named', at(m), None)
place(m, 'tests', w='<b>Tests</b>'); eq('its words are text', at(m)['words'], '<b>Tests</b>'); place(999, 'features'); place('x', 'features'); id = P.id; kill(); start(); P.open(id); eq('there after a restart', (at(n)['place'], at(m)['place']), ('design/walk/1', 'tests')); P.say('x'); P.idle(); place(P.st['ended'], 'tests'); eq('the last one shown is known', at(P.st['ended']), None)
P
echo 'app-design: ok'
