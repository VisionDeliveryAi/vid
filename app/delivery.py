"""What ViD's app reads for the pages of Delivery (docs/specs/DELIVERY-PAGES-SPEC.md, D2, D7, D8; DELIVERY-RUN-SPEC.md, E5, E7, E9, E12): files ViD wrote in the project, and nothing else.
Read only, as data: no script is run, GitHub is not asked, no link is followed and nothing outside the project is opened."""
import json, os, re

# what each kind of reader's pages are made of: `stamps` looks at them, and `data` serves them
CONSOLE, WATCH, LIST, ASKED = '.vid/face/console.json', '.vid-watch/console.json', '.vid/face/list.json', '.vid/face/asked.json'
FAILED, SETUP, SPEC, LOCK = ('.vid/console.failed', '.vid/console-post.failed'), '.vid/plan/setup', '.vid/spec-folder', '.vid/lock-session'
STATES, FLAGS, SETTINGS = '.vid/round/devagents', '.vid/decide/flags', '.vid/tw/settings'
HANDED, STAGE = '.vid/tw/handed', '.vid/decide/stage'
STATE, EVENTS, ANSWERS, LANDING, ERRORS = '.vid/RUN-STATE.md', '.vid/metrics-events', '.vid/decide/queue/answers', '.vid/landing', '.vid/round-errors'
FILES = (LIST, CONSOLE, WATCH, ASKED, *FAILED, SETUP, SPEC, LOCK, STATES, FLAGS, SETTINGS, STATE, EVENTS, ERRORS)


def plain(folder, name):
    """The file of this very name in the project, no link on the way; else None."""
    try: p = os.path.join(os.path.realpath(folder), *name.split('/')); return p if os.path.realpath(p) == p and os.path.isfile(p) else None
    except (OSError, ValueError): return None


def text(folder, name):
    f = plain(folder, name)
    try: return open(f, encoding='utf-8', errors='replace').read() if f else ''
    except OSError: return ''


def stamps(folder):
    """The time of each file, the list's first: from it alone comes the number in the page's menu."""
    out = []
    for n in FILES:
        f = plain(folder, n)
        try: s = os.stat(f) if f else None; out.append('%d.%d' % (s.st_mtime_ns, s.st_size) if s else '')
        except OSError: out.append('')
    return out


def reader(folder):
    """Whose pages: `engineer`, `auto`, `manual`, `spec` for a folder that holds a change to the spec, `local` for a build without GitHub, else ''. The mode by ViD's own rule (checks/lib.sh ghmode): the newest answer counts."""
    if plain(folder, WATCH): return 'engineer'
    if plain(folder, SPEC): return 'spec'
    m = re.findall(r'^setup-answered key=github-mode value="([a-z]*)"', text(folder, SETUP), re.M); st = state(folder)
    return m[-1] if m and m[-1] in ('auto', 'manual') else 'local' if st['run'] and not st['tickets'] else ''


def there(folder): return bool(reader(folder) or any(plain(folder, n) for n in (CONSOLE, LIST, ASKED)))


def state(folder):
    """The keys of ViD's record of the run that the app goes by: how it stands, by which conversation, and whether through tickets."""
    t = text(folder, STATE).split('\n## ', 1)[0]; g = lambda k: next(iter(re.findall(r'^%s:[ \t]*(.*?)[ \t]*$' % k, t, re.M)), '')
    return {'run': g('run'), 'session': g('session'), 'tickets': g('mode') == 'tickets'}


def run(folder, own):
    """Who last took the building from this folder: `none`, `here` when it was one of the conversations `own`, else `elsewhere`. Without GitHub ViD holds no lock: there its record of the run says it, while that run goes on or waits (E12)."""
    if reader(folder) == 'local': st = state(folder); s = st['session'] if st['run'] in ('active', 'waiting') else ''
    else: s = text(folder, LOCK).strip()
    return 'none' if not s else 'here' if s in own else 'elsewhere'


def events(folder): return text(folder, EVENTS).splitlines()
def when(l): return next(iter(re.findall(r' at=(\S+)$', l)), '')


def counts(folder):
    """What was added since is told by these: the answers in ViD's queue, and how often a run was begun or gone on with (E5)."""
    return [sum(1 for l in text(folder, ANSWERS).splitlines() if l.strip()), sum(l.startswith('run state=active') for l in events(folder))]


def errors(folder):
    """Whether ViD stopped at errors: of the lines for a run that begins and for an error of its round the last is an error, and at least the third (E5)."""
    l = next((l for l in reversed(events(folder)) if l.startswith(('run state=active', 'round-error '))), ''); n = re.search(r' count=(\d+)', l) if l.startswith('round-error ') else None
    return bool(n) and int(n.group(1)) >= 3


def closed(folder, n):
    """Whether stage n is closed at its newest candidate: a newer one is a correction of it, still under way."""
    l = re.findall(r'^stage-closed %s \|(.*)$' % n, text(folder, HANDED), re.M); m = l and re.search(r' candidate (\d+)', l[-1])
    try: return bool(l) and not (m and any(c.isdigit() and int(c) > int(m.group(1)) and plain(folder, '%s/%s/%s/ask' % (STAGE, n, c)) for c in os.listdir(os.path.join(folder, STAGE, n))))
    except OSError: return True


def asks(folder):
    """How many points of the owner's list wait for them; with no list yet, how many questions are open, but those an answer left open, "Not now"."""
    for n, k, f in ((LIST, 'todo', lambda x: True), (ASKED, 'asked', lambda x: x.get('open') is True and not x.get('who'))):
        try: return sum(1 for x in json.loads(text(folder, n))[k] if f(x))
        except (ValueError, KeyError, TypeError, AttributeError, RecursionError): pass
    return 0


def local(folder):
    """A build without GitHub (E9): ViD's own plan, and of its events the newest line of each step, the stages closed, and the end, empty until the build is complete. `is`: `closed`, `work`, or '' for a step to come."""
    st = state(folder); b = re.search(r'^## The plan[ \t]*$(?:(?!^## )[\s\S])*?^```vid-plan[ \t]*\n([\s\S]*?)^```', text(folder, STATE), re.M); steps, last, stages, end = [], {}, {}, ''
    for l in events(folder):
        w = l.split(' '); k = dict(x.split('=', 1) for x in w[1:] if '=' in x)
        if w[0] in ('step-start', 'step-resumed', 'step-closed') and k.get('step'): last[k['step']] = ['closed' if w[0] == 'step-closed' else 'work', when(l)]
        elif w[0] == 'stage-closed' and k.get('n'): stages[k['n']] = when(l)
        elif w[0] == 'completion': end = when(l) if (k.get('unmet'), k.get('strict-gaps')) == ('0', '0') else ''   # the newest one decides: `run: complete` is never taken back
    for l in (b.group(1) if b else '').splitlines():
        m = re.match(r'step (\S+)\s*\|(.*)', l)
        if m and '{{' not in l: n = next((x.strip()[5:].strip() for x in m.group(2).split('|') if x.strip().startswith('name:')), ''); s = last.get(m.group(1), ['', '']); steps.append({'id': m.group(1), 'name': n, 'is': s[0], 'at': s[1]})
    return {'run': st['run'], 'steps': steps, 'stages': stages, 'end': end if st['run'] == 'complete' else ''}


def stuck(folder):
    """Why nothing moves, as far as ViD's records on this computer say it, in GitHub auto: the errors of its round in a row, with the step and the time of the last; None for none. ViD's words for the cause stand in the chat alone."""
    l = next((l for l in reversed(events(folder)) if l.startswith(('run state=active', 'round-error '))), ''); m = re.match(r'round-error step=(\S+) count=(\d+)', l)
    try: n = int(text(folder, ERRORS).strip() or 0)
    except ValueError: n = 0
    return {'n': n, 'at': when(l)} if m and n else None


def token(name): return re.sub(rb'[^a-z0-9-]', b'-', name.encode('utf-8', 'replace').lower())[:40].decode()   # lib.sh dtoken


def stopped(folder):
    """Whose stop each flag of ViD's names, by round.sh's rule (stok): `<name> <report>`, `stopped-<name>-<n>`, and '' for `stopped-<n>`, which names nobody."""
    out = set()
    for l in re.findall(r'^devagent-stopped (\S.*)$', text(folder, FLAGS), re.M):
        w = l.split(); m = re.match(r'stopped-(.+)-[0-9]+$', w[0]); out.add(w[0] if len(w) > 1 else m.group(1) if m else '')
    return out


def devagents(folder):
    """The registered DevAgents, in the owner's order: name, whether it does the stage work and so starts first, its model, its state (`live`, `waiting` or ''), whether ViD waits for it now, and whether it has stopped. Behind them each one that has stopped while it is taken off (`retiring`): what it holds waits for it."""
    rows = [l.split('\t') for l in text(folder, STATES).splitlines() if l.count('\t') >= 2]; state = {l[0]: l[1] for l in rows}; due = re.findall(r'^devagent-waiting (\S+)\s*$', text(folder, FLAGS), re.M); stop = stopped(folder); out = []
    for l in re.findall(r'^devagent:(.*)$', text(folder, SETTINGS), re.M):
        p = [x.strip() for x in l.split('|')]; t = token(p[0])
        if p[0]: out.append({'name': p[0], 'first': 'stage' in p[1:], 'model': next((x[6:].strip() for x in p[1:] if x.startswith('model:')), ''), 'state': state.get(t, ''), 'due': t in due, 'stopped': t in stop})
    return out + [{'name': l[2], 'first': False, 'model': '', 'state': l[1], 'due': False, 'stopped': True} for l in rows if l[1] == 'retiring' and l[0] in stop and l[0] not in [token(g['name']) for g in out]]


def data(folder, own, copy, build=None, start=None):
    """window.DELIVERY. A file that is there and cannot be read is named in `unread`, and its field is left out. `copy`: the chat's program takes no answer of delivery, so a press always copies. `build`: how the build of this chat stands (app/build.py), None for none. `start`: what E1's question stands on: whether the spec is approved, and what the build may do without asking."""
    r = reader(folder); d = {'reader': r, 'run': run(folder, own), 'copy': copy, 'build': build, 'start': start, 'unread': [], 'stamps': stamps(folder)}
    for k, n in (('console', WATCH if r == 'engineer' else CONSOLE if r == 'auto' else ''), ('list', LIST if r in ('auto', 'manual') else ''), ('asked', ASKED if r == 'auto' else '')):
        f = n and plain(folder, n)
        if not f: continue
        try: d[k] = json.loads(open(f, encoding='utf-8').read())
        except (OSError, ValueError, RecursionError): d['unread'].append(k)
    d['failed'] = [l for n in FAILED for l in text(folder, n).splitlines() if l.strip()][:20]
    if r == 'auto': d['devagents'] = l = devagents(folder); d['stopped'] = bool(stopped(folder) - {token(g['name']) for g in l}); d['repo'] = next(iter(re.findall(r'^repo:[ \t]*(\S+)', text(folder, SETTINGS), re.M)), ''); d['stuck'] = stuck(folder)
    if r == 'local': d['local'] = local(folder)
    return d


def trail(folder, k):
    """Where one decision of the engineer's came from and what builds on it, by its number, from the folder the console's file names; else None."""
    try:
        d = json.loads(text(folder, WATCH) or '{}').get('cardsDir')
        if not (isinstance(d, str) and re.fullmatch(r'cards-[A-Za-z0-9._:-]+', d) and re.fullmatch(r'[A-Za-z0-9_-][A-Za-z0-9._-]*', k)): return None
        return {'dir': d, 'k': k, 'trail': json.loads(text(folder, '.vid-watch/%s/%s.json' % (d, k)))}
    except (ValueError, AttributeError, RecursionError): return None
