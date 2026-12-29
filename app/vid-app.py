#!/usr/bin/env python3
"""Purpose: ViD's app on a person's own computer (docs/specs/LOCAL-APP-SPEC.md): it serves a page to this computer, keeps the projects and the chats, and
passes what the person types or presses to the program they chose, and back what it writes. It adds nothing of its own to either (R0).
Usage: python3 app/vid-app.py [<folder>]   opens the page in the browser, at that project when the folder is one; starts the app where none runs.
       … --window [<folder>]   the same in ViD's own window on a Mac, which it puts into Applications where it is missing; the browser where that fails.
       … --shell   for that window alone (app/mac/main.swift): it runs as its child, and both speak by the pipes between them, a line at a time.
serves: both"""
import calendar, fcntl, getpass, glob, hashlib, hmac, importlib, json, os, pwd, re, secrets, shutil, signal, subprocess, sys, threading, time, urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE); sys.dont_write_bytecode = True
PROGRAMS = {k: importlib.import_module(k) for k in ('claude', 'codex')}   # a further program: its file, and its name here
KEEP = os.path.join(os.environ.get('XDG_CONFIG_HOME') or os.path.expanduser('~/.config'), 'vid', 'app')
VERSION = json.load(open(os.path.join(ROOT, '.claude-plugin', 'plugin.json')))['version']
PLAN, SITTING, SCREENS = '.vid/pages/overview', '.vid/face/sitting.json', ('.vid/design/draft', '.vid/design/work/design', 'design')
TYPES = {'html': 'text/html', 'css': 'text/css', 'js': 'text/javascript', 'svg': 'image/svg+xml', 'png': 'image/png', 'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'webp': 'image/webp', 'gif': 'image/gif', 'woff2': 'font/woff2', 'woff': 'font/woff', 'ttf': 'font/ttf'}
RECONCILE = re.compile(r'reconcile[^\S\n]*(?:\Z|\n|[,:;–—]|[.!?…]+(?=\s|\Z)|-+(?=\s|\Z))', re.I)   # the word to ViD's conversation, also with an answer behind it (R8)
SEEN = re.compile(r'\.(html|svg|png|jpe?g|webp|gif)\Z', re.I)   # a page or a picture, which the chat may open from anywhere in the project (R5)
# what a new terminal window has beside the shell's own: the folder for passing files; git's keys; the letters; on Linux what a browser and a store of passwords are reached by
WINDOW = ('TMPDIR', 'SSH_AUTH_SOCK', 'LANG', 'LC_ALL', 'LC_CTYPE', 'DISPLAY', 'WAYLAND_DISPLAY', 'XDG_RUNTIME_DIR', 'DBUS_SESSION_BUS_ADDRESS')
# what a project can bring that a program would run unasked (section 7, 2)
BRINGS = ('.claude/settings.json', '.claude/settings.local.json', '.claude/skills', '.claude/commands', '.mcp.json', '.codex')
# the patterns of checks/share.sh for keys of a known form, and no others (R18)
B = r'(?:(?<![A-Za-z0-9_])|(?<=\\[bfnrt])|(?<=\\x[0-9A-Fa-f]{2})|(?<=\\u[0-9A-Fa-f]{4})|(?<=%[0-9A-Fa-f]{2})|(?<=\x1b\[[0-9]m)|(?<=\x1b\[[0-9]{2}m))'   # a word's beginning, also after an escape
KEYS = [re.compile(x) for x in (r'-----BEGIN [A-Z ]*PRIVATE KEY(?: BLOCK)?-----[\s\S]*?(?:-----END [A-Z ]*PRIVATE KEY(?: BLOCK)?-----|\Z)', B + r'gh[pousr]_[A-Za-z0-9]{20,}', B + r'github_pat_[A-Za-z0-9_]{20,}', B + r'sk-ant-[\w-]{20,}', B + r'sk-(?:proj-)?[A-Za-z0-9_-]{32,}',
    B + r'[sr]k_(?:live|test)_[A-Za-z0-9]{10,}', B + r'(?:AKIA|ASIA)[0-9A-Z]{16}', B + r'xox[baprs]-[A-Za-z0-9-]{10,}', B + r'AIza[\w-]{35}', B + r'npm_[A-Za-z0-9]{36}', B + r'eyJ[\w-]{10,}\.eyJ[\w-]{10,}\.[\w-]{8,}')]
URL = re.compile(r'(?<=[a-z0-9+.-])(://)[^\s:/@"\'\\<>]*:[^\s@/"\'\\<>]+@')


def masked(x):
    if isinstance(x, dict): return {k: masked(v) for k, v in x.items()}
    if isinstance(x, list): return [masked(v) for v in x]
    if not isinstance(x, str): return x
    for k in KEYS: x = k.sub('••••••••', x)
    return URL.sub(r'\1••••••••@', x)


def read_json(path, other):
    try:
        with open(path, encoding='utf-8') as f: return json.load(f)
    except (OSError, ValueError): return other


def keep_json(name, x):
    p = os.path.join(KEEP, name); t = '%s.%d.%d' % (p, os.getpid(), threading.get_ident())
    with open(os.open(t, os.O_CREAT | os.O_WRONLY | os.O_TRUNC, 0o600), 'w', encoding='utf-8') as f: json.dump(masked(x), f, ensure_ascii=False)
    os.replace(t, p)


BESIDE = []   # folders of the programs the window found, for a PATH that does not name them (LOCAL-APP-INSTALLER-SPEC I6)


def shell_env():
    """The environment of a new terminal window, and nothing of what opened the app (section 6)."""
    base = {k: os.environ[k] for k in ('HOME', 'USER', 'LOGNAME', 'SHELL') + WINDOW if k in os.environ}
    if sys.platform == 'darwin': base['TMPDIR'] = os.confstr(65537) or base.get('TMPDIR', '/tmp')   # the computer's own, _CS_DARWIN_USER_TEMP_DIR: what opened the app may have another
    base.setdefault('HOME', os.path.expanduser('~')); base.setdefault('SHELL', pwd.getpwuid(os.getuid()).pw_shell or '/bin/sh'); base.update(TERM='xterm-256color', PATH='/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin')
    try: o = subprocess.run([base['SHELL'], '-lic', "printf '__vid__\\0'; env -0"], env=base, cwd=base['HOME'], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=20, start_new_session=True).stdout
    except (OSError, subprocess.TimeoutExpired): o = b''
    e = dict(x.split('=', 1) for x in o.split(b'__vid__\0')[-1].decode('utf-8', 'surrogateescape').split('\0') if '=' in x) if b'__vid__\0' in o else base
    for k in ('PWD', 'OLDPWD', 'SHLVL', '_'): e.pop(k, None)
    have = e.get('PATH', '').split(':'); e['PATH'] = ':'.join(have + [d for d in BESIDE if d not in have]); return e


def run(a, env, cwd=None):
    """What a short command prints, or None where it is not there or fails to start."""
    try: return subprocess.run([shutil.which(a[0], path=env.get('PATH')) or a[0]] + a[1:], env=env, cwd=cwd if cwd and os.path.isdir(cwd) else None, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=60, start_new_session=True).stdout.decode('utf-8', 'replace')
    except (OSError, subprocess.TimeoutExpired): return None


def num(v): return [int(x) if x.isdigit() else 0 for x in str(v).split('-')[0].split('.')]


def inside(folder, sub, name):
    """The file a request names, when it lies in folder/sub with every link followed, and folder/sub is no link elsewhere; else None."""
    try: top, r, p = (os.path.realpath(os.path.join(folder, x)) for x in ('', sub, os.path.join(sub, name)))
    except ValueError: return None
    return p if r == os.path.join(top, *sub.split('/')) and p.startswith(r + os.sep) and os.path.isfile(p) else None


def seen(folder, name):
    """A page or a picture anywhere in the project, named by its plain path: no link on the way, not even to another place inside; else None."""
    top = os.path.realpath(folder); p = os.path.join(top, name)
    try: return p if SEEN.search(name) and p.startswith(top + os.sep) and os.path.realpath(p) == p and os.path.isfile(p) else None
    except ValueError: return None


def blank(f):
    """A page that only a script draws, or that shows others in frames: neither works here, so it would stand there empty."""
    if not f.lower().endswith('.html'): return False
    try: t = open(f, encoding='utf-8', errors='replace').read(4000000).lower()
    except OSError: return True
    for a, b in (('<!--', '-->'), ('<script', '</script'), ('<style', '</style'), ('<title', '</title')):   # by cuts, and not by one pattern: a broken page must not hold the app up
        l = t.split(a); t = l[0] + ''.join(x.partition(b)[2] if b == '-->' else x.partition(b)[2].partition('>')[2] for x in l[1:])
    return '<iframe' in t or not re.search(r'<(img|svg)\b', t) and not re.sub(r'<[^<>]*>', '', t).strip()


def up(folder):
    """The folder and those above it, up to the root of its repository; the folder alone where there is none."""
    l, p = [], folder
    while True:
        l.append(p)
        if os.path.exists(os.path.join(p, '.git')): return l, True
        if os.path.dirname(p) == p: return [folder], False
        p = os.path.dirname(p)


def brings(folder):
    """What the folder brings that a program would run unasked: the names, one sum over all that is in them, and file by file a sum over what runs."""
    names, h, own = [], hashlib.sha256(), {}
    for d in up(folder)[0]:
        if d == os.path.realpath(os.path.expanduser('~')): continue   # the person's own settings, which count everywhere
        for n in BRINGS:
            p = os.path.join(d, n)
            if not os.path.lexists(p): continue
            names.append(os.path.relpath(p, folder)); files = [p] if not os.path.isdir(p) else sorted(os.path.join(a, f) for a, _, l in os.walk(p, followlinks=True) for f in l)
            for f in files:
                h.update(f.encode('utf-8', 'surrogateescape') + b'\0')
                try:
                    with open(f, 'rb') as x: t = x.read()
                except OSError: h.update(b'?'); own[os.path.relpath(f, folder)] = '?'; continue
                h.update(hashlib.sha256(t).digest()); r = runs(n, t.decode('utf-8', 'replace'), f.endswith('.json'))
                if r: own[os.path.relpath(f, folder)] = hashlib.sha256(r.encode('utf-8', 'replace')).hexdigest()
    return names, h.hexdigest() if names else '', own


# in a file of settings: what runs by itself, brings such, or lets things run unasked. A number, what the person allowed for themselves (settings.local.json), a plugin turned off is none
RUNS = ('hooks', 'mcpServers', 'env', 'statusLine', 'subagentStatusLine', 'fileSuggestion', 'apiKeyHelper', 'awsAuthRefresh', 'awsCredentialExport', 'gcpAuthRefresh', 'proxyAuthHelper', 'otelHeadersHelper', 'enabledPlugins', 'extraKnownMarketplaces', 'enableAllProjectMcpServers', 'enabledMcpjsonServers', 'sandbox')


def runs(name, t, in_json=False):
    """The part of such a file that is run unasked; '' for none. What cannot be read counts whole."""
    if not name.endswith('.json'): return t if name == '.codex' or (in_json and t) or re.search(r'hooks["\']?\s*:|allowed-tools|!`|```!', t) else ''
    try:
        d = json.loads(t) if t.strip() else {}; p = d.get('permissions') or {}; o = {k: d[k] for k in RUNS if d.get(k)}; mode = [p.get('defaultMode'), p.get('allow') if name.endswith('settings.json') else None]
        if isinstance(o.get('enabledPlugins'), dict) and not any(o['enabledPlugins'].values()): del o['enabledPlugins']
        return json.dumps([o, mode], sort_keys=True) if o or any(mode) else ''
    except (ValueError, AttributeError, RecursionError): return t


def plan(folder, name='data.js'):
    """The plan's data, read as data and never as a script."""
    f = inside(folder, PLAN, name)
    try: m = f and re.match(r'\s*window\.OVERVIEW\w*\s*=\s*([\s\S]*?);?\s*\Z', open(f, encoding='utf-8').read()); return json.loads(m.group(1)) if m else None
    except (OSError, ValueError): return None


def started(pid):
    return (run(['ps', '-o', 'lstart=', '-p', str(pid)], os.environ) or '').strip()


class Chat:
    """One project's chat. Its file holds a line for each change, written before the page sees it; reading the lines again gives the chat back (R11)."""
    def __init__(s, app, project):
        s.app, s.p, s.folder = app, project, project['folder']; s.items, s.vs, s.v, s.lock = [], [], 1, threading.Condition(threading.RLock())
        s.m = {'conv': {}, 'to': 'spec', 'said': 0, 'ended': 0, 'fields': {}, 'held': [], 'last': '', 'pids': [], 'turn': False, 'program': ''}   # kept
        s.talks, s.busy, s.raw, s.open, s.true, s.state, s.note, s.stopping, s.stamp, s.sitting, s.sending = {}, {}, {}, [], {}, None, '', False, 0, '', False; s.steps, s.phase, s.began = [], [], 0
        s.file = os.path.join(KEEP, 'chats', project['id'] + '.jsonl'); s.restore(); s.out = open(os.open(s.file, os.O_CREAT | os.O_APPEND | os.O_WRONLY, 0o600), 'a', encoding='utf-8'); s.recover()

    def restore(s):
        try: lines = open(s.file, encoding='utf-8').read().split('\n')
        except OSError: return
        for l in lines:
            try: o = json.loads(l)
            except ValueError: continue   # the line a crash cut off
            if 'set' in o: s.m.update(o['set']); continue
            while len(s.items) <= o['i']: s.items.append({}); s.vs.append(1)
            if '+' in o: s.items[o['i']]['t'] += o['+']
            else: s.items[o['i']].update(o['is'])

    def recover(s):
        """After a crash: nothing is sent again, nothing that was open is run, and what still runs is ended."""
        for pid, at in s.m['pids']:
            if at and started(pid) == at:
                try: os.killpg(pid, signal.SIGKILL)
                except OSError: pass
        for i, x in enumerate(s.items):
            if x.get('live'): s.change(i, live=False, answer=0, cut='The app was closed here. This is how far the answer had come.')
            if x.get('open'): s.change(i, open=False, done='Closed when the app was closed: nothing was run.')
            if x.get('going'): s.change(i, going=False, note='The app was closed just then: it is not certain that this arrived.')
        held, begun = s.m['held'], [s.m['fields'].pop(k) for k in list(s.m['fields']) if k]; s.back([h['t'] for h in held] + begun); s.set(pids=[], held=[], turn=bool(s.items), how='closed' if s.m.get('how') == 'runs' else s.m.get('how', 'done' if s.items else '')); s.state = s.m.get('state')

    # --- what is written, then shown ---
    def line(s, o): s.out.write(json.dumps(masked(o), ensure_ascii=False) + '\n'); s.out.flush(); s.v += 1; s.lock.notify_all()
    def add(s, k, **f):
        with s.lock: x = masked({'k': k, 't': '', **f}); s.items.append(x); s.vs.append(0); s.line({'i': len(s.items) - 1, 'is': x}); s.vs[-1] = s.v; return len(s.items) - 1
    def change(s, i, **f):
        with s.lock:
            f, old = masked(f), s.items[i].get('t', '')
            if list(f) == ['t'] and f['t'].startswith(old): s.line({'i': i, '+': f['t'][len(old):]})
            else: s.line({'i': i, 'is': f})
            s.items[i].update(f); s.vs[i] = s.v
    def set(s, **f):
        with s.lock: s.m.update(f); s.line({'set': f})   # the file gets it masked; what goes out next is kept true in memory alone
    def thin(s, text): s.add('line', t=text)
    def back(s, texts, of=''):
        """A text that did not go out stands in the field again, before what is there. The page gets it with a number, and with the request it was begun for."""
        texts = [t for t in texts if t]
        with s.lock:
            if texts: s.m['n'] = s.m.get('n', 0) + 1; s.set(fields={**s.m['fields'], '': '\n'.join(texts + ([s.m['fields']['']] if s.m['fields'].get('') else []))}, n=s.m['n'], came=s.m.get('came', [])[-19:] + [[s.m['n'], '\n'.join(texts), of]])

    def view(s, after, wait):
        s.look()
        with s.lock:
            if s.v <= after: s.lock.wait(wait)
            o, now = s.open[0] if s.open else None, time.time(); A = PROGRAMS[s.m['program'] or s.app.conf['spec']]
            b, silent = s.runs()
            return {'v': s.v, 'items': [[i, x] for i, x in enumerate(s.items) if s.vs[i] > after], 'open': o, 'more': max(0, len(s.open) - 1), 'turn': bool(o is not None or (s.m['turn'] and not s.busy)), 'ended': s.m['ended'], 'guard': 'r%s' % o if o is not None else s.sitting,
                'busy': b and {'step': s.step(b), 'for': int(now - b['since']), 'silent': silent}, 'now': s.now(), 'steps': s.steps, 'phase': s.phase, 'held': masked([h['t'] for h in s.m['held']]), 'heldn': [h.get('n') for h in s.m['held']], 'fields': s.m['fields'], 'n': s.m.get('n', 0), 'came': s.m.get('came', []), 'to': s.m['to'], 'state': s.state, 'note': s.note, 'stamp': s.stamp,
                'program': A.NAME, 'resume': A.RESUME % (s.m['conv'].get(s.m['to']) or '…'), 'folder': s.folder, 'loud': s.app.loud(s.app.conf['spec'])}

    def look(s):
        """The time of one file, and nothing else of the project (R6)."""
        try: t = os.stat(os.path.join(s.folder, PLAN, 'stamp.js')).st_mtime_ns
        except OSError: t = 0
        with s.lock:
            if str(t) != str(s.stamp): s.stamp = str(t); s.phase = phase(plan(s.folder) or {})[1]; s.v += 1; s.lock.notify_all()

    # --- what is happening, for the box, the list and the plan's page (APP-WORKING-SPEC W2 to W5) ---
    def runs(s): b = max(s.busy.values(), key=lambda x: x['heard'], default=None); return b, bool(b and not s.open and time.time() - b['heard'] > SILENT)
    def helps(s): return sum(getattr(t, 'helps', 0) for t in s.talks.values())
    def step(s, b):
        if b['step']: return b['step']
        w, n = list(b['on'].values())[-1] if b['on'] else ('', True), getattr(b['talk'], 'helps', 0)
        return w[0] if not w[1] else 'Writing to you' if b['writes'] else 'A helper is at work' if n == 1 else '%d helpers are at work' % n if n else w[0] or 'Thinking'

    def now(s):
        """How things stand, the first that holds. is: work, you or still, for the plan's page; mark: go and rest are the bars, else the sign itself."""
        A = PROGRAMS[s.m['program'] or s.app.conf['spec']]; k, how, (b, silent), n = (s.state or {}).get('k'), s.m.get('how'), s.runs(), s.helps(); run = bool(b or s.sending); back = 'What waited to go out was not sent: it is back in the field.' if s.m.get('unsent') else ''
        def r(is_, mark, title, words, more='', short=''): return {'is': is_, 'mark': mark, 'title': title, 'words': words, 'more': more, 'short': short or title, 'since': s.began if title == WORKS else 0, 'stop': (run or bool(n)) and not s.stopping}
        you = lambda words, more='': r('you', '▸', 'Your turn', words, more)
        if s.open: return you('Answer the question above.' if s.items[s.open[0]]['ask'] == 'question' else 'Allow what stands above, or not.')
        if s.stopping: return r('work', 'rest', 'Stopping', 'One moment.')
        if silent: return r('work', 'rest', WORKS, 'Nothing heard from it for %d min.' % max(1, (time.time() - b['heard']) // 60), 'It may still be at work, or it hangs. Wait, or stop it and write to it again.')
        if s.sending and not b: return r('work', 'go', WORKS, 'Starting ' + A.NAME)
        if b: return r('work', 'go', WORKS, s.step(b))
        if k == 'limit': u = s.state['until']; return r('still', '‖', 'Your usage limit is reached', time.strftime('It can go on from %A, %H:%M.', time.localtime(u)) if u else 'The program does not say until when.', 'Send your message again then. Nothing starts by itself. ' + back, 'Usage limit reached')
        if k in ('failed', 'gone') or not k and how in ('failed', 'gone'): return r('still', '!', 'Something went wrong', 'The chat says what, just above.', back)
        if k == 'brings': return you('Look at what this folder brings.')
        if k and k != 'old': return r('still', '!', 'ViD can’t work yet', 'The chat says what to do.')
        press = next((x.get('press') for x in reversed(s.items) if x['k'] == 'vid'), None)
        if how == 'done' and s.m.get('unsent') and (press or s.sitting): return you('ViD asks first: your message is in the field.', 'Your message waited until ViD had answered. ViD now %s, so the message was not sent: it would have been taken for the answer. It stands in the field. Answer first and send it afterwards, or send it now if it is your answer.' % ('asks for your approval' if press else 'waits for your answer to its questions'))
        if how == 'done' and (press or s.sitting): return you('Approve above, or write a change.' if press else 'ViD waits for your answer.')
        if n: return r('work', 'go', WORKS, 'A helper goes on without you.' if n == 1 else '%d helpers go on without you.' % n, ('ViD writes again by itself when they are done. You can write now too.' if A.AGAIN else 'When they are done it is your turn: ViD does not write again by itself here. You can write now too.'))
        if how == 'stopped': return r('still', '■', 'Stopped', time.strftime('At %H:%M. Your next message goes on.', time.localtime(s.m.get('at', 0))), back)
        if how == 'closed': return r('still', '■', 'Stopped', 'ViD was closed. Your next message goes on.', back)
        return you(ANSWERED) if how == 'done' and s.m['turn'] else r('still', '○', 'Ready', 'Write to ViD to go on.')

    def ended(s, how):
        """How the last answer ended, and when, for after a restart too."""
        s.stopping = False; s.set(how=how, at=time.time(), state=s.state if (s.state or {}).get('k') in ('limit', 'failed', 'gone') else None)

    def said(s, f):
        """A step in plain words: never a path, a command or an inner name."""
        act, w = f.get('act', 'read'), f.get('words') or ''
        if w and f.get('free') and not s.fit(w): w = f.get('else') or 'Running a command'
        if f.get('files'): l = [s.whose(p, act) for p in f['files']]; w = l[0] if len(set(l)) == 1 else '%s %d files' % ('Writing' if act == 'write' else 'Reading', len(l))
        return masked(w)[:200]
    def named(s, p): return any(p in x['t'] for x in s.items if x['k'] == 'me')
    def whose(s, p, act):
        r = os.path.realpath(os.path.join(s.folder, os.path.expanduser(p))); at = os.path.relpath(r, os.path.realpath(s.folder)).split(os.sep); v, n, own = 'Writing ' if act == 'write' else 'Reading ', os.path.basename(p), at[0] != '..'
        if own and (at[0] == 'design' or at[:2] == ['.vid', 'design']): return 'Drawing' if act == 'write' else 'Looking at the drawings'
        if own and at[0] != 'checks' and not any(x[0] == '.' for x in at) or not own and (s.named(p) or s.named(r)): return v + n
        if re.search(r'\.(png|jpe?g|webp|gif|svg)\Z', n, re.I): return 'Looking at a picture'
        if own: return v + 'the project’s records'
        return 'Reading its instructions' if act != 'write' and (re.search(r'/plugins/cache/(?:[^/]+/)*vid/|/skills/vid-', r) or any(x and r.startswith(os.path.realpath(x) + os.sep) for x in [ROOT] + [k.get('path') for k in s.app.known.values()])) else v + 'a file'
    def fit(s, w):
        """Whether a sentence of the program's names nothing that is not the person's."""
        if re.search(r'(?<!\d)/\S|\S/(?!\d)|`|mcp__|\b(?:%s)\b' % '|'.join(INNER), w): return False
        for f in os.listdir(s.folder) if os.path.isdir(s.folder) else []: w = w.replace(f, '') if '.' in f[1:] and f[0] != '.' else w
        return all(s.named(n) for n in re.findall(r'(?<![\w.-])[\w.-]*\w\.(?:md|sh|js|mjs|ts|css|html|json|jsonl|py|txt|ya?ml|toml|awk|swift)\b', w))

    # --- the person's messages (R8, R10) ---
    def say(s, text, to='', n=None):
        """One message or one answer. What it answers is named; where that is no longer open nothing is taken."""
        with s.lock:
            if not text.strip(): return {}
            if to: return s.reply(to, text)
            if s.open or (n is not None and n != s.m['ended']): return {'no': 'Something new has come in. Read it first; your text is still in the field.'}
            s.m['fields'].pop('', None)
            if s.busy or s.sending: n = s.m.get('hn', 0) + 1; s.set(held=s.m['held'] + [{'t': text, 'to': s.m['to'], 'n': n}], hn=n, fields=s.m['fields']); return {}
            return s.go(text)

    def go(s, text, way=''):
        """way: the conversation it was written to, when that is not the one of the last message."""
        A, word = PROGRAMS[s.app.conf['spec']], text.strip(); draw = A.VERB + 'vid:vid-design draw'
        if s.m['program'] not in ('', s.app.conf['spec']):
            for t in s.talks.values(): threading.Thread(target=t.close, daemon=True).start()
            s.talks = {}; way = ''; s.set(conv={}, to='spec'); s.anew(A)
        to = 'design' if word in (draw, 'redraw') else 'spec' if RECONCILE.match(word) else way or s.m['to']
        if word == 'redraw' and not s.m['conv'].get('design'): s.back([text]); s.thin('There is no design conversation here. Type `%s`' % draw); return {}
        if to != s.m['to']: s.thin('The design round' if to == 'design' else 'Back to ViD')
        for i, x in enumerate(s.items):
            if x.get('press'): s.unbutton(i)
        i = s.add('me', t=text, going=True); s.set(program=s.app.conf['spec'], to=to, said=time.time(), turn=False, fields=s.m['fields'], how='runs', state=None, unsent=False); s.steps, s.began = [], time.time(); s.state, s.sitting, s.stopping, s.sending = None, '', False, True
        threading.Thread(target=s.send, args=(i, text, to), daemon=True).start(); return {}

    def unbutton(s, i): s.change(i, press=None, rest=s.items[i]['press']['rest'])   # what was listed with it stays (R13)
    def anew(s, A): s.thin('A new conversation with %s. ViD goes on from the project’s files. If the start was not finished, type `%svid:vid-init`.' % (A.NAME, A.VERB))

    def send(s, i, text, to):
        A, why = PROGRAMS[s.m['program']], None
        t = s.talks.get(to); why = (None if t and t.p else s.brought()) or s.app.ill(s.m['program'], s.folder)
        if not why and not s.stopping:
            may = dict(s.app.conf['may'].get(s.m['program'], {}))
            if t and t.given != may: t.close(); t = None
            if not t: t = s.talks[to] = A.Talk(s.folder, s.m['conv'].get(to), may, s.app.env, KEEP, lambda e, /, **f: s.on(to, t, e, f)); t.given, t.told = may, None
            with s.lock:
                n = -1 if s.stopping else t.stops; t.at, t.me, t.words = i, i, text; s.busy[to] = doing(t, 'Starting ' + A.NAME)
            if n < 0: return s.on(to, t, 'end', {'how': 'stopped'})
            try: t.send(text, n)
            except OSError as e: s.on(to, t, 'end', {'how': 'gone', 'why': str(e)})
            s.pids()
        else:
            with s.lock: s.change(i, going=False, note='Not sent: it is back in the field.'); s.sending = False; s.state = why; s.unhold(); s.back([text]); s.set(turn=True); s.ended('stopped' if s.stopping else '')

    def brought(s): l, new, own = s.app.untold(s.p); return {'k': 'brings', 'names': l, 'new': new, 'own': own} if l else None
    def opened(s):
        """Looked at when the project opens: what the folder brings, and whether the program can work."""
        A = s.app.conf['spec']; w = s.brought() or s.app.ill(A, s.folder, True) or s.app.old(A)
        with s.lock:
            if not s.busy and not s.sending and (w or (s.state or {}).get('k') not in ('limit', 'failed', 'gone')): s.state = w; s.v += 1; s.lock.notify_all()

    def pids(s):
        with s.lock: l = [t.p.pid for t in s.talks.values() if t.p]
        l = [[p, started(p)] for p in l]
        with s.lock:
            if l != s.m['pids']: s.set(pids=l)

    def unhold(s):
        with s.lock: s.back([h['t'] for h in s.m['held']]); s.m['held'] and s.set(held=[], unsent=True)

    def reply(s, to, text):
        """The answer to the one question or permission that stands on the page."""
        i = s.open[0] if s.open else None
        if to != 'r%s' % i: return {'no': 'What this was to answer is no longer open. Your text is still in the field.'}
        x, how = s.items[i], 'reply'
        if x['ask'] == 'permission':
            w = re.sub(r'\s*[.!]*\s*$', '', text.strip()).lower(); how = 'yes' if w == 'yes' else 'always' if w == 'always' and x['always'] else 'no' if re.match(r'no(?!\w)', text.strip(), re.I) else ''
            if not how: return {'no': 'Nothing is run yet. Here “yes”%s or “no” counts, alone. To say something else, write “no” and your words after it, or press Stop.' % (', “always”' if x['always'] else '')}
        s.add('me', t=text); s.m['fields'].pop(to, None); s.set(said=time.time(), fields=s.m['fields']); return s.settle(i, how, text)

    def settle(s, i, how, words):
        t, id = s.true.pop(i); s.open.remove(i)
        for b in s.busy.values(): b['heard'] = time.time()   # a sign of life of the person's
        s.change(i, open=False, done={'yes': 'Allowed once', 'always': 'Always allowed in this chat', 'no': 'Not allowed', 'reply': 'Answered'}[how]); s.fold(i)
        told = t.told = {'i': i, 'words': words, 'out': False}
        def give():
            if t.answer(id, how, words): told['out'] = True   # a sign of life counts from here on: what came before may be older than the answer
            else: s.unsaid(t, told)
        threading.Thread(target=give, daemon=True).start(); return {}

    def unsaid(s, t, told):
        """An answer that did not arrive, or after which the program gave no sign any more: its words are not lost."""
        with s.lock:
            if not told or told.get('over'): return
            i, words, told['over'] = told['i'], told['words'], True; s.change(i, done='It is not certain that this reached the program.')
            if words and words != 'No': s.back([words])

    def fold(s, i):
        """A text begun for something that is over goes back into the field."""
        t = s.m['fields'].pop('r%s' % i, '')
        if t: s.back([t], 'r%s' % i)

    def press(s, i, what):
        with s.lock:
            x = s.items[i] if isinstance(i, int) and 0 <= i < len(s.items) else {}
            if what in ('yes', 'always', 'no'):
                if not s.open or s.open[0] != i or x.get('ask') != 'permission' or (what == 'always' and not x['always']): return {'no': 'That is no longer open. Nothing was done.'}
                return s.settle(i, what, 'No' if what == 'no' else '')
            p = x.get('press')
            if what != 'approve' or not p or s.busy or s.sending or s.open: return {'no': 'That is no longer open. Nothing was sent.'}
        now = s.approval(x['t'], x['of']) if s.app.conf['spec'] == s.m['program'] else None   # it is for the program that showed it
        with s.lock:
            if not now or now['of'] != p['of'] or now['send'] != p['send'] or masked(now['rest']) != p['rest'] or s.busy or s.sending: s.items[i].get('press') and s.unbutton(i); return {'no': 'This has changed since it was shown. Nothing was sent: ask ViD to show it again.'}
            return s.go(p['send'], x['of'])

    def stop(s):
        with s.lock:
            talks = [t for r, t in s.talks.items() if r in s.busy or getattr(t, 'helps', 0) or any(a is t for a, _ in s.true.values())]; s.stopping = bool(talks or s.sending); s.unhold(); s.shut('Stopped: nothing was run.'); s.v += 1; s.lock.notify_all()
        for t in talks: threading.Thread(target=t.stop, daemon=True).start()
        return {}

    def shut(s, why, t=None):
        for i in [i for i in s.open if t is None or s.true[i][0] is t]: s.true.pop(i); s.open.remove(i); s.change(i, open=False, done=why); s.fold(i)

    # --- what the program tells (R16) ---
    def on(s, to, t, kind, f):
        with s.lock:
            if s.talks.get(to) is not t: return
            b, A = s.busy.get(to), PROGRAMS[s.m['program']]
            if b: b['heard'] = time.time()
            if kind != 'end' and f.get('kind') != 'withdrawn' and t.told and t.told['out']: t.told = None
            if kind == 'step' and 'helpers' in f: t.helps = f['helpers']; s.v += 1; s.lock.notify_all(); return   # helpers begin no answer
            if kind == 'step' and f.get('over'):
                if b and b['on'].pop(f['id'], None): s.v += 1; s.lock.notify_all()
                return
            if kind == 'step' and not f.get('id') or kind == 'step' and f.get('helper') and not b: return   # a sign of life
            if kind in ('conversation', 'piece', 'step') and not b: b = s.busy[to] = doing(t); s.set(turn=False, how='runs', state=None); s.state, s.began = None, time.time()
            if b and not f.get('helper'): b['step'], b['writes'] = '', kind == 'piece'
            if kind == 'conversation':
                if f['name'] != s.m['conv'].get(to): s.set(conv={**s.m['conv'], to: f['name']})
                s.note = '%s works with an API key here, not with your subscription.' % A.NAME if f.get('key') else s.note; s.arrived(t); s.v += 1; s.lock.notify_all()
            elif kind == 'step':
                w, l = s.said(f), s.steps
                if f.get('helper'): w += ' (a helper)'
                else: b['on'][f['id']] = (w, bool(f.get('with')))
                if l and l[-1][1] == w: l[-1][2] += 1
                else: s.steps = l[-49:] + [[time.time(), w, 1]]
                s.v += 1; s.lock.notify_all()
            elif kind in ('piece', 'text'):
                k = (to, f['id']); r = s.raw.get(k) or s.raw.setdefault(k, {'i': s.add('vid', live=True, of=to), 't': ''})
                r['t'] = f['text'] if kind == 'text' else r['t'] + f['text']; m = masked(r['t'])
                if kind == 'text': s.change(r['i'], t=m, live=False); s.raw.pop(k)
                else:
                    m = masked(r['t'][:max(r['t'].rfind(c) for c in ' \n\t') + 1])   # the last word waits: it may be the beginning of a key
                    if m != s.items[r['i']]['t']: s.change(r['i'], t=m)
            elif kind == 'request': s.asked(t, f)
            elif kind == 'limit': t.limit = f.get('until') or 1
        if kind == 'end': s.end(to, t, f)

    def arrived(s, t):
        if getattr(t, 'at', None) is not None: s.change(t.at, going=False); t.at = None; s.sending = False

    def asked(s, t, f):
        old = next((i for i, (a, id) in s.true.items() if a is t and id == f['id']), None)
        if f['kind'] == 'withdrawn':
            if old is not None: s.true.pop(old); s.open.remove(old); s.change(old, open=False, done='No longer asked: nothing was run.'); s.fold(old)
            return
        A = PROGRAMS[s.m['program']]
        if f['kind'] == 'refused': s.add('line', t='%s asked for something that was refused. %s' % (A.NAME, f['why'])); return
        x = {k: f[k] for k in ('may', 'why', 'text', 'always', 'note', 'questions') if k in f}; hid = masked(x) != x
        i = s.add('ask', ask=f['kind'], who=A.NAME, often=A.OFTEN, hid=hid, open=True, **x); s.open.append(i); s.true[i] = (t, f['id'])

    def end(s, to, t, f):
        last = next((x for x in reversed(range(len(s.items))) if s.items[x]['k'] == 'vid' and s.items[x].get('of') == to), None)
        how = 'stopped' if s.stopping or f['how'] == 'stopped' else f['how']
        with s.lock:
            t.helps = 0 if how in ('stopped', 'gone') else getattr(t, 'helps', 0)
            if to not in s.busy:
                if s.stopping: s.thin('Stopped'); s.set(turn=True); s.ended('stopped')
                elif f.get('idle'): s.shut('Over: nothing was run.', t); s.unsaid(t, t.told); s.state = {'k': 'gone', 'why': masked(f.get('why') or ''), 'program': PROGRAMS[s.m['program']].NAME}; s.ended('gone')
                return
            for k in [k for k in s.raw if k[0] == to]: r = s.raw.pop(k); s.change(r['i'], t=masked(r['t']), live=False, stopped=how == 'stopped', cut='' if how in ('done', 'stopped') else 'The answer broke off here.')
        ok = s.approval(s.items[last]['t'], to) if how == 'done' and last is not None else None
        why = None if how in ('done', 'stopped') else s.app.ill(s.m['program'], s.folder, True); A = PROGRAMS[s.m['program']]; waits = s.waiting() if how == 'done' else ''
        with s.lock:
            at, t.at = getattr(t, 'at', None), None
            if how != 'done' or waits or s.open: s.unhold()
            if at is not None and how != 'done':   # it ended before the message had arrived
                stopped = how == 'stopped'; s.change(at, going=False, note='Stopped before it was certain that this arrived.' if stopped else 'Not sent: it is back in the field.')
                if not stopped: s.back([t.words])
            if how in ('failed', 'gone'): s.unsaid(t, t.told)
            s.sending = False; how == 'done' or s.shut('Over: nothing was run.', t); s.busy.pop(to, None); s.set(ended=s.m['ended'] + 1, turn=True)
            new = last is not None and s.items[last].get('answer') is None
            if how != 'done' and at is None and getattr(t, 'limit', None) and not new and getattr(t, 'me', None) is not None: s.change(t.me, note='Not answered: it is back in the field.'); s.back([t.words])
            if how == 'stopped' and at is None and not (new and s.items[last].get('stopped')): s.change(last, stopped=True) if new else s.thin('Stopped')   # also when it was stopped between two texts
            if new: s.change(last, answer=s.m['ended'], **({'press': ok} if ok else {}))
            if f.get('lost'): s.talks.pop(to, None); s.set(conv={k: v for k, v in s.m['conv'].items() if k != to}); s.anew(A)
            elif why: s.state = why
            elif how in ('failed', 'gone'): u = getattr(t, 'limit', None); s.state = {'k': 'limit', 'until': u if isinstance(u, (int, float)) and u > 1 else 0} if u else {'k': how, 'why': masked(f.get('why') or '')}
            if s.state: s.state['program'] = A.NAME
            t.limit = t.me = None; s.sitting = 's%s' % s.m['ended'] if waits else ''; s.busy or s.ended(how)
            if how == 'done' and not s.busy and s.m['held']: h = s.m['held']; s.go(h[0]['t'], h[0].get('to', '')); s.set(held=h[1:])   # in this order a crash between the two shows it twice, and never loses it
        s.pids()

    # --- an approval's button (R13) ---
    def waiting(s):
        """The sitting that waits, by ViD's own script, which only reads."""
        if not os.path.isfile(os.path.join(s.folder, SITTING)): return ''
        return (run(['sh', os.path.join(ROOT, 'checks', 'face.sh'), 'waiting'], s.app.env, s.folder) or '').split('\t')[0]

    def approval(s, message, to):
        d, A = read_json(os.path.join(s.folder, SITTING), None), PROGRAMS[s.m['program'] or s.app.conf['spec']]
        try:
            if not d or d['state'] != 'waiting' or d['session'] != s.m['conv'].get(to) or s.waiting() != d['sitting']: return None
            if int(s.m['said']) > calendar.timegm(time.strptime(d['written'], '%Y-%m-%dT%H:%M:%SZ')): return None
            if A.PAGELINKS and not os.path.exists(os.path.join(s.folder, '.vid', 'pagelinks')): return None
            points = [(c, i) for c in d['sections'] if not (c['empty'] and c['source'] == 'vid') for i in c['items']]
            if d['sitting'] == 'product':
                if len(points) != 1 or 'Yes' not in points[0][1]['choices']: return None
                name, send = 'Yes: ' + d['title'], points[0][1]['text'] + ' Yes'
            else:
                if not d['closing'].startswith('I approve') or not all(as_shown(d, c, i) for c, i in points): return None
                w = re.sub(r'[\s.]+\Z', '', re.match(r'I approve [^.]*\.?', d['closing']).group(0)); name, send = 'Approve' + w[len('I approve'):], d['closing']
        except (KeyError, TypeError, ValueError, AttributeError): return None
        picks = lambda i: i['preset'].startswith('choose:')   # a press approves this choice: it is always listed, since the message may name it in another sense
        flat = lambda x: re.sub(r'[\s*_`]+', ' ', x).strip(); m = flat(message)
        rest = [[i['text'] + (': ' + i['value'] if i['value'] else ''), i['detail'], i['recommend'] if picks(i) or i['presetBy'] == 'vid' else ''] for c, i in points if picks(i) or flat(i['text']) not in m or flat(i['value']) not in m]
        return {'name': name, 'send': send, 'rest': rest, 'of': [d['sitting'], d['written'], hashlib.sha256(json.dumps(d, sort_keys=True).encode()).hexdigest()]}


WORKS, ANSWERED = 'ViD is working', 'ViD has answered and waits for you.'
INNER = [k for A in PROGRAMS.values() for k in getattr(A, 'KINDS', {}) if re.search(r'[a-z][A-Z]', k)] + ['Bash', 'Grep', 'Glob', 'Subagent\\w+', 'NotebookEdit', 'MultiEdit']   # names of tools, which a sentence may hold
SILENT = float(os.environ.get('VID_APP_SILENT', 600))   # seconds without a word before the page says so; the variable is there for the cases


def doing(talk, step=''): return {'since': time.time(), 'heard': time.time(), 'step': step, 'on': {}, 'writes': False, 'talk': talk}


def phase(d):
    """Where the spec stands, in words for the list, and as [the phase, of how many] for the page."""
    ph = next((x for x in d.get('parts', []) if x.get('kind') == 'spec'), {}).get('phases') or []; n = next((n for n, x in enumerate(ph) if x != 'done'), len(ph))
    return ('', []) if not ph else ('Spec approved', []) if n == len(ph) else ('Spec, phase %d of %d' % (n + 1, len(ph)), [n + 1, len(ph)])


def as_shown(d, c, i):
    """Whether ViD's own page would take this point untouched, and its starting answer leaves the text as it is shown."""
    if not c['acts']: return True
    if i['alone'] or i['norecommend']: return False
    id, _, rest = i['preset'].partition(':'); a = next((a for a in c['acts'] if a['id'] == id), None)
    if not a: return c['kind'] == 'decided'
    if d['sitting'] == 'architecture' and id == 'choose': return bool(rest) and rest == i['recommend']
    return not a['words'] and a['label'] in ('Accept', 'Fine', 'Agree', 'Keep it', 'Keep apart')


class App:
    tell = None   # in ViD's own window: a line to it (LOCAL-APP-INSTALLER-SPEC I2)
    out, asked = '', 0   # a newer ViD that is out and has to be taken by hand, and when that was looked at
    def __init__(s):
        for d in (KEEP, os.path.join(KEEP, 'chats')): os.makedirs(d, mode=0o700, exist_ok=True); os.chmod(d, 0o700)
        for f in glob.glob(os.path.join(KEEP, 'ask-*.json')): os.unlink(f)
        s.env, s.key, s.codes, s.lock = shell_env(), secrets.token_urlsafe(32), {}, threading.RLock(); s.projects = read_json(os.path.join(KEEP, 'projects.json'), []); s.conf = {'spec': '', 'delivery': '', 'may': {}, **read_json(os.path.join(KEEP, 'settings.json'), {})}
        s.known, s.chats, s.files = {}, {}, {}; s.first = threading.Thread(target=s.begin, daemon=True); s.first.start()

    def begin(s):
        s.check()
        for k in ('spec', 'delivery'):
            if s.conf[k] not in PROGRAMS: s.conf[k] = next((p for p in PROGRAMS if s.known[p]['here']), next(iter(PROGRAMS)))

    def look(s):
        """Once a day in ViD's own window, on the person's yes to ViD's own question alone: whether a newer one is out for a program in which ViD does not update itself (LOCAL-APP-INSTALLER-SPEC I8)."""
        if not s.tell or time.time() - s.asked < 86400: return
        try: yes = open(os.path.join(os.path.dirname(KEEP), 'update', 'answer'), encoding='utf-8').read().split('\t')[0] == 'on'
        except OSError: yes = False
        if yes: s.asked = time.time(); s.out = next((v for A in PROGRAMS.values() if hasattr(A, 'late') for v in [A.late({**s.env, 'XDG_CONFIG_HOME': os.path.dirname(os.path.dirname(KEEP))}, ROOT, run)] if v), '')

    # --- the programs (R17) ---
    def check(s, only=None, folder=None):
        l = [threading.Thread(target=lambda k=k: s.known.__setitem__(k, PROGRAMS[k].check(s.env, folder, run))) for k in PROGRAMS if only in (None, k)]
        for t in l: t.start()
        for t in l: t.join()

    def ill(s, program, folder, fresh=False):
        """Why this program can't work now, or None. What was found amiss is looked at again each time."""
        def why():
            k = s.known[program]
            return None if k['here'] and k['signed'] is not False and k['plugin'] else {'k': 'missing' if not k['here'] else 'signin' if k['signed'] is False else 'plugin'}
        s.first.join(); w = why()
        if w or fresh: s.env = shell_env() if w and w['k'] == 'missing' else s.env; s.check(program, folder); w = why()
        A = PROGRAMS[program]
        return w and {**w, 'program': A.NAME, 'site': A.SITE, 'type': A.SIGNIN if w['k'] == 'signin' else '\n'.join(A.PLUGIN) if w['k'] == 'plugin' else ''}

    def old(s, program):
        k, A = s.known[program], PROGRAMS[program]; return {'k': 'old', 'program': A.NAME, 'type': '\n'.join(A.RENEW)} if k.get('plugin') and k['plugin'] != '?' and num(k['plugin']) < num(VERSION) else None
    def loud(s, program):
        """The name of a setting that has the maker's own warning, while it is on."""
        m = s.conf['may'].get(program, {}); return next((o[1] for f in PROGRAMS[program].MAY if 'if' not in f or m.get(f['if']['key']) == f['if']['is'] for o in f['options'] if o[3] and m.get(f['key']) == o[0]), '')
    def newer(s): return next((k['path'] for k in s.known.values() if k.get('path') and num(k['plugin']) > num(VERSION) and os.path.isfile(os.path.join(k['path'], 'app', 'vid-app.py'))), None)

    # --- the projects (R2, R3) ---
    def find(s, id): return next((p for p in s.projects if p['id'] == id), None)
    def chat(s, id):
        with s.lock:
            p = s.find(id)
            if not p: return None
            if id not in s.chats: s.chats[id] = Chat(s, p); s.files.setdefault(secrets.token_urlsafe(24), id)
            return s.chats[id]
    def put(s, folder, words='', runs=None):
        folder = os.path.realpath(folder); id = hashlib.sha256(folder.encode('utf-8', 'surrogateescape')).hexdigest()[:16]
        with s.lock:
            p = s.find(id) or {'id': id, 'folder': folder, 'words': words, 'runs': runs}; p['opened'] = time.time(); s.projects = [p] + [x for x in s.projects if x['id'] != id]; keep_json('projects.json', s.projects); return p
    def untold(s, p):
        """What the person has to be told of before anything starts here: at the first opening of a folder all it brings, later only what runs by itself and is new."""
        names, sum, own = brings(p['folder']); old = p.get('runs')
        if old is None and names and sum != p.get('sum'): return names, False, own
        if old is None: s.told(p, own); return [], False, own
        return [n for n in own if old.get(n) != own[n]], True, own
    def told(s, p, own):
        with s.lock: p['runs'] = own; keep_json('projects.json', s.projects)
    empty = False
    def is_project(s, f):
        """Also a new project's own folder, before anything stands in it. An empty folder is none, which is noted, so that the page can say so."""
        ls = lambda *d: [x for x in os.listdir(os.path.join(f, *d)) if x != '.DS_Store']
        try: l = ls(); v = '.vid' in l and ls('.vid')
        except OSError: return False
        yes = bool(v) or os.path.isfile(os.path.join(f, 'PRD.md')) or any(p['folder'] == os.path.realpath(f) for p in s.projects); s.empty = not yes and not [x for x in l if x != '.vid']; return yes

    def listed(s):
        l = []
        for p in s.projects:
            d = plan(p['folder']) or {}; c = s.chat(p['id']); w = phase(d)[0]
            with c.lock: n = c.now()
            quiet = n['is'] == 'still' and n['mark'] == '○' or w == 'Spec approved' and n['words'] == ANSWERED   # nothing asks for anything
            l.append({'id': p['id'], 'name': (d.get('product') or {}).get('name') or '', 'line': (d.get('product') or {}).get('line') or '', 'words': p.get('words') or os.path.basename(p['folder']), 'base': os.path.basename(p['folder']), 'phase': w, 'now': None if quiet else {k: n[k] for k in ('is', 'mark', 'short')}, 'opened': p['opened'], 'gone': not os.path.isdir(p['folder'])})
        return l

    def new(s, words):
        words = words.strip(); home = os.path.join(s.env.get('HOME') or os.path.expanduser('~'), 'ViD')
        if not words: return {'no': 'Write what you want to make.'}
        why = s.ill(s.conf['spec'], None)
        if why: return {'no': '', 'state': why}
        if up(home if os.path.isdir(home) else os.path.dirname(home))[1]: return {'no': 'This project can’t be started here: your home folder lies inside a git repository, and ViD would write into that one. Start it in a terminal, in an empty folder elsewhere, and open it here afterwards.'}
        short = ''
        for w in re.sub(r'[^\w\s-]', '', re.split(r'[.!?\n]', words)[0]).split():
            if len(short + ' ' + w) > 30 and short: break
            short = (short + ' ' + w).strip()[:60]
        os.makedirs(home, exist_ok=True); n, name = 1, short.strip(' -') or 'My project'
        while True:
            f = os.path.join(home, name if n == 1 else '%s %d' % (name, n))
            try: os.mkdir(f); break
            except FileExistsError: n += 1
        p = s.put(f, words, {}); s.chat(p['id']).say(PROGRAMS[s.conf['spec']].VERB + 'vid:vid-init ' + words); return {'id': p['id']}

    def pick(s):
        """The computer's own window for choosing a folder."""
        if sys.platform == 'darwin': a = ['osascript', '-e', 'POSIX path of (choose folder with prompt "The folder of the project")']
        else: a = next(([x] + l for x, l in (('zenity', ['--file-selection', '--directory']), ('kdialog', ['--getexistingdirectory'])) if shutil.which(x, path=s.env.get('PATH'))), None)
        if not a: return {'no': 'This computer has no window for that. Type %svid:vid-app in a terminal, in that project’s folder.' % PROGRAMS[s.conf['spec']].VERB}
        try: f = subprocess.run([shutil.which(a[0], path=s.env.get('PATH')) or a[0]] + a[1:], env=s.env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=600).stdout.decode().strip()
        except (OSError, subprocess.TimeoutExpired): f = ''
        return s.add(f) if f else {'no': ''}
    def add(s, f):
        if s.is_project(f): return {'id': s.put(f)['id']}
        return {'no': 'That folder is empty, so there is no project in it to open.' if s.empty else 'There is no project of ViD’s in that folder: it has neither a plan nor ViD’s own files.', 'new': True}

    def set(s, k, v):
        with s.lock:
            if k in ('spec', 'delivery') and v in list(PROGRAMS) and s.known[v]['here']: s.conf[k] = v
            else:
                p, _, f = k.partition('.'); g = next((x for x in PROGRAMS[p].MAY if x['key'] == f), None) if p in PROGRAMS else None
                if not g or v not in [o[0] for o in g['options']]: return {'no': 'There is no such setting.'}
                m = s.conf['may'].setdefault(p, {}); m[f] = v
                if m.get('own') == 'yes':
                    for x in PROGRAMS[p].MAY: m.setdefault(x['key'], x['options'][0][0])
            keep_json('settings.json', s.conf)
        for c in list(s.chats.values()):
            with c.lock: c.v += 1; c.lock.notify_all()
        return {}

    # --- opening, and the end ---
    def show(s, folder=''):
        """The app opens the browser itself, with a code that works once; whoever asked gets nothing back."""
        code = secrets.token_urlsafe(24); s.codes = {k: v for k, v in s.codes.items() if v[0] > time.time() - 120}; s.codes[code] = (time.time(), s.put(folder)['id'] if folder and s.is_project(folder) else 'empty' if folder and s.empty else ''); url = 'http://127.0.0.1:%d/#%s' % (s.port, code)
        if s.tell: return s.tell('open ' + url)
        o = next((x for x in (['open'] if sys.platform == 'darwin' else ['wslview', 'xdg-open']) if shutil.which(x, path=s.env.get('PATH'))), None)
        if o: subprocess.Popen([shutil.which(o, path=s.env['PATH']), url], env=s.env, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    def busy(s): return any(c.busy or c.sending or c.helps() for c in s.chats.values())
    def quit(s):
        l = [threading.Thread(target=t.close) for c in s.chats.values() for t in list(c.talks.values())]
        for t in l: t.start()
        for t in l: t.join(12)
        for c in s.chats.values(): c.set(pids=[])


def server(port, answer):
    """A server on this computer alone; answer(handler, method, path, body) gives (code, type, bytes, more headers)."""
    class H(BaseHTTPRequestHandler):
        protocol_version, server_version, sys_version, timeout = 'HTTP/1.1', 'vid-app', '', 90
        def log_message(x, *a): pass
        def do(x):
            n = x.headers.get('Content-Length') or '0'; body = x.rfile.read(int(n)) if n.isdigit() and int(n) <= 4000000 else None
            if x.headers.get('Host') != '127.0.0.1:%d' % x.server.server_port or body is None: r = (403,)
            else:
                try: r = answer(x, x.command, x.path, body)
                except (BrokenPipeError, ConnectionResetError): return
                except Exception: r = (500,)   # one request that fails is not the app that ends
            code, kind, out, more = (list(r) + ['text/plain', b'', {}][len(r) - 1:])[:4]
            x.send_response(code); x.send_header('Content-Type', kind + '; charset=utf-8'); x.send_header('Content-Length', str(len(out)))
            for k, v in {'Cache-Control': 'no-store', 'X-Content-Type-Options': 'nosniff', 'Referrer-Policy': 'no-referrer', 'Cross-Origin-Resource-Policy': 'same-origin', 'Content-Security-Policy': "default-src 'none'; frame-ancestors 'none'", **more}.items(): x.send_header(k, v)
            if body is None: x.send_header('Connection', 'close'); x.close_connection = True
            x.end_headers()
            try: x.wfile.write(out)
            except OSError: pass
        do_GET = do_POST = do_HEAD = do_PUT = do_DELETE = do_OPTIONS = do
    for p in (port, 0):
        try: v = ThreadingHTTPServer(('127.0.0.1', p), H); break
        except OSError: continue
    v.daemon_threads = True; return v


def main():
    lock, told = open(os.open(os.path.join(KEEP, 'lock'), os.O_CREAT | os.O_RDWR, 0o600), 'w'), json.loads(sys.stdin.readline() or '{}'); shell = sys.argv[1] == '--shell'
    def tell(line):
        try: sys.stdout.write(line + '\n'); sys.stdout.flush()
        except OSError: pass
    try: fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        if shell: told.get('show') and ask(told.get('folder') or ''); tell('taken')
        return
    BESIDE[:] = told.get('beside') or []; App.tell = staticmethod(tell) if shell else None; app = App(); ports = read_json(os.path.join(KEEP, 'ports.json'), [0, 0]); done = threading.Event(); done.how, done.next = 'quit', None

    def file(name): return open(os.path.join(HERE, name), 'rb').read()
    def js(o, code=200): return code, 'application/json', json.dumps(o, ensure_ascii=False).encode()

    def page(x, method, path, body):
        own = 'http://127.0.0.1:%d' % app.port
        if method == 'GET':
            if path not in ('/', '/page.js', '/page.css'): return (404,)
            return 200, TYPES[path.rpartition('.')[2]] if path != '/' else 'text/html', file(path[1:] or 'page.html'), {'Content-Security-Policy': "default-src 'none'; script-src 'self'; style-src 'self'; connect-src 'self'; img-src data:; frame-src http://127.0.0.1:%d; frame-ancestors 'none'; base-uri 'none'; form-action 'none'" % app.port2}
        if method != 'POST': return (405,)
        if path == '/open':   # the verb's: no web page may send it, and it gets nothing back
            if any(x.headers.get(h) for h in ('Origin', 'Referer', 'Sec-Fetch-Site', 'Sec-Fetch-Mode')): return (403,)
            app.show(json.loads(body or b'{}').get('folder') or ''); return (204,)
        if x.headers.get('Origin') != own or x.headers.get('Content-Type') != 'application/json': return (403,)
        try: q = json.loads(body); assert isinstance(q, dict)
        except (ValueError, AssertionError): return (400,)
        if path == '/enter':
            c = app.codes.pop(str(q.get('code')), None)
            return js({'key': app.key, 'at': c[1]}) if c and c[0] > time.time() - 120 else (403,)
        if not hmac.compare_digest((x.headers.get('X-Vid-Key') or '').encode(), app.key.encode()): return (403,)
        app.first.join()
        if path == '/api/chat':
            c = app.chat(q.get('id'))
            if not c: return js({'no': 'This project is not in the list any more.'})
            app.put(c.folder); threading.Thread(target=c.opened, daemon=True).start(); return js({'files': 'http://127.0.0.1:%d/%s' % (app.port2, next(k for k, v in app.files.items() if v == c.p['id']))})
        if path in CALLS: return js(CALLS[path](q) or {})
        c = app.chat(q.get('id')) if path in CHAT else None
        return js(CHAT[path](c, q) or {}) if c else (404,)

    def home(q):
        who = (pwd.getpwuid(os.getuid()).pw_gecos.split(',')[0] or getpass.getuser()).strip()
        t = threading.Thread(target=app.look, daemon=True); t.start(); t.join(3)
        return {'who': who, 'version': VERSION, 'window': shell, 'out': app.out, 'newer': bool(app.newer()), 'projects': app.listed(), 'conf': app.conf, 'programs': [{'id': k, 'name': A.NAME, 'verb': A.VERB, 'site': A.SITE, 'may': A.MAY, 'signin': A.SIGNIN, 'delivery': A.DELIVERY, 'note': A.DELIVERY_NOTE, 'tried': A.TRIED, 'plugins': A.PLUGIN, 'renew': A.RENEW,
            **{x: app.known[k].get(x) for x in ('here', 'version', 'signed', 'key', 'plugin')}, 'old': bool(app.old(k))} for k, A in PROGRAMS.items()]}
    def trust(q):
        c = app.chat(q.get('id'))   # the yes is to what was shown; what came after it is asked for by opened()
        w = c and c.state or {}
        if w.get('k') == 'brings': app.told(c.p, w['own']); c.state = None; c.opened()
    def leave(q):
        if app.busy() and not q.get('sure'): return {'ask': True}
        if shell and q.get('update'): done.how = 'update'
        if q.get('new'):
            root = app.newer()
            if not root or app.busy(): return {'no': 'There is nothing newer to start now.'}
            if shell: done.how = 'again'; threading.Timer(.3, done.set).start(); return {'code': ''}
            code = secrets.token_urlsafe(24); done.next = (os.path.join(root, 'app', 'vid-app.py'), code); threading.Timer(.3, done.set).start(); return {'code': code}
        threading.Timer(.3, done.set).start()
    def field(c, q):
        with c.lock:
            if isinstance(q.get('text'), str) and not q['text'] and not q.get('to') and c.m.get('unsent') and q.get('n') == c.m.get('n', 0): c.set(unsent=False)
            if isinstance(q.get('text'), str) and q.get('n') == c.m.get('n', 0) and q.get('to', '') in ('', 'r%s' % (c.open[0] if c.open else '')): c.set(fields={**{k: v for k, v in c.m['fields'].items() if k != q.get('to', '')}, **({q.get('to', ''): q['text']} if q['text'] else {})})
    def take(c, q):
        with c.lock:
            h, x = c.m['held'], next((x for x in c.m['held'] if x.get('n') == q.get('n')), None)
            if x: c.back([x['t']]); c.set(held=[y for y in h if y is not x])
            else: return {'no': 'It has gone out already.'}
    def place(c, q):
        with c.lock:
            i = next((i for i, x in enumerate(c.items) if x.get('answer') == q.get('answer')), None)
            if i is None or not all(isinstance(q.get(k), str) and len(q[k]) < 300 for k in ('place', 'words')) or q['place'] == c.m['last'] or c.items[i].get('at'): return
            c.change(i, at={'place': q['place'], 'words': q['words'], 'updated': q.get('updated') is True}); c.set(last=q['place'])
    def there(c, q):   # which of the paths a message names can be opened
        l = q.get('paths'); return {'there': [p for p in (l if isinstance(l, list) else [])[:500] if isinstance(p, str) and seen(c.folder, p) and not blank(seen(c.folder, p))]}
    CALLS = {'/api/home': home, '/api/new': lambda q: app.new(str(q.get('words') or '')), '/api/pick': lambda q: app.pick(), '/api/set': lambda q: app.set(str(q.get('k')), q.get('v')), '/api/check': lambda q: (setattr(app, 'env', shell_env()), app.check())[1], '/api/trust': trust, '/api/quit': leave}
    CHAT = {'/api/look': lambda c, q: c.view(int(q.get('after') or 0), 1), '/api/say': lambda c, q: c.say(str(q.get('text') or ''), str(q.get('to') or ''), q.get('n')), '/api/press': lambda c, q: c.press(q.get('i'), q.get('what')), '/api/stop': lambda c, q: c.stop(), '/api/field': field, '/api/take': take, '/api/there': there, '/api/place': place, '/api/spec': lambda c, q: (c.thin('Back to ViD'), c.set(to='spec'))[1] if c.m['to'] != 'spec' else None}

    def files(x, method, path, body):
        """Read only: the plan's page, the drawn screens, and a page or a picture of the project, each address with its key, framed by the app's page alone."""
        parts = path.split('?')[0].split('/', 3) + ['', '', '']; id = app.files.get(parts[1]); p = id and app.find(id)
        if method != 'GET' or not p: return (404,) if method == 'GET' else (405,)
        name = urllib.request.unquote(parts[3]); csp = "default-src 'none'; img-src 'self' data:; style-src 'self' 'unsafe-inline'; font-src 'self' data:; %sframe-ancestors http://127.0.0.1:%d; base-uri 'none'; form-action 'none'"
        if parts[2] == 'plan':
            if name in ('data.js', 'stamp.js'): d = plan(p['folder'], name); return (200, TYPES['js'], ('window.OVERVIEW%s=%s;' % ('_STAMP' if name[0] == 's' else '', json.dumps(d))).encode(), {'Content-Security-Policy': csp % ('', app.port)}) if d else (404,)
            f = inside(ROOT, 'templates/overview-page', name) if name in ('index.html', 'app.js', 'app.css') else inside(p['folder'], PLAN + '/img', name[4:]) if name.startswith('img/') and '/' not in name[4:] else None; more = csp % ("script-src 'self'; ", app.port)
        else: f = next((inside(p['folder'], d, name[len(d) + 1:]) for d in SCREENS if parts[2] == 'screen' and name.startswith(d + '/')), None) or (seen(p['folder'], name) if parts[2] == 'screen' else None); more = 'sandbox; ' + csp % ('', app.port)
        kind = f and TYPES.get(f.rpartition('.')[2].lower())
        if not kind or (kind == 'text/javascript' and parts[2] != 'plan') or (parts[2] == 'plan' and name.startswith('img/') and not kind.startswith('image/')): return (404,)
        # a sandboxed page is of no origin: what lies beside it (a picture, a style sheet) reaches it only as cross-origin; the plan's own files stay same-origin
        return 200, kind, open(f, 'rb').read(), {'Content-Security-Policy': more, **({} if parts[2] == 'plan' else {'Cross-Origin-Resource-Policy': 'cross-origin'})}

    a, b = server(ports[0], page), server(ports[1], files); app.port, app.port2 = a.server_port, b.server_port; keep_json('ports.json', [app.port, app.port2])
    for v in (a, b): threading.Thread(target=v.serve_forever, daemon=True).start()
    for g in (signal.SIGTERM, signal.SIGINT): signal.signal(g, lambda *_: done.set())
    if told.get('code'): app.codes[told['code']] = (time.time(), '')
    else: app.show(told.get('folder') or '')
    def orders():
        """What the window says. Its end is the app's end: nothing goes on behind a window that is gone."""
        for l in sys.stdin:
            w = l.rstrip('\n')
            if w in ('quit', 'update') and app.busy(): tell('busy')
            elif w.split(' ')[0] in ('quit', 'update'): done.how = w.split(' ')[0]; done.set()
            elif w.startswith('beside '): BESIDE[:] = json.loads(w[7:]); app.env = shell_env()
            elif w.startswith('open '): app.show(w[5:])
        done.set()
    if shell: threading.Thread(target=orders, daemon=True).start()
    else: print('ready', flush=True); null = os.open(os.devnull, os.O_RDWR); os.dup2(null, 1); os.dup2(null, 2)
    done.wait(); app.quit(); a.shutdown(); b.shutdown(); a.server_close(); b.server_close(); lock.close()
    if shell: tell(done.how); os._exit(0)
    if done.next: begin(done.next[0], {'code': done.next[1]})


def begin(script, told):
    """Starts the app apart from what called it, and waits until it stands."""
    p = subprocess.Popen([sys.executable, script, '--serve'], stdin=subprocess.PIPE, stdout=subprocess.PIPE, cwd='/', start_new_session=True)
    p.stdin.write((json.dumps(told) + '\n').encode()); p.stdin.close(); return p.stdout.readline() == b'ready\n'


def ask(folder):
    """Asks the app that runs to open its page; False where none runs."""
    try: lock = open(os.path.join(KEEP, 'lock'), 'r+'); fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB); return False
    except FileNotFoundError: return False
    except OSError: pass
    try: urllib.request.build_opener(urllib.request.ProxyHandler({})).open(urllib.request.Request('http://127.0.0.1:%d/open' % read_json(os.path.join(KEEP, 'ports.json'), [0])[0], json.dumps({'folder': folder}).encode(), {'Content-Type': 'application/json'}), timeout=30); return True
    except OSError: return False


def window(folder):
    """ViD's own window on a Mac, at that folder; False where there is none and none can be put into Applications (LOCAL-APP-INSTALLER-SPEC I2)."""
    if sys.platform != 'darwin': return False
    mac, at = os.path.join(HERE, 'mac'), ''
    for a in (os.path.expanduser('~/Applications/ViD.app'), '/Applications/ViD.app'):
        try: at = a if b'<string>ai.visiondelivery.vid</string>' in open(a + '/Contents/Info.plist', 'rb').read() else at
        except OSError: pass
    try: at = at or subprocess.run(['sh', os.path.join(mac, 'install.sh'), os.path.join(mac, 'ViD.zip')], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=60).stdout.decode().strip(); return bool(at) and subprocess.run(['open', '-a', at, folder], stdin=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=60).returncode == 0
    except (OSError, subprocess.TimeoutExpired): return False


if __name__ == '__main__':
    os.makedirs(KEEP, mode=0o700, exist_ok=True); os.chmod(KEEP, 0o700); args = sys.argv[1:]
    if args in (['--serve'], ['--shell']): main()
    else:
        own = args[:1] == ['--window']; args = args[own:]; folder = os.path.realpath(args[0] if args else '.')
        if own and (ask(folder) or window(folder)): sys.exit(print('ViD is open.'))
        print('ViD is open in your browser.' if ask(folder) or begin(os.path.abspath(__file__), {'folder': folder}) else 'ViD did not start.')
