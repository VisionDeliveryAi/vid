"""Purpose: what stands behind "Getting ViD ready" (setup.html) in ViD's own window on a Mac (docs/specs/LOCAL-APP-INSTALLER-SPEC.md, I6 to I8): what is there, and the one step whose button was pressed.
Run by the window alone (main.swift), it prints one JSON object:
  check <the window's version> [both]   the two programs side by side; it ends when one has all it needs and the other has had five seconds more, with `both` when both have answered. It changes nothing
  <a button's name>                     installing and signing in in a Terminal window, in the maker's own program; ViD's plugin by the program's own commands. Nothing else is known here"""
import json, os, plistlib, pwd, re, shlex, shutil, signal, subprocess, sys, threading, zipfile

HOME, FROM = os.path.expanduser('~'), 'VisionDeliveryAi/vid'
P = {'claude': {'name': 'Claude Code', 'signed': ['auth', 'status'], 'list': ['plugin', 'list', '--json'], 'market': ['plugin', 'marketplace', 'list', '--json'],
                'install': 'curl -fsSL https://claude.ai/install.sh | bash', 'signin': ['auth', 'login'], 'console': ['auth', 'login', '--console'],
                'add': [['plugin', 'marketplace', 'add', FROM], ['plugin', 'install', 'vid@vid']], 'update': [['plugin', 'marketplace', 'update', 'vid'], ['plugin', 'update', 'vid@vid']]},
     'codex': {'name': 'Codex', 'signed': ['login', 'status'], 'list': ['plugin', 'list', '--json', '-m', 'vid'],
               'install': 'curl -fsSL https://chatgpt.com/codex/install.sh | sh', 'signin': ['login'],
               'add': [['plugin', 'marketplace', 'add', FROM], ['plugin', 'add', 'vid@vid']], 'update': [['plugin', 'marketplace', 'upgrade', 'vid'], ['plugin', 'add', 'vid@vid']]}}
OFFLINE = re.compile(r'could ?n.t (?:resolve|connect)|could not resolve|failed to connect|unable to access|network is (?:down|unreachable)|timed out|ENOTFOUND|ECONNREFUSED|offline', re.I)
RUNS = set()   # what runs now


def end(p):
    try: os.killpg(p.pid, signal.SIGKILL)
    except OSError: pass


def run(a, env, limit):
    """The exit code and what it printed; no code when it gave no answer in time: then it is ended, with all it started."""
    try: p = subprocess.Popen(a, env=env, cwd=HOME, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, start_new_session=True)
    except OSError as e: return 127, '', str(e)
    RUNS.add(p)
    try: o, e = p.communicate(timeout=limit); RUNS.discard(p); return p.returncode, o.decode('utf-8', 'replace'), e.decode('utf-8', 'replace')
    except subprocess.TimeoutExpired: end(p); RUNS.discard(p); return None, '', 'It gave no answer.'


def shell():
    """The environment of a new terminal window: what the person's login shell gives."""
    base = {'HOME': HOME, 'USER': pwd.getpwuid(os.getuid()).pw_name, 'SHELL': os.environ.get('SHELL') or pwd.getpwuid(os.getuid()).pw_shell or '/bin/sh', 'TERM': 'xterm-256color', 'PATH': '/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin'}
    o = run([base['SHELL'], '-lic', "printf '__vid__\\0'; /usr/bin/env -0"], base, 20)[1]
    return {**(dict(x.split('=', 1) for x in o.split('__vid__\0')[-1].split('\0') if '=' in x) if '__vid__\0' in o else base), 'GIT_TERMINAL_PROMPT': '0'}


def find(k, env): return next((p for p in [shutil.which(k, path=env.get('PATH')), os.path.join(HOME, '.local', 'bin', k)] if p and os.access(p, os.X_OK) and os.path.isfile(p)), None)
def beside(f, env): return {**env, 'PATH': '%s:%s' % (env.get('PATH', ''), os.path.dirname(f))}
def num(v): return [int(x) if x.isdigit() else 0 for x in str(v).split('-')[0].split('.')]


def look(k, env):
    """One program: where it is, whether it is signed in, and its ViD: ok, missing, old, held (at a version without the app) or off. None: it gave no answer."""
    f = find(k, env); r = {'id': k, 'name': P[k]['name'], 'here': bool(f)}
    if not f: return r
    env, o = beside(f, env), {}; t = [threading.Thread(target=lambda x=x: o.__setitem__(x, run([f] + P[k][x], env, 20))) for x in ('signed', 'list', 'market') if x in P[k]]
    for x in t: x.start()
    for x in t: x.join()
    def data(x):
        try: return json.loads(o[x][1])
        except (KeyError, ValueError): return None
    code, l = o['signed'][0], data('list'); r['folder'] = os.path.dirname(f)
    if k == 'claude':
        a = data('signed'); r['signed'] = a.get('loggedIn') if isinstance(a, dict) else None; m = next((x for x in data('market') or [] if x.get('name') == 'vid'), {})
        v = l if l is None else next((x for x in l if x.get('id') == 'vid@vid' and x.get('scope') == 'user'), {}); pin, src, at = any(m.get(x) for x in ('ref', 'sha', 'commit')), m.get('repo') if m.get('source') == 'github' else m.get('url'), (v or {}).get('installPath')
    else:
        r['signed'] = None if code is None else code == 0; own = env.get('CODEX_HOME') or os.path.join(HOME, '.codex')
        v = l if l is None else next((x for x in l.get('installed') or [] if x.get('pluginId') == 'vid@vid' and x.get('installed')), {}); src = ((v or {}).get('marketplaceSource') or {}).get('source'); at = os.path.join(own, 'plugins', 'cache', 'vid', 'vid', str((v or {}).get('version')))
        try: pin = bool(re.search(r'^\[marketplaces\.vid\]\n(?:[^\[\n].*\n)*?ref\s*=', open(os.path.join(own, 'config.toml'), encoding='utf-8').read(), re.M))
        except OSError: pin = False
    if v is None: return {**r, 'plugin': None}
    app = os.path.join(at or '', 'app', 'vid-app.py'); r['version'] = str(v.get('version') or '')
    r['plugin'] = 'missing' if not v else 'off' if not v.get('enabled') else 'ok' if os.path.isfile(app) else 'held' if pin or not r['version'].endswith('.0') else 'old'
    if r['plugin'] == 'ok': r.update(app=app, ours=bool(re.fullmatch(r'(?:https://github\.com/)?VisionDeliveryAi/vid(?:\.git)?/?', src or '', re.I)))
    return r


def check(mine, both):
    env, got, some = shell(), {}, threading.Condition()
    def one(k):
        x = look(k, env)
        with some: got[k] = x; some.notify()
    for k in P: threading.Thread(target=one, args=(k,), daemon=True).start()
    ready = lambda: [x for x in got.values() if x.get('signed') and x.get('app')]
    with some:
        some.wait_for(lambda: len(got) == len(P) or (ready() and not both))
        if ready() and not both: some.wait_for(lambda: len(got) == len(P), 5)
        have = env.get('PATH', '').split(':'); r = {'programs': [got.get(k) or {'id': k, 'name': P[k]['name'], 'here': None} for k in P], 'beside': [x['folder'] for x in got.values() if x.get('folder') and x['folder'] not in have]}; l = sorted(ready(), key=lambda x: num(x['version']))
    if l:
        s = max(l, key=lambda x: (num(x['version']), x['id'] == 'claude'))
        r['start'] = {'app': s['app'], 'beside': r['beside']}; zip = os.path.join(os.path.dirname(s['app']), 'mac', 'ViD.zip')
        if s['ours']:   # from ViD's own repository alone may the window be replaced (I8)
            try: v = plistlib.loads(zipfile.ZipFile(zip).read('ViD.app/Contents/Info.plist'))['ViDVersion']
            except (OSError, KeyError, ValueError, zipfile.BadZipFile): v = '0'
            if num(v) > num(mine): r['start']['newer'] = {'zip': zip, 'version': v}
    return r


def terminal(name, line):
    """The maker's own line in a Terminal window, and nothing else: the person sees it and answers it."""
    d = os.path.join(os.environ.get('TMPDIR') or '/tmp', 'ViD-%d' % os.getuid()); os.makedirs(d, mode=0o700, exist_ok=True); f = os.path.join(d, name + '.command')
    if os.path.lexists(f): os.unlink(f)
    with open(os.open(f, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o700), 'w') as x: x.write('#!/bin/bash\n%s\n' % line)
    c, _, e = run(['open', f], dict(os.environ), 20); return {'ok': c == 0, 'terminal': True, 'last': e.strip()}


def press(k, what):
    if what == 'install': return terminal('Install ' + P[k]['name'], P[k]['install'])
    env = shell(); f = find(k, env)
    if not f: return {'ok': False, 'last': 'It is not on this computer any more.'}
    if what in ('signin', 'console'): return terminal('Sign in to ' + P[k]['name'], ' '.join(map(shlex.quote, [f] + P[k][what])))
    for a in P[k][what]:
        c, o, e = run([f] + a, beside(f, env), 600)
        if c != 0: t = (e if e.strip() else o).strip(); return {'ok': False, 'offline': bool(OFFLINE.search(o + e)), 'last': (t.split('\n') or [''])[-1][-300:]}
    return {'ok': True}


if __name__ == '__main__':
    a = sys.argv[1:]; k, _, what = (a or [''])[0].partition('-')
    r = check(a[1], a[2:] == ['both']) if a[:1] == ['check'] else press(k, what) if len(a) == 1 and k in P and what in P[k] and what in ('install', 'signin', 'console', 'add', 'update') else {'ok': False, 'last': 'There is no such button.'}
    print(json.dumps(r), flush=True)
    for p in list(RUNS): end(p)   # one that has not answered yet is not left behind
    os._exit(0)
