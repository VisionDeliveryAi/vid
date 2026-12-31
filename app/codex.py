"""Purpose: ViD's app, the adapter for Codex (docs/specs/LOCAL-APP-SPEC.md, R16), through its app server: six calls, seven kinds of event, nothing else passes.
serves: both"""
import json, os, re, signal, subprocess, threading

NAME, VERB, SITE = 'Codex', '$', 'https://developers.openai.com/codex/cli'
SIGNIN = 'codex login'
PLUGIN = ['codex plugin marketplace add VisionDeliveryAi/vid', 'codex plugin add vid@vid']
RENEW = ['codex plugin marketplace upgrade vid', 'codex plugin add vid@vid']
RESUME, TRIED = 'codex resume %s', '0.174.0'
PAGELINKS = OFTEN = False
DELIVERY = [['$vid:vid-devagent <owner/repo> <name>', 'in DevAgent’s own work folder: it builds the tickets on GitHub']]
DELIVERY_NOTE = 'Planning runs in Claude Code only.'
OWN = {'key': 'own', 'is': 'yes'}   # the three below show, and are passed on, only when "Choose here" is on
MAY = [{'key': 'own', 'label': '', 'options': [['', 'As set in Codex', 'ViD passes nothing on. If you never set it there, it may only read in a new project, and asks for the rest.', ''], ['yes', 'Choose here', 'Codex has three settings for this.', '']]},
       {'key': 'sandbox', 'label': 'Where it may write', 'if': OWN, 'options': [['workspace-write', 'Workspace', 'The project’s files, and no internet. Codex then notes the project’s folder as trusted in your own Codex settings.', ''], ['read-only', 'Read only', 'It changes nothing without asking.', ''], ['danger-full-access', 'Full access', 'Everything on this computer, and the internet.', 'Codex can then change any file on this computer and use the internet, and nothing holds it back.']]},
       {'key': 'approvalPolicy', 'label': 'When it asks', 'if': OWN, 'options': [['on-request', 'On request', 'It asks when it needs more than that.', ''], ['never', 'Never', 'What it would have to ask for is not done.', '']]},
       {'key': 'approvalsReviewer', 'label': 'Who answers', 'if': OWN, 'options': [['user', 'You', '', ''], ['auto_review', 'Its own reviewer', 'It answers most requests for you.', '']]}]
# what the person is asked once, before it first starts, where nothing is chosen or set (APP-FIRST-START-SPEC): the button, what it means, and what a press stands for
FIRST = [['Auto (recommended)', 'It works in the project’s folder without asking, and asks when it needs more. Codex then notes the folder as trusted in your own Codex settings.', {'own': 'yes', 'sandbox': 'workspace-write', 'approvalPolicy': 'on-request', 'approvalsReviewer': 'user'}],
         ['Read only', 'It asks before it changes files.', {'own': 'yes', 'sandbox': 'read-only', 'approvalPolicy': 'on-request', 'approvalsReviewer': 'user'}]]
UNSAYS = False  # a message is taken into the running answer at once: one that waited goes in only when a step is over, and with it what that step might have asked
AGAIN = False   # when helpers that went on are done, it does not write again by itself
CLIENT = {'name': 'vid_app', 'title': 'ViD', 'version': '1'}


def doing(i):
    """What a step is: the files, or what the program says a command is for, else what kind of step it is, and never an inner name."""
    k = i.get('type'); helpers = 'Waiting for its helpers' if i.get('tool') == 'wait' else 'Working with its helpers'; acts = i.get('commandActions') or []; for_ = {a.get('type') for a in acts}
    if k == 'fileChange' and i.get('changes'): return {'files': [str(c.get('path', '')) for c in i['changes']], 'act': 'write'}
    if k == 'imageView' and i.get('path') or for_ == {'read'}: return {'files': [str(a.get('path') or a.get('name') or '') for a in acts] or [str(i['path'])], 'act': 'read'}
    if k == 'commandExecution': return {'words': 'Running a command' if not for_ or not for_ <= {'read', 'search', 'listFiles'} else 'Searching the files' if 'search' in for_ else 'Looking at the folder'}
    if k == 'webSearch' and i.get('query'): return {'words': 'Searching the web: ' + str(i['query']), 'free': True, 'else': 'Searching the web'}
    return {'with': k in ('collabAgentToolCall', 'subAgentActivity'), 'words': {'webSearch': 'Searching the web', 'collabAgentToolCall': helpers, 'subAgentActivity': helpers,
        'contextCompaction': 'Shortening the conversation so far', 'mcpToolCall': 'Using a tool', 'dynamicToolCall': 'Using a tool', 'imageView': 'Looking at a picture', 'imageGeneration': 'Drawing a picture', 'plan': 'Making a plan', 'sleep': 'Waiting a moment'}.get(k, 'Working')}


def number(v): return [int(x) if x.isdigit() else 0 for x in str(v).split('-')[0].split('.')]


def check(env, folder, run):
    v = run(['codex', '--version'], env)
    if v is None: return {'here': False}
    r, t = {'here': True, 'version': v.strip().split(' ')[-1], 'signed': None, 'key': False, 'plugin': '?', 'path': None}, Talk(folder or env['HOME'], None, {}, env, None, lambda *a, **k: None)
    try:
        t.open(); a = t.call('account/read', refreshToken=False).get('result'); p = t.call('plugin/installed', cwds=[folder] if folder else []).get('result')
        if a: r['signed'] = bool(a.get('account')) or not a.get('requiresOpenaiAuth'); r['key'] = (a.get('account') or {}).get('type') == 'apiKey'
        if p: r['plugin'] = max((x.get('localVersion') or x.get('version') or '0' for m in p.get('marketplaces', []) for x in m.get('plugins', []) if x.get('name') == 'vid' and x.get('enabled') and x.get('installed')), key=number, default=None)
    except OSError: pass
    finally: t.close()
    return r


def look(env, folder, run):
    """Whether Codex itself has this set for this folder, asked without a message; '' for no, None where it is not known."""
    t = Talk(folder, None, {}, env, None, lambda *a, **k: None); late_ = threading.Timer(10, lambda: t.p and end(t.p)); late_.start()
    try: t.open(); c = (t.call('config/read', cwd=folder).get('result') or {}).get('config')
    except OSError: c = None
    finally: late_.cancel(); t.close()
    return None if not isinstance(c, dict) else 'set' if any(c.get(k) is not None for k in ('approval_policy', 'sandbox_mode', 'approvals_reviewer', 'default_permissions', 'profile')) else ''


def late(env, root, run):
    """The newer version of ViD that is out, when this one came from Codex, where ViD does not update itself; '' where it is held at a version, or does not come from a repository."""
    own = env.get('CODEX_HOME') or os.path.join(env['HOME'], '.codex')
    try: m = re.search(r'^\[marketplaces\.vid\]\n((?:[^\[\n].*\n)*)', open(os.path.join(own, 'config.toml'), encoding='utf-8').read() + '\n', re.M)
    except OSError: return ''
    if not m or not re.search(r'^source_type\s*=\s*"git"', m.group(1), re.M) or re.search(r'^ref\s*=', m.group(1), re.M) or not os.path.realpath(root).startswith(os.path.realpath(own) + os.sep): return ''
    m = re.search(r'^update: ([\d.]+) is out; in Codex', run(['sh', os.path.join(root, 'checks', 'update.sh'), 'now'], env, env['HOME']) or '', re.M); return m.group(1) if m else ''


class Talk:
    def __init__(s, folder, name, may, env, keep, emit):
        s.folder, s.name, s.env, s.emit = folder, name, env, emit; s.may = {k: v for k, v in may.items() if k != 'own'} if may.get('own') else {}
        s.p = s.turn = s.last = s.full = None; s.i = s.stops = s.mine = 0; s.wait = {}; s.got = {}; s.theirs = {}; s.asks = {}; s.into_ = {}; s.files = {}; s.closing = False; s.lock, s.one = threading.Lock(), threading.Lock()
    stopped = property(lambda s: s.stops != s.mine)   # Stop was pressed after the message that goes out now

    # --- the calls ---
    def send(s, text, n):   # n: how often Stop had been pressed when the message was taken
        with s.one: s.mine = n; s.stopped or s.go(text)

    def go(s, text):
        if not s.p or s.p.poll() is not None:
            s.open(); r = s.call('thread/resume', threadId=s.name, cwd=s.folder, **s.may) if s.name else s.call('thread/start', cwd=s.folder, **s.may)
            if 'result' not in r: s.fail(r, 'rollout' in str(r) or 'not found' in str(r)); return
            s.name, s.model = r['result']['thread']['id'], r['result'].get('model')
        if s.stopped: return
        r = s.call('turn/start', threadId=s.name, input=[{'type': 'text', 'text': text}])
        if 'result' not in r: s.fail(r)

    def fail(s, r, lost=False):
        e = r.get('error'); p = s.p; p.left = True; end(p)   # its end is told here, and not once more by who reads it
        s.emit('end', how='failed', why=(e.get('message') if isinstance(e, dict) else str(e)) or '', lost=lost)

    def into(s, text, id):
        """A message into the running answer. False: it does not go out. Else a step tells one of two: `arrived`, it was taken in, or `back`, it was not."""
        t = s.turn
        if not t: return False
        with s.lock: s.i += 1; n = s.i; s.into_[n] = id
        if s.put({'id': n, 'method': 'turn/steer', 'params': {'threadId': s.name, 'expectedTurnId': t, 'input': [{'type': 'text', 'text': text}]}}): return True
        return s.into_.pop(n, None) is None

    def unsay(s, id): pass   # it is taken in at once, or not at all

    def stop(s):
        s.stops += 1; t = s.turn
        for a, b in list(s.theirs.items()): s.put({'id': 'stop', 'method': 'turn/interrupt', 'params': {'threadId': a, 'turnId': b}})   # its helpers go on without it, and are stopped each
        if t is None or 'result' not in s.call('turn/interrupt', threadId=s.name, turnId=t): s.emit('end', how='stopped')

    def answer(s, id, how, words=''):
        with s.lock: m = s.asks.pop(id, None)
        if not m: return False
        k, q, ok = m['method'], m.get('params') or {}, how != 'no'
        if k == 'message': return s.steer(words, m['turn'])
        if k == 'item/tool/requestUserInput':
            qs = q['questions']
            if how == 'reply': a = {x['id']: {'answers': [words] if n == 0 else []} for n, x in enumerate(qs)}
            else: a = {qs[0]['id']: {'answers': [m['labels'][how]] if m['labels'].get(how) else []}}
            r = {'answers': a}
        elif k == 'item/permissions/requestApproval': r = {'permissions': q['permissions'] if ok else {}, 'scope': 'session' if how == 'always' else 'turn'}
        else: r = {'decision': {'yes': 'accept', 'always': 'acceptForSession'}.get(how, 'decline')}
        if not s.put({'id': m['id'], 'result': r}): return False
        # a refusal takes no words here: they follow as a message into the running answer
        return s.steer(words, m['turn']) if how == 'no' and words.strip(' .!').lower() not in ('', 'no') else True

    def close(s):
        s.closing = True
        if s.p and s.p.poll() is None:
            try: s.p.stdin.close(); s.p.wait(4)
            except (OSError, subprocess.TimeoutExpired): end(s.p)

    # --- the process ---
    def open(s):
        s.p = subprocess.Popen(['codex', 'app-server'], cwd=s.folder, env=s.env, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE, encoding='utf-8', errors='replace', start_new_session=True)
        s.err = []; s.turn = None; s.theirs = {}; t = threading.Thread(target=lambda e=s.p.stderr, k=s.err: [k.append(l.strip()) for l in e if l.strip()], daemon=True); t.start()
        threading.Thread(target=s.read, args=(s.p, t), daemon=True).start(); s.call('initialize', clientInfo=CLIENT); s.put({'method': 'initialized'})

    def put(s, m):
        try:
            with s.lock: s.p.stdin.write(json.dumps(m) + '\n'); s.p.stdin.flush()
            return True
        except (OSError, ValueError): return False

    def call(s, method, **params):
        with s.lock: s.i += 1; n = s.i; s.wait[n] = threading.Event()
        if s.put({'id': n, 'method': method, 'params': params}): s.wait[n].wait(60)
        s.wait.pop(n, None); return s.got.pop(n, {'error': {'message': (s.err or ['it gave no answer'])[-1]}})

    def steer(s, words, turn): return bool(turn) and turn == s.turn and 'result' in s.call('turn/steer', threadId=s.name, expectedTurnId=turn, input=[{'type': 'text', 'text': words}])

    def read(s, p, errs):
        with_ = set()   # the helpers that are at work; s.theirs: the answers they are at, by which it is known who goes on when the main answer has ended
        def helpers(): s.emit('step', words='', helpers=len(with_))
        for line in p.stdout:
            try: m = json.loads(line)
            except ValueError: continue
            k, q = m.get('method'), m.get('params') or {}; s.emit('step', words='')
            if k is None:
                w = s.into_.pop(m.get('id'), None)
                if w: s.emit('step', words='', **{'arrived' if 'result' in m else 'back': w})
                if m.get('id') in s.wait: s.got[m['id']] = m; s.wait[m['id']].set()
                continue
            if 'id' in m: s.request(m, k, q); continue
            i, main = q.get('item') or {}, q.get('threadId') in (None, s.name)
            if k == 'serverRequest/resolved':
                with s.lock: gone = next((x for x, a in s.asks.items() if a.get('id') == q.get('requestId')), None); s.asks.pop(gone, None)
                if gone: s.emit('request', id=gone, kind='withdrawn')
            elif k == 'item/started' and i.get('type') not in ('agentMessage', 'reasoning', 'userMessage'):
                if i.get('type') == 'fileChange': s.files[i['id']] = i.get('changes') or []
                if i['type'] == 'subAgentActivity': (with_.discard if i.get('kind') in ('completed', 'interrupted') else with_.add)(i.get('agentThreadId')); helpers()
                if i.get('kind') not in ('completed', 'interrupted'): s.emit('step', id=i.get('id'), helper=not main, **doing(i))
            elif k == 'item/completed' and i.get('type') not in ('agentMessage', 'reasoning', 'userMessage'): s.emit('step', words='', id=i.get('id'), over=True)
            elif k == 'account/rateLimits/updated': s.full = max((w['resetsAt'] for w in ((q.get('rateLimits') or {}).get(x) for x in ('primary', 'secondary')) if w and w.get('usedPercent', 0) >= 100 and w.get('resetsAt')), default=None)
            elif not main:
                if k == 'turn/started': s.theirs[q['threadId']] = q['turn']['id']; with_.add(q['threadId']); helpers()
                elif k == 'turn/completed': s.theirs.pop(q['threadId'], None); with_.discard(q['threadId']); helpers()
            elif k == 'turn/started': s.turn, s.last = q['turn']['id'], None; s.stopped and s.put({'id': 'stop', 'method': 'turn/interrupt', 'params': {'threadId': s.name, 'turnId': s.turn}}); s.emit('conversation', name=s.name, version='', model=getattr(s, 'model', ''), key=False)
            elif k == 'item/agentMessage/delta': s.emit('piece', id=q['itemId'], text=q['delta'])
            elif k == 'item/completed' and i.get('type') == 'agentMessage':
                s.emit('text', id=i['id'], text=i.get('text') or '')
                if i.get('questions'): s.asked(i['id'], {'method': 'message', 'turn': s.turn}, [{'q': x.get('title', ''), 'many': False, 'choices': [[o, ''] for o in x.get('options') or []]} for x in i['questions']])
            elif k == 'error': s.last = q.get('error')
            elif k == 'turn/completed':
                t = q['turn']; e = t.get('error') or (s.last if t['status'] == 'failed' else None) or {}; s.turn = None
                if e.get('codexErrorInfo') == 'usageLimitExceeded': s.emit('limit', until=s.full)
                with_.intersection_update(s.theirs); helpers(); s.over(s.theirs); s.emit('end', how={'completed': 'done', 'interrupted': 'stopped'}.get(t['status'], 'failed'), why=e.get('message') or '', lost=False)
        err = s.err; p.wait(); busy, s.turn = s.turn, None; with_.clear(); helpers()
        s.over()
        for w in list(s.wait.values()): w.set()
        for n in list(s.into_): w = s.into_.pop(n, None); w and s.emit('step', words='', back=w)
        errs.join(2)   # its last line may still be on the way; if a new one was started meanwhile, this end is no longer of any concern
        if s.p is p and not s.closing and not getattr(p, 'left', False): s.emit('end', how='stopped' if s.stopped else 'gone', why=(err or ['it said nothing'])[-1], lost=False, idle=not busy)

    # --- what it asks ---
    def over(s, but=()):
        """What is still open when an answer ends is no longer asked, but for what a helper asks that goes on."""
        with s.lock: left = [x for x, m in s.asks.items() if (m.get('params') or {}).get('threadId') not in but]; [s.asks.pop(x) for x in left]
        for x in left: s.emit('request', id=x, kind='withdrawn')

    def asked(s, id, m, questions):
        with s.lock: s.asks[id] = m
        s.emit('request', id=id, kind='question', questions=questions)

    def request(s, m, k, q):
        m['turn'] = s.turn; id, may, always, note, parts = 'r%s' % m['id'], '', True, '', []
        if k == 'item/tool/requestUserInput':
            qs = q.get('questions') or []; ls = [o.get('label', '') for x in qs for o in x.get('options') or []]
            if len(qs) == 1 and qs[0]['id'].startswith('mcp_tool_call_approval'):
                f = lambda *w: next((l for l in ls if any(x in l.lower() for x in w)), None); m['labels'] = {'always': f('session'), 'no': f('deny', 'cancel', 'decline'), 'yes': next((l for l in ls if l.lower().startswith(('allow', 'approve')) and not any(x in l.lower() for x in ('session', 'always', 'don', 'again'))), None)}
                if m['labels']['yes']: may, always, parts = 'use this tool', bool(m['labels']['always']), [qs[0]['question']]
            elif qs and not any(x.get('isSecret') for x in qs): return s.asked(id, m, [{'q': x['question'], 'many': False, 'choices': [[o.get('label', ''), o.get('description', '')] for o in x.get('options') or []]} for x in qs])
        elif k == 'item/commandExecution/requestApproval':
            n = q.get('networkApprovalContext'); may, parts = 'type this into a command that runs' if q.get('kind') == 'writeStdin' else 'run this command', [q.get('command') or '']
            if n: may, note = 'use the network', 'A yes may release every request that waits for the same destination.'; parts.insert(0, 'Destination: %s, by %s' % (n.get('host'), n.get('protocol')))
        elif k == 'item/fileChange/requestApproval':
            may, parts = 'change these files', ['%s\n%s' % (c.get('path'), c.get('diff')) for c in s.files.get(q.get('itemId'), [])] or ['It does not say which.']
            if q.get('grantRoot'): always, may, note = False, 'write in this folder', 'A yes may hold for the whole folder until the program is started anew.'; parts.insert(0, q['grantRoot'])
        elif k == 'item/permissions/requestApproval': may, note, parts = 'have these wider rights', '“Allow once” gives them for this answer.', [json.dumps(q.get('permissions'), ensure_ascii=False, indent=1)]
        if not may or (k == 'item/tool/requestUserInput' and not m.get('labels')):
            s.put({'id': m['id'], 'error': {'code': -32601, 'message': 'not supported'}})
            return s.emit('request', id=id, kind='refused', why='It asked for something secret.' if 'questions' in q and any(x.get('isSecret') for x in q['questions']) else 'It asked in a way ViD’s app does not know: %s.' % k)
        with s.lock: s.asks[id] = m
        s.emit('request', id=id, kind='permission', may=may, why=q.get('reason') or '', text='\n\n'.join(x for x in parts if x), always=always, note=note)


def end(p):
    """The process and what it started: asked, then made to."""
    for g in (signal.SIGTERM, signal.SIGKILL):
        if p.poll() is not None: return
        try: os.killpg(p.pid, g); p.wait(3)
        except (OSError, subprocess.TimeoutExpired): pass
