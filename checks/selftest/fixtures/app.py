"""Purpose: selftest fixture — the person in front of ViD's app, for the cases of docs/specs/LOCAL-APP-SPEC.md, section 9. Env: T (a folder of the case's own), CHECKS. It lays out a home, a login shell that gives
the stand-in programs (app-program.py) and a stand-in for the browser, starts the app as the verb does, and speaks to it as the page does. P is the page, `ends` closes everything, eq and ok fail the case by name."""
import atexit, glob, http.client, json, os, shutil, signal, subprocess, sys, time
T, CHECKS = os.path.realpath(os.environ['T']), os.environ['CHECKS']; ROOT = os.path.realpath(os.path.join(CHECKS, '..')); H, BIN, CONF = T + '/home', T + '/bin', T + '/conf'; KEEP = CONF + '/vid/app'; NAME = os.environ.get('NAME', 'app')
PY = os.path.realpath(sys.executable)
def write(p, x, mode=None): os.makedirs(os.path.dirname(p), exist_ok=True); open(p, 'w').write(x if isinstance(x, str) else json.dumps(x)); mode and os.chmod(p, mode)
def program(*names):
    for n in ('claude', 'codex'):
        if os.path.lexists(BIN + '/' + n): os.unlink(BIN + '/' + n)
    src = open(CHECKS + '/selftest/fixtures/app-program.py').read().split('\n', 1)[1]
    for n in names: write(BIN + '/' + n, '#!%s\n%s' % (PY, src), 0o755)
os.makedirs(H, exist_ok=True); os.makedirs(T + '/temp', exist_ok=True); program('claude', 'codex')
for o in ('open', 'xdg-open', 'wslview'): write(BIN + '/' + o, '#!/bin/sh\nprintf \'%%s\\n\' "$1" >> "%s/opened"\n' % T, 0o755)
for o in ('osascript', 'zenity'): write(BIN + '/' + o, '#!/bin/sh\ncat "%s/picked"\n' % T, 0o755)   # the computer's window for choosing a folder
write(T + '/shell', '#!/bin/sh\necho "a greeting of the shell"\nexec env -i HOME="%s" PATH="%s:/usr/bin:/bin:/usr/sbin:/sbin" XDG_CONFIG_HOME="%s" FROM_SHELL=yes ${TMPDIR:+TMPDIR="$TMPDIR"} ${SSH_AUTH_SOCK:+SSH_AUTH_SOCK="$SSH_AUTH_SOCK"} ${LANG:+LANG="$LANG"} ${SECRET_OF_THE_OPENER:+LEAK=1} sh -c "$2"\n' % (H, BIN, CONF), 0o755)
ENV = {'HOME': H, 'SHELL': T + '/shell', 'PATH': '/usr/bin:/bin', 'XDG_CONFIG_HOME': CONF, 'CLAUDECODE': '1', 'SECRET_OF_THE_OPENER': 'x', 'TMPDIR': T + '/temp', 'SSH_AUTH_SOCK': '/made/up/agent', 'LANG': 'C', **{k: v for k, v in os.environ.items() if k.startswith('VID_APP')}}
def fail(w): print('%s: %s' % (NAME, w), file=sys.stderr); sys.exit(1)
def eq(name, a, b): a == b or fail('%s: %r, not %r' % (name, a, b))
def ok(name, x): x or fail(name)
def data(folder, name='The choir page', line='Guests sign up.', phases=('done', 'now'), stamp='s1'): d = {'made': {'stamp': stamp}, 'product': {'name': name, 'line': line}, 'parts': [{'kind': 'spec', 'phases': list(phases)}]}; write(folder + '/.vid/pages/overview/data.js', 'window.OVERVIEW=%s;\n' % json.dumps(d)); write(folder + '/.vid/pages/overview/stamp.js', 'window.OVERVIEW_STAMP={"stamp":"%s"};\n' % stamp)
def tree(d): return sorted((os.path.relpath(os.path.join(a, x), d), os.path.isdir(os.path.join(a, x)) or open(os.path.join(a, x), 'rb').read()) for a, ds, fs in os.walk(d) for x in ds + fs)
def plan(**k): write(BIN + '/plan.json', {a.replace('_', ' '): b for a, b in k.items()})
def state(**k): write(BIN + '/state.json', k)
def got(kind=None, who=None): return [o for o in map(json.loads, open(BIN + '/got.jsonl'))if (kind in (None, o['kind'])) and who in (None, o['who'])] if os.path.exists(BIN + '/got.jsonl') else []
def forget(): os.path.exists(BIN + '/got.jsonl') and os.unlink(BIN + '/got.jsonl')
def until(name, f, sec=15):
    e = time.time() + sec
    while time.time() < e:
        x = f()
        if x: return x
        time.sleep(.05)
    fail('waited in vain: ' + name + ('' if not P.id else ' ' + json.dumps(P.st)[:600] + json.dumps(P.items)[-900:]))
def opened(): return open(T + '/opened').read().split() if os.path.exists(T + '/opened') else []
def raw(port, method='POST', path='/', body='{}', **h):
    c = http.client.HTTPConnection('127.0.0.1', port, timeout=30); h = {k.replace('_', '-'): v for k, v in h.items()}; c.putrequest(method, path, skip_host=True); h.setdefault('Host', '127.0.0.1:%d' % port); h.setdefault('Content-Length', str(len(body.encode())))
    for k, v in h.items():
        if v is not None: c.putheader(k, v)
    c.endheaders(body.encode()); r = c.getresponse(); b = r.read(); c.close(); return r.status, b, r.headers


class Page:
    """What the page does: it enters with the code of the address, and asks what is new since it last looked."""
    id, st, items, v, key = '', {}, [], 0, ''
    def enter(s):
        u = until('the browser is opened', lambda: opened()[s.n:] and opened()[-1]); s.n = len(opened()); s.port, s.code = int(u.split(':')[2].split('/')[0]), u.split('#')[1]; r = s.call('/enter', code=s.code); s.key = r['key']; return r['at']
    n = 0
    def call(s, path, **q):
        code, b, _ = raw(s.port, path=path, body=json.dumps(q), Origin='http://127.0.0.1:%d' % s.port, Content_Type='application/json', X_Vid_Key=s.key); ok('%s: %s' % (path, code), code != 500); return json.loads(b) if b else {}
    def open(s, id): s.id, s.st, s.items, s.v = id, {}, [], 0; r = s.call('/api/chat', id=id); s.files = r['files']; return s.look()
    def look(s):
        r = s.call('/api/look', id=s.id, after=s.v); s.v, s.st = r['v'], r
        for i, x in r['items']: s.items += [{}] * (i + 1 - len(s.items)); s.items[i] = x
        return r
    def see(s, name, f, sec=15): return until(name, lambda: (s.look(), f())[1], sec)
    def idle(s, name='the answer has ended'): return s.see(name, lambda: s.st['turn'] and s.st['busy'] is None and not s.st['held'])
    def say(s, text, **k): return s.call('/api/say', id=s.id, text=text, **{'to': '' if s.st.get('open') is None else 'r%s' % s.st['open'], 'n': s.st.get('ended'), **k})
    def asks(s, name='something is asked'): s.see(name, lambda: s.st['open'] is not None); return s.items[s.st['open']]
    def press(s, what, i=None): return s.call('/api/press', id=s.id, i=s.st['open'] if i is None else i, what=what)
    def asked(s, words): s.say(words); return s.asks()
    def went(s, i, name='the request is closed'): s.see(name, lambda: not s.items[i]['open']); s.idle(); return got('answer')[-1]['answer']
    def texts(s, k='vid'): return [x['t'] for x in s.items if x['k'] == k]
    def last(s): return [x for x in s.items if x['k'] == 'vid'][-1]
    def new(s, words): r = s.call('/api/new', words=words); 'id' in r or fail('not begun: %r' % r); s.open(r['id']); s.idle(); return r['id']


P = Page()
def start(folder=None): r = subprocess.run([PY, ROOT + '/app/vid-app.py'], env=ENV, cwd=folder or T, stdout=subprocess.PIPE, timeout=60); eq('the verb', r.stdout, b'ViD is open in your browser.\n'); return P.enter()
def pid(): return int((subprocess.run(['sh', '-c', 'ps -axo pid=,command= | grep -F "%s/app/vid-app.py --serve" | grep -v grep | while read -r p r; do [ "$(ps -Eww -o command= -p $p 2>/dev/null | grep -cF "%s")" = 0 ] && [ "$({ tr "\\0" "\\n" < /proc/$p/environ; } 2>/dev/null | grep -cF "%s")" = 0 ] || echo $p; done' % (ROOT, CONF, CONF)], stdout=subprocess.PIPE).stdout.split() or [0])[-1])
def alive(p):
    try: os.kill(p, 0); return True
    except OSError: return False
def kill(): p = pid(); ok('the app runs', p); os.kill(p, signal.SIGKILL); until('it is gone', lambda: not pid()); time.sleep(.1)
def ends():
    p = pid()
    if p: os.kill(p, signal.SIGTERM); e = time.time() + 15
    while p and pid() and time.time() < e: time.sleep(.1)
    for g in [o['pid'] for o in got('start')]:
        try: os.killpg(g, signal.SIGKILL); print('%s: a program was left behind' % NAME, file=sys.stderr); os._exit(1)
        except OSError: pass
atexit.register(ends)
