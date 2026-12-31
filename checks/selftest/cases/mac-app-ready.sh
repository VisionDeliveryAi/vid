#!/bin/sh
# Purpose: selftest case — "Getting ViD ready" in ViD's own window on a Mac (LOCAL-APP-INSTALLER-SPEC I2, I6, I8; section 6): with stand-in programs, each line missing in turn; nothing is run without a press, and a press runs the
# maker's own line and no other; one program is enough, and one that never answers holds nothing up; an older, a held and a switched-off ViD; the app's own pages have no channel; the app that runs in the browser already; an
# update in Codex ends the app first; quitting. It builds the window, off the screen, so it needs a Mac with swiftc, and skips elsewhere. Env: CHECKS.
# selftest-reads: the files app/mac/main.swift, app/mac/setup.py, app/mac/setup.html, app/vid-app.py, checks/selftest/fixtures/mac-app.py — the window, built and run
set -eu
NAME=mac-app-ready; . "$CHECKS/selftest/fixtures/app.sh"
mac_tools
{ cat "$CHECKS/selftest/fixtures/mac-app.py"; cat <<'P'; } > "$T/more.py"
NEW = '99.0.0.0.0'; A, C = plugin(T + '/plug/' + NEW, NEW), plugin(H + '/.codex/plugins/cache/vid/vid/' + NEW, NEW); APP = window(T + '/ViD.app')
CL = {'signed': True, 'plugin': NEW, 'path': A, 'to': A, 'brings': NEW}; CX = {'signed': True, 'plugin': NEW, 'brings': NEW}
def line(): until('something is opened', lambda: os.path.exists(T + '/opened')); x = open(open(T + '/opened').read().strip().split('\n')[-1]).read(); os.unlink(T + '/opened'); return x
def quiet(name): time.sleep(.5); eq(name + ': nothing was run or opened', (ran(), os.path.exists(T + '/opened')), ([], False))

# 1. Apple's tools: the window's own look; the rest waits
program(); state(claude={**CL, 'signed': False, 'plugin': ''}, codex={**CX, 'signed': False, 'plugin': ''}); W.open(APP); W.lines('○○○○'); eq('only Apple’s button', W.buttons(), ['tools', 'again']); eq('Apple was asked for nothing', set(open(T + '/asked-apple').read().split()), {'-p'}); quiet('the first look')
W.press('tools'); until('Apple’s own window', lambda: '--install' in open(T + '/asked-apple').read()); tools(); W.hand('front'); W.lines('✓○○○'); eq('one for each program', W.buttons(), ['claude-install', 'codex-install', 'again'])
# 2. the program: the maker's own installer, in Terminal, alone
W.press('claude-install'); eq('Claude Code’s own line', line(), '#!/bin/bash\ncurl -fsSL https://claude.ai/install.sh | bash\n'); W.lines('✓○○○'); W.press('codex-install'); eq('Codex’s own line', line(), '#!/bin/bash\ncurl -fsSL https://chatgpt.com/codex/install.sh | sh\n'); W.lines('✓○○○'); quiet('installing')
# a name that is no button, a command, something that is no text, and a page's own frame: nothing
for x in ('"claude-remove"', '"claude-add; touch %s/bad"' % T, '"--install"', '{step: "claude-add"}', '["claude-add"]', '"check"', '"goon"', '"back"', '"show"'): W.js('webkit.messageHandlers.vid.postMessage(%s); 1' % x)
quiet('no button'); W.lines('✓○○○')
# 3. signed in: found where no PATH names it
def beside(n): src = open(BIN + '/' + n).read(); os.unlink(BIN + '/' + n); write(H + '/.local/bin/' + n, src, 0o755)
program('claude'); beside('claude'); shutil.copy(BIN + '/state.json', H + '/.local/bin/state.json'); W.hand('front'); W.lines('✓✓○○'); ok('named', 'Signed in to Claude Code' in W.text()); eq('its ways', W.buttons(), ['claude-signin', 'claude-console', 'claude-add', 'again'])
W.press('claude-signin'); eq('by its full path', line(), '#!/bin/bash\n%s/.local/bin/claude auth login\n' % H); W.lines('✓✓○○'); W.press('claude-console'); eq('the Console account', line(), '#!/bin/bash\n%s/.local/bin/claude auth login --console\n' % H); shutil.rmtree(H + '/.local')
program('claude'); state(claude={**CL, 'plugin': ''}); W.hand('front'); W.lines('✓✓✓○'); eq('only the plugin', W.buttons(), ['claude-add', 'again'])
# 4. the plugin: the program's own two lines, shown before; one that fails keeps its button
for l in ('claude plugin marketplace add VisionDeliveryAi/vid', 'claude plugin install vid@vid'): ok('shown before', l in W.text())
quiet('until the press'); state(claude={**CL, 'plugin': '', 'fails': 'The disk is full.'}); W.press('claude-add'); W.see('its last line', lambda: 'The disk is full.' in W.text() and 'Trying.' not in W.text()); W.lines('✓✓✓○'); eq('the second is not run after the first failed', len(ran()), 1); ok('its button stays', 'claude-add' in W.buttons()); clean()
state(claude={**CL, 'plugin': '', 'fails': 'fatal: unable to access: Could not resolve host: github.com'}); W.press('claude-add'); W.see('no connection', lambda: 'no connection to the internet' in W.text()); W.lines('✓✓✓○'); clean()
for s, words, b in (({'plugin': '98.0.0.0.0', 'path': T}, 'Version 98.0.0.0.0 is there', True), ({'plugin': '98.0.0.0.2', 'path': T}, 'kept at version 98.0.0.0.2', False), ({'plugin': '98.0.0.0.0', 'path': T, 'pin': {'ref': 'v98'}}, 'type /vid:vid-update', False), ({'on': False}, 'type /plugin.', False)):
    state(claude={**CL, **s}); W.hand('front'); W.see(words, lambda: words in W.text()); eq(words, 'claude-update' in W.buttons(), b)
quiet('an older, a held, one that is off'); state(claude={**CL, 'plugin': '98.0.0.0.0', 'path': T}); W.hand('front'); W.see('older', lambda: 'claude-update' in W.buttons()); W.press('claude-update'); W.see('the app follows', lambda: W.shown()[0] == 'page')
eq('the two lines of an update', ran(), [['plugin', 'marketplace', 'update', 'vid'], ['plugin', 'update', 'vid@vid']])

# the app: its page is there, its address went through no command line, and it has no channel
W.see('its own page', lambda: W.js('!!document.querySelector("#top .logo") && !!document.querySelector("#what")', 'page')); eq('no browser', os.path.exists(T + '/opened'), False)
eq('no channel', W.js('(() => { try { webkit.messageHandlers.vid.postMessage("claude-add"); return "sent"; } catch (_) { return "none"; } })()', 'page'), 'none'); W.js('const f = document.createElement("iframe"); f.src = "about:blank"; document.body.append(f); 1', 'page')
c = do('ps', '-axww', '-o', 'command='); port = W.js('location.port', 'page'); ok('no address and no code in a command line', '127.0.0.1:%s' % port not in c and A + '/app/vid-app.py --shell' in c); W.js('location.href = "vid:ready"; 1', 'page'); time.sleep(.5); eq('no page leads back by itself', W.shown()[0], 'page')
# back to this page by a link the person presses, and its way back
W.js('const a = document.createElement("a"); a.href = "vid:ready"; document.body.append(a); a.click(); 1', 'page'); W.see('back here', lambda: W.shown()[0] == 'ready'); W.see('both are offered', lambda: 'codex-install' in W.buttons()); W.press('back'); W.see('the app again', lambda: W.shown()[0] == 'page')
clean(); P.port = int(port); quiet('the app’s pages'); W.hand('quit'); ok('quitting, 1', W.closed()); ok('the app ended with it', not [l for l in do('ps', '-axww', '-o', 'command=').split('\n') if A + '/app/vid-app.py' in l])

# two programs, each without something: no line has its tick, each program its own button
program('claude', 'codex'); state(claude={**CL, 'signed': False}, codex={**CX, 'plugin': ''}); W.open(APP); W.lines('✓✓○○'); eq('each its own', W.buttons(), ['claude-signin', 'claude-console', 'codex-add', 'again']); W.close()
# one program is enough, and the other's silence holds nothing up; nothing of it is left behind
program('claude', 'codex'); state(claude=CL, codex={'silent': True}); clean(); t = time.time(); W.open(APP); W.see('the app', lambda: W.shown()[0] == 'page'); ok('without waiting for the silent one', time.time() - t < 15)
s = [o['pid'] for o in got('silent') if o['argv'] != ['app-server']]; ok('Codex was asked', s); until('what was silent is not left behind', lambda: not [p for p in s if alive(p)])
W.hand('quit'); ok('quitting, 2', W.closed(90))
# the newer of two; an update in Codex: the app ends first, its two lines, then the app
older = T + '/plug/98.0.0.0.0'; plugin(older, '98.0.0.0.0'); state(claude={**CL, 'plugin': '98.0.0.0.0', 'path': older}, codex=CX); write(CONF + '/vid/update/answer', 'on\tx\tyes\n'); toml = lambda x: write(H + '/.codex/config.toml', '[marketplaces.vid]\nsource_type = "git"\nsource = "https://github.com/VisionDeliveryAi/vid.git"\n%s' % x)
write(BIN + '/git', '#!/bin/sh\ncase "$*" in *ls-remote*) echo "0	refs/tags/v%s" ;; *) exec /usr/bin/git "$@" ;; esac\n' % '99.1.0.0.0', 0o755); clean(); write(T + '/songs/PRD.md', 'x'); write(KEEP + '/projects.json', [{'id': 'a', 'folder': T + '/songs', 'opened': 1}])
toml('ref = "v98"\n'); W.open(APP); W.see('one that is held', lambda: W.shown()[0] == 'page' and W.js('document.body.innerText.includes("Your projects")', 'page')); time.sleep(4); ok('is offered nothing', not W.js('document.body.innerText.includes("A newer ViD")', 'page')); W.hand('quit'); ok('quitting, held', W.closed()); toml(''); W.open(APP); W.see('the newer one’s app', lambda: W.shown()[0] == 'page' and W.js('document.body.innerText.includes("99.1.0.0.0")', 'page'))
run_ = lambda: [l for l in do('ps', '-axww', '-o', 'command=').split('\n') if H + '/.codex/plugins/cache/vid/vid/' in l and '--shell' in l]; ok('Codex’s', run_()); eq('nothing is updated by itself', ran(), [])
W.js('[...document.querySelectorAll("button")].find(b => b.textContent === "Bring it up to date").click(); 1', 'page'); W.see('the update’s own page', lambda: W.shown()[:2] == ['ready', 'update']); ok('the app has ended', not run_()); eq('two ways', W.buttons(), ['codex-update', 'goon']); ok('its lines', 'codex plugin marketplace upgrade vid\ncodex plugin add vid@vid' in W.text()); W.hand('front'); quiet('until the press')
state(codex={**CX, 'fails': 'No such thing.'}); W.press('codex-update'); W.see('it failed', lambda: 'No such thing.' in W.text()); eq('no way on without', W.buttons(), ['codex-update']); eq('still here', W.shown()[1], 'update'); clean(); state(codex=CX); W.press('codex-update'); W.see('the app', lambda: W.shown()[0] == 'page'); eq('its two lines', ran(), [['plugin', 'marketplace', 'upgrade', 'vid'], ['plugin', 'add', 'vid@vid']])
W.hand('quit'); ok('quitting, 3', W.closed()); os.unlink(BIN + '/git')
# a program that no PATH names: the app finds it too, by its folder. A newer ViD that was installed meanwhile: “Restart ViD” ends the app and starts that one, in the same window
program('claude'); beside('claude'); LB = H + '/.local/bin/state.json'; write(LB, {'claude': {**CL, 'plugin': '98.0.0.0.0', 'path': older}}); W.open(APP); W.see('the app of the older', lambda: W.shown()[0] == 'page' and W.js('document.body.innerText.includes("Your projects")', 'page')); procs = lambda: do('ps', '-axww', '-o', 'command='); ok('it is the older one’s', older + '/app/vid-app.py --shell' in procs())
W.js('[...document.querySelectorAll("button")].find(b => b.textContent === "Start a new project").click(); 1', 'page'); W.see('the program is found', lambda: W.js('[...document.querySelectorAll("button")].some(b => b.textContent === "Start")', 'page')); write(LB, {'claude': CL})
W.js('fetch("/api/check", {method: "POST", headers: {"Content-Type": "application/json", "X-Vid-Key": sessionStorage.getItem("vid-key")}, body: "{}"}).then(() => document.querySelector("#top .all").click()); 1', 'page'); b = '[...document.querySelectorAll("button")].find(b => b.textContent === "Restart ViD")'; W.see('a newer one is installed', lambda: W.js('!!' + b, 'page')); W.js(b + '.click(); 1', 'page')
W.see('the newer one’s app', lambda: A + '/app/vid-app.py --shell' in procs() and W.shown()[0] == 'page' and W.js('document.body.innerText.includes("Your projects")', 'page')); ok('and it alone', older + '/app' not in procs()); W.hand('quit'); ok('quitting, 4', W.closed()); shutil.rmtree(H + '/.local')

# a program installed while the app runs is found by it; an older ViD in Codex is updated only when the app has ended
program('claude'); state(claude=CL); W.open(APP); W.see('the app', lambda: W.shown()[0] == 'page' and W.js('!!document.querySelector("#top .logo")', 'page')); L1 = 'const a = document.createElement("a"); a.href = "vid:ready"; document.body.append(a); a.click(); 1'
program('claude', 'codex'); state(claude=CL, codex={**CX, 'plugin': '97.0.0.0.0'}); shutil.rmtree(H + '/.codex/plugins', ignore_errors=True); beside('codex'); shutil.copy(BIN + '/state.json', H + '/.local/bin/state.json'); W.js(L1, 'page'); W.see('the older one', lambda: 'codex-update' in W.buttons()); clean()
W.see('the app finds it', lambda: W.js('fetch("/api/check", {method: "POST", headers: {"Content-Type": "application/json", "X-Vid-Key": sessionStorage.getItem("vid-key")}, body: "{}"}).then(() => fetch("/api/home", {method: "POST", headers: {"Content-Type": "application/json", "X-Vid-Key": sessionStorage.getItem("vid-key")}, body: "{}"})).then(r => r.json()).then(r => { window.found = r.programs.every(p => p.here); }); window.found', 'page'))
W.press('codex-update'); W.see('the update’s own page', lambda: W.shown()[:2] == ['ready', 'update']); eq('nothing is run before', ran(), []); ok('the app has ended', not [l for l in do('ps', '-axww', '-o', 'command=').split('\n') if A + '/app/vid-app.py' in l]); W.press('goon'); W.see('on without', lambda: W.shown()[0] == 'page'); W.hand('quit'); ok('quitting, 5', W.closed()); shutil.rmtree(H + '/.local')

# it runs already, opened in the browser
program('claude'); state(claude=CL); clean(); r = subprocess.run([PY, A + '/app/vid-app.py'], env=ENV, cwd=T, stdout=subprocess.PIPE, timeout=60); P.enter(); W.open(APP); W.see('it says so', lambda: W.shown()[1] == 'taken' and 'ViD is open in your browser' in W.text()); n = len(opened()); W.hand('front'); W.press('show'); W.see('its page is opened', lambda: len(opened()) == n + 1); P.enter()
P.call('/api/quit'); W.see('when it is gone and the window comes to the front', lambda: W.hand('front') and W.shown()[0] == 'page')
# a window that is gone ends the app; while an answer runs, quitting asks first
W.p.kill(); W.p.wait(); until('the app ended with its window', lambda: not [l for l in do('ps', '-axww', '-o', 'command=').split('\n') if A + '/app/vid-app.py' in l]); W.p = None
plan(slow=[['wait', 60]]); a = subprocess.Popen([PY, A + '/app/vid-app.py', '--shell'], env=ENV2, stdin=subprocess.PIPE, stdout=subprocess.PIPE); say = lambda l: (a.stdin.write((l + '\n').encode()), a.stdin.flush()); say('{}'); u = a.stdout.readline().decode()
ok('its address, by the pipe', u.startswith('open http://127.0.0.1:')); write(T + '/opened', u[5:]); P.n = 0; P.enter(); id = P.call('/api/new', words='slow')['id']; P.open(id); P.see('it works', lambda: P.st['busy']); eq('the page asks', P.call('/api/quit', update=True), {'ask': True}); say('quit'); eq('the window is to ask', a.stdout.readline(), b'busy\n'); say('quit sure'); eq('then it ends', (a.stdout.readline(), a.wait(30)), (b'quit\n', 0))
# while it builds, the app's own words, to a window that can show them (DELIVERY-RUN-SPEC E6)
plan(**{'vid-develop': [['text', 'On.'], ['wait', 60]]}); a = subprocess.Popen([PY, A + '/app/vid-app.py', '--shell'], env=ENV2, stdin=subprocess.PIPE, stdout=subprocess.PIPE); say = lambda l: (a.stdin.write((l + '\n').encode()), a.stdin.flush()); say('{"ends": true}'); write(T + '/opened', a.stdout.readline().decode()[5:]); P.n = 0; P.enter(); id = P.call('/api/new', words='x')['id']; P.open(id); P.idle(); eq('it starts', P.call('/api/build', id=P.id, do='start', way='develop'), {}); P.see('it builds', lambda: P.st['busy']); say('quit'); l = a.stdout.readline(); ok('its words and the two buttons: %s' % l, l[:5] == b'busy ' and json.loads(l[5:]) == {'words': 'ViD is building. Closed, it waits. It goes on when you open the app.', 'yes': 'Close', 'no': 'Keep open'}); say('quit sure'); eq('then it ends', (a.stdout.readline(), a.wait(30)), (b'quit\n', 0))
P
app_case < "$T/more.py"
echo 'mac-app-ready: ok'
