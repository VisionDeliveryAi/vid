#!/usr/bin/env python3
"""Purpose: selftest fixture — the stand-ins for the two programs ViD's app drives, `claude` and `codex` by the name this file is called by (docs/specs/LOCAL-APP-SPEC.md, section 9).
They send the messages the real ones sent in the tries, in their form, with made-up content, and write down what they got: got.jsonl beside this file, a line for each start (its options, folder and
environment), message and answer. What they do on a message stands in plan.json beside it: {"<a part of the message>": [<step>, ...]}, else `Fine.` A step is a list:
  text <words> | half <words> (pieces with no end) | run <command> <reason> (a permission) | both <command> <command> (two at once) | ask <question tool's questions> | path <file> (reads it, a permission) |
  tool <name> <input> | wait <seconds> | work <words> <seconds> <how> (a command of that long, after which it takes in what was sent into this turn; how, claude alone: `misses`, it does not; `keeps`, and does not give it back either) | write <file> <text> | sit <what differs> (a sitting written now, for this conversation) | self <words or steps> (an answer that begins by itself a second later) | limit [<seconds till it is over>] | empty (this answer has nothing in it) | fail <why> | die <last line> | raw <message>
codex alone: net | files | folder | rights | input <questions> | approval (a tool's, as a question) | withdraw | odd | secret. state.json beside it, for each of the two: signed, plugin, gone (conversations it has no more), unsteered (codex: it takes nothing into a turn)."""
import json, os, queue, signal, sys, threading, time, urllib.request
HERE = os.path.dirname(os.path.abspath(sys.argv[0])); ME = os.path.basename(sys.argv[0]); A = sys.argv[1:]; L = threading.Lock()
def read(f, o):
    try: return json.load(open(os.path.join(HERE, f)))
    except (OSError, ValueError): return o
def got(kind, **k):
    with L, open(os.path.join(HERE, 'got.jsonl'), 'a') as f: f.write(json.dumps({'who': ME, 'kind': kind, 'pid': os.getpid(), **k}) + '\n')
def out(m):
    if m.get('subtype') == 'init': m = {**m, 'permissionMode': mode()}
    with L: sys.stdout.write(json.dumps(m) + '\n'); sys.stdout.flush()
ST = {'signed': True, 'plugin': '99.0.0', 'gone': [], **read('state.json', {}).get(ME, {})}
# what it may do, which the app looks at before a start, written down as `look` (APP-FIRST-START-SPEC), by state.json too: set (what the person has set, '' for nothing; one mode by default), deaf (no answer to the look),
# noauto (Auto is not to be had), aged (it does not know Auto)
def set_():
    """What is set for this folder, from the weakest to the strongest: the person's, then the project's own files."""
    a, l = lambda f: (read(os.path.join(os.getcwd(), '.claude', f), {}).get('permissions') or {}).get('defaultMode'), []
    for w, m in (('userSettings', ST.get('set', 'default')), ('projectSettings', a('settings.json')), ('localSettings', a('settings.local.json'))): m and l.append((w, m))
    return l
def mode():   # the one in force; from a project's files Claude Code takes these two not
    m = A[A.index('--permission-mode') + 1] if '--permission-mode' in A else next((m for w, m in reversed(set_()) if w == 'userSettings' or m not in ('auto', 'bypassPermissions')), 'default'); return 'default' if m == 'auto' and ST.get('noauto') else m
def steps(text): return next((v for k, v in read('plan.json', {}).items() if k in text), [['text', 'Fine.']])
def new(): n = read('count.json', 0) + 1; json.dump(n, open(os.path.join(HERE, 'count.json'), 'w')); return '%08d-1111-4111-8111-111111111111' % n
if A == ['--version']:
    if 'VID_APP' in os.environ: open(os.path.join(HERE, 'leaked'), 'w').close()   # the sign is for a conversation alone
    print('2.1.358 (Claude Code)' if ME == 'claude' else 'codex-cli 0.174.0'); sys.exit()
if A[:2] == ['auth', 'status']: print(json.dumps({'loggedIn': ST['signed'], 'authMethod': 'claude.ai'})); sys.exit()
def put(**k): s = read('state.json', {}); s[ME] = {**s.get(ME, {}), **k}; json.dump(s, open(os.path.join(HERE, 'state.json'), 'w'))
# what "Getting ViD ready" asks and presses (LOCAL-APP-INSTALLER-SPEC I6); silent: no answer; fails: the last line of a press that goes wrong; brings: the version an install or an update brings
if ST.get('silent') and A[:1] != ['--version']: got('silent', argv=A); time.sleep(300)
if A == ['login', 'status']: sys.exit(0 if ST['signed'] else 1)
if A[:3] == ['plugin', 'marketplace', 'list']: print(json.dumps([{'name': 'vid', 'source': 'github', 'repo': ST.get('from', 'VisionDeliveryAi/vid'), **ST.get('pin', {})}])); sys.exit()
if A[:1] == ['plugin'] and A[1] != 'list':
    got('line', argv=A)
    if ST.get('fails'): sys.stderr.write('Trying.\n%s\n' % ST['fails']); sys.exit(1)
    if A[1] in ('install', 'add', 'update'): put(plugin=ST.get('brings', '99.0.0'), path=ST.get('to'))
    sys.exit()
if A[:2] == ['plugin', 'list'] and ME == 'codex': print(json.dumps({'installed': [{'pluginId': 'vid@vid', 'version': ST['plugin'], 'installed': True, 'enabled': ST.get('on', True), 'marketplaceSource': {'sourceType': 'git', 'source': 'https://github.com/%s.git' % ST.get('from', 'VisionDeliveryAi/vid')}}] if ST['plugin'] else []})); sys.exit()
if A[:2] == ['plugin', 'list']: print(json.dumps([{'id': 'vid@vid', 'version': ST['plugin'], 'scope': 'user', 'enabled': ST.get('on', True), 'installPath': ST.get('path', '/nowhere')}] if ST['plugin'] else [])); sys.exit()
if '--strict-mcp-config' in A:
    got('look', argv=A, cwd=os.getcwd()); m = json.loads(sys.stdin.readline()); ST.get('deaf') and time.sleep(300)
    print(json.dumps({'type': 'control_response', 'response': {'subtype': 'success', 'request_id': m['request_id'], 'response': {'effective': {}, 'sources': [{'source': w, 'settings': {'permissions': {'defaultMode': v}}} for w, v in set_()] + [{'source': 'flagSettings', 'settings': {'disableAllHooks': True}}]}}} if m['request'] == {'subtype': 'get_settings'} else {})); sys.exit()
if ST.get('aged') and 'auto' in A: sys.stderr.write("error: option '--permission-mode <mode>' argument 'auto' is invalid. Allowed choices are default, plan.\n"); sys.exit(1)
mask = os.umask(0); os.umask(mask); got('start', argv=A, cwd=os.getcwd(), env=dict(os.environ), umask=mask)


def pieces(words, n=7): return [words[i:i + n] for i in range(0, len(words), n)]
def common(s, conv):
    if s[0] == 'wait': time.sleep(s[1])
    elif s[0] == 'write': os.makedirs(os.path.dirname(s[1]) or '.', exist_ok=True); open(s[1], 'w').write(s[2])
    elif s[0] == 'sit': os.makedirs('.vid/face', exist_ok=True); open('.vid/face/sitting.json', 'w').write(json.dumps({'format': 2, 'session': conv, 'written': time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime()), 'state': 'waiting', **s[1]}, separators=(',', ':')))
    elif s[0] == 'die': sys.stderr.write(s[1] + '\n'); sys.stderr.flush(); os._exit(1)
    else: return False
    return True


def claude():
    conv = A[A.index('--resume') + 1] if '--resume' in A else new(); sess = {'session_id': conv, 'uuid': 'u'}; n = [0]
    if conv in ST['gone']: sys.stderr.write('No conversation found with session ID: %s\n' % conv); sys.exit(1)
    s = json.load(open(A[A.index('--mcp-config') + 1]))['mcpServers']['vidapp']; got('file', mode=oct(os.stat(A[A.index('--mcp-config') + 1]).st_mode & 0o777), url=s['url'], key=s['headers']['X-Vid-Key'], timeout=s['timeout'])
    def mcp(method, **p): n[0] += 1; r = urllib.request.build_opener(urllib.request.ProxyHandler({})).open(urllib.request.Request(s['url'], json.dumps({'jsonrpc': '2.0', 'id': n[0], 'method': method, 'params': p}).encode(), {'Content-Type': 'application/json', **s['headers']}), timeout=100); return json.loads(r.read())['result']
    mcp('initialize', protocolVersion='2025-06-18', capabilities={}); assert mcp('tools/list')['tools'][0]['name'] == 'ask'
    signal.signal(signal.SIGINT, lambda *_: (got('stopped'), out({'type': 'result', 'subtype': 'error_during_execution', 'is_error': True, 'errors': ['aborted'], **sess}), os._exit(0)))
    def ask(tool, i, t='t'): r = json.loads(mcp('tools/call', name='ask', arguments={'tool_name': tool, 'input': i, 'tool_use_id': t})['content'][0]['text']); got('answer', to=i, answer=r); return r
    def use(tool, i, says=True):   # says: whether a sign of it comes after the answer
        n[0] += 1; t = 't%d' % n[0]; out({'type': 'assistant', 'message': {'id': 'm', 'role': 'assistant', 'content': [{'type': 'tool_use', 'id': t, 'name': tool, 'input': i}]}, 'parent_tool_use_id': None, **sess}); ask(tool, i, t)
        says and out({'type': 'user', 'message': {'role': 'user', 'content': [{'type': 'tool_result', 'tool_use_id': t, 'content': 'done'}]}, 'parent_tool_use_id': None, **sess})
    def text(words, end=True):
        ev = lambda e: out({'type': 'stream_event', 'event': e, 'parent_tool_use_id': None, **sess}); ev({'type': 'content_block_start', 'index': 0, 'content_block': {'type': 'text', 'text': ''}})
        for p in pieces(words): ev({'type': 'content_block_delta', 'index': 0, 'delta': {'type': 'text_delta', 'text': p}})
        if end: out({'type': 'assistant', 'message': {'id': 'm', 'role': 'assistant', 'content': [{'type': 'text', 'text': words}]}, 'parent_tool_use_id': None, **sess}); ev({'type': 'content_block_stop', 'index': 0})
    Q, keeps = queue.Queue(), []
    def hear():
        for l in sys.stdin:
            m = json.loads(l)
            if m['type'] != 'control_request': Q.put(m); continue
            u, l = m['request']['message_uuid'], []; got('unsay', id=u)
            with Q.mutex: l = [x for x in Q.queue if x.get('uuid') == u and not keeps]; [Q.queue.remove(x) for x in l]
            out({'type': 'control_response', 'response': {'subtype': 'success', 'request_id': m['request_id'], 'response': {'cancelled': bool(l), 'message_uuid': u}}})
        Q.put(None)
    def back(m): got('message', raw=m, conv=conv); '--replay-user-messages' in A and out({'type': 'user', 'message': m['message'], 'uuid': m.get('uuid', 'u'), 'isReplay': True, 'parent_tool_use_id': None, 'session_id': conv})
    def turn(l, m=None):
        out({'type': 'system', 'subtype': 'init', 'cwd': os.getcwd(), 'tools': ['Bash'], 'model': 'claude-opus-5-6', 'permissionMode': 'default', 'apiKeySource': ST.get('key', 'none'), 'claude_code_version': '2.1.358', **sess}); err = ''; m and back(m)
        for x in l:
            if common(x, conv): pass
            elif x[0] in ('text', 'half'): text(x[1], x[0] == 'text')
            elif x[0] == 'work':
                n[0] += 1; t, how = 'w%d' % n[0], x[3:]; keeps[:] = [1] if how == ['keeps'] else []; out({'type': 'assistant', 'message': {'id': 'm', 'role': 'assistant', 'content': [{'type': 'tool_use', 'id': t, 'name': 'Bash', 'input': {'command': 'work', 'description': x[1]}}]}, 'parent_tool_use_id': None, **sess}); time.sleep(x[2])
                out({'type': 'user', 'message': {'role': 'user', 'content': [{'type': 'tool_result', 'tool_use_id': t, 'content': 'done'}]}, 'parent_tool_use_id': None, **sess})
                while not how and not Q.empty(): back(Q.get())
                out({'type': 'system', 'subtype': 'status', 'status': 'requesting', **sess})
            elif x[0] == 'run': use('Bash', {'command': x[1], 'description': x[2]})
            elif x[0] == 'behind': threading.Thread(target=use, args=('Bash', {'command': x[1], 'description': 'In the background'}, False), daemon=True).start(); time.sleep(.4)
            elif x[0] == 'both': t = [threading.Thread(target=use, args=('Bash', {'command': c, 'description': 'One of two'})) for c in x[1:]]; [(a.start(), time.sleep(.2)) for a in t]; [a.join() for a in t]
            elif x[0] == 'path': use('Read', {'file_path': x[1]})
            elif x[0] == 'tool': use(x[1], x[2])
            elif x[0] == 'ask': use('AskUserQuestion', {'questions': x[1]})
            elif x[0] == 'self': threading.Timer(1, lambda w=x[1]: turn(w if isinstance(w, list) else [['text', w]])).start()
            elif x[0] == 'raw': out(x[1])
            elif x[0] == 'nothing': threading.Timer(.4, lambda: (out({'type': 'system', 'subtype': 'init', 'claude_code_version': '2.1.358', **sess}), time.sleep(.3), out({'type': 'result', 'subtype': 'success', 'is_error': False, 'num_turns': 0, 'result': '', **sess}))).start()   # an answer with nothing in it, begun by itself after a helper's end
            elif x[0] == 'limit': out({'type': 'rate_limit_event', 'rate_limit_info': {'status': 'rejected', 'resetsAt': int(time.time() + x[1]) if x[1:] else 1798455600, 'rateLimitType': 'seven_day'}, **sess}); err = 'You have reached your limit'
            elif x[0] == 'fail': err = x[1]
        out({'type': 'result', 'subtype': 'success', 'num_turns': 0 if ['empty'] in l else 1, 'is_error': bool(err), 'result': err, 'permission_denials': [], **sess})
    threading.Thread(target=hear, daemon=True).start()
    for m in iter(Q.get, None): turn(steps(m['message']['content']), m)


def codex():
    assert A == ['app-server'], A; S = {'conv': None, 'turn': None, 'n': 0, 'wait': {}, 'steer': [], 'stop': False}
    def tell(m, **p): out({'method': m, 'params': {'threadId': S['conv'], **p}, 'emittedAtMs': 1})
    def item(i): tell('item/started', item=i, turnId=S['turn']); tell('item/completed', item=i, turnId=S['turn'])
    def req(method, **p):
        S['n'] += 1; n = S['n']; S['wait'][n] = e = [threading.Event(), None]; out({'method': method, 'id': n, 'params': {'threadId': S['conv'], 'turnId': S['turn'], 'itemId': 'i%d' % n, **p}})
        while not e[0].wait(.05):
            if S['stop']: return
        got('answer', to=method, answer=e[1]); tell('serverRequest/resolved', requestId=n)
    def text(words, end=True, questions=None):
        S['n'] += 1; i = {'type': 'agentMessage', 'id': 'msg_%d' % S['n'], 'text': '', 'phase': 'commentary', 'questions': None}; tell('item/started', item=i)
        for p in pieces(words): tell('item/agentMessage/delta', itemId=i['id'], delta=p, turnId=S['turn'])
        if end: tell('item/completed', item={**i, 'text': words, 'questions': questions})
    def run_(c, why): req('item/commandExecution/requestApproval', kind='command', reason=why, command=c, cwd=os.getcwd(), availableDecisions=['accept'])
    def turn(l):
        S['turn'] = t = new(); S['stop'] = False; tell('turn/started', turn={'id': t, 'status': 'inProgress', 'error': None}); err = None
        for x in l:
            if S['stop']: break
            if x[0] == 'wait':
                e = time.time() + x[1]
                while time.time() < e and not S['stop']: time.sleep(.05)
            elif common(x, S['conv']): pass
            elif x[0] in ('text', 'half'): text(x[1], x[0] == 'text')
            elif x[0] == 'run': run_(x[1], x[2])
            elif x[0] == 'both': ts = [threading.Thread(target=run_, args=(c, 'One of two?')) for c in x[1:]]; [(a.start(), time.sleep(.2)) for a in ts]; [a.join() for a in ts]
            elif x[0] == 'ask':
                S['steer'] = []; text('I need to know something.', True, [{'title': q['question'], 'options': [o['label'] for o in q.get('options', [])]} for q in x[1]])
                while not S['steer'] and not S['stop']: time.sleep(.05)
            elif x[0] == 'net': req('item/commandExecution/requestApproval', kind='command', reason='Reach the shop?', command='fetch', networkApprovalContext={'host': 'shop.example', 'protocol': 'https'})
            elif x[0] in ('files', 'folder'):
                i = 'i%d' % (S['n'] + 1); tell('item/started', item={'type': 'fileChange', 'id': i, 'changes': [{'path': 'NOTES.md', 'kind': {'type': 'add'}, 'diff': '+a note'}], 'status': 'inProgress'}); req('item/fileChange/requestApproval', reason='Write the note?', **({'grantRoot': '/made/up/folder'} if x[0] == 'folder' else {}))
            elif x[0] == 'rights': req('item/permissions/requestApproval', permissions={'network': {'enabled': True}}, reason='Wider rights?', cwd='.')
            elif x[0] == 'input': req('item/tool/requestUserInput', questions=x[1], isBlocking=True)
            elif x[0] == 'secret': req('item/tool/requestUserInput', questions=[{'id': 'q', 'header': 'h', 'question': 'Your password?', 'isSecret': True, 'options': None}], isBlocking=True)
            elif x[0] == 'approval': req('item/tool/requestUserInput', questions=[{'id': 'mcp_tool_call_approval_c1', 'header': 'h', 'question': 'Allow the calendar tool to add a day?', 'options': [{'label': l, 'description': ''} for l in ('Allow', 'Allow for this session', 'Cancel')]}], isBlocking=True)
            elif x[0] == 'work': i = {'type': 'commandExecution', 'id': 'w%d' % S['n'], 'command': 'work'}; S['n'] += 1; tell('item/started', item=i, turnId=S['turn']); time.sleep(x[2]); tell('item/completed', item=i, turnId=S['turn'])
            elif x[0] == 'withdraw': S['n'] += 1; S['wait'][S['n']] = [threading.Event(), None]; out({'method': 'item/commandExecution/requestApproval', 'id': S['n'], 'params': {'threadId': S['conv'], 'itemId': 'w', 'command': 'touch w', 'reason': 'Withdrawn?'}}); time.sleep(1); tell('serverRequest/resolved', requestId=S['n'])
            elif x[0] == 'odd': req('item/something/new', what='a thing nobody knows')
            elif x[0] == 'raw': out(x[1])
            elif x[0] == 'limit': err = {'message': 'You have hit your usage limit.', 'codexErrorInfo': 'usageLimitExceeded'}; tell('account/rateLimits/updated', rateLimits={'primary': {'usedPercent': 100, 'resetsAt': 1798455600}, 'secondary': None})
            elif x[0] == 'fail': err = {'message': x[1], 'codexErrorInfo': 'other'}
        S['turn'] = None; tell('turn/completed', turn={'id': t, 'status': 'interrupted' if S['stop'] else 'failed' if err else 'completed', 'error': err})
    for line in sys.stdin:
        m = json.loads(line); k, p = m.get('method'), m.get('params') or {}
        if k is None: w = S['wait'].pop(m['id'], [threading.Event(), None]); w[1] = m.get('result', m.get('error')); w[0].set(); continue
        got('look' if k == 'config/read' else 'call', raw=m); r = {}
        if k == 'config/read':
            if ST.get('deaf'): continue
            own = os.path.join(p['cwd'], '.codex', 'config.toml'); r = {'config': {'model': None, 'approval_policy': ST.get('set', 'on-request') or None, 'sandbox_mode': open(own).read().split('sandbox_mode = "')[1].split('"')[0] if os.path.exists(own) else None}}
        if k == 'account/read': r = {'account': {'type': 'chatgpt'} if ST['signed'] else None, 'requiresOpenaiAuth': True}
        elif k == 'plugin/installed': r = {'marketplaces': [{'name': 'vid', 'plugins': [{'name': 'vid', 'enabled': True, 'installed': True, 'localVersion': ST['plugin']}] if ST['plugin'] else []}]}
        elif k in ('thread/start', 'thread/resume'):
            if p.get('threadId') in ST['gone'] and 'threadId' in p: out({'id': m['id'], 'error': {'code': -32600, 'message': 'no rollout found for thread id'}}); continue
            S['conv'] = p.get('threadId') or new(); r = {'thread': {'id': S['conv']}, 'model': 'gpt-6.3-astra'}
        elif k == 'turn/start': r = {'turn': {'id': 'x'}}
        elif k == 'turn/steer':
            if not S['turn'] or ST.get('unsteered'): out({'id': m['id'], 'error': {'code': -32600, 'message': 'no turn'}}); continue
            S['steer'].append(p['input'][0]['text'])
        elif k == 'turn/interrupt' and p['threadId'] != S['conv']: out({'method': 'turn/completed', 'params': {'threadId': p['threadId'], 'turn': {'id': p['turnId'], 'status': 'interrupted'}}})   # a helper's own answer
        elif k == 'turn/interrupt': S['stop'] = True
        if 'id' in m: out({'id': m['id'], 'result': r})
        if k == 'turn/start': threading.Thread(target=turn, args=(steps(p['input'][0]['text']),), daemon=True).start()


{'claude': claude, 'codex': codex}[ME]()
