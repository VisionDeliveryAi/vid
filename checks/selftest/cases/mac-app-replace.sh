#!/bin/sh
# Purpose: selftest case — ViD's window takes the newer one from the installed plugin (LOCAL-APP-INSTALLER-SPEC I8; section 6): put in its place in one step and opened again; never from another source than ViD's own repository, never an
# older or the same one; a zip that is cut, one whose content was changed, a window that does not start or is another version than it says, a folder that may not be written, and one macOS will not open leave the old one, whole, and it goes
# on with the app. It builds the window, off the screen, so it needs a Mac with swiftc, and skips elsewhere. Env: CHECKS.
# selftest-reads: the files app/mac/main.swift, app/mac/setup.py, checks/selftest/fixtures/mac-app.py — the window, built and run
set -eu
NAME=mac-app-replace; . "$CHECKS/selftest/fixtures/app.sh"
[ "$(uname -s)" = Darwin ] && command -v swiftc > /dev/null 2>&1 && xcode-select -p > /dev/null 2>&1 || { echo "$NAME: opens a window of macOS: needs a Mac with Apple's developer tools"; exit 77; }
{ cat "$CHECKS/selftest/fixtures/mac-app.py"; cat <<'P'; } > "$T/more.py"
tools(); program('claude'); APPS = T + '/Apps'; AT = APPS + '/ViD.app'; NEW = '99.0.0.0.0'; A = plugin(T + '/plug/' + NEW, NEW); os.mkdir(A + '/app/mac'); ZIP = A + '/app/mac/ViD.zip'; os.mkdir(APPS); n = [0]
def zipped(version=NEW, change=None, sign=True):
    """A new window of that version in the plugin, changed before or after it was signed."""
    n[0] += 1; d = '%s/new%d' % (T, n[0]); window(d + '/ViD.app', version)
    if change: change(d + '/ViD.app')
    if sign and change: do('codesign', '--force', '--sign', '-', d + '/ViD.app')
    if os.path.exists(ZIP): os.unlink(ZIP)
    do('ditto', '-c', '-k', '--keepParent', d + '/ViD.app', ZIP)
def plist(**k):
    def f(a): p = a + '/Contents/Info.plist'; x = plistlib.load(open(p, 'rb')); plistlib.dump({**x, **k}, open(p, 'wb'))
    return f
def old(): shutil.rmtree(AT, ignore_errors=True); window(AT); return tree(AT)
def stays(name, said=True, **s):
    """The old one is there, whole, still opens, and has gone on with the app."""
    was = old(); state(claude={'signed': True, 'plugin': NEW, 'path': A, **s}); W.open(AT, HANDS=T + '/again'); W.see(name + ': the app all the same', lambda: W.shown()[0] == 'page'); eq(name + ': the old one', tree(AT), was); eq(name + ': it starts', do(AT + '/Contents/MacOS/ViD', '--version'), '1.0.0.0.0\n')
    eq(name + ': it says so', 'could not be put in the place' in W.shown()[2], said); eq(name + ': nothing beside it', os.listdir(APPS), ['ViD.app']); ok(name + ': no other was opened', not os.path.exists(T + '/again')); W.hand('quit'); ok(name + ': quitting', W.closed())

zipped(); old(); state(claude={'signed': True, 'plugin': NEW, 'path': A}); W.open(AT, HANDS=T + '/again'); ok('the old one ends', W.closed(60)); until('the new one is opened', lambda: os.path.exists(T + '/again')); eq('in its place', open(T + '/again').read(), NEW + ' ' + AT); eq('the new one is there', do(AT + '/Contents/MacOS/ViD', '--version'), NEW + '\n'); eq('and alone', os.listdir(APPS), ['ViD.app']); os.unlink(T + '/again'); until('it has ended', lambda: AT not in do('ps', '-axww', '-o', 'command='))
stays('from another repository', False, **{'from': 'someone/vid'}); zipped('1.0.0.0.0'); stays('the same one', False); zipped('0.9.0.0.0'); stays('an older one', False)
def after(a): open(a + '/Contents/Resources/setup.py', 'a').write('\n# more\n')
zipped(change=after, sign=False); stays('changed after it was signed')
def dead(a): write(a + '/Contents/MacOS/ViD', '#!/bin/sh\nexit 1\n', 0o755)
zipped(change=dead); stays('one that does not start')
def liar(a): write(a + '/Contents/MacOS/ViD', '#!/bin/sh\necho 98.0.0.0.0\n', 0o755)
zipped(change=liar); stays('one that is another version')
write(T + '/brief.swift', 'import Cocoa\nif CommandLine.arguments.contains("--version") { print("%s"); exit(0) }\nDispatchQueue.main.asyncAfter(deadline: .now() + 1) { exit(1) }\nNSApplication.shared.setActivationPolicy(.prohibited); NSApp.run()\n' % NEW); do('swiftc', '-o', T + '/brief', T + '/brief.swift')
def brief(a): shutil.copy(T + '/brief', a + '/Contents/MacOS/ViD')
zipped(change=brief); stays('one that opens and ends soon')
def runs(a): write(a + '/Contents/MacOS/ViD', '#!/bin/sh\ntouch %s/ran\necho %s\n' % (T, NEW), 0o755); do('codesign', '--force', '--sign', '-', a); after(a)
zipped(change=runs, sign=False); stays('one that is not whole'); ok('and it was never run', not os.path.exists(T + '/ran'))
zipped(change=plist(LSMinimumSystemVersion='99.0')); stays('one macOS does not open')
zipped(); b = bytearray(open(ZIP, 'rb').read()); z = zipfile.ZipFile(ZIP).getinfo('ViD.app/Contents/MacOS/ViD'); b[z.header_offset + 5000:z.header_offset + 5400] = b'x' * 400; open(ZIP, 'wb').write(b); stays('a zip that is damaged')
open(ZIP, 'wb').write(b[:len(b) // 2]); stays('a zip cut short', False)
zipped(); old(); os.chmod(APPS, 0o555); atexit.register(os.chmod, APPS, 0o755); state(claude={'signed': True, 'plugin': NEW, 'path': A}); W.open(AT, HANDS=T + '/again'); W.see('a folder that may not be written: the app', lambda: W.shown()[0] == 'page'); ok('it says so', 'could not be put in the place' in W.shown()[2]); eq('the old one', do(AT + '/Contents/MacOS/ViD', '--version'), '1.0.0.0.0\n'); W.hand('quit'); ok('quitting', W.closed())
P
app_case < "$T/more.py"
echo 'mac-app-replace: ok'
