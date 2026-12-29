#!/bin/sh
# Purpose: selftest case — helpers that go on after ViD's answer has ended (APP-WORKING-SPEC W5; section 5, 2), on both stand-in programs: the app says so, a step of theirs begins no answer, a message goes out at once, an empty
# answer after their end is none, Stop reaches them alone and beside an answer, and on Codex what a helper asks stays open. Env: CHECKS.
# selftest-reads: the files app/vid-app.py, app/claude.py, app/codex.py — the app itself, run
set -eu
NAME=app-helpers; . "$CHECKS/selftest/fixtures/app.sh"
app_case <<'P'
import re
now = lambda: (P.st['now']['title'], P.st['now']['mark'], P.st['now']['words'])
def is_(name, *w): P.see(name + ': ' + repr(w), lambda: now()[:len(w)] == w, 8)
def row(name, *w): is_(name, *w); l = next(x for x in P.call('/api/home')['projects'] if x['id'] == P.id)['now']; eq(name + ': the list says the same', l and (l['is'], l['mark']), (P.st['now']['is'], P.st['now']['mark']))
W, Y, S = 'ViD is working', 'Your turn', 'Stopped'
use = lambda id, name, up=None, **i: ['raw', {'type': 'assistant', 'message': {'content': [{'type': 'tool_use', 'id': id, 'name': name, 'input': i}]}, 'parent_tool_use_id': up}]
over = lambda id, up=None: ['raw', {'type': 'user', 'message': {'content': [{'type': 'tool_result', 'tool_use_id': id, 'content': 'x'}]}, 'parent_tool_use_id': up}]
tasks = lambda *k: ['raw', {'type': 'system', 'subtype': 'background_tasks_changed', 'tasks': [{'task_id': str(n), 'task_type': t} for n, t in enumerate(k)]}]
item = lambda m, id, type, thread=None, **f: ['raw', {'method': 'item/' + m, 'params': {'item': {'type': type, 'id': id, **f}, **({'threadId': thread} if thread else {})}}]
start()
for who in ('claude', 'codex'):
    P.call('/api/set', k='spec', v=who); forget(); plan(); P.new('A page for the choir ' + who)
    if who == 'claude':
        # helpers that go on after the answer: a step of theirs begins none, a message goes out at once; Stop reaches them alone
        plan(helped=[use('a', 'Agent', description='Look at the harms'), over('a'), tasks('local_agent', 'local_agent', 'local_bash'), ['text', 'Two look at it.'], ['self', [['text', 'Both are done.'], tasks(), ['nothing']]]]); P.say('helped'); row('helpers go on', W, 'go', '2 helpers go on without you.'); ok('Stop, and the time since the message', P.st['now']['stop'] and P.st['now']['since']); row('they are done', Y, '▸', 'ViD has answered and waits for you.')
        n, e, seen = P.st['ended'], time.time() + 1.2, set()
        while time.time() < e: P.look(); seen.add(now()[0])
        eq('one more beginning with nothing in it is no answer', (seen, P.st['ended']), ({Y}, n))
        plan(helped=[tasks('local_bash'), ['text', 'A server runs.']]); P.say('helped'); P.idle(); row('a command that goes on is no work', Y, '▸')
        plan(helped=[tasks('local_agent'), ['text', 'One looks at it.'], ['late']], quick=[['text', 'At once.'], tasks('local_agent')]); src = open(BIN + '/claude').read(); write(BIN + '/claude', src.replace("            elif x[0] == 'raw': out(x[1])\n", "            elif x[0] == 'raw': out(x[1])\n            elif x[0] == 'late': threading.Timer(.6, out, [{'type': 'assistant', 'message': {'content': [{'type': 'tool_use', 'id': 'z', 'name': 'Bash', 'input': {'command': 'x', 'description': 'A late step'}}]}, 'parent_tool_use_id': 'a'}]).start()\n", 1), 0o755)
        P.call('/api/set', k='claude.mode', v='plan'); P.say('helped'); is_('one goes on', W, 'go', 'A helper goes on without you.'); time.sleep(1); P.look(); eq('its step begins no answer', (P.st['busy'], now()[2]), (None, 'A helper goes on without you.')); P.say('quick'); eq('a message goes out at once', P.look()['held'], []); P.see('it is answered', lambda: 'At once.' in P.texts() and P.st['busy'] is None); is_('and it still goes on', W, 'go', 'A helper goes on without you.'); P.call('/api/stop', id=P.id); row('stopped with helpers alone', S, '■'); eq('said in the chat', P.texts('line')[-1:], ['Stopped']); write(BIN + '/claude', src, 0o755)
    else:
        h = lambda k, n: item('started', '%s-%s' % (k, n), 'subAgentActivity', kind=k, agentThreadId=n)
        at = lambda m, n: ['raw', {'method': 'turn/' + m, 'params': {'threadId': n, 'turn': {'id': 'of ' + n, 'status': 'completed'}}}]; over = lambda n: [h('completed', n), at('completed', n)]
        plan(helped=[h('started', 'y'), h('started', 'x'), at('started', 'x'), ['text', 'One looks at it.']], quick=[['text', 'At once.'], *over('x')]); P.say('helped'); is_('a helper goes on, here too', W, 'go', 'A helper goes on without you.'); ok('and it is said that nothing comes by itself', 'does not write again by itself' in P.st['now']['more'] and P.st['now']['stop']); P.say('quick'); P.idle(); row('it is done', Y, '▸', 'ViD has answered and waits for you.')
        ends = lambda: [c['raw']['params']['turnId'] for c in got('call') if c['raw']['method'] == 'turn/interrupt' and c['raw']['params']['threadId'] in 'xz']
        P.say('helped'); is_('once more', W, 'go', 'A helper goes on without you.'); P.call('/api/stop', id=P.id); row('Stop reaches it alone', S, '■'); eq('its own answer was stopped', ends(), ['of x']); plan(both=[h('started', 'z'), at('started', 'z'), ['wait', 60]]); P.say('both'); is_('both', W, 'go', 'A helper is at work'); P.call('/api/stop', id=P.id); row('Stop reaches both', S, '■'); eq('the helper’s too', ends(), ['of x', 'of z'])
        plan(asks=[h('started', 'x'), at('started', 'x'), ['raw', {'method': 'item/commandExecution/requestApproval', 'id': 900, 'params': {'threadId': 'x', 'turnId': 'of x', 'itemId': 'q', 'command': 'touch x', 'reason': 'May it?'}}], ['wait', .5], ['text', 'It asks.']]); P.say('asks'); P.see('the answer has ended', lambda: 'It asks.' in P.texts() and P.st['busy'] is None); is_('what a helper asks stays open', Y, '▸', 'Allow what stands above, or not.'); P.press('no'); is_('and is answered', W, 'go', 'A helper goes on without you.'); P.call('/api/stop', id=P.id); row('and stopped', S, '■')
P
echo 'app-helpers: ok'
