#!/bin/sh
# Purpose: selftest case — a build goes on by itself until the person pauses it (DELIVERY-RUN-SPEC E5, section 5): each row of its table, what the app never does by itself, the tries, "Pause building" and "Go on". On stand-in programs alone; a minute of the app's is a second here. Env: CHECKS.
# selftest-reads: the files app/vid-app.py, app/build.py, app/claude.py, app/delivery.py — the app itself, run
set -eu
export VID_APP_MINUTE=1; NAME=app-goes-on; . "$CHECKS/selftest/fixtures/app.sh"
app_case <<'P'
import re
now = lambda: (P.st['now']['title'], P.st['now']['mark'], P.st['now']['words'])
def is_(name, *w): P.see(name + ': ' + repr(w), lambda: now()[:len(w)] == w, 8)
tasks = lambda *k: ['raw', {'type': 'system', 'subtype': 'background_tasks_changed', 'tasks': [{'task_id': str(n), 'task_type': t} for n, t in enumerate(k)]}]
WAIT, NONE, RUN = tasks('local_bash'), tasks(), '/vid:vid-run'
B = lambda do, **k: P.call('/api/build', id=P.id, do=do, **k)
sent = lambda: [o['raw']['message']['content'] for o in got('message', 'claude')]
state = lambda run, more='mode: tickets': write(F + '/.vid/RUN-STATE.md', '# Run state\n\nrun: %s\nsession: x\n%s\n\n## The plan\n' % (run, more))
def ev(*l): open(F + '/.vid/metrics-events', 'a').write(''.join('%s at=2026-12-29T10:00:00Z\n' % x for x in l))
lines = lambda: P.texts('line')
def quiet(name, sec=2.5): n = len(sent()); time.sleep(sec); P.look(); eq(name + ': nothing goes out', sent()[n:], [])
def goes(name, why, sec=8): P.see(name, lambda: lines()[-1:] == ['Building goes on: %s. Sent: `%s`' % (why, LINE)] and P.st['busy'] is None and not P.st['now']['title'] == 'ViD is working', sec); eq(name + ': the line', sent()[-1], LINE); eq(name + ': the field stays empty', P.st['fields'], {})
def fresh(face='auto', way='run', **k):
    """A build of its own, which waits in the background after its first turn."""
    global F, LINE
    LINE = '/vid:vid-' + way; plan(**{'vid-' + way: [['text', 'At work.'], WAIT], **k}); P.new('Choir'); F = P.st['folder']; face and write(F + '/.vid/plan/setup', 'setup-answered key=github-mode value="%s"\n' % face); state('active', 'mode: tickets' if way != 'develop' else ''); B('start', way=way); P.see('it began', lambda: sent()[-1] == LINE and P.st['busy'] is None and P.st['turn'])
def restart(): kill(); start(); P.open(P.id)
start(); fresh()

# the app was closed while it was at work, beside a wait: it goes on when the app is open, also while the project is not on the page
quiet('while the wait runs'); id = P.id; kill(); n = len(sent()); start(); until('sent with no project open', lambda: len(sent()) == n + 1); P.open(id); goes('after a closing', 'the app was closed'); is_('and waits again', 'ViD is building', 'go')
# with an empty turn first, as after a reopening: what waits is not sent between, and it counts for nothing
plan(**{'vid-run': [['empty'], ['self', [['work', 'Judging', 1], ['text', 'Here again.'], WAIT]]]}); restart(); P.see('the real answer', lambda: 'Here again.' in P.texts() and P.st['busy'] is None); n = len(sent()); quiet('after an empty turn')
# the program broke off
plan(dies=[['text', 'x'], ['die', 'it fell over']], fails=[NONE, ['fail', 'Overloaded']], **{'vid-run': [['text', 'On.'], WAIT]}); P.say('dies'); is_('the box says it', 'ViD is building', '‖'); goes('after a crash', 'the program had broken off'); quiet('once is enough')
# less than an hour after the last try the next waits half an hour, here 30 seconds
P.say('fails'); P.see('an error', lambda: 'The program broke off.' in now()[2]); at = P.st['now']['words']; quiet('half an hour, not a minute', 3); eq('Go on is there meanwhile', P.st['act'], ['goon', 'Go on']); B('goon'); P.see('a press goes on at once', lambda: sent()[-1] == RUN and P.st['busy'] is None and now()[0] == 'ViD is building')
# a usage limit: at the time the program named; the message had arrived, so it is not put back
plan(limit=[NONE, ['limit', 4]], **{'vid-run': [['text', 'On.'], WAIT]}); P.say('limit'); is_('the box says when', 'Your usage limit is reached', '‖'); ok('and that it goes on', 'Goes on by itself on' in now()[2]); eq('nothing is put back', P.st['fields'], {}); goes('after the limit', 'your usage limit is free again', 12)
# a wait ended, and no turn began
B('goon') if P.st['act'] else None; plan(ends=[WAIT, ['text', 'I wait.'], ['self', [['text', 'It came.'], WAIT]]], misses=[WAIT, ['text', 'I wait.']], **{'vid-run': [['text', 'On.'], WAIT]}); src = open(BIN + '/claude').read()
write(BIN + '/claude', src.replace("            elif x[0] == 'raw': out(x[1])\n", "            elif x[0] == 'raw': out(x[1])\n            elif x[0] == 'late': threading.Timer(x[1], out, [x[2]]).start()\n            elif x[0] == 'gone': threading.Timer(x[1], os._exit, [1]).start()\n", 1), 0o755); restart(); goes('again after a closing', 'the app was closed'); P.idle()
B('pause'); P.see('paused', lambda: now()[0] == 'Building is paused'); B('goon'); P.idle(); plan(misses=[WAIT, ['late', 1, NONE[1]], ['text', 'I wait.']], **{'vid-run': [['text', 'On.'], WAIT]}); P.say('misses'); goes('a wake that is missing', 'nothing had woken ViD', 10)
B('pause'); P.see('paused', lambda: now()[0] == 'Building is paused'); B('goon'); P.idle(); plan(late=[WAIT, ['late', .8, NONE[1]], ['self', [['wait', .1], ['text', 'It came.'], WAIT]], ['text', 'I wait.']]); P.say('late'); P.see('a wake that comes', lambda: 'It came.' in P.texts()); quiet('a wake that came')

# beside nothing it is the person's turn, also after a reopening: ViD asked, stopped at a block of its own, or is complete
for run in ('waiting', 'stopped the setup names no repository', 'stopped lost the lock', 'complete'):
    state('active'); B('goon'); P.idle(); state(run); plan(done=[NONE, ['text', 'My last word.']], **{'vid-run': [['text', 'On.'], WAIT]}); P.say('done'); P.idle(); quiet(run); n = len(sent()); restart(); quiet(run + ', after a reopening')
ok('a build that is complete is over', P.st['act'] is None); state('active')
# at the person's turn the program's own end changes nothing
B('goon'); P.idle(); state('waiting'); plan(ask=[NONE, ['text', 'Which of the two?'], ['gone', .5]], **{'vid-run': [['text', 'On.'], WAIT]}); P.say('ask'); P.idle(); quiet('ViD has asked, and the program ended')
# a turn that failed beside a wait, and the program's end with that wait
state('active'); B('goon'); P.idle(); plan(fails=[['gone', .8], ['fail', 'Overloaded']], **{'vid-run': [['text', 'On.'], WAIT]}); P.say('fails'); P.see('the start line', lambda: sent()[-2:] == ['fails', RUN], 10); goes('both are gone', 'nothing had woken ViD')
# a limit is not free sooner because the app was closed
plan(limit=[NONE, ['limit', 8]], **{'vid-run': [['text', 'On.'], WAIT]}); P.say('limit'); is_('the limit', 'Your usage limit is reached'); restart(); quiet('before its time', 3); goes('at its time', 'your usage limit is free again', 12)
# an answer was added while it says `waiting`: once for each
os.makedirs(F + '/.vid/decide/queue', exist_ok=True); B('goon'); P.idle(); state('waiting'); plan(yes=[['write', '.vid/decide/queue/answers', 'answer Q1\n'], NONE, ['text', 'Written down.']], **{'vid-run': [['text', 'Still.'], NONE]}); P.say('yes'); goes('an answer', 'an answer was there'); quiet('once for each answer')
ev('run state=active'); write(F + '/.vid/decide/queue/answers', 'answer Q1\nanswer Q2\n'); quiet('an answer written beside it, with no turn')
# a turn that ended beside nothing though it says `active`, after one that had ended beside a wait
state('active'); plan(waits=[WAIT, ['text', 'I wait.']], stops=[NONE, ['text', 'Hm.']], **{'vid-run': [['text', 'On.'], NONE]}); B('pause'); P.see('paused', lambda: now()[0] == 'Building is paused'); B('goon'); P.idle(); P.say('stops'); P.idle(); quiet('with no wait before it, it is the person’s turn'); P.say('waits'); P.idle(); P.say('stops'); goes('named no reason', 'ViD had stopped and named no reason'); quiet('and once')
# errors in a row, a lost connection most often; not two, not after a run that began, not at a block
def errs(*l): ev('run state=active', *l)
B('pause'); P.see('paused', lambda: now()[0] == 'Building is paused'); state('active'); plan(**{'vid-run': [['text', 'On.'], WAIT]}); B('goon'); P.idle(); state('stopped three errors in a row'); errs('round-error step=read count=1', 'round-error step=read count=2'); plan(done=[NONE, ['text', 'It failed.']]); P.say('done'); P.idle(); quiet('two errors')
ev('round-error step=read count=3'); P.say('done'); is_('the box names it', 'ViD is building', '‖'); ok('with the time', re.search(r'Next try at \d\d:\d\d\. ViD stopped after three errors\.', now()[2])); goes('after three errors', 'ViD had stopped after three errors')
write(F + '/.vid/metrics-events', ''); ev('round-error step=read count=4', 'run state=active'); P.say('done'); P.idle(); quiet('a run began after them')

# without GitHub a server left running holds nothing up
fresh('', 'develop', fails=[['fail', 'Overloaded']]); t = open(F + '/.vid/RUN-STATE.md').read(); write(F + '/.vid/RUN-STATE.md', t.replace('session: x', 'session: ' + P.st['resume'].split()[-1])); P.say('fails'); P.see('the start line', lambda: sent()[-2:] == ['fails', LINE]); goes('beside a server', 'the program had broken off')

# E5: never in GitHub manual, and never where another conversation has the build
fresh('manual', 'next'); n = len(sent()); restart(); quiet('GitHub manual, after a closing'); eq('nothing is on', (P.st['act'], P.call('/api/build', id=P.id, do='look')), (None, {})); P.see('a look goes out', lambda: len(sent()) == n + 1 and sent()[-1] == '/vid:vid-next')
fresh(); kill(); write(F + '/.vid/lock-session', 'another-conversation\n'); n = len(sent()); start(); P.open(P.id); time.sleep(3); eq('another has it', len(sent()), n); P.look(); eq('the box says so, and offers no way to build twice', (now()[0], P.st['act'], bool(B('goon').get('no')), len(sent())), ('Building in another conversation', None, True, n))
os.unlink(F + '/.vid/lock-session'); B('settle'); P.see('“I closed it” sends the line', lambda: sent()[-1] == RUN and len(sent()) == n + 1)

# not while a permission is open
fresh(); plan(asks=[NONE, ['run', 'rm x', 'May it?']], **{'vid-run': [['text', 'On.'], WAIT]}); P.say('asks'); P.asks(); quiet('while something is asked'); P.press('no'); P.idle()
P
echo 'app-goes-on: ok'
