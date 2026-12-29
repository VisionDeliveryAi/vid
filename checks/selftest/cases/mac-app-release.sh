#!/bin/sh
# Purpose: selftest case — ViD's window belongs to its release (LOCAL-APP-INSTALLER-SPEC I1, I3; section 6): the version in plugin.json, in README.md's line, in install.sh and in ViD.zip is one; the checksum in the script is the zip's; and the
# zip is made from the sources that lie beside it: it names the sum over them, and holds its two files word for word. All that everywhere, with python3. On a Mac it is whole, signed by itself and for both kinds of chips; and with the
# same swiftc that made it, making it again gives the same zip. Behind in any of it: `sh app/mac/build.sh`, on a Mac, writes them all. Env: CHECKS.
# selftest-reads: the files README.md, .claude-plugin/plugin.json, app/mac/ — the release's own
set -eu
R=$CHECKS/..; [ -d "$R/app" ] || { echo 'mac-app-release: no app/ beside checks/ (a project layout)'; exit 77; }
command -v python3 > /dev/null 2>&1 || { echo 'mac-app-release: needs python3'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
python3 - "$R" "$T/by" <<'P'
import hashlib, json, plistlib, re, sys, zipfile
R, M = sys.argv[1], sys.argv[1] + '/app/mac/'; read = lambda f: open(f, 'rb').read(); bad = []
def eq(what, a, b): a == b or bad.append('%s: %s, not %s' % (what, a, b))
V = json.loads(read(R + '/.claude-plugin/plugin.json'))['version']; s = read(M + 'install.sh').decode(); z = zipfile.ZipFile(M + 'ViD.zip'); p = plistlib.loads(z.read('ViD.app/Contents/Info.plist'))
lines = re.findall(r'https://raw\.githubusercontent\.com/VisionDeliveryAi/vid/([^/\s]*)/app/mac/install\.sh', read(R + '/README.md').decode())
eq('the line in README.md', set(lines), {'v' + V}); eq('the version in install.sh', re.findall(r'^  VERSION=([^;]*);', s, re.M), [V]); eq('the version in ViD.zip', (p['ViDVersion'], p['CFBundleShortVersionString']), (V, V))
eq('the checksum in install.sh', re.findall(r'SUM=([0-9a-f]*)$', s, re.M), [hashlib.sha256(read(M + 'ViD.zip')).hexdigest()])
eq('the source of ViD.zip', p['ViDSource'], hashlib.sha256(b''.join(read(M + f) for f in ('main.swift', 'setup.py', 'setup.html', 'icon.png', 'build.sh'))).hexdigest())
for f in ('setup.py', 'setup.html'): z.read('ViD.app/Contents/Resources/' + f) == read(M + f) or bad.append(f + ' in ViD.zip is another')
eq('what is in ViD.zip', sorted(n for n in z.namelist() if n[-1] != '/'), ['ViD.app/Contents/' + n for n in ('Info.plist', 'MacOS/ViD', 'Resources/ViD.icns', 'Resources/setup.html', 'Resources/setup.py', '_CodeSignature/CodeResources')])
open(sys.argv[2], 'w').write(p['ViDCompiler'])
if bad: sys.exit('mac-app-release: ' + '; '.join(bad) + '. On a Mac, `sh app/mac/build.sh` writes them all')
P
fail() { echo "mac-app-release: $*" >&2; exit 1; }
[ "$(uname -s)" = Darwin ] || { echo 'mac-app-release: ok, but for what only a Mac can look at'; exit 0; }
ditto -x -k "$R/app/mac/ViD.zip" "$T"; codesign --verify --strict "$T/ViD.app" || fail 'it is not whole'
if xcode-select -p > /dev/null 2>&1; then [ "$(lipo -archs "$T/ViD.app/Contents/MacOS/ViD")" = 'x86_64 arm64' ] || fail 'not for both kinds of chips'; fi
if xcode-select -p > /dev/null 2>&1 && [ "$(swiftc --version 2> /dev/null | head -n 1)" = "$(cat "$T/by")" ]; then sh "$R/app/mac/build.sh" "$T/again" && cmp "$R/app/mac/ViD.zip" "$T/again/ViD.zip" || fail 'made again from the same source by the same swiftc it is another'
else echo 'mac-app-release: not made again: another swiftc, or none'; fi
echo 'mac-app-release: ok'
