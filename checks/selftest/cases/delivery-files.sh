#!/bin/sh
# Purpose: selftest case — what ViD's app reads for the pages of delivery (DELIVERY-PAGES-SPEC D2, D7, D8, D11; section 5, 2 and 5): whose pages, by ViD's own mark of the mode; each file missing, half written or not JSON; a name that is
# not on the list, and a link out of the project; the three states of `run`, with both programs; the DevAgents and their states; an engineer's trail; an engineer's folder counts as a project; nothing is written into the project. Env: CHECKS.
# selftest-reads: the files app/vid-app.py, app/delivery.py, checks/selftest/fixtures/delivery.py — the app itself, run
set -eu
NAME=delivery-files; . "$CHECKS/selftest/fixtures/app.sh"
{ cat "$CHECKS/selftest/fixtures/delivery.py"; cat <<'P'; } | app_case
def get(name, port=None): u = P.files.split('/'); return raw(int(u[2].split(':')[1]), 'GET', '/' + u[3] + '/plan/' + name, '')
def served():
    s, b, h = get('delivery.js'); eq('it is served', s, 200); ok('as a script that may load nothing', "default-src 'none'" in h['Content-Security-Policy']); return json.loads(b.decode()[len('window.DELIVERY='):].rstrip().rstrip(';'))
def folder(n): f = T + '/' + n; os.makedirs(f + '/.git'); write(f + '/PRD.md', 'x'); return f
# whose pages
A = folder('jobs'); w = delivery_(A, 'auto'); P.open(start(A)); t0 = tree(A); d = served()
eq('GitHub auto', (d['reader'], d['run'], d['copy'], d['unread'], d['failed']), ('auto', 'none', False, [], [])); eq('its files, as ViD wrote them', [d['console'], d['list'], d['asked']], [w['console'], w['list'], w['asked']])
eq('no other name', [get(n)[0] for n in ('console.json', 'delivery.js/x', '../face/console.json', 'delivery.py', 'panel-make.mjs', 'trail/D-1.js', 'trail/..%2F..%2Fx.js')], [404] * 7); eq('and what the page is made of', [get(n)[0] for n in ('panel.js', 'delivery-pages.js', 'delivery.css')], [200] * 3)
for k in ('console', 'list', 'asked'):
    delivery_(A, 'auto', **{k: None}); d = served(); eq(k + ' is not there', (k in d, d['unread']), (False, [])); delivery_(A, 'auto', **{k: '{"format":1,"wri'}); d = served(); eq(k + ' is half written', (k in d, d['unread']), (False, [k])); delivery_(A, 'auto', **{k: b'\xff\xfe'.decode('latin-1')}); eq(k + ' is no JSON', served()['unread'], [k])
delivery_(A, 'auto'); write(A + '/.vid/console.failed', '2026-11-28T06:20:00Z the console could not be posted\n\n'); eq('what could not be posted', served()['failed'], ['2026-11-28T06:20:00Z the console could not be posted']); os.unlink(A + '/.vid/console.failed')
# a link leads nowhere: of a file, and of a folder
write(T + '/out/list.json', w['list']); os.unlink(A + '/.vid/face/list.json'); os.symlink(T + '/out/list.json', A + '/.vid/face/list.json'); d = served(); eq('a link out of the project', ('list' in d, d['unread'], 'console' in d), (False, [], True)); os.unlink(A + '/.vid/face/list.json'); shutil.move(A + '/.vid/face', T + '/face'); os.symlink(T + '/face', A + '/.vid/face'); d = served(); eq('its folder is a link', [k in d for k in ('console', 'list', 'asked')], [False] * 3); os.unlink(A + '/.vid/face'); shutil.move(T + '/face', A + '/.vid/face'); delivery_(A, 'auto')
eq('nothing is written into the project', tree(A), t0)
# who has the build: no mark, another conversation's, this chat's; never the design round's
write(A + '/.vid/lock-session', 'another\n'); eq('another conversation', served()['run'], 'elsewhere'); P.say('hello'); P.idle(); conv = [o['conv'] for o in got('message', 'claude')][-1]
write(A + '/.vid/lock-session', conv + '\n'); eq('this one', served()['run'], 'here'); P.say('/vid:vid-design draw'); P.idle(); des = [o['conv'] for o in got('message', 'claude')][-1]; ok('a round of its own', des != conv); write(A + '/.vid/lock-session', des + '\n'); eq('the design round has no build', served()['run'], 'elsewhere')
# words for the field: turned back to ViD, nothing sent, nothing said over another's build
n = len(got('message')); r = P.call('/api/words', id=P.id); eq('not while another has the build', (r, P.look()['to']), ({'no': 'elsewhere'}, 'design')); r = P.call('/api/words', id=P.id, anyway=True); eq('at the person’s word', (r, P.look()['to'], P.texts('line')[-1]), ({'was': 'design'}, 'spec', 'Back to ViD')); os.unlink(A + '/.vid/lock-session'); eq('no mark', (P.call('/api/words', id=P.id), served()['run']), ({'was': 'spec'}, 'none')); eq('and nothing is sent', len(got('message')), n)
P.call('/api/set', k='spec', v='codex'); d = served(); eq('Codex takes no answer of delivery', (d['copy'], P.call('/api/words', id=P.id)), (True, {'no': 'elsewhere'})); P.call('/api/set', k='spec', v='claude')
# what the page is told, and when: one number of all files, one of the list alone
was = P.look()['delivery']; ok('two numbers', len(was) == 2 and all(was)); time.sleep(.02); l = again(w['list']); l['todo'] = []; delivery_(A, 'auto', list=l); P.see('a changed list, within three seconds', lambda: P.st['delivery'][0] != was[0] and P.st['delivery'][1] != was[1], 3); was = P.st['delivery']; time.sleep(.02); delivery_(A, 'auto', list=l, asked=None); P.see('another file', lambda: P.st['delivery'][0] != was[0], 3)
# the DevAgents ViD knows, which of them has started, and which one it waits for
write(A + '/.vid/tw/settings', 'repo: example/jobs\ndevagent: s | token: s | stage | model: claude-one\ndevagent: Mia T | token: mia-t | model: gpt-one\ndevagent: u\n'); write(A + '/.vid/round/devagents', 's\tlive\t2026-11-28T06:00:00Z\nmia-t\twaiting\t\n'); write(A + '/.vid/decide/flags', 'devagent-waiting mia-t\nother x\n'); d = served(); eq('its repository', d['repo'], 'example/jobs')
eq('each of them', [(x['name'], x['first'], x['model'], x['state'], x['due']) for x in d['devagents']], [('s', True, 'claude-one', 'live', False), ('Mia T', False, 'gpt-one', 'waiting', True), ('u', False, '', '', False)])
# one that is being taken off, stopped: named, and no stop of nobody's; one that is taken off and works is ViD's own page's
write(A + '/.vid/round/devagents', 's\tlive\ts\nold-t\tretiring\tOld T\nv\tretiring\tv\n'); write(A + '/.vid/decide/flags', 'devagent-stopped old-t stopped-old-t-2\n'); d = served(); eq('one being taken off', ([(x['name'], x['stopped']) for x in d['devagents']], d['stopped']), ([('s', False), ('Mia T', False), ('u', False), ('Old T', True)], False))
# the other readers
B = folder('hand'); w = delivery_(B, 'manual'); P.open(start(B)); d = served(); eq('GitHub manual', (d['reader'], 'console' in d, d['list'], 'asked' in d), ('manual', False, w['list'], False)); write(B + '/.vid/plan/setup', 'setup-answered key=github-mode value="manual"\nsetup-answered key=github-mode value="auto"\n'); eq('the newest answer counts', served()['reader'], 'auto')
write(B + '/.vid/spec-folder', 'x'); eq('a change to the spec', served()['reader'], 'spec'); C = folder('plain'); os.makedirs(C + '/.vid'); P.open(start(C)); eq('not begun', (served()['reader'], P.st['delivery']), ('', ['', '']))
E_ = T + '/eng'; delivery_(E_, 'engineer'); P.open(start(E_)); eq('an engineer’s folder is a project', (P.look()['folder'], served()['reader']), (E_, 'engineer')); os.path.exists(E_ + '/.vid') and fail('something was written into it')
x = again(MADE['eng']); x['cardsDir'] = 'cards-one'; delivery_(E_, 'engineer', console=x); write(E_ + '/.vid-watch/cards-one/0.json', {'trace': ['a']}); write(E_ + '/.vid-watch/secret.json', {'no': 1}); eq('one trail', json.loads(get('trail/0.js')[1].decode()[len('window.DELIVERY_TRAIL='):].rstrip().rstrip(';')), {'dir': 'cards-one', 'k': '0', 'trail': {'trace': ['a']}}); eq('and no other file', [get(n)[0] for n in ('trail/1.js', 'trail/..%2Fsecret.js', 'trail/0', 'trail/.js')], [404] * 4)
P
echo 'delivery-files: ok'
