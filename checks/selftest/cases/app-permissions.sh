#!/bin/sh
# Purpose: selftest case — permissions in ViD's app (LOCAL-APP-SPEC R12, R10; section 9, 4 and 5), on both stand-in programs: each line of R12's table pressed and typed, and what the program gets for it; two at once; an old button; a "yes" begun before
# the request was on the page; no "always" where the program has none; a tool's approval that comes as a question; what the adapter does not know, or a secret, is refused and said. Env: CHECKS.
# selftest-reads: the files app/vid-app.py, app/claude.py, app/codex.py — the app itself, run
set -eu
NAME=app-permissions; . "$CHECKS/selftest/fixtures/app.sh"
app_case <<'P'
start(); CMD = 'touch "a file"\necho $HOME && echo ok'; LONG = '\n'.join('line %d' % n for n in range(6300)) + '\nthe last line'
plan(late=[['wait', .8], ['run', CMD, 'Make a file']], run=[['run', CMD, 'Make a file'], ['text', 'Done.']], star=[['run', 'ls *.md', 'Look'], ['text', 'Done.']], both=[['both', 'touch one', 'touch two'], ['text', 'Done.']], long=[['run', LONG, 'Long'], ['text', 'Done.']], path=[['path', '/made/up/file']],
     other=[['tool', 'NotebookEdit', {'cell': 3, 'new_source': '<b>x</b>'}]], net=[['net']], files=[['files']], folder=[['folder']], rights=[['rights']], tool=[['approval']], odd=[['odd'], ['text', 'Went on.']], secret=[['secret']], draw_back=[['withdraw'], ['text', 'Without it.']])
for who in ('claude', 'codex'):
    P.call('/api/set', k='spec', v=who); P.new('Permissions with ' + who); C = who == 'claude'; i = lambda: P.st['open']
    yes = {'behavior': 'allow', 'updatedInput': {'command': CMD, 'description': 'Make a file'}} if C else {'decision': 'accept'}
    rule = [{'type': 'addRules', 'rules': [{'toolName': 'Bash', 'ruleContent': CMD}], 'behavior': 'allow', 'destination': 'session'}]; always = {**yes, 'updatedPermissions': rule} if C else {'decision': 'acceptForSession'}
    for how in (lambda: P.press('yes'), lambda: P.say('yes'), lambda: P.say(' YES! ')): x = P.asked('run it'); eq(who + ': what it shows', (x['may'], x['why'], x['text'], x['always'], x['hid']), ('run this command', 'Make a file', CMD, True, False)); n = i(); eq('taken', how(), {}); eq(who + ': yes', P.went(n), yes)
    for how in (lambda: P.press('always'), lambda: P.say('Always.')): P.asked('run it'); n = i(); how(); eq(who + ': always', P.went(n), always)
    P.asked('run it'); n = i(); P.press('no'); eq(who + ': no', P.went(n), {'behavior': 'deny', 'message': 'No'} if C else {'decision': 'decline'}); eq('said so', P.items[n]['done'], 'Not allowed')
    P.asked('run it'); n = i(); before = len(got())
    for w in ('ok', 'yes, but quickly', 'yes yes', 'now', 'nothing', 'always and ever'): ok('%s: “%s” is no answer' % (who, w), 'no' in P.say(w))
    P.look(); eq(who + ': nothing went, and it stays open', (len(got()), P.st['open'], P.items[n]['open']), (before, n, True)); w = 'No, put it in “other”/\nplease'; P.say(w); a = P.went(n)
    if C: eq('the words go as the reason', a, {'behavior': 'deny', 'message': w})
    else: eq('declined', a, {'decision': 'decline'}); eq('the words follow', [c['raw']['params']['input'][0]['text'] for c in got('call') if c['raw']['method'] == 'turn/steer'][-1:], [w])
    ok(who + ': an old button does nothing', all('no' in P.press(k, n) for k in ('yes', 'always', 'no')))
    # a text begun before the request was on the page is not its answer, and comes back
    P.call('/api/field', id=P.id, to='', text='yes', n=P.st['n']); P.say('run it'); P.call('/api/field', id=P.id, to='', text='yes', n=P.st['n']); P.asks(); n = i(); ok(who + ': begun before', 'no' in P.say('yes', to='')); P.look(); ok('still open, the text stands', P.items[n]['open'] and P.st['fields'] == {'': 'yes'})
    P.call('/api/field', id=P.id, to='r%d' % n, text='no wa', n=P.st['n']); P.press('no'); P.went(n); eq(who + ': both texts come back', P.st['fields'], {'': 'no wa\nyes'}); P.call('/api/field', id=P.id, to='', text='', n=P.st['n'])
    P.call('/api/field', id=P.id, to='', text='', n=P.st['n']); P.say('late'); P.say('waits'); P.asks(); n = i(); P.call('/api/field', id=P.id, to='r%d' % n, text='no, but', n=P.st['n']); P.call('/api/take', id=P.id, n=P.look()['heldn'][0]); eq(who + ': a text taken back leaves the answer that is being written', P.look()['fields'], {'': 'waits', 'r%d' % n: 'no, but'}); P.press('no'); P.idle(); P.call('/api/field', id=P.id, to='', text='', n=P.st['n'])
    # two at once: one after the other
    P.say('both'); P.see('both wait', lambda: P.st['more'] == 1); n = i(); m = next(k for k, x in enumerate(P.items) if x.get('open') and k != n); eq('the first first', P.items[n]['text'], 'touch one'); ok(who + ': the second waits its turn', 'no' in P.press('yes', m)); P.press('no', n); P.see('the second', lambda: i() == m); ok(who + ': a “yes” typed for the one before is not for this one', 'no' in P.say('yes', to='r%d' % n)); P.look(); ok('it stays open', i() == m); P.press('yes', m); P.went(m); eq(who + ': each its own', [('deny' in str(a['answer']) or 'decline' in str(a['answer'])) for a in got('answer')[-2:]], [True, False])
    x = P.asked('long one'); eq(who + ': nothing is left out', x['text'], LONG); P.press('no'); P.idle()
P.call('/api/set', k='spec', v='claude'); P.new('What only Claude Code sends'); x = P.asked('star'); ok('no “always” with a *', not x['always'] and 'no' in P.press('always') and 'no' in P.say('always') and P.items[P.st['open']]['open']); P.press('no'); P.idle()
plan(behind=[['behind', 'touch b'], ['text', 'The rest is done.']], path=[['path', '/made/up/file']], other=[['tool', 'NotebookEdit', {'cell': 3, 'new_source': '<b>x</b>'}]])
P.say('behind'); P.see('the answer ended', lambda: P.texts()[-1] == 'The rest is done.' and not P.st['busy']); n = P.st['open']; ok('what a helper asks stays open after it', n is not None and P.items[n]['open']); P.press('yes', n); P.see('answered', lambda: got('answer')[-1]['to']['command'] == 'touch b'); eq('and gets its answer', got('answer')[-1]['answer']['behavior'], 'allow')
for w in ('', 'no, use the other file'):
    P.say('behind'); P.see('it asks', lambda: P.st['open'] is not None and not P.st['busy']); n = P.st['open']; g = len(got('answer'))
    if w: P.say(w); P.see('it has the answer', lambda: len(got('answer')) > g); time.sleep(.2)
    os.kill(got('message', 'claude')[-1]['pid'], signal.SIGKILL); P.see('it ended', lambda: (P.st['state'] or {}).get('k') == 'gone'); eq('no buttons of a program that is gone', (P.st['open'], P.items[n]['open']), (None, False)); eq('and no words lost', P.look()['fields'].get('', ''), w); P.call('/api/field', id=P.id, to='', text='', n=P.st['n']); eq('one can go on', P.say('go on'), {}); P.idle()
P.say('behind'); P.see('again', lambda: P.st['open'] is not None and not P.st['busy']); P.call('/api/stop', id=P.id); P.see('Stop closes it too', lambda: P.st['open'] is None); time.sleep(.5); x = P.asked('path'); eq('a file', (x['may'], x['text']), ('read this file', '/made/up/file')); P.press('yes'); P.idle(); x = P.asked('other'); eq('an unknown tool, whole', (x['may'], x['text'], x['always']), ('use “NotebookEdit”', 'cell: 3\n\nnew_source: <b>x</b>', False)); P.press('no'); P.idle()
plan(net=[['net']], files=[['files']], folder=[['folder']], rights=[['rights']], tool=[['approval']], odd=[['odd'], ['text', 'Went on.']], secret=[['secret']], draw_back=[['withdraw'], ['text', 'Without it.']])
P.call('/api/set', k='spec', v='codex'); P.new('What only Codex sends'); last = lambda: got('answer')[-1]['answer']
def both(word, check, yes, always):
    x = P.asked(word); check(x); P.press('yes'); P.idle(); eq(word + ': yes', last(), yes); P.asked(word); r = P.press('always')
    if always: P.idle(); eq(word + ': always', last(), always); P.asked(word)
    else: ok(word + ': no always', 'no' in r and not x['always'])
    P.press('no'); P.idle()
both('net', lambda x: ok('the network: %r' % x, 'shop.example' in x['text'] and 'https' in x['text'] and 'release every request' in x['note']), {'decision': 'accept'}, {'decision': 'acceptForSession'})
both('files', lambda x: eq('the files', x['text'], 'NOTES.md\n+a note'), {'decision': 'accept'}, {'decision': 'acceptForSession'}); both('folder', lambda x: ok('the folder', x['text'].startswith('/made/up/folder') and 'whole folder' in x['note']), {'decision': 'accept'}, None)
W = {'network': {'enabled': True}}; both('rights', lambda x: ok('the rights', '"enabled": true' in x['text'] and 'for this answer' in x['note']), {'permissions': W, 'scope': 'turn'}, {'permissions': W, 'scope': 'session'}); eq('none', last(), {'permissions': {}, 'scope': 'turn'})
T = lambda l: {'answers': {'mcp_tool_call_approval_c1': {'answers': [l]}}}; both('tool', lambda x: eq('a tool’s approval', (x['ask'], x['text']), ('permission', 'Allow the calendar tool to add a day?')), T('Allow'), T('Allow for this session')); eq('not allowed', last(), T('Cancel'))
for w in ('odd', 'secret'): P.say(w); P.idle(); ok(w + ': refused', last()['code'] == -32601); ok(w + ': and said', any('was refused' in t for t in P.texts('line')[-1:]))
x = P.asked('draw back'); n = P.st['open']; P.see('withdrawn', lambda: not P.items[n]['open']); eq('withdrawn', P.items[n]['done'], 'No longer asked: nothing was run.'); P.idle()
P
echo 'app-permissions: ok'
