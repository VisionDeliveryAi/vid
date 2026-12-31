#!/bin/sh
# Purpose: makes app/mac/ViD.zip, ViD's window for a Mac, for both kinds of chips, and writes the release's version and the zip's checksum where they stand beside it (docs/specs/LOCAL-APP-INSTALLER-SPEC.md, I1, I3).
# At a release, once .claude-plugin/plugin.json names the new version, on a Mac:   sh app/mac/build.sh
#   While the zip is made from the sources that lie here, it is left as it is, byte for byte, and only the version in install.sh and the line in README.md are written: macOS takes another build for another app, and may
#   ask again for what a person has allowed (docs/specs/APP-VOICE-SPEC.md, V5). Else a new zip is made, with its checksum in install.sh; that needs Apple's developer tools with the SDK of macOS 26.
#   The window's number is its own, and a new window's is always higher than the one that lies here: the release's, or, where that is not higher, the old one with a last part more. mac-app-release.sh fails while something is behind.
#   sh app/mac/build.sh <folder>   makes the zip there and writes nothing else; the same sources take the number of the zip that lies here
# The zip names its source (ViDSource, the sum over the files below) and the compiler, so the case sees a changed source without building. The icon is the word mark of app/page.css, drawn once.
set -eu
HERE=$(cd "$(dirname "$0")" && pwd -P); OUT=${1:-$HERE}; mkdir -p "$OUT"; OUT=$(cd "$OUT" && pwd -P); cd "$HERE"; ROOT=$(cd ../.. && pwd -P); [ "$OUT" != "$HERE" ] || set --
V=$(sed -n 's/^[[:space:]]*"version":[[:space:]]*"\([^"]*\)".*/\1/p' "$ROOT/.claude-plugin/plugin.json" | head -n 1); SUM=$(cat main.swift setup.py setup.html icon.png build.sh | shasum -a 256 | cut -d ' ' -f 1)
is() { unzip -p ViD.zip ViD.app/Contents/Info.plist 2> /dev/null | sed -n "s|.*<key>$1</key><string>\([^<]*\).*|\1|p"; }   # what the zip that lies here says of itself
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT; OLD=$(is ViDVersion); N=$OLD; NEW=yes
if [ "$(is ViDSource)" != "$SUM" ]; then N=$(awk -v v="$V" -v o="$OLD" 'BEGIN { n = split(v, a, "."); m = split(o, b, "."); for (i = 1; i <= n || i <= m; i++) if (a[i] + 0 != b[i] + 0) { if (a[i] + 0 > b[i] + 0) { print v; exit } break }
  if (m < 6) print o ".1"; else { l = b[1]; for (i = 2; i < m; i++) l = l "." b[i]; print l "." b[m] + 1 } }'); elif [ $# = 0 ]; then NEW=; fi
if [ -n "$NEW" ]; then   # --- the window itself ---
[ "$(xcrun --show-sdk-version 2> /dev/null | cut -d . -f 1)" -ge 26 ] 2> /dev/null || { echo "build.sh: a new window needs Apple's developer tools with the SDK of macOS 26. Nothing was changed." >&2; exit 1; }
BY=$(swiftc --version 2> /dev/null | head -n 1); A=$W/ViD.app/Contents; mkdir -p "$A/MacOS" "$A/Resources" "$W/ViD.iconset"
for c in arm64 x86_64; do swiftc -O -module-name ViD -target $c-apple-macos13.0 -o "$W/$c" main.swift; done
lipo -create "$W/arm64" "$W/x86_64" -output "$A/MacOS/ViD"; cp setup.py setup.html "$A/Resources/"; chmod 644 "$A/Resources/"*
for s in 16 32 128 256 512; do sips -z $s $s icon.png --out "$W/ViD.iconset/icon_${s}x$s.png" > /dev/null; sips -z $((s * 2)) $((s * 2)) icon.png --out "$W/ViD.iconset/icon_${s}x$s@2x.png" > /dev/null; done
iconutil -c icns "$W/ViD.iconset" -o "$A/Resources/ViD.icns"
cat > "$A/Info.plist" <<X
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>ai.visiondelivery.vid</string><key>CFBundleName</key><string>ViD</string><key>CFBundleExecutable</key><string>ViD</string><key>CFBundlePackageType</key><string>APPL</string><key>CFBundleIconFile</key><string>ViD</string>
<key>CFBundleShortVersionString</key><string>$N</string><key>CFBundleVersion</key><string>$N</string><key>ViDVersion</key><string>$N</string><key>ViDSource</key><string>$SUM</string><key>ViDCompiler</key><string>$BY</string>
<key>NSHumanReadableCopyright</key><string>The version of this window. ViD itself is updated on its own.</string><key>NSMicrophoneUsageDescription</key><string>ViD writes down what you say, on this Mac only. The sound is not kept.</string>
<key>LSMinimumSystemVersion</key><string>13.0</string><key>NSHighResolutionCapable</key><true/><key>NSPrincipalClass</key><string>NSApplication</string><key>NSAppTransportSecurity</key><dict><key>NSAllowsLocalNetworking</key><true/></dict>
<key>CFBundleDocumentTypes</key><array><dict><key>CFBundleTypeRole</key><string>Viewer</string><key>LSHandlerRank</key><string>None</string><key>LSItemContentTypes</key><array><string>public.folder</string></array></dict></array>
</dict></plist>
X
codesign --force --sign - --timestamp=none "$W/ViD.app" 2> /dev/null; codesign --verify --strict "$W/ViD.app"
# the same times, order and rights each time, so that the same source gives the same zip
find "$W/ViD.app" -exec env TZ=UTC touch -h -t 202601010000 {} +; rm -f "$OUT/ViD.zip"; (cd "$W" && find ViD.app | LC_ALL=C sort | TZ=UTC zip -q -X -@ "$OUT/ViD.zip")
[ $# = 0 ] || exit 0
fi
Z=$(shasum -a 256 ViD.zip | cut -d ' ' -f 1); put() { sed "$2" "$1" > "$W/new"; cat "$W/new" > "$1"; }
put install.sh "s/^\( *VERSION=\)[^ ;]*\(; *SUM=\)[0-9a-f]*/\1$V\2$Z/"; put "$ROOT/README.md" "s|\(/VisionDeliveryAi/vid/\)v[0-9.]*\(/app/mac/install.sh\)|\1v$V\2|g"
echo "ViD $V, its window $N: $(wc -c < ViD.zip | tr -d ' ') bytes, $Z"
