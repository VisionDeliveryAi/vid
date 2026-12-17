#!/bin/sh
# Purpose: selftest case — no part of a quoted secret stays visible in a share (P8-11). A logs file and a conversation hold made-up
# secrets in quotes, opened by ", by ' and by \" : with a \n or \r escape in the value's middle, at its start, or twice; with a quote and
# a comma inside; with an escaped quote inside; with a whole secret shape (a token) first; as an assignment, a quoted name, a flag, a
# call, a subscript, a name and value pair, a header after its name and one in quotes with its name, a user:password of curl, a
# pass: argument, a typed declaration, and in <name>…</name> (a < or an escaped slash among them); each on a short line and on one over 8192 characters. Convicts unless, in the
# bundle the build makes: no word of any value is there, the word after each value's closing quote is, each line stays one line, each
# conversation line keeps its next field, and the scan is clean, after the build and run again; a bundle whose record holds a marker with
# the rest of its value after it is convicted by the scan, printing none of it; an unclosed quote followed by another secret hides both; a
# value with no closing quote in 8192 characters, text in quotes after no secret name, a secret-named value that is a reference, a JSON
# key after a secret name, a header starting a conversation's string and the lines after it, and a container of elements stay as they were.
# Then, over 300 random lines of names, quotes left open or not, escapes and planted words, against the same program without its last step
# (tail_), which is the one before P8-11: every planted word that one hides is hidden, fewer stay visible, and a second reading changes
# nothing more than that one's second reading does. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "share-quote-tail: $*" >&2; exit 1; }
[ -f "$CHECKS/share.sh" ] || fail 'no checks/share.sh'
export CLAUDE_CONFIG_DIR="$T/claude"; mkdir -p "$CLAUDE_CONFIG_DIR/projects"
P=$T/proj; mkdir -p "$P/checks" "$P/.vid" "$T/lg"; cp "$CHECKS/share.sh" "$P/checks/"; cd "$P"; git init -q
printf 'run: active\n' > .vid/RUN-STATE.md
# the lines: W a planted word, Q the quote, N the \n escape, R the \r one, I an escaped quote of the same kind; K the word after the value
cat > "$T/forms" <<'X'
export DB_PASSWORD=QVQ
client_secret: QVQ
{Qapi_keyQ: QVQ}
login --password QVQ
login --token=QVQ
setPassword(QVQ)
os.environ[QAPI_KEYQ] = QVQ
name: QDB_PASSWORDQ, value: QVQ
X-Auth-Token: QVQ
Authorization: QBearer VQ
curl -H QCookie: sid=VQ
curl -u Qbob:VQ
PASSWORD_2=QVQ
X
cat > "$T/values" <<'X'
W WNW
WNWRW W
WIWNW
W,W;WNW
noneNW
W{W}NW(W)
X
printf '%s\n' 'NWNW' 'WQ2,W WNW' > "$T/values.lead"   # a value starting with an escape; one holding the other quote and a comma
awk -v D="$T" 'function r(c, n,   s) { s = ""; while (n-- > 0) s = s c; return s }
  function sub1(s, a, b,   o, p) { o = ""; while ((p = index(s, a)) > 0) { o = o substr(s, 1, p - 1) b; s = substr(s, p + length(a)) } return o s }
  function w(s,   o, p) { o = ""; while ((p = index(s, "W")) > 0) { o = o substr(s, 1, p - 1) "zq" (++n) "qz"; s = substr(s, p + 1) } return o s }
  function je(s) { return sub1(sub1(s, "\\", "\\\\"), "\"", "\\\"") }
  function put(f, v, q,   t, h, lg) { for (lg = 0; lg < 2; lg++) { t = w(v); t = sub1(sub1(sub1(sub1(t, "N", "\\n"), "R", "\\r"), "I", "\\" q), "Q2", q == "\"" ? "\047" : "\"")
      p = index(f, "V"); h = substr(f, 1, p - 1); g = substr(f, p + 1); if (q != "") { h = sub1(h, "Q", q); g = sub1(g, "Q", q) }
      t = (lg ? L : "") "run " h t g " then kept" (++k) "tail" (lg ? " " L : "")
      print t > (D "/lg/app.log"); print "{\"type\":\"user\",\"message\":{\"content\":\"" je(t) "\"},\"next\":\"field\"}" > (D "/S-t.jsonl") } }
  BEGIN { L = r("plain words of a long line ", 250); while ((getline x < (D "/forms")) > 0) F[++nf] = x; while ((getline x < (D "/values")) > 0) V[++nv] = x
    nl = nv; while ((getline x < (D "/values.lead")) > 0) V[++nl] = x
    Q[1] = "\""; Q[2] = "\047"; Q[3] = "\\\""
    for (i = 1; i <= nf; i++) for (j = 1; j <= nl; j++) { if (j > nv && F[i] !~ /(_PASSWORD|_secret|--password|setP|_KEYQ?|value|_2)/) continue; if (F[i] ~ /^curl/ && V[j] ~ /^(none|W.2)/) continue; if (V[j] == "WQ2,W WNW" && F[i] ~ /curl/) continue
        for (q = 1; q <= 3; q++) put(F[i], V[j], Q[q]) }
    put("token=QVQ", "ghp_" r("a", 24) " WNW", "\""); put("Authorization: QBearer VQ", "eyJ" r("b", 12) ".eyJ" r("b", 12) "." r("c", 12) "NW", "\"")
    put("openssl -passin Qpass:VQ", "W WNW", "\""); put("curl -u Qalice smith:VQ", "WNW", "\047"); put("password: str = QVQ", "NWNW", "\"")
    put("<password>V</password>", "WNW", ""); put("<api_secret>V</api_secret>", "W<WNW W", ""); put("<client-token>V<\\/client-token>", "WNWNW", ""); put("<pass>V</pass>", "<![CDATA[WNW]]>", "")
    # the three lines of the finding, as it names them
    put("token=QVQ", "W\",W W", "\047"); put("password=QVQ", "W WNW", "\""); print n > (D "/n"); print k > (D "/k") }'
NK=$(cat "$T/k"); [ "$NK" -gt 500 ] || fail "only $NK lines made"
# what stays as it was: each line is read back whole, but for the marker of the value a rule of before hides
ns=$(awk 'BEGIN { for (i = 0; i < 400; i++) printf "kept words with no quote " }')
{ printf 'say "hello\\nthere", it'\''s fine\\nand so on\n'
  printf 'API_TOKEN="$API_TOKEN" and password: "${DB_PASSWORD}" and <token><placeholder></token>\n'
  printf '["token","other":"x"] {"password": null, "note": "a\\nb"}\n'
  printf '<secrets><item>one</item></secrets> the word token "\\n" and if (password == '\''\\nx'\'') go\n'
  printf '{"type":"user","content":"Authorization: none\\nHost: here\\nAccept: all","k":"v"}\n'
} > "$T/lg/same.log"
printf 'password="mapleOne mapleSee\\n%s" end\n' "$ns" > "$T/lg/far.log"
printf 'password="elmOne and secret='\''elmTwo elmThree'\'' rest\n' > "$T/lg/open.log"
cp "$T/lg/same.log" "$T/same"
[ "$(wc -c < "$T/lg/far.log" | tr -d ' ')" -gt 9000 ] || fail 'the far value is not over 8192 characters'
sh checks/share.sh build --run 2026-12-t --session "$T/S-t.jsonl" --logs "$T/lg" > "$T/out" 2>&1 || { tail -n 20 "$T/out" >&2; fail 'the build failed (its own scan found something left)'; }
B=.vid/shares/2026-12-t
rd() { if [ -f "$1.gz" ]; then gzip -dc "$1.gz"; else cat "$1"; fi; }
rd "$B/logs/app.log" > "$T/log"; rd "$(find "$B/conversations" -name 'S-t.jsonl*' | head -n 1 | sed 's/\.gz$//')" > "$T/conv"
for f in log conv; do
  [ "$(wc -l < "$T/$f" | tr -d ' ')" = "$NK" ] || fail "$f: not $NK lines"
  N=$(grep -c 'zq[0-9]*qz' "$T/$f" || true); [ "$N" = 0 ] || fail "$f: $N of $NK lines show a part of a quoted secret, the first: $(grep 'zq[0-9]*qz' "$T/$f" | head -n 1 | sed 's/plain words of a long line //g' | cut -c1-200)"
  awk '{ if (!index($0, "kept" NR "tail")) { print NR; exit } }' "$T/$f" > "$T/lost"; [ ! -s "$T/lost" ] || fail "$f: the word after the closing quote is gone on line $(cat "$T/lost"): $(sed -n "$(cat "$T/lost")p" "$T/$f" | sed 's/plain words of a long line //g' | cut -c1-200)"
done
[ "$(grep -c '"},"next":"field"}$' "$T/conv")" = "$NK" ] || fail 'a conversation line lost its next field'
grep -qx 'scan	clean' "$B.summary" || fail 'the summary does not say the scan is clean'
sh checks/share.sh scan "$B" > "$T/out" 2>&1 || fail 'scan run again on the bundle found something'
rd "$B/logs/same.log" > "$T/same2"; cmp -s "$T/same" "$T/same2" || fail "ordinary text was changed: $(diff "$T/same" "$T/same2" | head -n 6)"
rd "$B/logs/far.log" | grep -q '^password="\[REDACTED:secret-assignment\]\\nkept words.*" end$' || fail "a value with no closing quote in reach: $(rd "$B/logs/far.log" | cut -c1-120)"
! rd "$B/logs/open.log" | grep -q 'elmOne\|elmTwo\|elmThree' || fail "an unclosed quote left another secret visible: $(rd "$B/logs/open.log")"
# the scan reads the rest of a value too
printf 'API_TOKEN="[REDACTED:secret-assignment]\\nplantedTail" end\n' > "$B/records/plant.txt"; RC=0; sh checks/share.sh scan "$B" > "$T/scan" 2>&1 || RC=$?
[ "$RC" -ne 0 ] && grep -q '^records/plant.txt	' "$T/scan" && ! grep -q plantedTail "$T/scan" || fail "the scan passed the rest of a quoted secret after its marker: $(cat "$T/scan")"
# against the program without its last step, over random lines
sed -n "/^REDLIB='/,/^RED=/p" checks/share.sh > "$T/r.sh"; ( . "$T/r.sh"; printf '%s\n' "$RED" ) > "$T/new.awk"; sed 's/t = tail_(s);/t = s;/' "$T/new.awk" > "$T/old.awk"
! cmp -s "$T/new.awk" "$T/old.awk" || fail 'the last step is not where this case takes it out'
awk 'function pk(a,   n, A) { n = split(a, A, "~"); return A[int(rand() * n) + 1] }
  function W() { return "zq" (++n) "qz" }
  BEGIN { srand(812); NM = "password~DB_PASSWORD~token~api_key~pass~AUTH~x-api-token~Cookie~note~title~address"; QT = "\"~\047~\\\"~\\\047~\\\\\\\""
    for (i = 0; i < 300; i++) { s = ""; m = 5 + int(rand() * 60)
      while (m-- > 0) { x = int(rand() * 12); q = pk(QT); a = pk(NM)
        s = s (x < 3 ? W() " " : x == 3 ? "\\n" : x == 4 ? pk("\"~\047~\\\"~\",~, ~)~\\r~\\") : x == 5 ? a "=" q : x == 6 ? a ": " q : x == 7 ? a "=" q W() "\\n" W() q " " : x == 8 ? " --" a " " q W() : x == 9 ? "<" a ">" W() "\\n" W() "</" a ">" : x == 10 ? a ": " q W() " " W() q ", " : (rand() < .2 ? substr(sprintf("%2000s", ""), 1, 1500) : "word ")) }
      if (rand() < .4) { gsub(/\\/, "\\\\", s); gsub(/"/, "\\\"", s); s = "{\"c\":\"" s "\"}" }
      print s } }' > "$T/rnd"
rdx() { SHARE_MODE=plain SHARE_KNOWN='' SHARE_COUNTS='' LC_ALL=C awk -f "$1" "$2"; }
rdx "$T/old.awk" "$T/rnd" > "$T/r.old"; rdx "$T/new.awk" "$T/rnd" > "$T/r.new"
for f in old new; do awk '{ s = $0; while (match(s, /zq[0-9]+qz/)) { print NR " " substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH) } }' "$T/r.$f" | sort -u > "$T/v.$f"; done
[ "$(wc -l < "$T/r.new" | tr -d ' ')" = 300 ] || fail 'the random lines are not 300 after'
[ -z "$(comm -13 "$T/v.old" "$T/v.new")" ] || fail "a word hidden before is visible now: $(comm -13 "$T/v.old" "$T/v.new" | head -n 3 | tr '\n' ' ')"
[ "$(wc -l < "$T/v.new")" -lt "$(wc -l < "$T/v.old")" ] || fail 'the last step hides nothing more on the random lines'
for f in old new; do rdx "$T/$f.awk" "$T/r.$f" | diff "$T/r.$f" - | grep -c '^>' > "$T/d.$f" || true; done
[ "$(cat "$T/d.new")" -le "$(cat "$T/d.old")" ] || fail "a second reading changes $(cat "$T/d.new") lines, $(cat "$T/d.old") without the last step"
echo 'share-quote-tail: ok'
