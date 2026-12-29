#!/bin/sh
# Purpose: selftest case — what a share leaves out, and that it says how many (PH-4). A file named <stem>@<commit>.ts, .spec.ts or .test.ts reads
# as a mail address; it is in the bundle as <stem>-at-<commit>.ts when the commit is one of the project's or of a clone the walk left out, its text
# redacted like any other's, and the new name is in no row of the manifest as left out. Still out, each with its row: the same names with no such
# commit, with a tag's id or capital letters; a real address's form with a commit in it; an ending that is a mail domain's or none of the list's; a stem
# that is or holds the machine's user name, also one of two letters, an author's, a person's, or a known address's own part, beside a _ or inside a word too; a user name elsewhere in the path;
# a word the user's file names; a name of a file that holds secrets before the @; a name another file has. Text with Windows line ends, read through a
# stand-in awk that drops the carriage return before each line end, is in the bundle with the secret in it redacted; a file that holds a NUL beside
# such line ends is out. The number of files left out, by reason, is the same in the summary, MANIFEST.json, MANIFEST.md, the build's last line and
# scan's; with none, they say so, in the two GitHub modes as in a project that works locally; a bundle with no number in its manifest scans as before. The helpers' scratch files, .vid/tmp/ of the records and of a logs folder, are out, each folder named. No planted value is anywhere in the bundles. Env: CHECKS.
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "share-left-out: $*" >&2; exit 1; }
[ -f "$CHECKS/share.sh" ] || fail 'no checks/share.sh'
U=Users; HN=wrenka; export HOME="$T/h/$U/$HN"; mkdir -p "$HOME"; export CLAUDE_CONFIG_DIR="$T/claude"; mkdir -p "$CLAUDE_CONFIG_DIR/projects"; unset USERNAME
printf '[user]\n\temail = own.box@example.test\n\tname = Ada Morrow\n' > "$T/gitconfig"; export GIT_CONFIG_GLOBAL="$T/gitconfig" GIT_CONFIG_NOSYSTEM=1 VID_SHARE_HOST=box-z1
P=$T/proj; mkdir -p "$P/checks" "$P/.vid"; cp "$CHECKS/share.sh" "$P/checks/"; cd "$P"; git init -q; printf 'run: active\n' > .vid/RUN-STATE.md
git -c user.name='Ilse Marrow' -c user.email=ilse@corp.test commit -q --allow-empty -m base; C=$(git rev-parse HEAD | cut -c1-7); CL=$(git rev-parse HEAD)
git tag -a -m t v1; TG=$(git rev-parse v1 | cut -c1-9); NC=0123456789; ! git cat-file -e "$NC^{commit}" 2>/dev/null || fail 'the scene: the made-up id is a commit'
UPC=$(printf %s "$C" | tr 'a-f' 'A-F')
L=$T/dev; mkdir -p "$L/clones/app" "$L/cases/wrenka" "$L/cases/deep"; git init -q "$L/clones/app"; git -C "$L/clones/app" commit -q --allow-empty -m 'another'; C2=$(git -C "$L/clones/app" rev-parse HEAD | cut -c1-8)
S=hunter2planted9; D=$L/cases
w() { printf 'case text\npassword=%s\nby the end\n' "$S" > "$D/$1"; }
IN="sign-in@$C.ts sign-in@$C.spec.ts sign-in@$C.test.ts page@$CL.json shot@$C2.kt deep/list@$C.sql"
for f in $IN; do w "$f"; done
# every name that stays out
OUT="sign-in@$NC.ts sign-in@$NC.spec.ts sign-in@$TG.ts wren@$C.example.com.md wren@$C.example.com.ts x@$C.md x@$C.py x@$C.rs x@$C.sh x@$C.pl x@$C.ts.com
wren@example.test.ts x@$C.spec.md wrenka@$C.ts WrenKa@$C.spec.ts log-wrenka@$C.ts wrenka_notes@$C.ts notesOfWrenka2@$C.ts morrow@$C.ts Ilse_marrow_list@$C.ts own_box-list@$C.ts adamorrow@$C.ts morrow_notes@$C.ts marrowilse2@$C.ts list-Ada@$C.ts ownbox@$C.ts ilse@$C.ts own.box@$C.ts wrenka/list@$C.ts planted-word@$C.ts
credentials@$C.json credentials.old@$C.json .env@$C.ts id_rsa@$C.xml server.key@$C.json prod.env@$C.json b@c.com@$C.ts same@$C.ts"
[ "$UPC" = "$C" ] || OUT="$OUT up@$UPC.ts"
mkdir -p .vid/tmp/a1 "$L/p/.vid/tmp/a1"; echo scratch > .vid/tmp/a1/s.txt; echo scratch > "$L/p/.vid/tmp/a1/s.txt"   # INIT-FIXES-6: the helpers' scratch files
for f in $OUT; do w "$f"; done; w "same-at-$C.ts"; printf 'planted-word@%s\n' "$C" > "$T/words"
printf 'a\r\nb\000\r\n' > "$D/nul.txt"; printf 'one line\r\napi_key=%s\r\nlast\r\n' "$S" > "$D/win.txt"; printf 'one line\r\ntoken: %s\r\nno final end' "$S" > "$D/win2.txt"; printf 'a\rb\r\n' > "$D/lone.txt"
NO=$(($(echo $OUT | wc -w) + 1))
b() { RC=0; sh checks/share.sh build --run "$1" --logs "$L" --leave-out conversations --redact-file "$T/words" < /dev/null > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || { cat "$T/out" >&2; fail "the build $1 ($RC)"; }; B=.vid/shares/$1; }
b 2026-12-l
for f in $IN; do n=$(echo "$f" | sed 's/@/-at-/'); [ "$(cat "$B/logs/cases/$n" 2>/dev/null)" = 'case text
password=[REDACTED:secret-assignment]
by the end' ] || fail "$f is not in the bundle as $n, redacted: $(cat "$B/logs/cases/$n" 2>&1 | head -n 3)"; done
for x in records/.vid/tmp logs/p/.vid/tmp; do [ ! -e "$B/$x" ] && grep -q "^left-out	$x	the scratch files of helpers" "$B.summary" || fail "$x is in the bundle, or not named as left out: $(grep '/tmp' "$B.summary")"; done
# what is there of cases/ is those, the file the second of one name met, and the texts
( cd "$B/logs/cases" && find . -type f | sed 's|^\./||' | LC_ALL=C sort ) > "$T/have"; { for f in $IN; do echo "$f" | sed 's/@/-at-/'; done; echo "same-at-$C.ts"; printf 'win.txt\nwin2.txt\nlone.txt\n'; } | LC_ALL=C sort > "$T/want"
cmp -s "$T/have" "$T/want" || fail "the bundle's cases are not those that may go: $(diff "$T/want" "$T/have" | head -n 6)"
R=$(grep -c '^left-out	logs/cases/' "$B.summary" || true); [ "$R" = "$NO" ] || fail "$R rows for $NO files left out of cases/"
grep -q "^left-out	logs/cases/\[REDACTED:email\]	another file here has the name" "$B.summary" || fail "the second file of one name is not said: $(grep 'another file' "$B.summary" || true)"
[ "$(grep -c 'a file that holds secrets by its name' "$B.summary")" = 6 ] || fail "the names of files that hold secrets: $(grep 'holds secrets' "$B.summary")"
# the number, the same in every place: here and in the records, where nothing is left out
WD="1 not text, $((NO - 1)) by their names"; SAY="; $NO files left out ($WD), listed in MANIFEST.md"
said() { grep -qxF "left-out-files	$1	$2" "$B.summary" || fail "$3: the summary says $(grep '^left-out-files' "$B.summary" || echo nothing)"; grep -qx 'scan	clean' "$B.summary" || fail "$3: the summary's scan line"
  tail -n 1 "$T/out" | grep -qF "$PWD/$B — scan clean$4" && [ "$(tail -n 1 "$T/out" | sed 's/.*scan clean//')" = "$4" ] || fail "$3: the last line says $(tail -n 1 "$T/out")"
  sh checks/share.sh scan "$B" > "$T/scan" 2>&1 || fail "$3: scan: $(cat "$T/scan")"; [ "$(sed 's/.*[/]shares[/][^;]*//' "$T/scan")" = "$4" ] || fail "$3: scan says $(cat "$T/scan")"; }
said "$NO" "$WD" 'the first build' "$SAY"; grep -qF "\"left_out_files\": {\"total\": $NO, \"not text\": 1, \"by their names\": $((NO - 1))}" "$B/MANIFEST.json" || fail "MANIFEST.json says $(grep left_out_files "$B/MANIFEST.json" || echo nothing)"
grep -qxF -- "- Files left out of the parts here: $NO ($WD)." "$B/MANIFEST.md" || fail "MANIFEST.md says $(grep 'Files left out' "$B/MANIFEST.md" || echo nothing)"
# a bundle with no number in its manifest, made before: scanned as before
cp -R "$B" "$T/old"; cp "$B.known" "$T/old.known"; grep -v left_out_files "$B/MANIFEST.json" > "$T/old/MANIFEST.json"; sh checks/share.sh scan "$T/old" > "$T/scan" 2>&1 && ! grep -q 'left out' "$T/scan" || fail "a bundle with no number: $(cat "$T/scan")"
# a stand-in awk that drops the carriage return before each line end, as a rule put first in every program it is given
AW=$(command -v awk); mkdir -p "$T/aw"; cat > "$T/aw/awk" <<SH
#!/bin/sh
A=''; q() { printf "'%s'" "\$(printf %s "\$1" | sed "s/'/'\\\\\\\\''/g")"; }
R='{ sub(/\\r\$/, "") }'; P=''; X=''; trap '[ -z "\$X" ] || rm -f "\$X"' EXIT
while [ \$# -gt 0 ]; do case \$1 in -F|-v) A="\$A \$1 \$(q "\$2")"; shift 2 ;; -f) X=\$(mktemp); { printf '%s\\n' "\$R"; cat "\$2"; } > "\$X"; A="\$A -f \$(q "\$X")"; P=1; shift 2 ;; -*) A="\$A \$(q "\$1")"; shift ;; *) break ;; esac; done
[ -n "\$P" ] || { P="\$R
\$1"; shift; A="\$A \$(q "\$P")"; }
for a in "\$@"; do A="\$A \$(q "\$a")"; done; eval "$AW \$A"
SH
chmod +x "$T/aw/awk"; [ "$(printf 'a\r\nb\n' | "$T/aw/awk" '{ n += length($0) + 1 } END { print n }')" = 4 ] || fail 'the scene: the stand-in awk'
OP=$PATH; PATH=$T/aw:$PATH; b 2026-12-w; PATH=$OP
for f in win.txt win2.txt; do [ -f "$B/logs/cases/$f" ] || fail "$f, text with Windows line ends, is left out: $(grep "$f" "$B.summary")"; done
[ "$(sed -n 2p "$B/logs/cases/win.txt")" = 'api_key=[REDACTED:secret-assignment]' ] && [ "$(sed -n 2p "$B/logs/cases/win2.txt")" = 'token: [REDACTED:secret-assignment]' ] && [ "$(wc -l < "$B/logs/cases/win.txt" | tr -d ' ')" = 3 ] || fail "the secret in a text with Windows line ends: $(cat "$B/logs/cases/win.txt")"
[ ! -e "$B/logs/cases/nul.txt" ] && grep -q '^left-out	logs/cases/nul.txt	binary: not text' "$B.summary" || fail 'a file with a NUL and Windows line ends is in the bundle'
# a carriage return inside a line is one this awk reads, so the count differs: still out
[ ! -e "$B/logs/cases/lone.txt" ] || fail 'a file whose other carriage returns the awk reads is in the bundle'
# a user name of two letters, which the redaction never reads as a bare word; in GitHub manual, then, below, GitHub auto
printf 'run: active\nmode: tickets\n' > .vid/RUN-STATE.md
mkdir -p "$T/h2/$U/zq"; rm -rf "$D"; mkdir -p "$D"; for f in "zq@$C.ts" "list-zq@$C.ts" "listZq@$C.ts" "quizzqa@$C.ts" "list@$C.ts"; do w "$f"; done; HOME=$T/h2/$U/zq b 2026-12-z
[ "$(ls "$B/logs/cases")" = "list-at-$C.ts
quizzqa-at-$C.ts" ] || fail "with a user name of two letters: $(ls "$B/logs/cases")"; said 3 '3 by their names' 'two letters' '; 3 files left out (3 by their names), listed in MANIFEST.md'
# none, and one
grep -qx 'mode	github-manual' "$B.summary" || fail "not GitHub manual: $(grep '^mode' "$B.summary")"
mkdir -p .vid/plan; printf 'setup-answered key=github-mode value="auto" at=2026-12-01T00:00:00Z\n' > .vid/plan/setup
rm -f "$D"/*[zZ]q*; b 2026-12-n; grep -qx 'mode	github-auto' "$B.summary" && [ -f "$B/logs/cases/list-at-$C.ts" ] || fail 'in GitHub auto'; said 0 '' 'with none' '; no file left out'; printf 'x\000' > "$D/x.bin"; b 2026-12-o; said 1 '1 not text' 'with one' '; 1 file left out (1 not text), listed in MANIFEST.md'
L=$P/.vid; b 2026-12-v; [ ! -e "$B/logs/tmp" ] && grep -q '^left-out	logs/tmp	the scratch files of helpers' "$B.summary" || fail 'a .vid/ named as the logs folder shares its tmp/'
N=$(grep -rlF -e "$S" -e planted-word .vid/shares | grep -v '\.known$' | wc -l | tr -d ' '); [ "$N" = 0 ] || fail "a planted value is in $N files of the shares: $(grep -rlF -e "$S" -e planted-word .vid/shares | head -n 3)"
echo "share-left-out: ok ($NO left out, all named)"
