#!/bin/sh
# Purpose: selftest case — a DevAgent that moves to another computer comes back with what runs its tests. On the stand-in GitHub, a work
# folder whose dev setup record names scripts in a folder of its own: a save puts that folder's files in the notes, the ones run as programs
# still so, with each ticket's requests-, cases- and no-red- lists and the fault patches; a .env file and a private key there never reach
# GitHub and are named once as left out; nor do the job notes, the agents' folders, a run or a node_modules. A new, empty work folder at
# another path gets them back, its record's command lines name the new folder, its start: runs there, and the measure of the old machine is
# gone, so a new one is due. A list with a private key in it stays out too; a folder named between quotes, or with an escaped blank, is found; in a
# work folder whose own path has a blank the record is left as it was, and that is said. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh — the script it reads by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-notes-testenv: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; gh issue create -R owner/code --title t1 --body x --label ticket > /dev/null
note() { mkdir -p "$1"; printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 3600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$1" > "$T/note.$2"
  RC=0; ( cd "$1" && sh "$DM" here "$T/note.$2" ) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here in $1 ($RC)"; }
W=$T/old; note "$W" 1; mkdir -p "$W/bed/web" "$W/bed/node_modules/x" "$W/tickets" "$W/faults/1" "$W/jobs" "$W/agents/builder-1" "$W/runs/r1"
printf '#!/bin/sh\necho "up from $0"\n' > "$W/bed/up.sh"; chmod +x "$W/bed/up.sh"; echo 'image: web' > "$W/bed/web/compose.yml"; echo x > "$W/bed/node_modules/x/i.js"
echo 'TOKEN=not-for-github' > "$W/bed/.env"; printf -- '-----BEGIN %s KEY-----\nnot-for-github\n' PRIVATE > "$W/bed/web/tls.pem"
printf -- '-----BEGIN %s KEY-----\nnot-for-github\n' 'RSA PRIVATE' > "$W/bed/web/settings.txt"; printf 'root %s/bed\nother %s-er/bed\n' "$W" "$W" > "$W/bed/web/paths.conf"
printf -- '-----BEGIN %s KEY-----\nnot-for-github\n' PRIVATE > "$W/requests-2.txt"; mkdir -p "$W/two words" "$W/three words"; echo q > "$W/two words/q.sh"; echo e > "$W/three words/e.sh"
mkdir -p "$W/heap" "$HOME/elsewhere"; i=0; while [ "$i" -lt 501 ]; do : > "$W/heap/$i"; i=$((i + 1)); done; echo x > "$HOME/elsewhere/ready.sh"; dd if=/dev/zero of="$W/bed/image.bin" bs=1024 count=1100 2>/dev/null
printf 'repo: x\nengines: one\nservices: ls %s/heap; sh %s/elsewhere/ready.sh; sh "%s/two words/q.sh"; sh %s/three\\ words/e.sh\nstart: sh %s/bed/up.sh start\nstop: sh %s/bed/up.sh stop\nmeasured: 12 900 2026-12-01T00:00:00Z\n' "$W" "$HOME" "$W" "$W" "$W" "$W" > "$W/dev-setup.txt"
echo 'claimed: the record' > "$W/tickets/1.txt"; echo ask > "$W/requests-1.txt"; echo end > "$W/cases-1.txt"; echo ROW-001 > "$W/no-red-1.txt"; echo patch > "$W/faults/1/ROW-001.patch"
echo job > "$W/jobs/1-builder-1.txt"; echo out > "$W/runs/r1/log"; echo n > "$W/agents/builder-1/kept"
( cd "$W" && DM_WORK=$W sh "$DM" next ) > "$T/out" 2>&1 || true
git -C "$T/code.git" ls-tree -r refs/heads/vid-dev/notes > "$T/tree" 2>/dev/null || fail 'no notes were saved'
on() { cut -f2 "$T/tree" | grep -qxF "$1"; }
on dev-setup.txt || fail 'the scene proves nothing: the setup record is not in the notes'
on bed/up.sh && on bed/web/compose.yml || fail 'the files the setup record runs are not in the notes: a DevAgent on another computer cannot run a test'
grep -q '^100755 .*	bed/up.sh$' "$T/tree" || fail 'a script run as a program is saved as a plain file'
for f in 'two words/q.sh' 'three words/e.sh' requests-1.txt cases-1.txt no-red-1.txt faults/1/ROW-001.patch; do on "$f" || fail "$f is not in the notes"; done
! grep -E '	(jobs|agents|runs)/|node_modules' "$T/tree" || fail 'a job note, an agent folder, a run or a node_modules reached GitHub'
! on bed/.env && ! on bed/web/tls.pem && ! on bed/web/settings.txt && ! on requests-2.txt || fail 'a secret reached GitHub'
! git -C "$T/code.git" grep -q 'not-for-github' refs/heads/vid-dev/notes -- || fail 'the text of a secret reached GitHub'
git -C "$T/code.git" log -1 --format=%B refs/heads/vid-dev/notes | grep -q 'left out: .*bed/\.env' || fail 'the secret left out is not named'
L=$(grep -c 'left out of the notes' "$W/dm-report.txt" || true); [ "$L" = 1 ] || fail "what is left out is named $L times in dm-report.txt, not once"
for x in 'heap/, over 500 files' 'ready.sh, outside the work folder' 'bed/web/settings.txt, a secret' 'bed/image.bin, over 1 MB'; do grep 'left out of the notes' "$W/dm-report.txt" | grep -qF "$x" || fail "dm-report.txt does not name: $x"; done
! grep -q '	heap/' "$T/tree" && ! on bed/image.bin || fail 'a folder of over 500 files, or a file over 1 MB, is in the notes'
! grep -rq 'notes not saved' "$T"/gh* 2>/dev/null && ! grep -q 'could not be saved' "$W/dm-report.txt" || fail 'what is left out by rule is said as a failed save'
( cd "$W" && echo more >> tickets/1.txt && DM_WORK=$W sh "$DM" next ) > "$T/out" 2>&1 || true
[ "$(grep -c 'left out of the notes' "$W/dm-report.txt")" = 1 ] || fail 'what is left out is named again at the next save'
N=$T/new; note "$N" 2; [ -x "$N/bed/up.sh" ] && [ -f "$N/bed/web/compose.yml" ] && [ -f "$N/faults/1/ROW-001.patch" ] || fail 'the new folder did not get the test environment back'
! grep -F "$W/" "$N/dev-setup.txt" || fail 'the record still names the old folder'
printf 'root %s/bed\nother %s-er/bed\n' "$N" "$W" | cmp -s - "$N/bed/web/paths.conf" || fail "a file of the environment does not name the new folder, or another folder's name was changed"
c=$(sed -n 's/^start: //p' "$N/dev-setup.txt"); [ "$(sh -c "$c")" = "up from $N/bed/up.sh" ] || fail "the record's start: does not run in the new folder"
! grep -q '^measured:' "$N/dev-setup.txt" || fail 'the measure of the other machine stands'
N=$T/new\ place; note "$N" 3; [ -x "$N/bed/up.sh" ] && grep -q "^start: sh $W/bed/up.sh" "$N/dev-setup.txt" && ! grep -q '^measured:' "$N/dev-setup.txt" && grep -q 'the setup pass writes its command lines again' "$N/dm-report.txt" || fail 'in a work folder with a blank in its path the record is not left as it was, or that is not said'
echo 'devagent-notes-testenv: ok'
