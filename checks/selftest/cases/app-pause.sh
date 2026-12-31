#!/bin/sh
# Purpose: selftest case — a build paused and gone on with, the tenth try, the end of the app while it builds, and the Mac kept awake (DELIVERY-RUN-SPEC E5, E6; section 5). On stand-in programs alone; a minute of the app's is a second here. Env: CHECKS.
# selftest-reads: the files app/vid-app.py, app/build.py, app/claude.py, app/delivery.py — the app itself, run
set -eu
export VID_APP_MINUTE=1; NAME=app-pause; . "$CHECKS/selftest/fixtures/app.sh"
app_case <<'P'
now = lambda: (P.st['now']['title'], P.st['now']['mark'], P.st['now']['words'])
def is_(name, *w): P.see(name + ': ' + repr(w), lambda: now()[:len(w)] == w, 8)
tasks = lambda *k: ['raw', {'type': 'system', 'subtype': 'background_tasks_changed', 'tasks': [{'task_id': str(n), 'task_type': t} for n, t in enumerate(k)]}]
WAIT, NONE, RUN = tasks('local_bash'), tasks(), '/vid:vid-run'
B = lambda do, **k: P.call('/api/build', id=P.id, do=do, **k)
sent = lambda: [o['raw']['message']['content'] for o in got('message', 'claude')]
state = lambda run, more='mode: tickets': write(F + '/.vid/RUN-STATE.md', '# Run state\n\nrun: %s\nsession: %s\n%s\n\n## The plan\n' % (run, P.st['resume'].split()[-1], more))
def quiet(name, sec=2.5): n = len(sent()); time.sleep(sec); P.look(); eq(name + ': nothing goes out', sent()[n:], [])
awake = lambda: [int(x) for x in open(T + '/awake').read().split()] if os.path.exists(T + '/awake') else []
write(BIN + '/caffeinate', '#!/bin/sh\nprintf \'%%s\\n\' "$*" >> "%s/how"; echo $$ >> "%s/awake"\nwhile kill -0 "$3" 2>/dev/null; do sleep 1; done\n' % (T, T), 0o755); MAC = sys.platform == 'darwin'
def begin(way):
    global F
    plan(**{'vid-' + way: [['text', 'At work.'], WAIT]}); P.new('Choir'); F = P.st['folder']; way == 'run' and write(F + '/.vid/plan/setup', 'setup-answered key=github-mode value="auto"\n'); state('active', 'mode: tickets' if way == 'run' else ''); B('start', way=way); P.see('it began', lambda: sent()[-1:] == ['/vid:vid-' + way] and P.st['busy'] is None and P.st['turn'])
start(); begin('run')

# E6: while it is at work the Mac stays awake, on mains power alone, bound to the app; the setting ends it, and so does a pause
if MAC:
    until('kept awake', awake); eq('on mains power alone, and no longer than the app', open(T + '/how').read(), '-s -w %d\n' % pid()); P.call('/api/set', k='awake', v=False); until('the setting ends it', lambda: not alive(awake()[-1])); P.call('/api/set', k='awake', v=True); until('and brings it back', lambda: len(awake()) == 2 and alive(awake()[-1]))
r = P.call('/api/quit'); eq('the end of the app asks', (r['ask'], r['words'], r['yes'], r['no']), (True, 'ViD is building. Closed, it waits. It goes on when you open the app.', 'Close', 'Keep open'))
os.makedirs(F + '/.vid/landing'); ok('while an approval is written into the spec it says that', 'writing your approval into the spec. Closed now, that is undone' in P.call('/api/quit')['words'])

# a pause: the running turn, and an approval that is being written, come to their end first; then the program is closed, and nothing goes on by itself
plan(long=[['wait', 1.5], ['text', 'The turn has ended.'], WAIT]); P.say('long'); P.see('it works', lambda: P.st['busy']); k = len(got('stopped')); eq('pause', B('pause'), {}); P.idle(); ok('the turn has ended by itself', 'The turn has ended.' in P.texts()); is_('it still writes the approval', 'Pausing', 'rest', 'ViD is writing your approval into the spec. Then it stops.'); eq('and runs', len(got('stopped')), k)
os.rmdir(F + '/.vid/landing'); is_('then it is paused', 'Building is paused', '‖'); until('the program is closed', lambda: len(got('stopped')) == k + 1); eq('with the way on', P.st['act'], ['goon', 'Go on']); quiet('paused')
if MAC: until('the Mac may sleep', lambda: not alive(awake()[-1]))
kill(); start(); P.open(P.id); quiet('paused, after a reopening'); is_('as before', 'Building is paused', '‖')
# what waits while it pauses: the person's own words come back, or go out
plan(**{'vid-run': [['wait', 1], ['text', 'On.'], WAIT], 'continue': [['text', 'It goes on.'], WAIT]}); state('stopped owner asked to pause'); n = len(sent()); B('goon'); P.see('the start line, then “continue” once that turn has ended', lambda: sent()[n:] == [RUN, 'continue'] and P.st['busy'] is None); state('active'); n = len(sent()); B('pause'); is_('paused', 'Building is paused'); B('goon'); P.idle(); quiet('no “continue” after a pause of the app’s own'); eq('the line alone', sent()[n:], [RUN])

# “Go on”, and a pause or a stop within that turn: no “continue” after it, then or later
for how in ('pause', 'stop'):
    state('stopped owner asked to pause'); n = len(sent()); B('goon'); P.see('it works', lambda: P.st['busy']); B('pause') if how == 'pause' else P.call('/api/stop', id=P.id); P.see('it has ended', lambda: P.st['busy'] is None); quiet('no “continue” after a ' + how); P.say('How is it?'); P.idle(); quiet('nor behind a word of the person’s'); eq('sent', sent()[n:], [RUN, 'How is it?'])
state('active'); B('goon'); P.idle()

# ten tries in a day did not help: it is paused, with the last that was said; openings do not count
plan(dies=[['text', 'x'], ['die', 'No route to the host']]); B('pause'); is_('paused', 'Building is paused'); B('goon'); P.idle(); kill()
f = '%s/chats/%s.jsonl' % (KEEP, P.id); b = [json.loads(l)['set']['build'] for l in open(f) if '"build"' in l and 'set' in json.loads(l) and 'build' in json.loads(l)['set']][-1]
t = time.time(); open(f, 'a').write(json.dumps({'set': {'build': {**b, 'tries': [t - 600 - k for k in range(9)][::-1]}}}) + '\n'); plan(dies=[['text', 'x'], ['die', 'No route to the host']], **{'vid-run': [['text', 'On.'], WAIT]}); start(); P.open(P.id); P.see('an opening is no try', lambda: sent()[-1] == RUN and P.st['busy'] is None); P.say('dies'); P.see('the tenth goes out', lambda: P.texts('line')[-1:] == ['Building goes on: the program had broken off. Sent: `/vid:vid-run`'] and P.st['busy'] is None, 8)
P.say('dies'); is_('then it is paused', 'Building is paused', '‖', 'Ten tries in a day did not help.'); ok('with the last words', 'No route to the host' in P.st['now']['more']); quiet('and nothing more'); n = len(sent()); B('goon'); P.see('a press goes on', lambda: len(sent()) == n + 1 and P.st['busy'] is None); P.say('dies'); is_('and its tries are new', 'ViD is building', '‖')

# without GitHub ViD's own `pause`, into the running turn, and `continue` in place of the start line; a server it left running is no work
begin('develop'); is_('a command that goes on is no work here', 'Your turn', '▸'); plan(long=[['work', 'Building', 2], ['text', 'Paused after S1.']], **{'continue': [['text', 'On.']]}); P.say('long'); P.see('it works', lambda: P.st['busy']); B('pause'); P.see('“pause” goes in at once', lambda: any(x.get('into') and x['t'] == 'pause' for x in P.items)); state('stopped owner asked to pause after S1', ''); P.idle(); is_('paused', 'Building is paused', '‖'); quiet('paused'); n = len(sent()); B('goon'); P.see('“continue”', lambda: sent()[n:] == ['continue'] and P.st['busy'] is None); state('active', '')
kill(); n = len(sent()); start(); P.open(P.id); quiet('beside nothing nothing goes out after a reopening')
plan(helped=[tasks('local_agent'), ['text', 'A helper builds.']], **{'vid-develop': [['text', 'I look where it stands.']]}); P.say('helped'); is_('a helper is work', 'ViD is building', 'go', 'A helper goes on without you.'); kill(); start(); P.open(P.id); P.see('and is taken up again', lambda: sent()[-1] == '/vid:vid-develop' and P.st['busy'] is None)

# complete, and the app closed before that turn had ended: the build is over
begin('run'); state('complete'); MAC and until('awake', lambda: alive(awake()[-1])); kill(); MAC and until('its caffeinate ends with the app', lambda: not alive(awake()[-1])); n = len(sent()); start(); P.open(P.id); quiet('complete'); eq('it asks nothing at its end', P.call('/api/look', id=P.id, after=0)['on'], False); MAC and until('the Mac may sleep then', lambda: not alive(awake()[-1]))

# the app closed for good leaves nothing awake
begin('run')
if MAC: until('awake', lambda: alive(awake()[-1]))
p = pid(); P.call('/api/quit', sure=True); until('the app has ended', lambda: not pid()); MAC and until('nothing is left behind', lambda: not alive(awake()[-1]))
P
echo 'app-pause: ok'
