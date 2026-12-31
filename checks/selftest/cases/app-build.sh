#!/bin/sh
# Purpose: selftest case — the build's own conversation behind the same chat, how it stands, and what is written while it works (DELIVERY-RUN-SPEC E1, E2, E4; section 5): on stand-in programs alone. Env: CHECKS.
# selftest-reads: the files app/vid-app.py, app/build.py, app/claude.py, app/delivery.py — the app itself, run
set -eu
export VID_APP_MINUTE=2; NAME=app-build; . "$CHECKS/selftest/fixtures/app.sh"
app_case <<'P'
now = lambda: (P.st['now']['title'], P.st['now']['mark'], P.st['now']['words'])
def is_(name, *w): P.see(name + ': ' + repr(w), lambda: now()[:len(w)] == w, 8)
tasks = lambda *k: ['raw', {'type': 'system', 'subtype': 'background_tasks_changed', 'tasks': [{'task_id': str(n), 'task_type': t} for n, t in enumerate(k)]}]
B = lambda do, **k: P.call('/api/build', id=P.id, do=do, **k)
sent = lambda: [o['raw']['message']['content'] for o in got('message', 'claude')]
convs = lambda: [(o['conv'], o['raw']['message']['content']) for o in got('message', 'claude')]
state = lambda run, more='': write(F + '/.vid/RUN-STATE.md', '# Run state\n\nrun: %s\nsession: x\nmode: tickets\n%s\n## The plan\n' % (run, more))
start(); plan(); P.new('A page for the choir'); F = [p for p in [os.path.join(H, 'ViD', d) for d in os.listdir(H + '/ViD')]][0]; write(F + '/.vid/plan/setup', 'setup-answered key=github-mode value="auto"\n'); state('active')

# E1, E2: a start sends the words it shows, to a conversation of its own, and each word after it goes there
spec = convs()[0][0]; plan(**{'vid-run': [['text', 'I plan.'], ['tool', 'Bash', {'command': 'w'}], tasks('local_bash')]}); eq('no other way', B('start', way='rm').get('no'), 'There is no such way.')
eq('a start', B('start', way='run'), {}); P.asks(); is_('a permission of the build', 'Your turn', '▸'); eq('no second start while it asks', bool(B('start', way='run').get('no')), True); P.press('yes'); P.idle(); eq('it was sent as shown', sent()[-1], '/vid:vid-run'); own = convs()[-1][0]; ok('to another conversation', own != spec); eq('said in the chat', P.texts('line'), ['ViD builds now'])
ok('the sign that a person can write', got('start', 'claude')[-1]['env'].get('VID_APP') == '1')
# E4: an ended turn beside a wait is not the person's turn
is_('it waits by itself', 'ViD is building', 'go', 'It looks again by itself.'); ok('Stop is there, and nothing to press', P.st['now']['stop'] and not P.st['act'])
write(F + '/.vid/face/asked.json', {'format': 1, 'asked': [{'q': 'Q1', 'key': 'x', 'open': True}]}); is_('with a question open', 'ViD is building', '▸', '1 for you. The rest goes on.'); os.unlink(F + '/.vid/face/asked.json')
P.say('a remark'); P.see('answered at once', lambda: sent()[-1] == 'a remark' and P.st['busy'] is None); eq('to the build', convs()[-1][0], own); is_('and the wait goes on', 'ViD is building', 'go')
for w in ('reconcile', 'reconcile: the drawings are done'): P.say(w); P.idle(); eq('“reconcile” is to the build', convs()[-1], (own, w))
P.say('/vid:vid-design draw'); P.idle(); other = convs()[-1][0]; ok('the design round has its own', other not in (own, spec)); eq('its way back', (P.st['to'], P.call('/api/spec', id=P.id)), ('design', {})); eq('leads to the build', P.look()['to'], 'build')
P.say('/vid:vid-design draw'); P.idle(); eq('so does a press on Delivery’s pages', (P.call('/api/words', id=P.id), P.look()['to']), ({'was': 'design'}, 'build'))
# a message in the middle of a turn goes in at once; the program gives it back
plan(long=[['work', 'Judging', 2], ['work', 'Writing', 1], tasks('local_bash')]); P.say('long'); P.see('a step', lambda: P.st['busy'] and P.st['busy']['step'] == 'Judging'); P.say('one more thing'); P.see('it stands in the chat before the turn has ended', lambda: any(x.get('into') and x['t'] == 'one more thing' for x in P.items) and P.st['busy']); P.idle()
# a sitting the person has seen holds back nothing they write: only one written in this very turn does
plan(sits=[['sit', {'sitting': 'plan', 'title': 'The plan', 'sections': [], 'closing': ''}], tasks('local_bash')], long=[['wait', 1.2], ['work', 'Judging', 1.2], tasks('local_bash')]); P.say('sits'); P.idle(); time.sleep(1.1); P.say('long'); P.see('it works', lambda: P.st['busy']); P.say('a remark beside the question'); P.see('goes out while the question stands', lambda: 'a remark beside the question' in sent()); P.idle(); eq('and is not put back', P.st['fields'], {})
os.unlink(F + '/.vid/face/sitting.json')

# each conversation keeps its program: another choice for the spec ends neither the build nor its talk
plan(); P.say('hello'); P.idle(); P.call('/api/set', k='spec', v='codex'); P.say('and now'); P.idle(); eq('the build goes on with Claude Code', convs()[-1], (own, 'and now'))
eq('Codex can’t be chosen for Delivery', bool(P.call('/api/set', k='delivery', v='codex').get('no')), True); P.call('/api/set', k='spec', v='claude')
# a permission changed while it runs: the process, and its wait, stay; the box offers the new start
plan(beside=[tasks('local_bash')], **{'vid-run': [['text', 'Again.'], tasks('local_bash')]}); P.say('beside'); P.idle(); n = len(got('start', 'claude')); eq('Delivery’s own', P.call('/api/set', k='build', v='auto'), {}); P.see('it is offered', lambda: P.st['act'] == ['again', 'Start it again with this']); P.say('beside'); P.idle(); eq('no new process', len(got('start', 'claude')), n)
B('again'); P.see('started again', lambda: len(got('start', 'claude')) == n + 1); P.idle(); a = got('start', 'claude')[-1]['argv']; eq('with the new setting, in the same conversation', (a[a.index('--permission-mode') + 1], a[a.index('--resume') + 1]), ('auto', own)); eq('and with its line', (sent()[-1], P.texts('line')[-1]), ('/vid:vid-run', 'Building goes on: it starts with the new setting. Sent: `/vid:vid-run`')); eq('nothing more to press', P.look()['act'], None)

# Stop reaches a wait, and pauses
P.call('/api/stop', id=P.id); P.see('it is paused', lambda: P.st['now']['title'] in ('Building is paused',)); eq('with the way on', P.st['act'], ['goon', 'Go on']); time.sleep(4.5); eq('and nothing goes out by itself', sent()[-1], '/vid:vid-run'); n = len(sent())
state('stopped the spec names no server'); B('goon'); P.see('gone on', lambda: len(sent()) == n + 1 and P.st['busy'] is None); eq('with the start line', sent()[-1], '/vid:vid-run')
plan(ends=[tasks(), ['text', 'I stop.']]); P.say('ends'); P.idle(); is_('ViD’s own stop, with its reason', 'Your turn', '▸', 'ViD stopped: the spec names no server.'); eq('and the way on', P.st['act'], ['goon', 'Go on'])
P
echo 'app-build: ok'
