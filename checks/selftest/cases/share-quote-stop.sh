#!/bin/sh
# Purpose: selftest case — the share's hiding is idempotent: the build and its own scan read a quoted value by one stop rule.
# A conversation line longer than 8192 characters is redacted in pieces cut after a \n escape, and the scan reads the bundle's
# line, made shorter by the build's markers, whole or cut elsewhere. Convicts unless, on JSON conversation lines whose quoted
# secret value has no closing quote before a \n escape (one opened by \", one by '), and on a short line of the same shape: the
# build succeeds, its scan clean in MANIFEST.json and the summary; scan run again on the bundle finds nothing; every word of
# each value before the escape is hidden, in the bundle and in the summary's pages; and a value marked once is read again as
# the marker alone. P8-11: the rest of the value, past the escape, is hidden too, up to its closing quote; with no closing quote the
# marker stands right before the escape and the text after it is kept. A long JSON line whose value's own opening quote is followed by a
# comma is not cut there (only a quote that closes a JSON string is a cut), the value hidden whole; a value over 4096 characters with
# no escape is never cut inside, one marker for it; a single-quoted value holding an escaped quote before the escape is hidden to its
# close (that quote is no close), short and long; an escaped quote right at the 4096th character before such a comma-led value; and a
# header value opened in quotes on a long JSON line, never past its JSON string's end (the next field kept); a \r escape as a \n one.
# Each line's output is read on its own, and the text after each closing quote is kept. What is not caught is named: the summary's
# not-caught line, MANIFEST.md and (where the tree holds skills/) the share skill say a value over several real lines is hidden only on its
# first, and over escapes to its closing quote within 8,192 characters. And in the logs: a long plain line's
# Cookie header value before a \n escape, by the same rule (the marker right before the escape); a short plain line's quote and comma
# is no stop (a Set-Cookie value after a quoted attribute hidden whole, as before). Made-up values alone. Env: CHECKS.
# selftest-reads: the files skills/vid-share/SKILL.md — its words on what is not caught, where the tree holds skills/
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "share-quote-stop: $*" >&2; cat "$T/out" >&2 2>/dev/null || true; exit 1; }
[ -f "$CHECKS/share.sh" ] || fail 'no checks/share.sh'
export CLAUDE_CONFIG_DIR="$T/claude"; mkdir -p "$CLAUDE_CONFIG_DIR/projects"
P=$T/proj; mkdir -p "$P/checks" "$P/.vid"; cp "$CHECKS/share.sh" "$P/checks/"; cd "$P"; git init -q
printf 'run: active\n' > .vid/RUN-STATE.md
# a long line: a long secret first (its marker makes the line shorter), then the value of the shape, then padding past 8192
q=$(awk 'BEGIN { for (i = 0; i < 300; i++) printf "Q" }'); a=$(awk 'BEGIN { for (i = 0; i < 3900; i++) printf "a" }')
b=$(awk 'BEGIN { for (i = 0; i < 3950; i++) printf "b" }')
{ printf '{"type":"user","sessionId":"S-q","message":{"role":"user","content":"password=\\"%s\\" %s API_TOKEN=\\"plumOne plumTwo\\nplumTail\\" %s end"}}\n' "$q" "$a" "$b"
  printf '{"type":"user","sessionId":"S-q","message":{"role":"user","content":"secret=\\"%s\\" %s passwd: '\''pearOne pearTwo\\nlater %s end"}}\n' "$q" "$a" "$b"
  printf '{"type":"user","sessionId":"S-q","message":{"role":"user","content":"export DB_PASSWORD=\\"figOne figTwo\\nfigTail\\" short"}}\n'
  printf '{"type":"user","sessionId":"S-q","message":{"role":"user","content":"password=\\"%s\\" %s"},"password":",sloeOne sloeTwo","pad":"%s"}\n' "$q" "$a" "$b"
  k=$(awk 'BEGIN { for (i = 0; i < 900; i++) printf "Kx7%dm", i % 10 }')
  printf '{"type":"user","sessionId":"S-q","message":{"role":"user","content":"x","api_key":"%s"},"stop_reason":"tool_use","pad":"%s"}\n' "$k" "$b"
  printf '{"type":"user","sessionId":"S-q","message":{"role":"user","content":"password='\''cherryOne\\\\'\''cherryTwo\\ncherryTail'\''"}}\n'
  printf '{"type":"user","sessionId":"S-q","message":{"role":"user","content":"secret=\\"%s\\" %s token='\''dateOne\\\\'\''dateTwo\\ndateTail'\'' %s"}}\n' "$q" "$a" "$b"
  a3=$(awk 'BEGIN { for (i = 0; i < 4026; i++) printf "a" }'); b5=$(awk 'BEGIN { for (i = 0; i < 5000; i++) printf "b" }')
  printf '{"type":"user","sessionId":"S-q","message":{"role":"user","content":"%s\\"x","password":",figgOne figgTwo","pad":"%s"}}\n' "$a3" "$b5"
  printf '{"type":"user","sessionId":"S-q","message":{"role":"user","content":"%s say \\"Authorization: Bearer limaOne limaTwo","pad":"%s"}}\n' "$a" "$b5"
  printf '{"type":"user","sessionId":"S-q","message":{"role":"user","content":"password=\\"%s\\" %s api_token=\\"oakOne oakTwo\\roakTail\\" %s end"}}\n' "$q" "$a" "$b"
} > "$T/S-q.jsonl"
[ "$(head -n 1 "$T/S-q.jsonl" | wc -c | tr -d ' ')" -gt 8192 ] || fail 'the fixture line is not over 8192 characters'
# a plain text file: a long line with a Cookie header's value before a \n escape; a short line whose quote and comma (no JSON string
# end) is no stop, the value after it hidden as before
mkdir -p "$T/lg"
{ printf 'log: password=\\"%s\\" %s Cookie: limeOne limeTwo\\nlimeTail %s end\n' "$q" "$a" "$b"
  printf 'Set-Cookie: theme="dark", sid=kiwiOne kiwiTwo\n'
} > "$T/lg/app.log"
sh checks/share.sh build --run 2026-12-q --session "$T/S-q.jsonl" --logs "$T/lg" > "$T/out" 2>&1 || fail 'the build failed (its own scan found something left)'
B=.vid/shares/2026-12-q
grep -q '"scan": {"result": "clean"' "$B/MANIFEST.json" || fail 'MANIFEST.json does not say the scan is clean'
grep -qx 'scan	clean' "$B.summary" || fail 'the summary does not say the scan is clean'
sh checks/share.sh scan "$B" > "$T/out" 2>&1 || fail 'scan run again on the bundle found something'
z=$(find "$B/conversations" -name '*.jsonl.gz' | head -n 1); [ -n "$z" ] || fail 'no conversation in the bundle'
gzip -dc "$z" > "$T/conv"; [ "$(wc -l < "$T/conv" | tr -d ' ')" = 10 ] || fail 'the conversation is not ten lines'
# each line's own output: has <n> <pattern> <what>
has() { sed -n "$1p" "$T/conv" | grep -q -- "$2" || fail "line $1: $3"; }
has 1 'API_TOKEN=\\"\[REDACTED:secret-assignment\]\\" b' 'the value is not hidden to its closing quote, the text after it kept'
has 2 'passwd: '\''\[REDACTED:secret-assignment\]\\nlater' 'the marker does not stand right before the escape (single quote)'
has 3 'DB_PASSWORD=\\"\[REDACTED:secret-assignment\]\\" short' 'the value is not hidden to its closing quote (short line)'
has 4 '"password":"\[REDACTED:[a-z-]*\]","pad"' 'a value starting with a comma was not hidden whole'
has 5 '"api_key":"\[REDACTED:[a-z-]*\]"},"stop_reason"' 'a long value with no escape was cut inside (one marker for it)'
has 6 'password='\''\[REDACTED:secret-assignment\]'\''"' 'an escaped quote before the escape was taken as the close (short line)'
has 7 'token='\''\[REDACTED:secret-assignment\]'\'' b' 'an escaped quote before the escape was taken as the close (long line)'
has 8 '"password":"\[REDACTED:[a-z-]*\]","pad"' 'a value starting with a comma after an escaped quote at the cut was not hidden whole'
has 9 'Bearer \[REDACTED:auth-header\]","pad"' 'a header value read past the end of its JSON string'
has 10 'api_token=\\"\[REDACTED:secret-assignment\]\\" b' 'the value is not hidden to its closing quote, past a \\r escape'
[ -f "$B/logs/app.log.gz" ] || fail 'the logs file is not in the bundle, gzipped'
gzip -dc "$B/logs/app.log.gz" > "$T/log"
grep -qx 'Set-Cookie: \[REDACTED:auth-header\]' "$T/log" || fail 'a short line was cut at a quote and comma'
grep -q 'Cookie: \[REDACTED:auth-header\]\\nlimeTail' "$T/log" || fail 'the header marker does not stand right before the escape'
for w in plumTail figTail cherryTail dateTail oakTail oakOne oakTwo plumOne plumTwo sloeOne sloeTwo figgOne figgTwo limaOne limaTwo cherryOne cherryTwo dateOne dateTwo pearOne pearTwo figOne figTwo kiwiOne kiwiTwo limeOne limeTwo; do
  ! grep -q "$w" "$T/conv" "$T/log" || fail "a word of a secret value is in the bundle: $w"
  ! grep -rq "$w" "$B" || fail "a word of a secret value is in the bundle's pages: $w"; done
W='a secret value in quotes written over several real lines is hidden only on its first; with its line breaks written as escapes (a backslash and an n), to its closing quote within 8,192 characters'
grep -q "^not-caught	.*$W" "$B.summary" || fail "the summary's not-caught line does not say: $W"
grep -qF "$W" "$B/MANIFEST.md" || fail "MANIFEST.md does not say: $W"
SK=$CHECKS/../skills/vid-share/SKILL.md
[ ! -f "$SK" ] || tr '\n' ' ' < "$SK" | sed 's/  */ /g' | grep -qF "$W" || fail "the share skill does not say: $W"
echo 'share-quote-stop: ok'
