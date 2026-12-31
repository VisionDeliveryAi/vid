#!/bin/sh
# Purpose: selftest case — what ViD's app says of how things stand (APP-WORKING-SPEC W2, W5 and W7; section 5, 2 and 5), on both stand-in programs: each state in its order, two that hold at once, a reload and a restart, Stop before the
# start and with a request open; a message that waited and did not go out, and why (helpers: app-helpers.sh); the list of projects by the same rule. Env: CHECKS.
# selftest-reads: the files app/vid-app.py, app/claude.py, app/codex.py — the app itself, run
set -eu
NAME=app-working; . "$CHECKS/selftest/fixtures/app.sh"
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
ENV['VID_APP_SILENT'] = '2'; start()
for who, name in (('claude', 'Claude Code'), ('codex', 'Codex')):
    P.call('/api/set', k='spec', v=who); forget(); plan(); P.new('A page for the choir ' + who); C = who == 'claude'
    row(who + ', answered', Y, '▸', 'ViD has answered and waits for you.'); F = P.st['folder']; write(F + '/.vid/RUN', '')
    # a permission, and after it, however long it stood, no silence; then Stop
    plan(asks=[['behind', 'touch x'] if C else ['run', 'touch x', 'Make a file'], ['wait', 20], ['text', 'Made.']]); P.say('asks'); is_('a permission', Y, '▸', 'Allow what stands above, or not.'); row(who + ', a permission', Y, '▸'); ok('and Stop stands there', P.st['now']['stop']); time.sleep(2.3); P.look(); eq('it is not silent while it waits', now()[0], Y); P.press('yes'); P.look(); time.sleep(.3); P.look(); ok(who + ': nor right after it: %r' % (now(),), 'Nothing heard' not in now()[2] and now()[:2] == (W, 'go')); P.call('/api/stop', id=P.id); P.idle()
    P.say('asks'); P.asks(); P.call('/api/stop', id=P.id); row(who + ', stopped', S, '■'); ok('when', re.match(r'At \d\d:\d\d\. Your next message goes on\.$', now()[2]))
    # silent, and stopping comes before it
    plan(quiet=[['wait', 60]]); P.say('quiet'); is_('it works', W, 'go'); is_(who + ', silent', W, 'rest', 'Nothing heard from it for 1 min.'); ok('and what it may be', 'it hangs' in P.st['now']['more'] and P.st['now']['since']); P.call('/api/stop', id=P.id); row(who + ', stopped out of the silence', S, '■')
    # an approval or a sitting that waits, also before helpers; the message that waited says why it did not go out
    plan(sit=[*([tasks('local_agent')] if C else []), ['wait', .8], ['write', '.vid/face/sitting.json', '{"format":2,"sitting":"interview","state":"waiting","session":"x","title":"The interview","send":"x","closing":"","sections":[]}'], ['text', 'Ten questions.']]); P.say('sit'); is_('it works', W)
    # LAST-FIXES-22, 2: beside a helper, where the program writes again by itself, it is work until the helper has gone; both are said
    if C: row('a sitting, and a helper at work', W, 'go', 'A helper goes on without you.'); eq('both are said', (P.st['now']['more'], P.st['now'].get('asks')), ('ViD has a question ready. If its message asks it, you can answer now. Else wait: ViD writes again by itself when they are done.', True)); k = json.load(open(BIN + '/plan.json')); plan(gone=[tasks(), ['text', 'It is done.']]); P.say('gone'); P.idle(); write(BIN + '/plan.json', k)
    row(who + ', a sitting', Y, '▸', 'ViD waits for your answer.'); ok('nothing else is marked', 'asks' not in P.st['now']); P.say('sit'); is_('again', W); P.say('one more thing'); is_(who + ', what waited is in the field, and why', Y, '▸', 'ViD asks first: your message is in the field.'); eq('it is there', P.st['fields'], {'': 'one more thing'}); ok('the whole of it', 'was not sent' in P.st['now']['more'] and 'waits for your answer' in P.st['now']['more'])
    P.open(P.id); eq('also after a reload', now()[2], 'ViD asks first: your message is in the field.'); P.call('/api/field', id=P.id, to='', text='', n=P.st['n']); P.look(); eq('until it is gone from there', now()[2], 'A helper goes on without you.' if C else 'ViD waits for your answer.')
    # a button to approve comes before a helper on both; on Codex, where nothing comes by itself, so does a sitting without one
    A = lambda id, l: {'id': id, 'label': l, 'words': id == 'fix'}; item_ = {'id': '1', 'text': 'The page lists the songs', 'detail': [], 'recommend': '', 'choices': [], 'value': '', 'preset': 'accept', 'presetBy': '', 'alone': False, 'norecommend': False}; one = [tasks('local_agent')] if C else [item('started', 'h1', 'subAgentActivity', kind='started', agentThreadId='x'), ['raw', {'method': 'turn/started', 'params': {'threadId': 'x', 'turn': {'id': 'of x', 'status': 'inProgress'}}}]]; END = 'I approve the test list. I have not read it line by line.'
    sitting = lambda name, closing: ['sit', {'sitting': name, 'title': 'The sitting', 'send': 'Send to ViD', 'closing': closing, 'ready': 'It is ready', 'sections': [{'id': 's', 'kind': 'questions', 'title': 'Points', 'source': 'session', 'empty': False, 'why': '', 'acts': [A('accept', 'Accept'), A('fix', 'Change')], 'items': [item_]}]}]
    write(F + '/.vid/pagelinks', 'yes\n'); plan(button=[*one, sitting('tests', END), ['text', 'Please look:\n\n- The page lists the songs']]); P.say('button'); P.idle(); ok('the button stands there, and the helper goes on', P.last().get('press') and P.st['now']['stop']); row(who + ', a button, and a helper at work', Y, '▸', 'Approve above, or write a change.')
    if not C: plan(plain=[*one, sitting('interview', ''), ['text', 'Ten questions.']]); P.say('plain'); P.idle(); ok('a helper goes on', P.st['now']['stop']); row(who + ', a sitting, and a helper at work', Y, '▸', 'It is ready.')
    P.call('/api/stop', id=P.id); P.see('the helper is stopped', lambda: not P.st['now']['stop']); os.unlink(F + '/.vid/face/sitting.json')
    # it went wrong; the limit; not signed in: also after a restart, with what the chat says of it
    P.say('dies') if plan(dies=[['half', 'I beg'], ['die', 'the last line']], limit=[['limit']]) is None else 0; row(who + ', gone', 'Something went wrong', '!', 'The chat says what, just above.'); kill(); start(); P.open(P.id); row('after a restart', 'Something went wrong', '!'); eq('the chat still says it', P.st['state'] and P.st['state']['why'], 'the last line')
    P.say('limit'); is_(who + ', the limit', 'Your usage limit is reached', '‖'); ok('until when', re.match(r'It can go on from \w+day, \d\d:\d\d\.$', now()[2])); eq('short in the list', next(x for x in P.call('/api/home')['projects'] if x['id'] == P.id)['now']['short'], 'Usage limit reached')
    state(**{who: {'signed': False}}); P.call('/api/check'); P.say('again'); row(who + ', not signed in', 'ViD can’t work yet', '!', 'The chat says what to do.'); state(); P.call('/api/check'); P.call('/api/field', id=P.id, to='', text='', n=P.st['n'])
    # Stop before the program has started; the app killed in the middle of a step, with no text yet
    time.sleep(.2); src = open(BIN + '/' + who).read(); state(**{who: {'silent': True}}); P.app = None
    state(); plan(first=[['wait', 60]]); write(BIN + '/' + who, src.replace('import ', 'import time; time.sleep(1.5) if len(__import__("sys").argv) > 1 and "--version" not in __import__("sys").argv else None\nimport ', 1), 0o755); kill(); start(); P.open(P.id); n = len(got('message')) + len([c for c in got('call') if c['raw']['method'] == 'turn/start'])
    P.say('first'); is_('the message is on its way', W, 'go', 'Starting ' + name); P.call('/api/stop', id=P.id); row(who + ', stopped before it had begun', S, '■'); P.see('the message is not lost', lambda: P.st['fields'].get('') == 'first' or any(x.get('note') for x in P.items if x['t'] == 'first')); time.sleep(2); P.look(); eq('and it stays so', now()[0], S); write(BIN + '/' + who, src, 0o755); P.call('/api/field', id=P.id, to='', text='', n=P.st['n'])
    P.say('first'); P.see('it runs', lambda: P.st['now']['words'] == 'Thinking'); kill(); start(); P.open(P.id); row(who + ', closed in the middle', S, '■', 'ViD was closed. Your next message goes on.'); plan(); P.say('and on'); P.idle()
    # two that wait: a number each, so that a late press takes no other
    plan(slow=[['wait', 1]], two=[['wait', 1.5]]); P.say('slow'); is_('it works', W); P.say('two'); P.say('three'); P.look(); a, b = P.st['heldn']; P.see('the first has gone out', lambda: P.st['held'] == ['three']); r = P.call('/api/take', id=P.id, n=a); eq(who + ': a press for one that has gone', (r.get('no'), P.look()['held']), ('It has gone out already.', ['three'])); P.call('/api/take', id=P.id, n=b); eq('its own', (P.look()['held'], P.st['fields']), ([], {'': 'three'})); P.idle(); P.call('/api/field', id=P.id, to='', text='', n=P.st['n'])
# the list: a spec that is approved, and nothing asked, shows nothing; its folder's name until it has one of its own
data(F, phases=('done',) * 6); plan(); P.say('fine'); P.idle(); l = next(x for x in P.call('/api/home')['projects'] if x['id'] == P.id); eq('approved, and nothing is asked', (l['now'], l['phase'], l['base']), (None, 'Spec approved', os.path.basename(F))); eq('the phase, for the page', P.st['phase'], []); data(F, phases=('done', 'work') + ('coming',) * 4, stamp='s2'); P.see('it is read when the stamp changes', lambda: P.st['phase'] == [2, 6])
P
echo 'app-working: ok'
