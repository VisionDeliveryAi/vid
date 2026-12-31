#!/bin/sh
# Purpose: selftest case — the rule above the others in ViD's app (LOCAL-APP-SPEC R0, R16; section 9, 12), on both stand-in programs: what each got, its options, its environment and its messages, is what section 6 names and what the person typed or pressed,
# letter by letter, and nothing else; the project's folder is the same before and after; the shared part and the page name no program. Env: CHECKS.
# selftest-reads: the files app/vid-app.py, app/claude.py, app/codex.py, app/page.js, app/page.html — the app itself, run, and their text
set -eu
NAME=app-pass-through; . "$CHECKS/selftest/fixtures/app.sh"
app_case <<'P'
import re
F = T + '/product'; write(F + '/PRD.md', 'x'); write(F + '/.vid/DECISIONS.md', 'y'); data(F); before = tree(F); W = [' two  spaces, “quotes”, \\n and a tab\t\nand a line ', 'yes', '/vid:vid-stage', '{"a":1}', 'no'.upper() + ' 😀']
id = start(F); P.open(id); plan(slow=[['wait', .7]], run=[['run', 'ls', 'Look']]); SHELL = {'HOME': H, 'PATH': BIN + ':/usr/bin:/bin:/usr/sbin:/sbin', 'XDG_CONFIG_HOME': CONF, 'FROM_SHELL': 'yes', 'SSH_AUTH_SOCK': '/made/up/agent', 'LANG': 'C',   # what a terminal window has, and on a Mac its own folder for passing files, not the opener's
    'TMPDIR': subprocess.run(['getconf', 'DARWIN_USER_TEMP_DIR'], stdout=subprocess.PIPE).stdout.decode().strip() if sys.platform == 'darwin' else T + '/temp'}; odd = ('PWD', 'OLDPWD', 'SHLVL', '_', '__CF_USER_TEXT_ENCODING', 'LC_CTYPE')
for who in ('claude', 'codex'):
    P.call('/api/set', k='spec', v=who); P.call('/api/set', k='codex.own', v=''); forget(); typed = []
    def say(w): typed.append(w); P.say(w)
    for w in W: say(w); P.idle()
    say('slow'); say('waits'); P.idle(); say('run'); P.asks(); P.press('yes'); P.idle(); say('run'); P.asks(); P.say('no, not that'); P.idle(); P.call('/api/stop', id=id); P.call('/api/field', id=id, to='', text='never sent', n=P.st['n']); P.call('/api/field', id=id, to='', text='', n=P.st['n']); id2 = P.id; P.call('/api/home'); P.open(id2); P.call('/api/check')
    talks = {o['pid'] for o in got('message', who)} | {c['pid'] for c in got('call', who) if c['raw']['method'].startswith('thread/')}; ok(who + ' had a conversation', talks)
    for g in got('start', who): eq(who + ': its environment', {k: v for k, v in g['env'].items() if k not in odd}, {**SHELL, **({'VID_APP': '1'} if g['pid'] in talks else {})})   # the sign that a person can write goes to a conversation, not to the look whether the program is ready (DELIVERY-RUN-SPEC E3)
    mask = os.umask(0); os.umask(mask); eq(who + ': its files get the rights a terminal gives them', {g['umask'] for g in got('start', who)}, {mask})
    if who == 'claude':
        eq('its messages', [o['raw'] for o in got('message', who)], [{'type': 'user', 'message': {'role': 'user', 'content': w}} for w in typed]); s = got('start', who); eq('one process', (len(s), s[0]['cwd']), (1, F)); a = s[0]['argv']; i = a.index('--mcp-config'); ok('the tool’s file is the app’s', a[i + 1].startswith(KEEP + '/ask-'))
        eq('its options', a[:i] + a[i + 2:], ['-p', '--input-format', 'stream-json', '--output-format', 'stream-json', '--verbose', '--include-partial-messages', '--replay-user-messages', '--permission-prompt-tool', 'mcp__vidapp__ask']); eq('its answers', [o['answer'] for o in got('answer', who)], [{'behavior': 'allow', 'updatedInput': {'command': 'ls', 'description': 'Look'}}, {'behavior': 'deny', 'message': 'no, not that'}])
        eq('nothing in the tool’s file but its address, key and time', set(got('file')[0]), {'who', 'kind', 'pid', 'mode', 'url', 'key', 'timeout'})
    else:
        eq('its options', {tuple(g['argv']) for g in got('start', who)}, {('app-server',)}); calls = [(c['raw']['method'], c['raw'].get('params')) for c in got('call', who) if c['raw']['method'] not in ('account/read', 'plugin/installed', 'initialize', 'initialized')]; th = next(p['threadId'] for m, p in calls if m == 'turn/start'); one = lambda w: [{'type': 'text', 'text': w}]
        exp = [('thread/start', {'cwd': F})] + [('turn/start', {'threadId': th, 'input': one(w)}) for w in typed]; steer = [(m, p) for m, p in calls if m == 'turn/steer']; eq('its calls', [c for c in calls if c[0] != 'turn/steer'], exp); eq('the words of a no', [(p['threadId'], p['input']) for _, p in steer], [(th, one('no, not that'))])
        eq('what says who calls', {json.dumps(c['raw'].get('params'), sort_keys=True) for c in got('call', who) if c['raw']['method'] in ('initialize', 'initialized')}, {'null', json.dumps({'clientInfo': {'name': 'vid_app', 'title': 'ViD', 'version': '1'}}, sort_keys=True)}); eq('its answers', [o['answer'] for o in got('answer', who)], [{'decision': 'accept'}, {'decision': 'decline'}])
        for how, v in (('read-only', 'on-request'), ('danger-full-access', 'never')):
            for k, x in (('own', 'yes'), ('sandbox', how), ('approvalPolicy', v), ('approvalsReviewer', 'auto_review')): P.call('/api/set', k='codex.' + k, v=x)
            P.say('hello'); P.idle(); eq('what was chosen, and no more', [c['raw']['params'] for c in got('call', who) if c['raw']['method'] == 'thread/resume'][-1], {'threadId': th, 'cwd': F, 'sandbox': how, 'approvalPolicy': v, 'approvalsReviewer': 'auto_review'})
for m in ('default', 'acceptEdits', 'plan', 'auto', 'dontAsk', 'bypassPermissions'): P.call('/api/set', k='spec', v='claude'); P.call('/api/set', k='claude.mode', v=m); P.say('hello'); P.idle(); a = got('start', 'claude')[-1]['argv']; eq('the mode as it is named', a[a.index('--permission-mode') + 1], m)
ok('the sign stands in the environment of a conversation alone', not os.path.exists(BIN + '/leaked')); ends(); eq('the project’s folder is the same', tree(F), before)
for f in ('vid-app.py', 'page.js', 'page.html'): x = re.sub(r"for k in \('claude', 'codex'\)", '', open(ROOT + '/app/' + f).read()); x = re.sub(r"'\.claude[^']*'|'\.codex'", '', x); x = re.sub(r'(?m)^const NAMES = .*$', '', x); ok(f + ' names a program', not re.search(r'claude|codex|anthropic|openai', x, re.I) or print([m.group(0) + ' at ' + x[max(0, m.start() - 30):m.end() + 20] for m in re.finditer(r'claude|codex|anthropic|openai', x, re.I)][:6]))
P
echo 'app-pass-through: ok'
