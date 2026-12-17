#!/bin/sh
# Purpose: selftest case — a save of DevAgent's notes makes few git calls (PH-5), devagent/dev-manager/dm.sh nsave on the fake gh. A conversation's
# work folder of 300 ticket records and the rest: one `next` with its save makes at most 25 git calls, counted through a stand-in on PATH. The notes'
# tree is the one the older way gives, one hash-object and one update-index a file, made here: a name with a space and one that ends in a carriage return kept, dm-report.txt's newest lines
# alone once it is past 1 MB, the dev setup record less its private lines. A record over 1 MB is left out and named in the commit; a save with nothing
# changed makes no commit; .notes.git gets no index file, nothing stays in the temporary folder, and an index left by an older save goes. When the one
# hash-object or the one update-index fails, git's first line is the words, no path of this machine in them, and the next save makes it. Skips where
# devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh — the script it runs by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh; NB=refs/heads/vid-dev/notes
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-notes-calls: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake
# the stand-in git: each call a line in $T/calls, the real one run; a call whose words hold what $T/git-fail names fails, with git's own kind of words
RG=$(command -v git); mkdir -p "$T/gb"; cat > "$T/gb/git" <<SH
#!/bin/sh
echo "\$*" >> "$T/calls"
if [ -f "$T/git-fail" ]; then case " \$* " in *" \$(cat "$T/git-fail") "*) cat > /dev/null; echo "warning: in the working copy of 'x', LF will be replaced by CRLF" >&2; echo "fatal: Unable to create '$T/w/.notes.git/index.lock': Permission denied" >&2; echo 'a second line' >&2; exit 128 ;; esac; fi
exec "$RG" "\$@"
SH
chmod +x "$T/gb/git"; PATH=$T/gb:$PATH; export PATH
W="$T/w"; mkdir -p "$W/tickets" "$W/production/p1" "$T/tmp"
printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 3600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$W" > "$T/note"
RC=0; sh "$DM" here "$T/note" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here ($RC)"; DM_WORK=$W; export DM_WORK; sh "$DM" next > "$T/out" 2>&1 || fail 'a first save'; "$RG" --git-dir="$W/.notes.git" read-tree --empty; [ -f "$W/.notes.git/index" ] || fail 'the older index was not laid'
i=1; while [ "$i" -le 300 ]; do printf 'claimed\nstep %s\r\n' "$i" > "$W/tickets/$i.txt"; i=$((i + 1)); done; echo 'kept by hand' > "$W/tickets/7 a note.txt"; : > "$W/tickets/empty.txt"; echo one > "$W/tickets/cr"; echo another > "$W/tickets/cr$(printf '\r')"
awk 'BEGIN { for (i = 0; i < 60000; i++) print "line " i " of a long record" }' > "$W/tickets/301.txt"; awk 'BEGIN { for (i = 0; i < 60000; i++) print "report line " i " of many" }' > "$W/dm-report.txt"
printf 'repo: owner/code\nhost-login: hostco login --token made-up-token\nready: hostco wait\ninfrastructure: provided\n' > "$W/dev-setup.txt"; echo 'TA	1	m	5	2' > "$W/agents.txt"
echo p1 > "$W/production/live"; echo 1111111 > "$W/production/p1/commit"
nx() { : > "$T/calls"; RC=0; TMPDIR=$T/tmp sh "$DM" next > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next ($RC)"; N=$(wc -l < "$T/calls" | tr -d ' '); }
tip() { "$RG" -C "$T/code.git" rev-parse "$NB" 2>/dev/null || echo none; }
cp "$W/dm-report.txt" "$T/report"; nx; ! grep -q 'could not' "$T/out" || fail 'the save failed'; [ "$N" -le 25 ] || fail "a save of 300 records made $N git calls: $(cut -d' ' -f1-4 "$T/calls" | sort | uniq -c | sort -rn | head -n 4)"; N1=$N
# the older way: one hash-object and one update-index a file, into an index of its own
"$RG" init -q --bare "$T/old.git"; o() { "$RG" --git-dir="$T/old.git" --work-tree="$W" "$@"; }
put() { o update-index --add --cacheinfo "100644,$2,$1"; }
( cd "$W" && find tickets -type f ! -name 301.txt; echo dm-note.txt; echo agents.txt; echo live.txt; echo production/live; echo production/p1/commit ) > "$T/list"
while IFS= read -r f; do put "$f" "$(o hash-object -w -- "$W/$f")"; done < "$T/list"
put dm-report.txt "$(tail -c 1048575 "$T/report" | sed 1d | o hash-object -w --stdin)"; put dev-setup.txt "$(printf 'repo: owner/code\ninfrastructure: provided\n' | o hash-object -w --stdin)"
OT=$(o write-tree); NT=$("$RG" -C "$T/code.git" rev-parse "$NB^{tree}"); [ "$OT" = "$NT" ] || { "$RG" -C "$T/code.git" ls-tree -r "$NT" > "$T/a"; o ls-tree -r "$OT" > "$T/b"; fail "the tree is not the older way's: $(diff "$T/b" "$T/a" | head -n 5)"; }
"$RG" -C "$T/code.git" cat-file -e "$NB:tickets/7 a note.txt" 2>/dev/null || fail 'a name with a space was not kept'
! "$RG" -C "$T/code.git" show "$NB:dev-setup.txt" | grep -Eq '^(host-login|ready):' || fail 'the private lines were saved'
[ "$("$RG" -C "$T/code.git" log -1 --format=%s "$NB")" = 'dev notes — left out: tickets/301.txt' ] && ! "$RG" -C "$T/code.git" cat-file -e "$NB:tickets/301.txt" 2>/dev/null || fail "the record over 1 MB: $("$RG" -C "$T/code.git" log -1 --format=%s "$NB")"
noix() { [ -z "$(find "$W/.notes.git" -maxdepth 1 -name '*index*' -o -maxdepth 1 -name save-list)" ] || fail "$1: .notes.git holds $(ls "$W/.notes.git")"; [ -z "$(ls -A "$T/tmp")" ] || fail "$1 left files in the temporary folder: $(ls -A "$T/tmp")"; }
noix 'a save'
# nothing left out and nothing changed: no commit
rm -f "$W/tickets/301.txt"; nx; C0=$(tip); nx; [ "$(tip)" = "$C0" ] || fail 'a save with nothing changed made a commit'
# the one call fails: git's first line, with no path of this machine, and no commit; the next save makes it
for w in --stdin-paths --index-info; do echo "more $w" >> "$W/tickets/5.txt"; echo "$w" > "$T/git-fail"; C0=$(tip); nx; rm -f "$T/git-fail"; [ "$(tip)" = "$C0" ] || fail "with $w failing a commit was made"
  l=$(grep ' the notes could not be saved: ' "$W/dm-report.txt" | tail -n 1); case $l in *" the notes could not be saved: fatal: Unable to create 'index.lock': Permission denied") ;; *) fail "with $w failing the words are: $l" ;; esac
  noix "a save with $w failing"; nx; "$RG" -C "$T/code.git" show "$NB:tickets/5.txt" | grep -qxF "more $w" || fail "the save after $w failed did not make it"; done
# a record that cannot be read: named, as before
if [ "$(id -u)" != 0 ]; then chmod 000 "$W/tickets/9.txt"; C0=$(tip); echo more >> "$W/tickets/5.txt"; nx; chmod 644 "$W/tickets/9.txt"; [ "$(tip)" = "$C0" ] && grep -qF ' the notes could not be saved: tickets/9.txt could not be put in the notes' "$W/dm-report.txt" || fail "a record that cannot be read: $(tail -n 2 "$W/dm-report.txt")"; fi
echo "devagent-notes-calls: ok ($N1 git calls)"
