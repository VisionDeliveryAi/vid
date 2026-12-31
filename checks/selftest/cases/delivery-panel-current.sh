#!/bin/sh
# Purpose: selftest case — templates/overview-page/panel.js, the panel's rules for Delivery's pages in ViD's app, is what its command makes (DELIVERY-PAGES-SPEC D3): each checksum it
# holds is that of its source in hooks/face as it stands, and of its own text; with a node that can (22.13 or newer) it is made again and compared. A changed source, or an edit by hand, convicts. Env: CHECKS.
# selftest-reads: the whole tree — hooks/face/'s sources, templates/overview-page/panel.js and panel-make.mjs
set -eu
NAME=delivery-panel-current; R=$(cd "$CHECKS/.." && pwd -P); P=$R/templates/overview-page/panel.js
[ -d "$R/hooks/face" ] || { echo "$NAME: needs the plugin's hooks/face/"; exit 77; }
fail() { echo "FAIL $NAME: $*" >&2; exit 1; }
sum() { if command -v shasum > /dev/null 2>&1; then shasum -a 256; else sha256sum; fi | cut -d ' ' -f 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
# current <root> <panel.js>: what is not as it stands, one line each
current() { [ -f "$2" ] || { echo 'there is no panel.js'; return 0; }; n=0
  sed -n 's|^// \([0-9a-f]\{64\}\)  \(hooks/face/.*\)$|\1 \2|p' "$2" > "$T/sums"; while read -r s f; do n=$((n + 1)); [ "$(sum < "$1/$f")" = "$s" ] || echo "$f has changed since: node templates/overview-page/panel-make.mjs"; done < "$T/sums"
  [ "$n" = 5 ] || echo "it names $n sources, not 5"; s=$(sed -n "s|^// \([0-9a-f]\{64\}\)  this file's own text\$|\1|p" "$2"); [ "$(sed '1,/  this file.s own text$/d' "$2" | sum)" = "$s" ] || echo 'its text was changed by hand'; }
current "$R" "$P" > "$T/out"; [ ! -s "$T/out" ] || fail "$(cat "$T/out")"
mkdir -p "$T/r/hooks"; cp -R "$R/hooks/face" "$T/r/hooks/"; echo '// x' >> "$T/r/hooks/face/pace.ts"; current "$T/r" "$P" | grep -q '^hooks/face/pace.ts has changed' || fail 'a changed source is not seen'
sed 's/25/26/' "$P" > "$T/p.js"; current "$R" "$T/p.js" | grep -q 'by hand' || fail 'an edit by hand is not seen'
if command -v node > /dev/null 2>&1 && node -e 'process.exit(typeof require("node:module").stripTypeScriptTypes === "function" ? 0 : 1)' 2> /dev/null; then
  node "$R/templates/overview-page/panel-make.mjs" "$T/made.js" 2> "$T/err" || fail "the command failed: $(cat "$T/err")"; cmp "$T/made.js" "$P" || fail 'the command makes another one'; echo "$NAME: ok, made again too"
else echo "$NAME: ok (not made again: no node that can)"; fi
