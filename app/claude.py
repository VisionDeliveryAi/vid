"""Purpose: ViD's app, the adapter for Claude Code (docs/specs/LOCAL-APP-SPEC.md, R16): six calls, seven kinds of event, nothing else passes.
serves: both
One long process for each open conversation, messages in and out as stream-json. It asks for a permission through a tool that this file serves on
an address of its own; that address takes questions only, and its key stands in a file only the person can read (R12, R18)."""
import hmac, json, os, secrets, signal, subprocess, threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

NAME, VERB, SITE = 'Claude Code', '/', 'https://code.claude.com/docs/en/setup'
SIGNIN = 'claude auth login'
PLUGIN = ['claude plugin marketplace add VisionDeliveryAi/vid', 'claude plugin install vid@vid']
RENEW = ['claude plugin marketplace update vid', 'claude plugin update vid@vid']
RESUME, TRIED = 'claude --resume %s', '2.1.358'
PAGELINKS = True   # here ViD asks whether it may publish its pages, and an approval waits for that answer (R13, 4)
OFTEN = True       # its requests carry the link "How often it asks" (R12)
UNSAYS = True      # a message on its way into the running answer can be withdrawn
AGAIN = True       # when helpers that went on are done, it writes again by itself
DELIVERY = [['/vid:vid-develop', 'ViD’s own agents build it on this computer'], ['/vid:vid-run', 'It is built through GitHub tickets']]
DELIVERY_NOTE = ''
MAY = [{'key': 'mode', 'label': '', 'options': [
    ['', 'As set in Claude Code', 'ViD passes nothing on. If you never set it there, it asks before most things. In a terminal it would then start in Auto.', ''],
    ['default', 'Manual', 'It asks before it changes files, before most commands, and before it reads outside the project: 142 times in one try, up to the system.', ''],
    ['acceptEdits', 'Accept edits', 'It changes files in the project without asking, and asks before most commands.', ''],
    ['plan', 'Plan', 'It reads and plans, and changes nothing.', ''],
    ['auto', 'Auto', 'It asks rarely: a check of its own looks at each action. Some dangerous removals are refused where a terminal asks.', ''],
    ['dontAsk', 'Don’t ask', 'It never asks. What would need your yes is not done.', ''],
    ['bypassPermissions', 'Bypass permissions', 'It does everything without asking, with almost no checks.', 'Claude Code advises this only on a computer or in a container that is closed off from the internet. Nothing asks you any more.']]}]

# what the person is asked once, before it first starts, where nothing is chosen or set (APP-FIRST-START-SPEC): the button, what it means, and what a press stands for
FIRST = [['Auto (recommended)', 'It rarely asks you. A check of its own looks at risky steps and can refuse them.', {'mode': 'auto'}],
         ['Manual', 'It asks before it changes files, before most commands, and before it reads outside the project. That can be more than a hundred times in one spec.', {'mode': 'default'}]]
NOT_AUTO = 'Claude Code does not allow Auto here and works in Manual, so it asks often. Your organization, the model or a setting can be the reason.'
TOO_OLD = 'This Claude Code is too old for Auto. Update it, or choose Manual in the settings.'


def look(env, folder, run):
    """The mode that is set in Claude Code itself for this folder, asked without a message; '' for none, None where it is not known. Without the switches it would run the folder's hooks and servers."""
    o = run(['claude', '-p', '--input-format', 'stream-json', '--output-format', 'stream-json', '--verbose', '--strict-mcp-config', '--settings', '{"disableAllHooks":true}'], env, folder, json.dumps({'type': 'control_request', 'request_id': 'look', 'request': {'subtype': 'get_settings'}}) + '\n', 10)
    l = next((r['response'].get('sources') for r in ((load(x) or {}).get('response') or {} for x in (o or '').splitlines() if '"control_response"' in x) if r.get('subtype') == 'success'), None)
    if l is None: return None
    set_ = [(x.get('source'), ((x.get('settings') or {}).get('permissions') or {}).get('defaultMode')) for x in l]   # from the weakest to the strongest
    return next((m for w, m in reversed(set_) if m and not (w in ('projectSettings', 'localSettings') and m in ('auto', 'bypassPermissions'))), '')   # these two Claude Code ignores there


def check(env, folder, run):
    """Installed, signed in, and ViD's plugin with it."""
    v = run(['claude', '--version'], env)
    if v is None: return {'here': False}
    a, p = load(run(['claude', 'auth', 'status'], env)), load(run(['claude', 'plugin', 'list', '--json'], env, folder))
    mine = [x for x in p or [] if x.get('id', '').startswith('vid@') and x.get('enabled') and (x.get('scope') == 'user' or folder and x.get('projectPath') == folder)]
    new = max(mine, key=lambda x: number(x.get('version')), default=None)
    return {'here': True, 'version': v.split(' ')[0].strip(), 'signed': (a or {}).get('loggedIn'), 'key': 'key' in str((a or {}).get('authMethod', '')).lower(),
            'plugin': new and new.get('version') if p is not None else '?', 'path': new and new.get('installPath')}


HELPERS, PLANS, WITH = 'Working with its helpers', 'Planning its steps', ('Agent', 'Task')
KINDS = {'Bash': 'Running a command', 'Skill': 'Reading its instructions', 'ToolSearch': 'Looking for the right tool', 'WebSearch': 'Searching the web', 'WebFetch': 'Reading a web page', 'Grep': 'Searching the files', 'Glob': 'Searching the files', 'AskUserQuestion': 'Asking you', 'Agent': HELPERS, 'Task': HELPERS,
         'SendMessage': HELPERS, 'ListAgents': HELPERS, 'TaskOutput': 'Waiting for work in the background', 'BashOutput': 'Waiting for work in the background', 'TodoWrite': PLANS, 'TaskCreate': PLANS, 'TaskUpdate': PLANS, 'TaskList': PLANS}


def doing(name, i):
    """What a step is: the program's own sentence for it, or the file, else what kind of step it is, and never an inner name."""
    kind = KINDS.get(name) or ('Using a tool' if name.startswith('mcp__') else 'Working')
    if name in ('Read', 'Write', 'Edit', 'MultiEdit', 'NotebookEdit') and (i.get('file_path') or i.get('notebook_path')): return {'files': [str(i.get('file_path') or i['notebook_path'])], 'act': 'read' if name == 'Read' else 'write'}
    return {'words': str(name in ('Bash', *WITH) and i.get('description') or kind), 'free': name in ('Bash', *WITH), 'else': kind, 'with': name in WITH}


def load(x):
    try: return json.loads(x)
    except (TypeError, ValueError): return None


def narrated(m):
    """What it says in the middle of its work and stream-json gives as thinking, by the block's place: only what the line itself marks as said, `narration_block_indexes` beside `message`. Its other thinking is never shown."""
    c, i = m['message']['content'], m.get('narration_block_indexes')
    if not isinstance(i, list) or not all(type(x) is int and 0 <= x < len(c) for x in i): return {}
    return {x: t for x in i if c[x].get('type') == 'thinking' and (t := str(c[x].get('thinking') or '').rstrip('\r\n')).strip()}


def number(v): return [int(x) if x.isdigit() else 0 for x in str(v).split('-')[0].split('.')]


class Talk:
    def __init__(s, folder, name, may, env, keep, emit):
        s.folder, s.name, s.may, s.env, s.keep, s.emit = folder, name, may, env, keep, emit
        s.p = s.file = s.srv = s.cur = None; s.sent = False; s.n = s.stops = s.mine = 0; s.open, s.passed = {}, set(); s.lock, s.one, s.pipe = threading.Lock(), threading.Lock(), threading.Lock()
    stopped = property(lambda s: s.stops != s.mine)   # Stop was pressed after the message that goes out now

    # --- the calls ---
    def send(s, text, n):   # n: how often Stop had been pressed when the message was taken; one more, and it no longer goes out
        with s.one:
            p, s.mine = s.p, n
            if p and p.stopped: p.wait()   # the one that was stopped is let go first
            if s.stopped: return
            if not p or p.poll() is not None: s.start()
            if not s.stopped: s.sent = True; s.put(s.p, {'type': 'user', 'message': {'role': 'user', 'content': text}})

    def into(s, text, id):
        """A message into the running answer, while a command runs: the program takes it in when that ends. False: it does not go out. Else a step tells one of two: `arrived`, it was taken in, or `back`, it was not and never will be:
        what the program has not taken in when it asks the model on is withdrawn, or it would begin an answer of its own with it, maybe just after ViD has asked something. It may come even so, with the answer after this one; then `arrived` comes there."""
        p = s.p
        with s.lock:
            if not p or p.stopped or p.poll() is not None or not p.gap: return False
            p.into.add(id)
            try: s.put(p, {'type': 'user', 'message': {'role': 'user', 'content': text}, 'uuid': id}); return True
            except OSError: p.into.discard(id); return False

    def unsay(s, id):
        """Withdraws it, when the program has not taken it in yet."""
        p = s.p
        try: p and id in p.into and s.put(p, {'type': 'control_request', 'request_id': 'unsay ' + id, 'request': {'subtype': 'cancel_async_message', 'message_uuid': id}})
        except OSError: pass

    def put(s, p, m):
        with s.pipe: p.stdin.write(json.dumps(m) + '\n'); p.stdin.flush()

    def stop(s):
        p = s.p; s.stops += 1
        if p and p.poll() is None: p.stopped = True; p.send_signal(signal.SIGINT); threading.Timer(8, end, [p]).start()
        else: s.emit('end', how='stopped')

    def answer(s, id, how, words=''):
        with s.lock: q = s.open.pop(id, None)
        if not q: return False
        i = q['ask'].get('input') or {}
        if how == 'no': a = {'behavior': 'deny', 'message': words}
        elif how == 'reply': a = {'behavior': 'allow', 'updatedInput': {**i, 'answers': {}, 'response': words}}
        else: a = {'behavior': 'allow', 'updatedInput': i}
        if how == 'always': a['updatedPermissions'] = [{'type': 'addRules', 'rules': [{'toolName': q['ask']['tool_name'], 'ruleContent': i['command']}], 'behavior': 'allow', 'destination': 'session'}]
        q['answer'] = a; q['ready'].set(); q['done'].wait(10); return q.get('sent', False)

    def close(s):
        p, s.closing = s.p, True
        if p and p.poll() is None:
            try: p.send_signal(signal.SIGINT); p.stdin.close()
            except OSError: pass
            try: p.wait(5)
            except subprocess.TimeoutExpired: end(p)
        s.tidy()

    # --- the process ---
    found = ''   # the mode the look found, when nothing is passed on
    closing = False
    def start(s):
        s.tidy(); s.serve()
        a = ['claude', '-p', '--input-format', 'stream-json', '--output-format', 'stream-json', '--verbose', '--include-partial-messages', '--replay-user-messages', '--mcp-config', s.file, '--permission-prompt-tool', 'mcp__vidapp__ask']
        a += (['--permission-mode', s.may['mode']] if s.may.get('mode') else []) + (['--resume', s.name] if s.name else [])
        s.p = subprocess.Popen(a, cwd=s.folder, env=s.env, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE, encoding='utf-8', errors='replace', start_new_session=True); s.p.stopped = s.p.gap = False; s.p.into = set()   # gap: a command runs, after which a message is taken in
        s.err = []; t = threading.Thread(target=lambda e=s.p.stderr, k=s.err: [k.append(l.strip()) for l in e if l.strip()], daemon=True); t.start()
        threading.Thread(target=s.read, args=(s.p, t), daemon=True).start()

    def read(s, p, errs):
        busy = fail = told = less = False; here, behind, waits, new = set(), 0, 0, None   # the helpers the answer waits for, and those that go on; commands in the background; an answer it began by itself
        think, kept = 0, []   # thinking begun in the stream whose line has not come: its words may be meant for the person, so the pieces of the text after it wait
        def helpers(): s.emit('step', words='', helpers=len(here) + behind, waits=waits)
        def free():
            for k in kept: s.emit('piece', **k)
            kept.clear()
        for line in p.stdout:
            m = load(line)
            if not isinstance(m, dict): continue
            t, helper = m.get('type'), m.get('parent_tool_use_id'); s.emit('step', words='')
            if t == 'user' and m.get('isReplay'):   # given back: the conversation has it now. A helper's report comes back so too, and is no message of the person's
                if m.get('uuid') in p.into: p.into.discard(m['uuid']); s.emit('step', words='', arrived=m['uuid'])
                continue
            r = m.get('response') or {} if t == 'control_response' else {}; w = str(r.get('request_id')).rpartition('unsay ')[2]
            if w in p.into and (r.get('response') or {}).get('cancelled') is True: p.into.discard(w); s.emit('step', words='', back=w)
            if t == 'system' and m.get('status') == 'requesting' or t == 'result' or t == 'stream_event' and not helper and (m['event'].get('delta') or {}).get('stop_reason') not in (None, 'tool_use'):
                with s.lock: p.gap, left = False, list(p.into)
                for w in left: s.unsay(w)
            if new:   # after its helpers it may begin once more and end at once, with nothing in it: that is no answer
                f, new = new, None
                if t == 'result' and m.get('num_turns') == 0 and not m.get('is_error'): busy = False; continue
                s.emit('conversation', **f)
            if t == 'system' and m.get('subtype') == 'init':
                busy, fail = True, False; s.name = m['session_id']; f = {'name': s.name, 'version': m.get('claude_code_version'), 'model': m.get('model'), 'key': m.get('apiKeySource', 'none') != 'none'}
                if not less and m.get('permissionMode') == 'default' and 'auto' in (s.may.get('mode'), s.found): f['line'], less = NOT_AUTO, True   # it says nothing of it by itself
                if s.sent: s.emit('conversation', **f)
                else: new = f
            elif t == 'stream_event' and not helper:
                e = m.get('event', {})
                if e.get('type') == 'content_block_start' and e.get('content_block', {}).get('type') == 'text': s.n += 1; s.cur = 'c%d' % s.n
                elif e.get('type') == 'content_block_start' and e.get('content_block', {}).get('type') == 'thinking': think += 1
                elif e.get('delta', {}).get('type') == 'text_delta' and s.cur: kept.append({'id': s.cur, 'text': e['delta']['text']}); think or free()
            elif t == 'assistant':
                said = {} if helper else narrated(m)
                for i, c in enumerate(m['message']['content']):
                    if c.get('type') == 'thinking' and not helper:
                        id = '%s:%d' % (m.get('uuid'), i)
                        if id in s.passed: continue   # the same line again
                        if i in said: s.passed.add(id); s.emit('text', id=id, text=said[i])
                        think = max(think - 1, 0); think or free()
                    elif c.get('type') == 'text' and not helper:
                        think = 0; kept.clear()
                        if not s.cur: s.n += 1; s.cur = 'c%d' % s.n
                        s.emit('text', id=s.cur, text=c['text']); s.cur = None
                    elif c.get('type') == 'tool_use':
                        p.gap = p.gap or not helper and c['name'] != 'AskUserQuestion'   # what stands behind a question would read as its answer
                        if c['name'] in WITH and not helper and (c.get('input') or {}).get('run_in_background') is not True: here.add(c['id']); helpers()
                        s.emit('step', id=c['id'], helper=bool(helper), **doing(c['name'], c.get('input') or {}))
            elif t == 'user' and isinstance((m.get('message') or {}).get('content'), list):
                for c in m['message']['content']:
                    if c.get('type') == 'tool_result': s.emit('step', words='', id=c.get('tool_use_id'), over=True); c.get('tool_use_id') in here and (here.discard(c['tool_use_id']), helpers())
            elif t == 'system' and m.get('subtype') == 'background_tasks_changed': behind, waits = (sum(x.get('task_type') == k for x in m.get('tasks') or []) for k in ('local_agent', 'local_bash')); helpers() if behind or waits or busy else threading.Timer(1, helpers).start()   # the last one is done: it mostly begins again at once
            elif t == 'rate_limit_event' and (m.get('rate_limit_info') or {}).get('status') == 'rejected': s.emit('limit', until=m['rate_limit_info'].get('resetsAt'))
            elif t == 'result':
                think = 0; kept.clear(); here.clear(); helpers(); busy = s.sent = False; told = p.stopped; s.cur = None; fail = bool(m.get('is_error')); why = str(m.get('result') or ' '.join(map(str, m.get('errors') or [])) or m.get('subtype') or '')
                if p.stopped or not (fail and s.closing): s.emit('end', how='stopped' if p.stopped else 'failed' if fail else 'done', why=why if fail else '', lost=lost(why) if fail else False, empty=not fail and m.get('num_turns') == 0)   # empty: it begins so after a reopening, and the real answer comes by itself. An answer the app's own end broke is no failure: the next opening says that ViD was closed (LAST-FIXES-22, 3)
        p.wait(); errs.join(2)
        with s.lock: p.gap, left = False, list(p.into); p.into.clear()
        for w in left: s.emit('step', words='', back=w)   # it ended first
        if s.p is p: s.p = None; s.let_go()
        if s.closing: return
        if p.stopped: told or s.emit('end', how='stopped')
        elif fail and (behind or waits): behind = waits = 0; helpers()   # its end was told, but not that what went on beside it is gone too
        elif not fail: s.emit('end', how='gone', why=TOO_OLD if any("argument 'auto' is invalid" in l for l in s.err) else (s.err or ['it said nothing'])[-1], lost=lost(' '.join(s.err)), idle=not busy)

    # --- the tool it asks for a permission ---
    def serve(s):
        key, me = secrets.token_hex(24), s

        class H(BaseHTTPRequestHandler):
            protocol_version = 'HTTP/1.1'
            def log_message(x, *a): pass
            def out(x, code, body=b''): x.send_response(code); x.send_header('Content-Type', 'application/json'); x.send_header('Content-Length', str(len(body))); x.end_headers(); x.wfile.write(body)
            def right(x): return x.headers.get('Host') == '127.0.0.1:%d' % me.srv.server_port and hmac.compare_digest(x.headers.get('X-Vid-Key', '').encode(), key.encode())
            def do_GET(x): x.out(405 if x.right() else 403)
            def do_DELETE(x): x.out(200 if x.right() else 403)
            def do_POST(x):
                body = x.rfile.read(int(x.headers.get('Content-Length') or 0)); b = load(body)
                if not x.right(): return x.out(403)
                if not isinstance(b, dict) or 'id' not in b: return x.out(202)
                k, q, r = b.get('method'), None, {}
                if k == 'initialize': r = {'protocolVersion': b['params']['protocolVersion'], 'capabilities': {'tools': {}}, 'serverInfo': {'name': 'vidapp', 'version': '0'}}
                elif k == 'tools/list': r = {'tools': [{'name': 'ask', 'description': 'Asks the person for a permission', 'inputSchema': {'type': 'object'}}]}
                elif k == 'tools/call': q = me.ask(b['params'].get('arguments') or {}); r = {'content': [{'type': 'text', 'text': json.dumps(q['answer'])}]}
                try: x.out(200, json.dumps({'jsonrpc': '2.0', 'id': b['id'], 'result': r}).encode()); ok = True
                except OSError: ok = False
                if q: q['sent'] = ok; q['done'].set()
        s.srv = ThreadingHTTPServer(('127.0.0.1', 0), H); s.srv.daemon_threads = True; threading.Thread(target=s.srv.serve_forever, daemon=True).start()
        s.file = os.path.join(s.keep, 'ask-%s.json' % secrets.token_hex(6)); fd = os.open(s.file, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600)
        os.write(fd, json.dumps({'mcpServers': {'vidapp': {'type': 'http', 'url': 'http://127.0.0.1:%d/ask' % s.srv.server_port, 'headers': {'X-Vid-Key': key}, 'timeout': 86400000}}}).encode()); os.close(fd)

    def ask(s, a):
        q = {'ask': a, 'ready': threading.Event(), 'done': threading.Event(), 'answer': {'behavior': 'deny', 'message': 'The app was closed.'}}
        with s.lock: s.n += 1; id = 'r%d' % s.n; s.open[id] = q
        t, i = a.get('tool_name') or '?', a.get('input') if isinstance(a.get('input'), dict) else {}
        if t == 'AskUserQuestion': s.emit('request', id=id, kind='question', questions=[{'q': x.get('question', ''), 'many': bool(x.get('multiSelect')), 'choices': [[o.get('label', ''), o.get('description', '')] for o in x.get('options') or []]} for x in i.get('questions') or []])
        else:
            i = dict(i); may, said = {'Bash': 'run this command', 'Read': 'read this file', 'Write': 'write this file', 'Edit': 'change this file', 'WebFetch': 'open this web page', 'WebSearch': 'search the web', 'Skill': 'use this skill'}.get(t, 'use “%s”' % t), i.pop('description', '')
            always = t == 'Bash' and '*' not in str(i.get('command', '*')) and not i.get('dangerouslyDisableSandbox')
            parts = [str(i.pop(k)) for k in ('command', 'file_path', 'url', 'query', 'skill') if k in i]
            if 'new_string' in i: parts += ['Instead of:\n' + str(i.pop('old_string', '')), 'It would stand there:\n' + str(i.pop('new_string'))]
            if 'content' in i: parts.append(str(i.pop('content')))
            parts += ['%s: %s' % (k, v if isinstance(v, str) else json.dumps(v, ensure_ascii=False)) for k, v in i.items()]
            s.emit('request', id=id, kind='permission', may=may, why=said, text='\n\n'.join(parts), always=always)
        q['ready'].wait(); return q

    def let_go(s):
        """What was open is over: nothing is run."""
        with s.lock: left = list(s.open.values()); s.open.clear()
        for q in left: q['ready'].set()

    def tidy(s):
        s.let_go()
        if s.srv: s.srv.shutdown(); s.srv.server_close(); s.srv = None
        if s.file:
            try: os.unlink(s.file)
            except OSError: pass
            s.file = None


def lost(why): return 'No conversation found' in why


def end(p):
    """The process and what it started: asked, then made to."""
    for g in (signal.SIGTERM, signal.SIGKILL):
        if p.poll() is not None: return
        try: os.killpg(p.pid, g); p.wait(3)
        except (OSError, subprocess.TimeoutExpired): pass
