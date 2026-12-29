#!/bin/sh
# Purpose: selftest case — the settings of ViD's app, and when the program cannot work (LOCAL-APP-SPEC R14, R15, R17; section 9, 9): a setting changed while an answer arrives, a request waits and a text is unsent loses nothing and holds from the next message;
# the other program chosen, and a conversation that is gone; each state of R17, with the message back in the field and the next one checked again; a newer ViD started at a press. Env: CHECKS.
# selftest-reads: the files app/vid-app.py, app/claude.py, app/codex.py — the app itself, run
set -eu
NAME=app-settings; . "$CHECKS/selftest/fixtures/app.sh"
app_case <<'P'
start(); setting = lambda k, v: P.call('/api/set', k=k, v=v); home = lambda: P.call('/api/home'); prog = lambda n: next(p for p in home()['programs'] if p['id'] == n)
plan(slow=[['text', 'One.'], ['wait', 1.5], ['text', 'Two.']], ask=[['run', 'touch x', 'A file'], ['text', 'Done.']], limit=[['limit']], fail=[['fail', 'It is broken.']], dies=[['half', 'I beg'], ['die', 'the last line it said']]); argv = lambda: [g['argv'] for g in got('start', 'claude')][-1]
eq('what is chosen first', (home()['conf']['spec'], home()['conf']['delivery']), ('claude', 'claude')); P.new('Settings'); conv = P.st['resume'].split()[-1]; ok('nothing passed on', '--permission-mode' not in argv())
P.say('slow one'); P.see('it works', lambda: 'One.' in P.texts()); eq('taken', setting('claude.mode', 'acceptEdits'), {}); P.idle(); eq('no piece is lost', P.texts()[-2:], ['One.', 'Two.']); n = len(got('start', 'claude')); P.asked('ask me'); eq('from the next message, with the same conversation', (len(got('start', 'claude')), argv()[-4:]), (n + 1, ['--permission-mode', 'acceptEdits', '--resume', conv]))
P.call('/api/field', id=P.id, to='r%d' % P.st['open'], text='no, el', n=P.st['n']); i = P.st['open']; setting('claude.mode', 'bypassPermissions'); home(); P.open(P.id); eq('a request and a text stay', (P.st['open'], P.st['fields'], P.st['loud']), (i, {'r%d' % i: 'no, el'}, 'Bypass permissions')); P.press('yes'); P.idle(); setting('claude.mode', ''); P.look(); eq('the line is gone', P.st['loud'], '')
for k, v in (('claude.mode', 'mine'), ('codex.sandbox', '--x'), ('else.mode', 'auto'), ('spec', 'else'), ('mode', 'auto')): ok('no such setting: %s' % k, 'no' in setting(k, v))
# the other program, chosen while an answer arrives and a message waits
P.say('slow two'); P.see('it works', lambda: P.st['busy']); P.say('for the next one'); setting('spec', 'codex'); setting('codex.own', 'yes'); setting('codex.approvalPolicy', 'never'); P.idle(); eq('the waiting one goes to the other', [c['raw']['params']['input'][0]['text'] for c in got('call') if c['raw']['method'] == 'turn/start'], ['for the next one'])
eq('a line says so', P.texts('line')[-1], 'A new conversation with Codex. ViD goes on from the project’s files. If the start was not finished, type `$vid:vid-init`.'); C = [c['raw'] for c in got('call') if c['raw']['method'] == 'thread/start'][-1]['params']; eq('its three settings', {k: C.get(k) for k in ('sandbox', 'approvalPolicy', 'approvalsReviewer')}, {'sandbox': 'workspace-write', 'approvalPolicy': 'never', 'approvalsReviewer': 'user'}); setting('codex.own', '')
# a conversation the program no longer has
for who, get in (('claude', lambda: P.st['resume'].split()[-1]), ('codex', lambda: P.st['resume'].split()[-1])):
    setting('spec', who); P.say('hello'); P.idle(); c = get(); state(**{who: {'gone': [c]}}); setting(who + ('.mode' if who == 'claude' else '.own'), 'auto' if who == 'claude' else 'yes'); P.say('are you there'); P.see(who + ': back in the field', lambda: P.st['fields'] == {'': 'are you there'} and P.st['turn']); ok(who + ': and said', P.texts('line')[-1].startswith('A new conversation with') and P.items[[i for i, x in enumerate(P.items) if x['k'] == 'me'][-1]]['note'])
    P.say('are you there'); P.idle(); ok(who + ': a new one', get() != c and P.last()['t'] == 'Fine.' and not P.st['state'])
# R17
def back(name, k, *words):
    P.say('again'); P.see(name, lambda: P.st['fields'] == {'': 'again'} and P.st['state']); x = P.st['state']; eq(name, x['k'], k); [ok('%s says “%s”: %r' % (name, w, x), w in str(x)) for w in words]; ok(name + ': the person’s turn', P.st['turn'] and not P.st['busy'])
    P.open(P.id); P.see('there after a reload', lambda: P.st['state'] and P.st['state']['k'] == k)
def well(name): state(); program('claude', 'codex'); P.say('again'); P.idle(); eq(name + ': the next one is checked again', (P.st['state'], P.last()['t']), (None, 'Fine.')); P.call('/api/field', id=P.id, to='', text='', n=P.st['n'])
for who, name, up in (('claude', 'Claude Code', 'claude plugin marketplace update vid'), ('codex', 'Codex', 'codex plugin marketplace upgrade vid')):
    setting('spec', who); setting('claude.mode', ''); setting('codex.own', ''); well('chosen'); program('codex' if who == 'claude' else 'claude'); P.call('/api/check'); ok('not installed can’t be chosen', 'no' in setting('spec', who) and not prog(who)['here']); back(who + ' is missing', 'missing', name, 'https://'); well('installed')
    state(**{who: {'signed': False}}); P.call('/api/check'); back(who + ' is not signed in', 'signin', {'claude': 'claude auth login', 'codex': 'codex login'}[who]); well('signed in'); state(**{who: {'plugin': None}}); P.call('/api/check'); back(who + ' has no ViD', 'plugin', who + ' plugin marketplace add'); well('ViD is there')
    state(**{who: {'plugin': '0.1.2'}}); P.open(P.id); P.see('an older ViD is said', lambda: P.st['state'] and P.st['state']['k'] == 'old' and up in P.st['state']['type']); ok('and works', prog(who)['old']); well('an older ViD')
    P.say('limit'); P.see(who + ': the limit', lambda: P.st['turn']); eq(who + ': when it comes back', (P.st['state']['k'], P.st['state']['until']), ('limit', 1798455600)); eq(who + ': the message is back in the field', P.look()['fields'], {'': 'limit'}); P.call('/api/field', id=P.id, to='', text='', n=P.st['n']); P.say('fail'); P.see('failed', lambda: P.st['turn']); eq(who + ': failed', (P.st['state']['k'], P.st['state']['why']), ('failed', 'It is broken.'))
    P.say('dies'); P.see('gone', lambda: P.st['turn']); eq(who + ': its last line, and what it wrote', (P.st['state']['k'], P.st['state']['why'], P.last()['t'], bool(P.last()['cut'])), ('gone', 'the last line it said', 'I beg', True)); well('started again')
state(claude={'key': 'ANTHROPIC_API_KEY'}); setting('spec', 'claude'); setting('claude.mode', 'plan'); P.say('hello'); P.idle(); ok('an API key is said', 'API key' in P.st['note'])
# a newer ViD
R = T + '/newer'; [shutil.copytree(ROOT + '/' + d, R + '/' + d) for d in ('app', '.claude-plugin', 'checks/lib')]; m = json.load(open(R + '/.claude-plugin/plugin.json')); m['version'] = '98.0.0'; write(R + '/.claude-plugin/plugin.json', m); ok('nothing newer yet', not home()['newer']); state(claude={'plugin': '98.0.0', 'path': R}); P.call('/api/check'); ok('a newer one is seen', home()['newer'])
P.say('slow three'); P.see('it works', lambda: P.st['busy']); ok('not while it works', 'no' in P.call('/api/quit', new=True, sure=True)); ok('quitting asks', P.call('/api/quit').get('ask')); P.idle(); code = P.call('/api/quit', new=True)['code']; until('the old one has ended', lambda: not pid()); n = P.key
def there():
    try: return P.call('/enter', code=code).get('key')
    except OSError: return ''
P.key = until('the newer one stands, for the same tab', there); ok('another key', P.key != n); eq('it is the newer', home()['version'], '98.0.0'); P.open(P.id); ok('with the chat', 'slow three' in P.texts('me')); ROOT = R
P
echo 'app-settings: ok'
