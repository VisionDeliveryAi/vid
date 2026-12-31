# Purpose: selftest fixture — ViD's window on a Mac, for the cases mac-app-ready, mac-app-replace and mac-app-voice (docs/specs/LOCAL-APP-INSTALLER-SPEC.md, section 6). Read in after app.py, whose home, login shell and
# stand-in programs it uses. It builds the window of app/mac/ with fixtures/mac-app.swift in it, off the screen, and speaks to it line by line. W is the window.
import plistlib, zipfile
TOOLS = T + '/tools'; ENV2 = {**ENV, 'PATH': BIN + ':/usr/bin:/bin:/usr/sbin:/sbin', 'CFFIXED_USER_HOME': H, 'TMPDIR': T + '/tmp'}; os.mkdir(T + '/tmp')
write(BIN + '/xcode-select', '#!/bin/sh\necho "$1" >> "%s/asked-apple"\n[ "$1" = -p ] || exit 0\n[ -d "%s" ] && echo "%s"\n' % (T, TOOLS, TOOLS), 0o755)
def tools():
    for n in ('git', 'python3'): write(TOOLS + '/usr/bin/' + n, '#!/bin/sh\n', 0o755)
def do(*a, **k): r = subprocess.run(a, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, **k); r.returncode == 0 or fail('%s: %s' % (a[0], r.stdout.decode()[-900:])); return r.stdout.decode()
do('swiftc', '-D', 'TEST', '-module-name', 'ViD', '-o', T + '/run', ROOT + '/app/mac/main.swift', CHECKS + '/selftest/fixtures/mac-app.swift')
REG = '/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister'; MADE = []   # macOS notes each app that ran: these are taken out again
atexit.register(lambda: [subprocess.run([REG, '-u', a], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL) for a in MADE] + [shutil.rmtree(os.path.join(do('getconf', 'DARWIN_USER_CACHE_DIR').strip(), 'ai.visiondelivery.vid.selftest'), ignore_errors=True)])
def window(at, version='1.0.0.0.0', run=T + '/run', id='ai.visiondelivery.vid.selftest'):
    """A window of that version at that place, signed as the real one is. Its own name, so that macOS never takes it for the person's ViD."""
    MADE.append(at); os.makedirs(at + '/Contents/MacOS'); os.mkdir(at + '/Contents/Resources'); shutil.copy(run, at + '/Contents/MacOS/ViD')
    for f in ('setup.py', 'setup.html'): shutil.copy(ROOT + '/app/mac/' + f, at + '/Contents/Resources/')
    plistlib.dump({'CFBundleIdentifier': id, 'CFBundleExecutable': 'ViD', 'CFBundleName': 'ViD', 'CFBundlePackageType': 'APPL', 'ViDVersion': version, 'LSUIElement': True, 'NSAppTransportSecurity': {'NSAllowsLocalNetworking': True}}, open(at + '/Contents/Info.plist', 'wb')); do('codesign', '--force', '--sign', '-', at); return at
def plugin(at, version, zip=None):
    """An installed ViD of that version, with the app in it, and a window's zip when one is given."""
    for d in ('app', 'templates/overview-page'): shutil.copytree(ROOT + '/' + d, at + '/' + d, ignore=shutil.ignore_patterns('mac', '__pycache__'))
    write(at + '/.claude-plugin/plugin.json', {**json.load(open(ROOT + '/.claude-plugin/plugin.json')), 'version': version}); os.mkdir(at + '/checks')
    for f in glob.glob(CHECKS + '/*.sh'): shutil.copy(f, at + '/checks')
    if zip: os.mkdir(at + '/app/mac'); shutil.copy(zip, at + '/app/mac/ViD.zip')
    return at


class Window:
    p = None
    def open(s, at, **env): s.p = subprocess.Popen([at + '/Contents/MacOS/ViD'], env={**ENV2, **env}, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, cwd='/'); s.see('the page is there', lambda: s.js('document.querySelectorAll("h1").length') == 1)
    def hand(s, l): s.p.stdin.write((l + '\n').encode()); s.p.stdin.flush(); return json.loads(s.p.stdout.readline())['is']
    def js(s, x, where='ready'): return s.hand('%s %s' % (where, x.replace('\n', ' ')))
    def see(s, name, f, sec=30):
        e = time.time() + sec
        while time.time() < e:
            x = f()
            if x: return x
            time.sleep(.1)
        fail('waited in vain: %s: %r: %s' % (name, s.shown(), s.text()))
    def shown(s): return s.hand('shown')
    def text(s): return s.js('document.querySelector("main").innerText')
    def marks(s): return s.js('[...document.querySelectorAll("li")].map(l => l.className === "ok" ? "✓" : "○").join("")')
    def buttons(s): return s.js('[...document.querySelectorAll("button:not(:disabled)")].map(b => b.id)')
    def press(s, id): ok('a button to press: %s among %r' % (id, s.buttons()), s.js('(() => { const b = document.getElementById("%s"); if (b) b.click(); return !!b; })()' % id))
    def lines(s, m): s.see('the lines %s' % m, lambda: s.shown()[1] != 'look' and s.marks() == m and not s.js('[...document.querySelectorAll("button")].some(b => b.disabled)'))
    def closed(s, sec=20):
        try: s.p.wait(sec); return True
        except subprocess.TimeoutExpired: return False
    def close(s):
        if s.p and s.p.poll() is None:
            s.p.stdin.close()
            if not s.closed(10): s.p.kill()
W = Window(); atexit.register(lambda: subprocess.run(['pkill', '-f', T + '/plug/'])); atexit.register(W.close)   # a case that fails leaves no app behind
def ran(): return [o['argv'] for o in got('line')]
def clean(): os.path.exists(T + '/opened') and os.unlink(T + '/opened'); forget()
