"""Purpose: selftest fixture — a real browser without a window, for the cases that look at the app's page itself (APP-WORKING-SPEC, section 5, 1, 4 and 5). Read in after app.py, by app_page of app.sh. Env: VID_APP_SHOTS, a folder for a picture of each state, for a release; VID_APP_PLAN, the plan's data for them."""
import base64, tempfile
CHROME = next((c for c in ['/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', *map(shutil.which, ('google-chrome', 'google-chrome-stable', 'chromium', 'chromium-browser'))] if c and os.path.exists(c)), None)


class Browser:
    """Chrome over a pipe: no port, a folder of its own, one page."""
    def __init__(s):
        r, s.w = os.pipe(); s.r, w = os.pipe(); s.dir = tempfile.mkdtemp(dir=T); s.buf, s.n, s.frames = b'', 0, {}
        def pre(): os.dup2(r, 103); os.dup2(w, 104); os.dup2(103, 3); os.dup2(104, 4)
        s.p = subprocess.Popen([CHROME, '--headless=new', '--remote-debugging-pipe', '--no-first-run', '--disable-gpu', *(['--no-sandbox'] if os.getuid() == 0 else []), '--user-data-dir=' + s.dir, 'about:blank'], preexec_fn=pre, close_fds=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True); os.close(r); os.close(w); atexit.register(s.end)
        t = s.raw('Target.createTarget', url='about:blank')['targetId']; s.id = s.raw('Target.attachToTarget', targetId=t, flatten=True)['sessionId']; s.call('Page.enable'); s.call('Runtime.enable')
    def raw(s, method, sess=None, **p):
        s.n += 1; os.write(s.w, json.dumps({'id': s.n, 'method': method, 'params': p, **({'sessionId': sess} if sess else {})}).encode() + b'\0')
        while True:
            while b'\0' not in s.buf:
                x = os.read(s.r, 65536); s.buf += x; x or fail('the browser has ended')
            x, s.buf = s.buf.split(b'\0', 1); x = json.loads(x)
            if x.get('method') == 'Runtime.executionContextCreated': c = x['params']['context']; s.frames[c['origin']] = c['id']
            if x.get('id') == s.n: return x.get('result', x)
    def call(s, method, **p): return s.raw(method, s.id, **p)
    def js(s, e, origin=None):
        r = s.call('Runtime.evaluate', expression=e, returnByValue=True, awaitPromise=True, **({'contextId': s.frames[origin]} if origin else {})); 'exceptionDetails' in r and fail('in the page: %s: %s' % (e[:200], json.dumps(r['exceptionDetails'])[:500])); return r.get('result', {}).get('value')
    def size(s, w, h=850, dark=False, still=False): s.call('Emulation.setDeviceMetricsOverride', width=w, height=h, deviceScaleFactor=1, mobile=w < 500); s.call('Emulation.setEmulatedMedia', features=[{'name': 'prefers-color-scheme', 'value': 'dark' if dark else 'light'}, {'name': 'prefers-reduced-motion', 'value': 'reduce' if still else 'no-preference'}])
    def go(s, url): s.call('Page.navigate', url=url)
    def sees(s, name, e, sec=10, origin=None):
        end = time.time() + sec
        while time.time() < end:
            if origin and origin not in s.frames: s.js('1')   # the page within has not begun: what the browser says of it is read with an answer
            elif s.js('!!(%s)' % e, origin): return
            time.sleep(.05)
        fail('waited in vain on the page: %s: %s | %s' % (name, e, s.js('document.body.innerText')[-1200:]))
    def at(s, q, words=''): return s.js('(() => { const x = [...document.querySelectorAll(%s)].filter(x => x.offsetParent && x.textContent.includes(%s)).at(-1); if (!x) return null; const r = x.getBoundingClientRect(); return [r.x + r.width / 2, r.y + r.height / 2]; })()' % (json.dumps(q), json.dumps(words))) or fail('not on the page: %s %s' % (q, words))
    def mouse(s, kind, x, y): s.call('Input.dispatchMouseEvent', type=kind, x=x, y=y, **({} if kind == 'mouseMoved' else {'button': 'left', 'clickCount': 1}))
    def press(s, q, words=''): p = s.at(q, words); [s.mouse(k, *p) for k in ('mouseMoved', 'mousePressed', 'mouseReleased')]
    def key(s, k, code=0, text=None): s.call('Input.dispatchKeyEvent', type='keyDown', key=k, code=k if k != ' ' else 'Space', windowsVirtualKeyCode=code, **({'text': text} if text else {})); s.call('Input.dispatchKeyEvent', type='keyUp', key=k, code=k if k != ' ' else 'Space', windowsVirtualKeyCode=code)
    def write(s, words): s.call('Input.insertText', text=words)
    def shot(s, path): open(path, 'wb').write(base64.b64decode(s.call('Page.captureScreenshot', format='png')['data']))
    def end(s):
        if s.p.poll() is None:
            try: os.killpg(s.p.pid, signal.SIGTERM); s.p.wait(5)
            except (OSError, subprocess.TimeoutExpired): os.killpg(s.p.pid, signal.SIGKILL); s.p.wait(5)


# --- what the cases of the page share: the plan's page with a phase of one's choice, the measure, what a person does ---
import re
SHOTS = os.environ.get('VID_APP_SHOTS'); WIDE = (1280, 1000, 390); c = Browser(); c.size(1280); base, shown = {}, set()
DATA = json.loads(re.search(r'=\s*(\{[\s\S]*\})', open(T + '/plan/data.js').read()).group(1)); n_ = [0]
def page(folder, at=1, asks=False, phases=None):
    """The plan's page with the phase that is at work, or that asks."""
    n_[0] += 1; d = json.loads(json.dumps(DATA)); s = next(p for p in d['parts'] if p['kind'] == 'spec'); s['phases'] = phases or ['done'] * at + ['asks' if asks else 'work'] + ['coming'] * (5 - at); s.pop('ask', 0); asks and s.update(ask={'title': 'The product features', 'count': 1, 'phase': at + 1}); d['made']['stamp'] = d['made']['stamp'] + n_[0]
    os.makedirs(folder + '/.vid/pages/overview', exist_ok=True); write(folder + '/.vid/pages/overview/data.js', 'window.OVERVIEW=%s;' % json.dumps(d)); write(folder + '/.vid/pages/overview/stamp.js', 'window.OVERVIEW_STAMP={"version":4,"stamp":%d};' % d['made']['stamp'])
GEO = "(async () => { for (let i = 0; i < 3; i++) await new Promise(requestAnimationFrame); const H = innerHeight, r = q => { const b = document.querySelector(q).getBoundingClientRect(); return [H - b.bottom, b.height]; }, cut = q => { const x = document.querySelector(q); return x.scrollWidth > x.clientWidth; }; return [r('#now'), r('#msg'), cut('#now .r1') || cut('#now .r2'), document.documentElement.scrollWidth > innerWidth, document.querySelector('#now .r1').textContent + ' | ' + document.querySelector('#now .r2').textContent]; })()"
def same(name, own=True, wide=WIDE):
    for w in wide:
        c.size(w); g = c.js(GEO); b = base.setdefault(w, g[:2]); eq('%s, at %d: the box and the field stand where they stood' % (name, w), g[:2], b); ok('%s, at %d: the app’s own words are cut: %s' % (name, w, g[4]), not own or not g[2]); ok('%s, at %d: wider than the window' % (name, w), not g[3])
        if SHOTS: c.mouse('mouseMoved', 5, 300); time.sleep(.35); c.shot('%s/%s-%d-light.png' % (SHOTS, name.replace(' ', '-'), w)); c.size(w, dark=True); time.sleep(.1); c.shot('%s/%s-%d-dark.png' % (SHOTS, name.replace(' ', '-'), w))
    c.size(1280); c.js(GEO)
def box(first, second='', sec=10): c.sees(first + ' | ' + second, "document.querySelector('#now .r1 b').textContent === %s && document.querySelector('#now .r2').textContent.startsWith(%s)" % (json.dumps(first), json.dumps(second)), sec)
def say(w): c.js("document.querySelector('#msg').focus()"); c.write(w); c.key('Enter', 13, '\r')
def left():
    c.sees('“Send” counts', "!document.querySelector('#send').disabled"); time.sleep(2.1)   # the two seconds after something new
def clear(): c.js("(() => { const m = document.querySelector('#msg'); m.value = ''; m.dispatchEvent(new Event('input', {bubbles: true})); })()"); time.sleep(.35)
W, Y, S = 'ViD is working', 'Your turn', 'Stopped'; LONG = 'Repair the overview texts, save the opening words, finish the interview steps and count the brief’s requirements by phase, then look once more at what the person said'
tool = lambda id, name, **i: ['raw', {'type': 'assistant', 'message': {'content': [{'type': 'tool_use', 'id': id, 'name': name, 'input': i}]}, 'parent_tool_use_id': None}]
F = T + '/songs'; write(F + '/PRD.md', 'x'); os.mkdir(F + '/.git'); write(F + '/Choir brief.md', 'x'); ENV['VID_APP_SILENT'] = '6'; key = 'gh' + 'p_' + 'A1b2C3d4' * 5
def start_(folder):
    k = len(opened()); subprocess.run([PY, ROOT + '/app/vid-app.py'], env=ENV, cwd=folder, stdout=subprocess.PIPE, timeout=60); until('opened', lambda: len(opened()) > k); P.n = len(opened()); c.go(opened()[-1]); c.sees('the box', "document.querySelector('#now .r1 b')?.textContent")
