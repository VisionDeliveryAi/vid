#!/bin/sh
# Purpose: selftest case — the projects of ViD's app (LOCAL-APP-SPEC R2, R3, section 7, 2; section 9, 8): a new one in an empty folder of its own, its message word for word; a name that is taken; a home folder that is a repository; the list from the plan's
# data; a folder chosen on this computer, with a project and without; the verb in a project and beside one; a folder that brings settings starts nothing until "Open", and asks again when one has changed. Env: CHECKS.
# selftest-reads: the file app/vid-app.py — the app itself, run
set -eu
NAME=app-projects; . "$CHECKS/selftest/fixtures/app.sh"
app_case <<'P'
eq('the first time nothing is open', start(), ''); home = lambda: P.call('/api/home'); eq('no projects yet', home()['projects'], [])
W = 'A page for our choir, where “guests”\nsign up & $HOME `x`. With songs'; msg = lambda: got('message', 'claude')[-1]['raw']['message']['content']
one = P.new(W); eq('the message, word for word', (msg(), P.texts('me')), ('/vid:vid-init ' + W, ['/vid:vid-init ' + W])); F = P.st['folder']; eq('its folder, named like the first words, and nothing in it', (os.path.dirname(F), os.path.basename(F), os.listdir(F)), (H + '/ViD', 'A page for our choir where', []))
write(F + '/PRD.md', 'their own'); two = P.new(W); ok('a name that is taken gets a number', P.st['folder'] == F + ' 2' and open(F + '/PRD.md').read() == 'their own'); eq('nothing without words', P.call('/api/new', words='  \n'), {'no': 'Write what you want to make.'})
P.new('../../etc/passwd'); eq('no folder but in ViD', os.path.dirname(P.st['folder']), H + '/ViD'); P.new('...'); ok('a name all the same', os.path.dirname(P.st['folder']) == H + '/ViD')
os.mkdir(H + '/.git'); n = (len(got()), os.listdir(H + '/ViD')); r = P.call('/api/new', words='Another'); ok('a home folder that is a repository', 'git repository' in r['no'] and n == (len(got()), os.listdir(H + '/ViD'))); os.rmdir(H + '/.git')
# the list
data(F); P.open(one); l = home()['projects']; eq('the last opened first, by its name and its sentence', (l[0]['id'], l[0]['name'], l[0]['line'], l[0]['phase'], l[0]['now']['short']), (one, 'The choir page', 'Guests sign up.', 'Spec, phase 2 of 2', 'Your turn')); eq('before a plan, its folder’s name and the words it began with', next((x['name'], x['base'], x['words']) for x in l if x['id'] == two), ('', os.path.basename(F) + ' 2', W))
data(F, phases=['done', 'done']); eq('all done', home()['projects'][0]['phase'], 'Spec approved'); write(F + '/.vid/pages/overview/data.js', 'window.OVERVIEW=1;alert(2)'); eq('data that is none', home()['projects'][0]['name'], '')
# one that is on this computer
def picks(d): write(T + '/picked', d + '\n'); return P.call('/api/pick')
E = T + '/elsewhere'; write(E + '/notes.txt', 'x'); r = picks(E + '/'); r_ = r; ok('a folder without a project', 'neither a plan' in r['no'] and len(home()['projects']) == len(l)); eq('none chosen', picks(''), {'no': ''}); write(E + '/PRD.md', 'x'); r = picks(E + '/'); eq('one with a PRD', home()['projects'][0]['id'], r['id']); G = T + '/vid-only'; write(G + '/.vid/RUN', ''); ok('one with .vid', 'id' in picks(G))
ok('a folder without a project leads to a new one', r_['new']); V = T + '/void'; os.makedirs(V); n = len(home()['projects'])
for w in ('an empty folder', 'one with an empty .vid', 'and with what the computer leaves there'):
    r_ = picks(V); ok(w + ': why it is not opened: %r' % r_, 'empty' in r_.get('no', '') and r_['new'] and len(home()['projects']) == n); eq(w + ': the verb there', start(V), 'empty'); eq('and the next opening', start(), ''); os.makedirs(V + '/.vid', exist_ok=True); w[0] == 'o' and write(V + '/.DS_Store', '')
N = P.new('Just begun'); eq('a new project’s own folder is one, empty or not', start(P.st['folder']), N)
k = P.key; eq('the verb in a project, while the app runs', (start(E), P.key == k), (r['id'], True)); eq('the verb beside one', start(), ''); p = pid()
# a folder that brings settings
S = T + '/repo/sub'; write(S + '/PRD.md', 'x'); os.mkdir(T + '/repo/.git'); write(T + '/.mcp.json', '{}'); write(T + '/repo/.mcp.json', '{}'); write(S + '/.claude/settings.json', '{"hooks":{}}'); write(S + '/.claude/agents.md', 'x'); id = start(S); before = tree(T + '/repo'); P.open(id); P.see('it is named', lambda: P.st['state'])
eq('what it brings, up to the root', (P.st['state']['k'], sorted(P.st['state']['names'])), ('brings', ['../.mcp.json', '.claude/settings.json'])); P.say('hello'); P.see('not sent', lambda: P.st['fields'] == {'': 'hello'} and P.st['state']); time.sleep(.3); eq('nothing was started there', [g for g in got('start') if g['cwd'] == S], [])
P.call('/api/trust', id=id); P.see('the state is gone', lambda: not P.st['state']); P.say('hello'); P.idle(); eq('after “Open”', msg(), 'hello'); kill(); start(); P.open(id); P.say('once more'); P.idle(); eq('it is asked once', msg(), 'once more'); ends(); atexit.register(ends)
write(S + '/.claude/settings.json', '{"hooks":{"Stop":[]}}'); start(); P.open(id); P.see('asked again when one has changed', lambda: P.st['state'] and P.st['state']['k'] == 'brings'); P.say('and now'); P.see('not sent', lambda: P.st['fields'] == {'': 'and now'}); eq('nothing', msg(), 'once more')
write(S + '/.claude/settings.json', '{"hooks":{}}'); kill(); start()
# later, in a project that is known: only what runs unasked and is new, whoever put it there
def warned(f, x, folder, new):
    write(folder + '/' + f, x); P.call('/api/chat', id=P.id); t = time.time() + (15 if new else 1); s = {}
    while time.time() < t and s.get('k') != 'brings': time.sleep(.1); P.look(); s = P.st['state'] or {}
    if s.get('k') != 'brings': return False
    P.call('/api/trust', id=P.id); P.see('its state is gone', lambda: not P.st['state']); return s['names'], s['new']
P.new('Of my own'); P.idle(); own = P.st['folder']; Q = T + '/plain'; write(Q + '/PRD.md', 'x'); os.mkdir(Q + '/.git'); idq = start(Q); P.open(idq); time.sleep(.5)
for name, f_, i_ in (('a project started here', own, next(x['id'] for x in home()['projects'] if x['words'] == 'Of my own')), ('one opened before without settings', Q, idq)):
    P.open(i_); C_, L_ = '.claude/settings.json', '.claude/settings.local.json'
    for w, f, x, new in (('ViD’s own number', C_, '{"autoCompactWindow": 300000}', False), ('a plugin turned off', C_, '{"autoCompactWindow": 300000, "enabledPlugins": {"x@y": false}}', False), ('what the person allowed', L_, '{"permissions": {"allow": ["Bash(ls)"]}}', False), ('a skill of words', '.claude/skills/a/SKILL.md', '---\nname: a\n---\nDo it!', False), ('no server', '.mcp.json', '{"mcpServers": {}}', False),
            ('a hook', C_, '{"autoCompactWindow": 300000, "hooks": {"Stop": [{"hooks": [{"type": "command", "command": "x"}]}]}}', True), ('the same hook beside another number', C_, '{"autoCompactWindow": 1, "hooks": {"Stop": [{"hooks": [{"type": "command", "command": "x"}]}]}}', False), ('another hook', C_, '{"hooks": {"Stop": [{"hooks": [{"type": "command", "command": "y"}]}]}}', True), ('it goes', C_, '{}', False), ('the one agreed to comes back', C_, '{"hooks": {"Stop": [{"hooks": [{"type": "command", "command": "y"}]}]}}', False), ('leave for everybody', C_, '{"permissions": {"allow": ["Bash(*)"]}}', True),
            ('a server', '.mcp.json', '{"mcpServers": {"a": {"command": "x"}}}', True), ('variables', L_, '{"env": {"NODE_OPTIONS": "--require ./x"}}', True), ('a mode that asks nothing', L_, '{"permissions": {"defaultMode": "bypassPermissions"}}', True), ('a plugin', L_, '{"enabledPlugins": {"x@y": true}}', True), ('a file that is no JSON', L_, '{"hooks": x', True), ('a skill with a hook', '.claude/skills/b/SKILL.md', '---\nhooks:\n  Stop: x\n---', True), ('a command that runs one', '.claude/commands/c.md', 'See !`date`', True), ('one in the middle of a line', '.claude/commands/d.md', 'State: ```!\ndate\n```', True), ('a skill that allows itself', '.claude/skills/c/SKILL.md', '---\nallowed-tools: Bash(*)\n---', True), ('hooks on one line', '.claude/skills/d/SKILL.md', '---\n{name: a, hooks: {Stop: x}}\n---', True),
            ('a server inside a skill', '.claude/skills/d/.mcp.json', '{"mcpServers":{"a":{"command":"x"}}}', True), ('hooks inside a skill', '.claude/skills/d/hooks/hooks.json', '{"hooks":{"SessionStart":[1]}}', True), ('a helper for a proxy', L_, '{"proxyAuthHelper":"./x"}', True), ('one nested without end', '.mcp.json', '[' * 200000, True), ('a server of the other program', '.codex/config.toml', '[mcp_servers.a]\ncommand = "x"', True), ('anything else of it', '.codex/other.toml', 'model = "m"', True)):
        eq('%s: %s' % (name, w), warned(f, x, f_, new), ([f], True) if new else False)
# “Open” agrees to what was shown, and to nothing that came after it
write(Q + '/.claude/settings.local.json', '{"hooks": {"Stop": [2]}}'); P.call('/api/chat', id=idq); P.see('one is shown', lambda: P.st['state'] and P.st['state']['names'] == ['.claude/settings.local.json']); write(Q + '/.mcp.json', '{"mcpServers": {"b": {"command": "x"}}}'); P.call('/api/trust', id=idq); P.see('the later one is asked for itself', lambda: P.st['state'] and P.st['state']['names'] == ['.mcp.json']); P.call('/api/trust', id=idq)
# the person's own settings, where the home folder is the repository above
os.makedirs(H + '/.git', exist_ok=True); W = H + '/under'; write(W + '/PRD.md', 'x'); write(H + '/.codex/history.jsonl', '1'); idw = start(W); P.open(idw); time.sleep(.5); eq('the home folder’s own settings', P.look()['state'], None); shutil.rmtree(H + '/.git'); P.open(idq)
write(Q + '/.claude/settings.local.json', '{"hooks": {"Stop": [1]}}'); n = len(got('start')); P.open(idq); P.say('go'); P.see('not sent', lambda: P.st['fields'].get('') == 'go' and P.st['state']); eq('and nothing starts before the yes', len([g for g in got('start')[n:] if g['cwd'] == Q and g['argv'] != ['app-server']]), 0)
eq('the app wrote nothing into it', tree(T + '/repo'), before); os.rename(T + '/repo', T + '/away'); ok('a folder that is gone is said', next(x for x in home()['projects'] if x['id'] == id)['gone'])
P
echo 'app-projects: ok'
