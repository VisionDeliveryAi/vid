#!/bin/sh
# Purpose: selftest case — speaking to ViD's window on a Mac (APP-VOICE-SPEC V1, V2): a recording made by `say` goes the way of the microphone, and plain words of it reach the app's page, and its field at a press of "Speak"; a stop, also
# one while macOS asks or before the recogniser has started, and the window closed, minimised, hidden or on its other page: the microphone is off and the end is told, once; a page that is loaded anew is told nothing of what was before; "no" to the microphone, and none
# there; no sound, and sound without words: each end with its reason (V7). A frame, another address and another word start nothing. Without macOS 26 or its English the window does not say that it can, and the rest is skipped. No microphone is in the window that is built here, and it is never on the
# screen. Env: CHECKS.
# selftest-reads: the files app/mac/main.swift, app/page.js, checks/selftest/fixtures/mac-app.py, checks/selftest/fixtures/mac-app.swift — the window, built and run
set -eu
NAME=mac-app-voice; . "$CHECKS/selftest/fixtures/app.sh"
mac_tools
{ cat "$CHECKS/selftest/fixtures/mac-app.py"; cat <<'P'; } > "$T/more.py"
NEW = '99.0.0.0.0'; A = plugin(T + '/plug/' + NEW, NEW); APP = window(T + '/ViD.app'); tools(); program('claude'); state(claude={'signed': True, 'plugin': NEW, 'path': A, 'to': A, 'brings': NEW})
write(T + '/can.swift', 'import Speech\nif #available(macOS 26, *) { let l = await SpeechTranscriber.installedLocales; print(SpeechTranscriber.isAvailable && l.contains { $0.identifier(.bcp47) == "en-US" }) } else { print(false) }\n'); can = do('swift', T + '/can.swift').strip().endswith('true')
page = lambda x: W.js(x, 'page'); W.open(APP); W.see('the app', lambda: W.shown()[0] == 'page' and page('!!document.querySelector("#what")')); time.sleep(1); eq('the window can where this Mac can', W.hand('mic'), [False, 0, can]); eq('the button is there then, and only then', page('[...document.querySelectorAll("button")].filter(b => b.textContent === "Speak").length'), int(can))
if not can: W.hand('quit'); print(NAME + ': this Mac has no macOS 26 or not its English: the window does not say that it can, and the rest is not looked at'); os._exit(77)
WORDS = 'Please show the yellow garden on the first page. After that, open the window in the morning.'; do('say', '-v', 'Samantha', '-o', T + '/a.wav', '--data-format=LEI16@22050', WORDS)
EAR = 'window.told = []; window.voice = x => { told.push(x); }; 1'; told = lambda: page('window.told'); ends = lambda: [x['end'] for x in told() if 'end' in x]; heard = lambda: next((x['said'] + x['now'] for x in reversed(told()) if 'said' in x), '').lower(); on = lambda: W.hand('mic')[0]; n = lambda: W.hand('mic')[1]
def post(w): page('webkit.messageHandlers.voice.postMessage(%s); 1' % w)
def begin(says='yes', *how):
    W.hand('speak %s %s/a.wav' % (says, T)); [W.hand(x) for x in how]; page(EAR); post('"start"')
asks = lambda: any('asks' in x for x in told()); levels = lambda: [x['level'] for x in told() if 'level' in x]
def over(name, why=''): W.see(name + ': the end', ends); time.sleep(.4); eq(name + ': once, and why', ends(), [why]); eq(name + ': the microphone', on(), False)

# in the page: a press, the words in the field, a second press
W.hand('speak yes %s/a.wav' % T); BTN = '[...document.querySelectorAll("button")].find(b => b.textContent === "%s").click(); 1'; page(BTN % 'Speak'); W.see('the words stand in the field', lambda: 'morning' in page('document.querySelector("#what").value').lower()); page(BTN % 'Stop'); W.see('and it is over', lambda: page('!document.querySelector("#what").readOnly')); eq('the microphone is off', on(), False); v = page('document.querySelector("#what").value').lower(); ok('plain words of it: ' + v, sum(w in v for w in ('yellow', 'garden', 'first page', 'window', 'morning')) >= 4)
# the channel alone: the words, the end, and a second start that has its own
begin(); W.see('words, while it is spoken', lambda: 'garden' in heard()); ok('the microphone is on', on()); eq('no end yet', ends(), []); post('"stop"'); over('a stop'); post('"stop"'); time.sleep(.3); eq('a stop too many', ends(), ['']); begin(); W.see('a second time', lambda: 'garden' in heard()); post('"stop"'); over('the second')
# macOS asks (V7): told at once; a stop ends it at once, also when macOS never answers, and a late yes starts nothing
k = n(); begin('wait'); W.see('the page is told that macOS is asking', asks); post('"stop"'); W.see('the end at once', ends, 1); W.hand('allow'); over('a stop first', 'asked'); time.sleep(5.5); eq('and no second end after the five seconds', ends(), ['asked']); begin('wait'); W.see('it asks', asks); W.hand('away closed'); W.hand('allow'); over('the window closed first', 'asked'); begin('yes', 'zeros 9'); post('"stop"'); over('a stop at once', 'early')
eq('nothing was heard then', levels(), []); k = n(); begin('wait'); W.see('it asks', asks); post('"stop"'); over('no answer from macOS', 'asked'); eq('the microphone was not on', n(), k); begin(); W.see('and a new start', lambda: 'garden' in heard()); eq('allowed: nothing is asked', asks(), False); W.hand('allow'); post('"stop"'); over('the new one')
begin('wait'); W.see('it asks', asks); W.hand('allow'); W.see('a yes: words', lambda: 'garden' in heard()); post('"stop"'); over('after the yes')
# out of sight
for w in ('closed', 'minimised', 'hidden', 'ready'): begin(); W.see(w + ': it listens', lambda: 'garden' in heard()); W.hand('away ' + w); eq(w + ': off at once', on(), False); over(w); k = n(); w == 'ready' and (page(EAR), post('"start"'), over('a start out of sight', 'early'), eq('nothing is on', n(), k), W.hand('away page'))
begin('no'); over('refused', 'no'); begin('none'); over('no microphone', 'none')
# the sound (V7): of one channel; how loud it is, as it is spoken, and nothing for zeros; before the recogniser has started nothing is lost; without sound, or without words, the end says so
begin('yes', 'one'); W.see('one channel', lambda: 'morning' in heard()); l = levels(); ok('the loudness follows it: %s to %s of %d' % (min(l), max(l), len(l)), len(l) > 20 and 0 < min(l) < max(l) / 5 and max(l) <= 1); time.sleep(1); m = len(levels()); time.sleep(.5); eq('zeros are no sound', len(levels()), m); post('"stop"'); over('one channel')
begin('yes', 'hold 2'); W.see('sound before the recogniser', levels, 1.5); eq('no words yet', heard(), ''); W.see('the first words are there', lambda: 'yellow' in heard() and 'garden' in heard()); post('"stop"'); over('held')
begin('yes', 'hold 3'); W.see('sound', levels, 2); time.sleep(1.5); post('"stop"'); eq('off at once', on(), False); over('a stop before the recogniser has started'); ok('what was said is written down: ' + heard(), 'yellow' in heard())
begin('yes', 'hold 3'); W.see('sound', levels, 2); time.sleep(1.5); W.hand('unplug'); eq('off with the microphone', on(), False); over('the microphone goes', 'error'); ok('what was said before is written down: ' + heard(), 'yellow' in heard()); begin('yes', 'zeros 9'); W.see('it is on', on); W.hand('unplug'); over('it goes before any sound', 'none')
begin('yes', 'hold 9'); W.see('sound', levels, 2); post('"stop"'); over('the recogniser comes too late', 'late')
begin('yes', 'zeros 60'); time.sleep(3); eq('zeros: no sound is told', (levels(), ends()), ([], [])); W.see('and it ends by itself', ends, 6); over('zeros', 'silent'); eq('with the name of the microphone', told()[-1].get('mic'), 'Test microphone'); begin('yes', 'zeros 60'); time.sleep(2.5); post('"stop"'); W.see('at once', ends, 1); over('a stop after zeros', 'silent')
begin('yes', 'zeros 2'); W.see('zeros until someone speaks', lambda: 'garden' in heard()); post('"stop"'); over('late sound')
begin('yes', 'second'); time.sleep(1); eq('the other channel alone is no sound', levels(), []); post('"stop"'); over('the other channel', 'early')
import random, struct, wave; f = wave.open(T + '/noise.wav', 'wb'); f.setparams((1, 2, 22050, 0, 'NONE', '')); f.writeframes(b''.join(struct.pack('<h', random.randint(-60, 60)) for _ in range(22050 * 4))); f.close(); W.hand('speak yes %s/noise.wav' % T); page(EAR); post('"start"'); W.see('noise', lambda: len(levels()) > 30); post('"stop"'); over('noise without words', 'unheard')
# who else asks: another word, a frame of the page, another address
k = n(); W.hand('speak yes %s/a.wav' % T); page(EAR)
for w in ('"Start"', '"start "', '"begin"', '["start"]', '{start: 1}', '1', '"claude-install"'): post(w)
page('const f = document.createElement("iframe"); f.srcdoc = "<p>x</p>"; f.onload = () => { f.contentWindow.webkit.messageHandlers.voice.postMessage("start"); window.sent = 1; }; document.body.append(f); 1'); W.see('the frame has asked', lambda: page('window.sent')); home = W.hand('home http://127.0.0.1:1'); post('"start"'); time.sleep(.6); eq('nothing was started', (n(), told(), ran()), (k, [], [])); W.hand('home ' + home)
# another project, opened from outside while it listens: the end comes to the page before it goes
begin(); page('window.voice = x => { told.push(x); sessionStorage.setItem("last", JSON.stringify(x)); }; 1'); W.see('it listens', lambda: 'garden' in heard()); W.hand('heard open %s/' % home); eq('off at once', on(), False); W.see('the other page', lambda: page('!!document.querySelector("#what") && !window.told')); eq('it had its end', json.loads(page('sessionStorage.getItem("last")'))['end'], '')
# the page loaded anew while it listens: off, and it hears nothing of the one before
begin(); W.see('it listens', on); page('location.reload(); 1'); W.see('off with the page', lambda: not on()); W.see('it is there again', lambda: page('!!document.querySelector("#what") && !window.told')); page(EAR); time.sleep(5.5); eq('nothing of the one before', [x for x in told() if 'can' not in x], []); W.hand('quit'); ok('quitting', W.closed())
P
app_case < "$T/more.py"
echo 'mac-app-voice: ok'
