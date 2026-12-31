#!/bin/sh
# Purpose: selftest case — ViD's window belongs to its release (LOCAL-APP-INSTALLER-SPEC I1, I3; section 6): the version in plugin.json, in README.md's line and in install.sh is one, and the window's own number is not above it; the checksum
# in the script is the zip's; and the zip is made from the sources that lie beside it: it names the sum over them, and holds its two files word for word. All that everywhere, with python3. On a Mac it is whole, signed by itself and for both
# kinds of chips; and with the same swiftc that made it, making it again gives the same zip. A release that leaves the sources alone changes no byte of the zip; sources that changed go out under a higher number, whether the window is
# built before the release's number is raised or after (APP-VOICE-SPEC V5). Behind in any of it: `sh app/mac/build.sh`, on a Mac, writes them all. Env: CHECKS.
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
eq('the line in README.md', set(lines), {'v' + V}); eq('the version in install.sh', re.findall(r'^  VERSION=([^;]*);', s, re.M), [V]); num = lambda v: [int(x) for x in v.split('.')]
eq('the numbers in ViD.zip', (p['CFBundleShortVersionString'], p['CFBundleVersion']), (p['ViDVersion'],) * 2); num(p['ViDVersion'])[:5] <= num(V) or bad.append('the window is %s, above the release’s %s' % (p['ViDVersion'], V))
eq('the checksum in install.sh', re.findall(r'SUM=([0-9a-f]*)$', s, re.M), [hashlib.sha256(read(M + 'ViD.zip')).hexdigest()])
eq('the source of ViD.zip', p['ViDSource'], hashlib.sha256(b''.join(read(M + f) for f in ('main.swift', 'setup.py', 'setup.html', 'icon.png', 'build.sh'))).hexdigest())
eq('what macOS shows about the microphone', p.get('NSMicrophoneUsageDescription'), 'ViD writes down what you say, on this Mac only. The sound is not kept.'); eq('what “About ViD” says', p.get('NSHumanReadableCopyright'), 'The version of this window. ViD itself is updated on its own.')
for f in ('setup.py', 'setup.html'): z.read('ViD.app/Contents/Resources/' + f) == read(M + f) or bad.append(f + ' in ViD.zip is another')
eq('what is in ViD.zip', sorted(n for n in z.namelist() if n[-1] != '/'), ['ViD.app/Contents/' + n for n in ('Info.plist', 'MacOS/ViD', 'Resources/ViD.icns', 'Resources/setup.html', 'Resources/setup.py', '_CodeSignature/CodeResources')])
open(sys.argv[2], 'w').write(p['ViDCompiler'])
if bad: sys.exit('mac-app-release: ' + '; '.join(bad) + '. On a Mac, `sh app/mac/build.sh` writes them all')
P
fail() { echo "mac-app-release: $*" >&2; exit 1; }
[ "$(uname -s)" = Darwin ] || { echo 'mac-app-release: ok, but for what only a Mac can look at'; exit 0; }
# the next release, in a copy: the zip is left byte for byte, and what names the release moves
mkdir -p "$T/r/app" "$T/r/.claude-plugin"; cp "$R/README.md" "$T/r/"; cp "$R/.claude-plugin/plugin.json" "$T/r/.claude-plugin/"; cp -R "$R/app/mac" "$T/r/app/"; B=$T/r/app/mac; was=$(shasum -a 256 < "$B/ViD.zip")
raise() { sed 's/^\([[:space:]]*"version":[[:space:]]*"\)[^"]*"/\1'"$1"'"/' "$T/r/.claude-plugin/plugin.json" > "$T/v"; cat "$T/v" > "$T/r/.claude-plugin/plugin.json"; }
of() { python3 -c 'import plistlib, sys, zipfile; print(plistlib.loads(zipfile.ZipFile(sys.argv[1]).read("ViD.app/Contents/Info.plist"))["ViDVersion"])' "$B/ViD.zip"; }
says() { grep -q "^  VERSION=$1; SUM=$(shasum -a 256 "$B/ViD.zip" | cut -d ' ' -f 1)$" "$B/install.sh" && grep -q "/vid/v$1/app/mac/install.sh" "$T/r/README.md"; }
higher() { python3 -c 'import sys; n = lambda v: [int(x) for x in v.split(".")]; sys.exit(not n(sys.argv[1]) > n(sys.argv[2]))' "$1" "$2"; }
raise 98.0.0.0.0; sh "$B/build.sh" > "$T/o" 2>&1 || fail "the next release: $(cat "$T/o")"; [ "$(shasum -a 256 < "$B/ViD.zip")" = "$was" ] || fail 'the next release, its sources unchanged, has another zip'; says 98.0.0.0.0 || fail 'the next release: install.sh or README.md is behind'
ditto -x -k "$R/app/mac/ViD.zip" "$T"; codesign --verify --strict "$T/ViD.app" || fail 'it is not whole'
if xcode-select -p > /dev/null 2>&1; then [ "$(lipo -archs "$T/ViD.app/Contents/MacOS/ViD")" = 'x86_64 arm64' ] || fail 'not for both kinds of chips'; fi
if xcode-select -p > /dev/null 2>&1 && [ "$(xcrun --show-sdk-version | cut -d . -f 1)" -ge 26 ] && [ "$(swiftc --version 2> /dev/null | head -n 1)" = "$(cat "$T/by")" ]; then sh "$R/app/mac/build.sh" "$T/again" && cmp "$R/app/mac/ViD.zip" "$T/again/ViD.zip" || fail 'made again from the same source by the same swiftc it is another'
else echo 'mac-app-release: not made again: another swiftc, or none'; fi
# a source is changed: without the SDK of macOS 26 nothing is; with it another zip under a higher number, built before the release's number is raised or after, and once more before the release
echo '// one' >> "$B/main.swift"; mkdir "$T/bin"; printf '#!/bin/sh\necho 15.5\n' > "$T/bin/xcrun"; chmod +x "$T/bin/xcrun"; W=$(cat "$B/install.sh" "$T/r/README.md"; shasum "$B/ViD.zip")
! PATH=$T/bin:$PATH sh "$B/build.sh" > "$T/o" 2>&1 && grep -q 'SDK of macOS 26' "$T/o" && [ "$(cat "$B/install.sh" "$T/r/README.md"; shasum "$B/ViD.zip")" = "$W" ] || fail "an older SDK: $(cat "$T/o")"
if xcode-select -p > /dev/null 2>&1 && [ "$(xcrun --show-sdk-version | cut -d . -f 1)" -ge 26 ]; then
  a=$(of); raise "$(echo "$a" | cut -d . -f 1-5)"; sh "$B/build.sh" > "$T/o" 2>&1 || fail "a changed source: $(cat "$T/o")"; b=$(of); higher "$b" "$a" && [ "$(shasum -a 256 < "$B/ViD.zip")" != "$was" ] || fail "a changed source goes out as $b, after $a"
  raise 98.0.0.0.0; was=$(shasum -a 256 < "$B/ViD.zip"); sh "$B/build.sh" > /dev/null; [ "$(shasum -a 256 < "$B/ViD.zip")" = "$was" ] && says 98.0.0.0.0 || fail 'the number raised after: the zip is touched again, or something is behind'
  echo '// two' >> "$B/main.swift"; sh "$B/build.sh" > /dev/null; c=$(of); [ "$c" = 98.0.0.0.0 ] || fail "a second change goes out as $c"; echo '// three' >> "$B/main.swift"; sh "$B/build.sh" > /dev/null; d=$(of); [ "$d" = 98.0.0.0.0.1 ] && says 98.0.0.0.0 || fail "a third change goes out as $d"
else echo 'mac-app-release: a changed source is not built: that needs the SDK of macOS 26'; fi
echo 'mac-app-release: ok'
