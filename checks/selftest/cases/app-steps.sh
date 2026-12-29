#!/bin/sh
# Purpose: selftest case — the steps of an answer in plain words (APP-WORKING-SPEC W4 to W6; section 5, 3), from messages as both programs send them, with made-up content: the person's file by its name, ViD's own and the project's
# records by their kind, a program's own sentence unless it names a path, a file that is not the person's or a tool; an ended step no longer stands there, of several the last that still runs; helpers by their number; a key across the
# cut is hidden whole. Env: CHECKS.
# selftest-reads: the files app/vid-app.py, app/claude.py, app/codex.py — the app itself, run
set -eu
NAME=app-steps; . "$CHECKS/selftest/fixtures/app.sh"
app_case <<'P'
import re
W, Y, S = 'ViD is working', 'Your turn', 'Stopped'
use = lambda id, name, up=None, **i: ['raw', {'type': 'assistant', 'message': {'content': [{'type': 'tool_use', 'id': id, 'name': name, 'input': i}]}, 'parent_tool_use_id': up}]
over = lambda id, up=None: ['raw', {'type': 'user', 'message': {'content': [{'type': 'tool_result', 'tool_use_id': id, 'content': 'x'}]}, 'parent_tool_use_id': up}]
tasks = lambda *k: ['raw', {'type': 'system', 'subtype': 'background_tasks_changed', 'tasks': [{'task_id': str(n), 'task_type': t} for n, t in enumerate(k)]}]
item = lambda m, id, type, thread=None, **f: ['raw', {'method': 'item/' + m, 'params': {'item': {'type': type, 'id': id, **f}, **({'threadId': thread} if thread else {})}}]
start()
for who in ('claude', 'codex'):
    P.call('/api/set', k='spec', v=who); forget(); plan(); P.new('A page for the choir ' + who); C = who == 'claude'; F = P.st['folder']; write(F + '/Choir brief.md', 'x'); write(T + '/mine/list.txt', 'x'); os.symlink('/etc/hosts', F + '/out.md'); key = 'gh' + 'p_' + 'A1b2C3d4' * 5; O = ROOT + '/skills/vid-init/SKILL.md'; said = []; GO = 'go on, with %s/mine/list.txt' % T
    # one at a time: it stands there while it runs, and no longer
    def step(name, l, want, end):
        plan(**{GO: [*l, ['wait', .8], *end, ['wait', .6]]}); P.say(GO); P.see('%s, %s: %r' % (who, name, want), lambda: P.st['now']['words'] == want, 6); P.see('%s, %s: over' % (who, name), lambda: P.st['now']['words'] == 'Thinking', 6); said.extend(P.st['steps']); P.idle()
    # many in one answer: what was done so far
    def steps(l):
        plan(**{GO: [e for _, a, _, b in l for e in (a, b)] + [['wait', .3]]}); P.say(GO); P.idle(); g = [w for _, w, n in P.st['steps'] for _ in range(n)]; [eq('%s, %s' % (who, n), g[i] if i < len(g) else g, w) for i, (n, _, w, _) in enumerate(l)]; said.extend(P.st['steps'])
    files = [('their file', F + '/Choir brief.md', 'Reading Choir brief.md'), ('one they named', T + '/mine/list.txt', 'Reading list.txt'), ('one from elsewhere', '/etc/hosts', 'Reading a file'), ('a link out', F + '/out.md', 'Reading a file'), ('ViD’s own', O, 'Reading its instructions'), ('the records', F + '/.vid/RUN', 'Reading the project’s records'), ('a drawing', F + '/.vid/design/draft/P01.dc.html', 'Looking at the drawings'), ('a picture', '/tmp/x/shot.png', 'Looking at a picture')]
    if C:
        rd = lambda f: use('a', 'Read', file_path=f); step('their file', [rd(files[0][1])], files[0][2], [over('a')])
        steps([(n, rd(f), w, over('a')) for n, f, w in files] + [(n, l, w, over('a')) for n, l, w in (('writing', use('a', 'Edit', file_path=F + '/PRD.md'), 'Writing PRD.md'), ('drawing', use('a', 'Write', file_path=F + '/design/a.html'), 'Drawing'), ('its own words', use('a', 'Bash', command='sh x', description='Save the opening words'), 'Save the opening words'), ('no words', use('a', 'Bash', command='sh /x/y.sh'), 'Running a command'),
                        ('a path in them', use('a', 'Bash', command='x', description='Read /etc/hosts now'), 'Running a command'), ('a file of ViD’s in them', use('a', 'Bash', command='x', description='Look at SKILL.md'), 'Running a command'), ('an inner name in them', use('a', 'Bash', command='x', description='Load ToolSearch first'), 'Running a command'), ('their file in them', use('a', 'Bash', command='x', description='Count the lines of Choir brief.md'), 'Count the lines of Choir brief.md'),
                        ('a key across the cut', use('a', 'Bash', command='x', description='w ' * 95 + key), ('w ' * 95 + '•' * 8)[:200]), ('an unknown tool', use('a', 'AnInnerName'), 'Working'))])
        step('two at once', [use('a', 'Bash', command='x', description='The first'), use('b', 'Bash', command='x', description='The second'), ['wait', .3], over('b')], 'The first', [over('a')]); step('one that goes on, told of twice', [use('a', 'Agent', description='Look at the harms', run_in_background=True), tasks('local_agent'), ['wait', .2]], 'A helper is at work', [over('a'), tasks()]); step('two helpers', [use('a', 'Agent', description='Look at the harms'), use('b', 'Agent', description='Read it blind'), use('c', 'Bash', 'a', command='x', description='Its own step')], '2 helpers are at work', [over('a'), over('b')])
        ok('a helper’s step is in what was done, as one', 'Its own step (a helper)' in [w for _, w, _ in said]); step('the same again', [use(x, 'Read', file_path=O) for x in 'abc'], 'Reading its instructions', [over(x) for x in 'abc']); eq('equal ones are counted', said[-1][1:], ['Reading its instructions', 3])
    else:
        act = lambda *l: dict(command='sh /x/y.sh', commandActions=[dict(type=t, command='x', **({'path': p, 'name': os.path.basename(p)} if p else {})) for t, p in l])
        rd = lambda f: item('started', 'a', 'commandExecution', **act(('read', f))); end = item('completed', 'a', 'x'); step('their file', [rd(files[0][1])], files[0][2], [end])
        steps([(n, rd(f), w, end) for n, f, w in files] + [(n, item('started', 'a', t, **f), w, end) for n, t, f, w in (('a search', 'commandExecution', act(('search', '')), 'Searching the files'), ('a folder', 'commandExecution', act(('listFiles', '')), 'Looking at the folder'), ('unknown', 'commandExecution', act(('read', '/etc/hosts'), ('unknown', '')), 'Running a command'), ('two files', 'commandExecution', act(('read', F + '/a.md'), ('read', F + '/b.md')), 'Reading 2 files'), ('writing', 'fileChange', dict(changes=[{'path': F + '/PRD.md', 'diff': 'x'}]), 'Writing PRD.md'), ('an unknown kind', 'anInnerName', {}, 'Working'))])
        h = lambda k, n: item('started', '%s-%s' % (k, n), 'subAgentActivity', kind=k, agentThreadId=n); step('two helpers', [h('started', 'x'), item('completed', 'started-x', 'subAgentActivity', kind='started', agentThreadId='x'), h('started', 'y'), item('completed', 'started-y', 'subAgentActivity', kind='started', agentThreadId='y'), item('started', 'c', 'commandExecution', 'x', **act(('search', '')))], '2 helpers are at work', [h('completed', 'x'), h('completed', 'y')]); step('one of them broken off', [h('started', 'v'), item('completed', 'started-v', 'subAgentActivity', kind='started', agentThreadId='v'), h('started', 'w'), item('completed', 'started-w', 'subAgentActivity', kind='started', agentThreadId='w'), h('interrupted', 'w'), item('completed', 'interrupted-w', 'subAgentActivity', kind='interrupted', agentThreadId='w')], 'A helper is at work', [h('completed', 'v')]); ok('a helper’s step', 'Searching the files (a helper)' in [w for _, w, _ in said])
    bad = [w for _, w, _ in said if re.search(r'/|SKILL|ToolSearch|\bsh\b|InnerName|' + key[:12], w)]; eq(who + ': nothing inner in what was done', bad, [])
P
echo 'app-steps: ok'
