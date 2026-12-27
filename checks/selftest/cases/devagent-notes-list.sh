#!/bin/sh
# Purpose: selftest case — ENGINEERS-WATCH EW-7.1 and EW-7.2, DevAgent's notes reach GitHub, on the stand-in GitHub whose code repository
# refuses a file over 100 MB, as GitHub does: a nameless DevAgent (agents: conversation, so each next saves the notes) commits only its
# own records, on the notes head as the remote holds it. A 101 MB file in the work folder (sparse) and a file off the list are not in the
# pushed tree, and the save succeeds; a local notes history holding a refused commit does not stop the next save, which starts from the
# remote's head; a listed record over 1 MB is left out, the commit message names it, and `vid: notes not saved - — …` names it on the open
# ticket the pass works, once over two failed saves, then `vid: notes saved -` once; a failure standing across two tickets tells each once
# and both hear `vid: notes saved`, the closed one too; with no open ticket nothing is posted, until the next ticket's pass; a lost folder
# brings the list back with a ticket's open doubt and the deployer's state, a hosted production's `live` and `prev`, and nothing off the list; a dm-report.txt
# over 1 MB is saved as its newest whole lines, under 1 MB, the folder's own left whole; a loop's pass (agents: command) tells its ticket once
# and a whole save then says so. Skips where devagent/
# is absent. Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh — the script it reads by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-notes-list: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
# the stand-in remote refuses a file over 100 MB, as GitHub does
cat > "$T/code.git/hooks/pre-receive" <<'HOOK'
#!/bin/sh
z=0000000000000000000000000000000000000000
while read -r o n r; do [ "$n" != "$z" ] || continue
  git rev-list --objects "$n" --not --all | git cat-file --batch-check='%(objecttype) %(objectsize) %(rest)' | awk '$1 == "blob" && $2 > 104857600 { print "error: File " $3 " is over 100 MB; this exceeds the file size limit of 100.00 MB"; b = 1 } END { exit b }' >&2 || exit 1; done
exit 0
HOOK
chmod +x "$T/code.git/hooks/pre-receive"
gh_fake; g() { gh "$@" > /dev/null; }
NB=refs/heads/vid-dev/notes; W=$T/w; mkdir -p "$W"
note() { printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 3600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$1" > "$T/note.$2"; }
note "$W" 1; RC=0; sh "$DM" here "$T/note.1" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here failed ($RC)"
nx() { RC=0; DM_WORK=$W sh "$DM" next > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next failed ($RC)"; }
on() { git -C "$T/code.git" ls-tree -r --name-only "$NB" 2>/dev/null | grep -qxF "$1"; }
cnt() { n=0; for k in $(ls "$FAKEGH/issues/$1/comments" 2>/dev/null); do head -n 1 "$FAKEGH/issues/$1/comments/$k" | grep -q "^$2" && n=$((n + 1)); done; echo "$n"; }
big() { awk 'BEGIN { for (i = 0; i < 15000; i++) printf "ROW-%05d a known limit, written out at some length to pass a megabyte in all\n", i }' > "$W/known-limits.txt"; }
g issue create -R owner/code --title t1 --body x --label ticket
mkdir -p "$W/tickets"; echo 'claimed: the record' > "$W/tickets/1.txt"; printf 'host: local\n' > "$W/dev-setup.txt"; echo 'off the list' > "$W/scratch.txt"
printf 'grade\tdoubt ROW-001 (1) | what | repair\t\n' > "$W/doubts-1.txt"; echo part > "$W/doubts-1.txt.t"
dd if=/dev/null of="$W/big.bin" bs=1 seek=105906176 2> /dev/null || fail 'the 101 MB sparse file could not be made'
# a 101 MB file in the work folder: the notes saved, and it is not in the pushed tree, nor a file off the list
nx; grep -qx 'claim 1' "$T/out" || fail 'next did not print claim 1'
on tickets/1.txt || fail "the notes were not saved beside a 101 MB file: $(tail -n 3 "$W/dm-report.txt" 2>/dev/null)"
on dm-note.txt && on dev-setup.txt || fail 'the job note or the dev setup record is not in the notes'
! on big.bin || fail 'the 101 MB file reached the notes branch'; ! on scratch.txt || fail 'a file off the list reached the notes branch'
on doubts-1.txt || fail "a ticket's settled doubts are not in the notes"; ! on doubts-1.txt.t || fail 'a part-written doubts file reached the notes branch'
! git -C "$T/code.git" ls-tree -r --name-only "$NB" | grep -q '^\.claude/' || fail 'the work folder'"'"'s .claude/ reached the notes branch'
[ "$(cnt 1 'vid: notes ')" = 0 ] || fail 'a whole save posted a notes comment'
# a local notes history holding a refused commit: the next save starts from the remote's head and succeeds
NG=$W/.notes.git; b=$(git --git-dir="$NG" hash-object -w "$W/big.bin"); t=$(printf '100644 blob %s\tbig.bin\n' "$b" | git --git-dir="$NG" mktree)
p=$(git --git-dir="$NG" rev-parse -q --verify refs/heads/notes || true); c=$(git --git-dir="$NG" -c user.name=x -c user.email=x@y commit-tree "$t" ${p:+-p "$p"} -m 'dev notes')
git --git-dir="$NG" update-ref refs/heads/notes "$c"; rm -f "$W/big.bin"
echo 'built: the record' >> "$W/tickets/1.txt"; nx
git -C "$T/code.git" show "$NB:tickets/1.txt" 2>/dev/null | grep -qx 'built: the record' || fail "the save after a refused commit in the local history did not reach the remote: $(tail -n 2 "$W/dm-report.txt" 2>/dev/null)"
! git -C "$T/code.git" rev-list --objects "$NB" | grep -q " big.bin$" || fail 'the refused commit was pushed again'
# a listed record over 1 MB: left out, named in the commit message and, once over two failed saves, on the open ticket
big; echo 'a step' >> "$W/tickets/1.txt"; nx
! on known-limits.txt || fail 'a listed record over 1 MB reached the notes branch'
git -C "$T/code.git" log -1 --format=%s "$NB" | grep -q '^dev notes — left out: known-limits\.txt' || fail "the save's message does not begin with the file left out: $(git -C "$T/code.git" log -1 --format=%s "$NB")"
git -C "$T/code.git" show "$NB:tickets/1.txt" | grep -qx 'a step' || fail 'the save that left a file out did not save the rest'
[ "$(cnt 1 'vid: notes not saved - — ')" = 1 ] || fail "the open ticket got $(cnt 1 'vid: notes not saved') vid: notes not saved comments, not 1"
for k in $(ls "$FAKEGH/issues/1/comments"); do head -n 1 "$FAKEGH/issues/1/comments/$k"; done | grep '^vid: notes not saved' | grep -qF known-limits.txt || fail 'the notes not saved comment does not name the file left out'
echo 'another step' >> "$W/tickets/1.txt"; nx; [ "$(cnt 1 'vid: notes not saved')" = 1 ] || fail "a second failed save told the ticket again: $(cnt 1 'vid: notes not saved')"
rm -f "$W/known-limits.txt"; echo 'small' > "$W/known-limits.txt"; nx
[ "$(cnt 1 'vid: notes saved -')" = 1 ] || fail "the whole save posted $(cnt 1 'vid: notes saved') vid: notes saved comments, not 1"; on known-limits.txt || fail 'the shrunk record was not saved'
nx; [ "$(cnt 1 'vid: notes saved')" = 1 ] || fail 'a later whole save posted vid: notes saved again'
# a failure standing across two tickets: each told once, both hear vid: notes saved, the closed one too
big; echo 'a third step' >> "$W/tickets/1.txt"; nx; [ "$(cnt 1 'vid: notes not saved')" = 2 ] || fail 'a new failure did not tell the ticket'
g issue close 1 -R owner/code; g issue create -R owner/code --title t2 --body x --label ticket; nx; grep -qx 'claim 2' "$T/out" || fail 'next did not print claim 2'
[ "$(cnt 2 'vid: notes not saved')" = 1 ] && [ "$(cnt 1 'vid: notes not saved')" = 2 ] || fail "a pass on a new ticket: #2 told $(cnt 2 'vid: notes not saved'), #1 told $(cnt 1 'vid: notes not saved')"
nx; [ "$(cnt 2 'vid: notes not saved')" = 1 ] || fail 'the new ticket was told twice'
echo small > "$W/known-limits.txt"; nx; [ "$(cnt 1 'vid: notes saved')" = 2 ] && [ "$(cnt 2 'vid: notes saved')" = 1 ] || fail "after the whole save: #1 heard $(cnt 1 'vid: notes saved'), #2 $(cnt 2 'vid: notes saved')"
# no open ticket: nothing posted, until the next ticket's pass
g issue close 2 -R owner/code; big; nx; grep -qx none "$T/out" || fail 'next with no open ticket'
[ "$(cnt 2 'vid: notes not saved')" = 1 ] && [ "$(cnt 1 'vid: notes not saved')" = 2 ] || fail 'a failed save with no open ticket was posted'
g issue create -R owner/code --title t3 --body x --label ticket; nx; [ "$(cnt 3 'vid: notes not saved')" = 1 ] || fail 'the next ticket'"'"'s pass was not told'
# a dm-report.txt over 1 MB: saved as its newest complete lines, under 1 MB, and left whole in the work folder
awk 'BEGIN { for (i = 0; i < 16000; i++) printf "report line %06d, a line of the report written out to pass a megabyte\n", i }' > "$W/dm-report.txt"
echo small > "$W/known-limits.txt"; z0=$(wc -c < "$W/dm-report.txt" | tr -d ' '); echo 'a fourth step' >> "$W/tickets/1.txt"; nx
on dm-report.txt || fail 'a dm-report.txt over 1 MB is not in the notes'; zr=$(git -C "$T/code.git" cat-file -s "$NB:dm-report.txt")
[ "$zr" -lt 1048576 ] || fail "the saved report is $zr bytes, not under 1 MB"
git -C "$T/code.git" show "$NB:dm-report.txt" | sed -n 1p | grep -qE '^report line [0-9]{6}, a line' || fail 'the saved report does not begin with a whole line'
[ "$(git -C "$T/code.git" show "$NB:dm-report.txt" | tail -n 1)" = "$(tail -n 1 "$W/dm-report.txt")" ] || fail 'the saved report does not end with the newest line'
[ "$(wc -c < "$W/dm-report.txt" | tr -d ' ')" = "$z0" ] || fail 'the save cut the work folder'"'"'s own report'
# a lost folder: the list back, with the deployer's state (a hosted production's live and prev), nothing off it
echo small > "$W/known-limits.txt"; P=$W/production; mkdir -p "$P/p2-1/checkout" "$P/data" "$P/backups"; echo p2-1 > "$P/live"; echo p2-1 > "$P/hosted"
echo 1111111 > "$P/p2-1/commit"; echo 0000000 > "$P/p2-1/prev"; echo none > "$P/p2-1/backup"; echo https://app.example.invalid > "$P/p2-1/addr"
echo code > "$P/p2-1/checkout/main.c"; echo rows > "$P/data/store"; echo dump > "$P/backups/b.sql"; echo log > "$P/p2-1/log"; echo tests/a.spec > "$W/again-seen"; nx; on again-seen || fail 'the test files seen to fail in company are not in the notes'
on production/live && on production/hosted && on production/p2-1/prev && on production/p2-1/commit || fail "the deployer's state is not in the notes"
! on production/p2-1/checkout/main.c && ! on production/data/store && ! on production/backups/b.sql && ! on production/p2-1/log || fail "a checkout, data, a backup or a log reached the notes branch"
W2=$T/w2; mkdir -p "$W2"; note "$W2" 2; RC=0; sh "$DM" here "$T/note.2" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here in a new folder failed ($RC)"
[ "$(cat "$W2/production/live" 2>/dev/null)" = p2-1 ] && [ "$(cat "$W2/production/p2-1/prev" 2>/dev/null)" = 0000000 ] || fail "a lost folder did not find its hosted production's live and prev again"
grep -qx 'claimed: the record' "$W2/tickets/1.txt" && [ -f "$W2/dev-setup.txt" ] || fail 'a lost folder did not get its records back'
RC=0; DM_WORK=$W2 sh "$DM" doubts 1 > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && grep -q '^settled 1: .*1 open' "$T/out" && grep -qxF 'doubt ROW-001 (1) | what | repair' "$T/out" || fail "a lost folder lost the ticket's open doubt ($RC)"
[ ! -e "$W2/scratch.txt" ] && [ ! -e "$W2/production/p2-1/checkout" ] || fail 'a lost folder got back a file off the list'
[ "$(sed -n 's/^work: *//p' "$W2/dm-note.txt")" = "$W2" ] || fail 'the given note did not stand over the one the notes hold'
# the loop (agents: command), on a stand-in GitHub of its own: a pass whose save leaves a file out tells the pass's ticket once, then a whole save says so
{ git init -q --bare "$T/code3.git"; git -C "$T/code3.git" symbolic-ref HEAD refs/heads/main; git -C "$T/s" push -q "$T/code3.git" HEAD:refs/heads/main; }
mkdir -p "$T/gh3"; echo owner/code > "$T/gh3/repo"; echo "$T/code3.git" > "$T/gh3/remote"; FAKEGH=$T/gh3; export FAKEGH
cat > "$T/bin/claude" <<'C'
#!/bin/sh
printf '{"type":"system","subtype":"init","model":"%s"}\n' "$FC_MODEL"
printf '{"type":"result","subtype":"success","is_error":false,"duration_ms":1000,"num_turns":1,"result":"done"}\n'
C
chmod +x "$T/bin/claude"; FC_MODEL=$(sed -n 's/^MODEL0=\([^ ]*\).*/\1/p' "$DM"); export FC_MODEL
W3=$T/w3; mkdir -p "$W3/tickets"; printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 60\nagent-time-limit: 60\nagent-turn-limit: 5\nagents: command\n' "$W3" > "$W3/note"
echo 'a record' > "$W3/tickets/1.txt"; g issue create -R owner/code --title t1 --body x --label ticket; W=$W3; big
lo() { RC=0; DM_WORK=$W3 DM_TICK=1 DM_FIRST=5 sh "$DM" loop "$W3/note" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the loop failed ($RC)"; }
lo; grep -q 'the loop stopped: a pass ended twice' "$W3/dm-report.txt" || fail "the loop did not end after its passes: $(tail -n 2 "$W3/dm-report.txt")"
[ "$(cnt 1 'vid: notes not saved - — left out: known-limits.txt')" = 1 ] || fail "a loop's passes told their ticket $(cnt 1 'vid: notes not saved') times, not once"
echo small > "$W3/known-limits.txt"; echo x > "$W3/dm-stop"; lo; rm -f "$W3/dm-stop"
[ "$(cnt 1 'vid: notes saved -')" = 1 ] || fail "the loop's whole save posted $(cnt 1 'vid: notes saved') vid: notes saved comments, not 1"
exit 0
