#!/bin/sh
# Purpose: selftest case — a DevAgent shares its run by the one share. A made-up DevAgent work folder (a space in its path; no .vid,
# no git) holding its note, report, agents' list, known limits, an agent's folder whose log names its session, a clone with a
# committer and a .env, a test run with its checkout c/, a package store, and the deployer's state with its data store, a backup,
# staging's seed dump, a rehearsal's data and dump; and a Claude projects folder of the case's own with the agent's session (and its subagent), the
# work folder's own session (and its helper), a session in a folder whose name only begins like the work folder's, and one
# elsewhere. Convicts unless `share.sh build --devagent <work folder>`, run from another folder, writes the bundle under
# <work folder>/shares/ alone (no .vid made, nothing else changed), named <yyyy-mm>-devagent-<project>, with the work folder in
# logs/ and none of the clone, a helper's scratch files, the checkout, the store, the data, the backup, the rehearsal's data and dump (each listed as left
# out, the data as the product's), no records/, the two named sessions and their folders in conversations/ and neither other;
# the planted token, the committer's name and the .env value redacted, the scan clean, .known and the review page beside it; the
# summary naming shares/<run>, GitHub auto and the project; FINDINGS.md naming the report and the known limits, the run card the
# code repository. A named DevAgent's run, built from inside the folder, is <yyyy-mm>-devagent-<token>-<project> and leaves the
# first share out. A folder with no note is refused; --devagent with --logs is a usage error. share-push from the work folder puts
# the bundle at projects/<project>/<run>/ and refuses one with a value planted after its scan. ViD's own share naming the same
# folder as its logs, or a folder holding it, in GitHub auto, leaves the data, the dumps and shares/ out too. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "share-devagent: $*" >&2; cat "$T/out" >&2 2>/dev/null || true; exit 1; }
[ -f "$CHECKS/share.sh" ] || fail 'no checks/share.sh'
SH=$CHECKS/share.sh; GS=$CHECKS/github.sh
. "$CHECKS/selftest/fixtures/share-toy.sh"; sh_toy "$T/ghs"   # the share's fake gh first on PATH, its made-up accounts
export CLAUDE_CONFIG_DIR="$T/claude"; PR=$CLAUDE_CONFIG_DIR/projects; mkdir -p "$PR"
enc() { printf '%s' "$1" | sed 's/[^A-Za-z0-9]/-/g'; }
# the work folder
WK="$T/dev work"; mkdir -p "$WK"; WK=$(cd "$WK" && pwd -P)
mkdir -p "$WK/agents/builder-1" "$WK/clones/dm" "$WK/runs/r1/c" "$WK/production/data" "$WK/production/backups" "$WK/rehearsal/h1/data" "$WK/staging/s1" "$WK/pkg-store/v1" "$WK/tickets"
printf 'repo: quill-tester/Toy-App\nlabels-prefix: vid:\nwork: %s\ntime-limit: 3600\nagents: command\n' "$WK" > "$WK/dm-note.txt"
TOKEN="gh""p_Zq7Xv9Lm2Np4Rs6Tu8Wy0Ab1Cd3Ef5"   # built, so the file holds no token shape
printf '2026-12-01T10:00:00Z the loop stopped: the time limit\nreviewed by Bramble Okonkwo-Vale\nused %s\n' "$TOKEN" > "$WK/dm-report.txt"
printf 'BU\t12\tclaude-opus-5-5\t300\t20\n' > "$WK/agents.txt"; printf 'state\tstopped\t2026-12-01T10:00:00Z\n' > "$WK/live.txt"
printf 'row 7: the export to the old format is a known limit\nthe key was qv8Rt5Yw3Kp9Lm2Xz\n' > "$WK/known-limits.txt"
printf '{"type":"system","subtype":"init","session_id":"S-agent-1","model":"claude-opus-5-5"}\n{"type":"result","result":"built"}\n' > "$WK/agents/builder-1/log"
mkdir -p "$WK/agents/fixer-2"; printf '{"type": "system", "subtype": "init", "session_id": "S-agent-2"}\n' > "$WK/agents/fixer-2/log"   # JSON's spaces
printf 'built the login form\n' > "$WK/agents/builder-1/handback"; printf 'ticket: 12\n' > "$WK/agents/builder-1/note"
( cd "$WK/clones/dm" && git init -q && printf 'app\n' > app.txt && printf 'API_SECRET=qv8Rt5Yw3Kp9Lm2Xz\n' > .env && git add app.txt \
  && GIT_AUTHOR_NAME='Bramble Okonkwo-Vale' GIT_AUTHOR_EMAIL=bramble@example.net GIT_COMMITTER_NAME='Bramble Okonkwo-Vale' GIT_COMMITTER_EMAIL=bramble@example.net \
  git commit -qm one ) || fail 'the clone could not be made'
mkdir -p "$WK/clones/dm/vendor/widget"; ( cd "$WK/clones/dm/vendor/widget" && git init -q && printf 'w\n' > w.txt && git add w.txt \
  && GIT_AUTHOR_NAME='Quentin Marlowe-Ashby' GIT_AUTHOR_EMAIL=quentin@example.net GIT_COMMITTER_NAME='Quentin Marlowe-Ashby' GIT_COMMITTER_EMAIL=quentin@example.net \
  git commit -qm one ) || fail 'the nested repository could not be made'
printf 'ask here\nstarted 2026-12-01T09:00:00Z\n' > "$WK/runs/r1/run.txt"; printf 'checkout\n' > "$WK/runs/r1/c/app.txt"
printf 'customer row\n' > "$WK/production/data/store.txt"; printf 'INSERT INTO people VALUES (1);\n' > "$WK/production/backups/r3.dump"
printf 'r3\n' > "$WK/production/live"; printf 'INSERT INTO people VALUES (3);\n' > "$WK/staging/s1/seed.dump"; printf 's1\n' > "$WK/staging/s1/commit"; printf 'copy row\n' > "$WK/rehearsal/h1/data/store.txt"; printf 'INSERT 2\n' > "$WK/rehearsal/h1/dump"
printf 'package\n' > "$WK/pkg-store/v1/a.txt"; mkdir -p "$WK/agents/builder-1/tmp"; echo scratch > "$WK/agents/builder-1/tmp/s.txt"   # INIT-FIXES-6: a helper's scratch files
# the Claude projects folder: the agent's session by its id, the work folder's own, and two neither names
CA=$PR/$(enc "$WK/clones/dm"); CW=$PR/$(enc "$WK"); mkdir -p "$CA/S-agent-1/subagents" "$CW/C-conv/subagents" "$CW-other" "$PR/-elsewhere"
printf '{"sessionId":"S-agent-1","type":"user","text":"the fix was made by Bramble Okonkwo-Vale, the widget by Quentin Marlowe-Ashby"}\n' > "$CA/S-agent-1.jsonl"; printf '{"sessionId":"S-agent-2"}\n' > "$CA/S-agent-2.jsonl"; printf '{"agent":"x"}\n' > "$CA/S-agent-1/subagents/agent-x.jsonl"
printf '{"sessionId":"C-conv","type":"user"}\n' > "$CW/C-conv.jsonl"; printf '{"agent":"h1"}\n' > "$CW/C-conv/subagents/agent-h1.jsonl"
printf '{"sessionId":"U-other"}\n' > "$CW-other/U-other.jsonl"; printf '{"sessionId":"U-else"}\n' > "$PR/-elsewhere/U-else.jsonl"
( cd "$WK" && find . | LC_ALL=C sort ) > "$T/before"
# the build, from a folder that is no project
mkdir -p "$T/away"; cd "$T/away"
sh "$SH" build --devagent "$WK" > "$T/out" 2>&1 || fail 'the DevAgent build failed'
M=$(date -u '+%Y-%m'); R=$M-devagent-toy-app; B=$WK/shares/$R
[ -d "$B" ] || { ls -a "$WK/shares" >&2 2>/dev/null || true; fail "no bundle at shares/$R in the work folder"; }
[ ! -e "$WK/.vid" ] || fail 'the build made a .vid in the work folder'
( cd "$WK" && find . -path ./shares -prune -o -print | LC_ALL=C sort ) > "$T/after"; grep -vx './shares' "$T/before" > "$T/before.s" || true
cmp -s "$T/before.s" "$T/after" || fail "the build changed the work folder outside shares/: $(diff "$T/before.s" "$T/after" | head -n 3)"
[ ! -e "$T/away/.vid" ] && [ -z "$(ls -A "$T/away")" ] || fail 'the build wrote in the folder it ran from'
S=$WK/shares/$R.summary; [ -f "$S" ] || fail 'no summary beside the bundle'
grep -qx "folder	shares/$R" "$S" || fail "the summary's folder: $(grep '^folder' "$S")"
grep -qx 'mode	github-auto' "$S" && grep -qx 'project	toy-app' "$S" && grep -qx "run	$R" "$S" && grep -qx 'scan	clean' "$S" || fail "the summary's mode, project, run or scan: $(head -n 6 "$S" | paste -sd '|' -)"
grep -q "^review	shares/$R.review	" "$S" || fail "the summary's review line: $(grep '^review' "$S")"
[ -f "$WK/shares/$R.known" ] && [ -f "$WK/shares/$R.review" ] || fail 'no .known or review page beside the bundle'
for f in dm-note.txt dm-report.txt agents.txt live.txt known-limits.txt agents/builder-1/handback agents/builder-1/log.gz agents/builder-1/note production/live staging/s1/commit runs/r1/run.txt; do
  [ -f "$B/logs/$f" ] || fail "logs/$f is not in the bundle"; done
[ ! -e "$B/records" ] || fail 'a records/ part on the DevAgent side'
for x in clones agents/builder-1/tmp runs/r1/c pkg-store production/data production/backups staging/s1/seed.dump rehearsal/h1/data rehearsal/h1/dump; do
  [ ! -e "$B/logs/$x" ] || fail "logs/$x is in the bundle"; grep -q "\"logs/$x\"" "$B/MANIFEST.json" || fail "logs/$x is not listed as left out"; done
grep -q '"logs/production/backups", "[^"]*the product'"'"'s data, never shared"' "$B/MANIFEST.json" || fail "the backups' reason: $(grep -o '"logs/production/backups", "[^"]*"' "$B/MANIFEST.json")"
grep -q '"records/"' "$B/MANIFEST.json" || fail 'records/ is not listed as left out'
grep -qF "(logs: DevAgent's work folder; claude-projects:" "$B/MANIFEST.md" || fail "MANIFEST.md does not name the work folder as the logs' root"
for c in S-agent-1/S-agent-1.jsonl.gz S-agent-2/S-agent-2.jsonl.gz S-agent-1/subagents/agent-x.jsonl.gz C-conv/C-conv.jsonl.gz C-conv/subagents/agent-h1.jsonl.gz; do
  [ -f "$B/conversations/$c" ] || fail "conversations/$c is not in the bundle"; done
[ ! -e "$B/conversations/U-other" ] && [ ! -e "$B/conversations/U-else" ] || fail 'a session no one named is in the bundle'
# redaction: the token, the committer's name and the .env value, in no file, plain or gzipped
( grep -r . "$B" 2>/dev/null; find "$B" -name '*.gz' -exec gzip -dc {} + ) > "$T/all" || true
! grep -q "$TOKEN" "$T/all" || fail 'the planted token is in the bundle'
! grep -qi 'bramble okonkwo' "$T/all" || fail "the clone's committer is in the bundle"
! grep -q 'qv8Rt5Yw3Kp9Lm2Xz' "$T/all" || fail "the clone's .env value is in the bundle"
! grep -qE 'customer row|copy row|INSERT' "$T/all" || fail "the product's data or a dump of it is in the bundle"
grep -q 'dm-report.txt' "$B/FINDINGS.md" && grep -q 'known-limits.txt' "$B/FINDINGS.md" || fail "FINDINGS.md does not say where DevAgent's findings are: $(sed -n 3p "$B/FINDINGS.md")"
grep -qF "DevAgent's side (its work folder)" "$B/RUN.md" || fail "the run card's mode: $(grep 'Mode:' "$B/RUN.md")"
grep -qF -- '- **Code repository:** quill-tester/Toy-App' "$B/RUN.md" || fail "the run card's code repository: $(grep 'Code repository' "$B/RUN.md" | head -n 1)"
# a named DevAgent, built from inside its work folder: its token in the run's name, the first share left out
printf 'repo: quill-tester/Toy-App\nname: Lark\ntoken: lark\nwork: %s\nagents: conversation\n' "$WK" > "$WK/dm-note.txt"
cd "$WK"; sh "$SH" build --devagent . > "$T/out" 2>&1 || fail "the named DevAgent's build failed"
R2=$M-devagent-lark-toy-app; B2=$WK/shares/$R2; [ -d "$B2" ] || fail "no bundle at shares/$R2"
[ ! -e "$B2/logs/shares" ] && grep -q '"logs/shares"' "$B2/MANIFEST.json" || fail "the first share is in the second's logs/, or not listed as left out"
grep -qF 'named Lark' "$B2/RUN.md" || fail "the named DevAgent's run card does not name it"
# the logs left out: the clone's committer still redacted in the conversations
sh "$SH" build --devagent . --leave-out logs --run 2026-12-nologs > "$T/out" 2>&1 || fail 'the build with the logs left out failed'
[ ! -e "$WK/shares/2026-12-nologs/logs" ] || fail 'logs/ written though left out'
[ -f "$WK/shares/2026-12-nologs/conversations/S-agent-1/S-agent-1.jsonl.gz" ] || fail 'no agent session with the logs left out'
! find "$WK/shares/2026-12-nologs" -name '*.gz' -exec gzip -dc {} + | grep -qiE 'bramble okonkwo|quentin marlowe' || fail "a clone's committer is in a conversation with the logs left out"
# the work folder named by a link to it: its Claude projects folder by the path as given too
ln -s "$WK" "$T/wlink"; CL=$PR/$(enc "$T/wlink"); mkdir -p "$CL"; printf '{"sessionId":"L-conv"}\n' > "$CL/L-conv.jsonl"
cd "$T/away"; sh "$SH" build --devagent "$T/wlink" --run 2026-12-link > "$T/out" 2>&1 || fail 'the build through a link failed'
[ -f "$WK/shares/2026-12-link/conversations/L-conv/L-conv.jsonl.gz" ] || fail "the session of the work folder's path as given is not in the bundle"
cd "$WK"
# the refusals
mkdir -p "$T/plain"; if sh "$SH" build --devagent "$T/plain" > "$T/out" 2>&1; then fail 'a folder with no dm-note.txt was built'; fi
grep -q 'is not a DevAgent work folder' "$T/out" || fail 'the refusal does not say the folder is no DevAgent work folder'
for lg in "$WK" ''; do e=0; sh "$SH" build --devagent "$WK" --logs "$lg" > "$T/out" 2>&1 || e=$?; [ "$e" = 2 ] || fail "--devagent with --logs '$lg' exited $e, not 2"
  grep -qF '[--devagent <work folder> | --logs <folder>]' "$T/out" || fail "the usage does not name --devagent: $(cat "$T/out")"; done
# the send, from the work folder: the bundle at projects/<project>/<run>/; one with a value planted after its scan refused
RP=quill-tester/vid-shares
sh "$GS" share-create --repo "$RP" > "$T/out" 2>&1 || fail 'share-create failed from the work folder'
sh "$GS" share-push --repo "$RP" --project toy-app --run "$R" "shares/$R" > "$T/out" 2>&1 || fail 'share-push failed from the work folder'
G=$(sh_dir "$RP")/remote.git; git --git-dir="$G" cat-file -e "main:projects/toy-app/$R/logs/dm-report.txt" 2>/dev/null || fail "the bundle is not at projects/toy-app/$R/"
C0=$(git --git-dir="$G" rev-parse main); printf 'used %s\n' "$TOKEN" >> "$B2/logs/dm-report.txt"
if sh "$GS" share-push --repo "$RP" --project toy-app --run "$R2" "shares/$R2" > "$T/out" 2>&1; then fail 'a bundle with a value left was pushed'; fi
[ "$(git --git-dir="$G" rev-parse main)" = "$C0" ] || fail 'main moved after a refused push'
# ViD's own share naming the work folder as its logs, in GitHub auto: the same leave-outs
V=$T/vidp; mkdir -p "$V/.vid/plan"; cd "$V"; git init -q
printf 'run: active\nmode: tickets\n' > .vid/RUN-STATE.md; printf 'setup-answered key=github-mode value="auto" words="our own DevAgent" at=2026-12-01T09:00:00Z\n' > .vid/plan/setup
sh "$SH" build --logs "$WK" --run 2026-12-vid-logs > "$T/out" 2>&1 || fail "ViD's build with the work folder as its logs failed"
VB=.vid/shares/2026-12-vid-logs; [ -f "$VB/logs/agents.txt" ] || fail "ViD's logs/ lacks the work folder's records"
grep -qF "(home: the run's home; logs: the folder the user named; claude-projects:" "$VB/MANIFEST.md" || fail "ViD's MANIFEST.md roots changed"
for x in shares production/data production/backups staging/s1/seed.dump rehearsal/h1/data rehearsal/h1/dump; do
  [ ! -e "$VB/logs/$x" ] || fail "ViD's share holds logs/$x"; grep -q "\"logs/$x\"" "$VB/MANIFEST.json" || fail "ViD's manifest does not list logs/$x"; done
# and naming a folder that holds work folders: the same leave-outs in each
PA=$T/devagents; mkdir -p "$PA/two/production/data"; cp -R "$WK" "$PA/one"
printf 'repo: quill-tester/Toy-App\n' > "$PA/note-kept"; ln -s ../note-kept "$PA/two/dm-note.txt"; printf 'customer row\n' > "$PA/two/production/data/store.txt"   # a note that is a link
sh "$SH" build --logs "$PA" --run 2026-12-vid-parent > "$T/out" 2>&1 || fail "ViD's build with a folder of work folders as its logs failed"
VB=.vid/shares/2026-12-vid-parent; [ -f "$VB/logs/one/agents.txt" ] || fail "ViD's logs/ lacks the work folder's records under the parent"
for x in two/production/data one/shares one/production/data one/production/backups one/staging/s1/seed.dump one/rehearsal/h1/data one/rehearsal/h1/dump; do
  [ ! -e "$VB/logs/$x" ] || fail "ViD's share holds logs/$x"; grep -q "\"logs/$x\"" "$VB/MANIFEST.json" || fail "ViD's manifest does not list logs/$x"; done
# a logs folder with no note: its folders of those names keep the reasons they had
LN=$T/plainlogs; mkdir -p "$LN/staging/backups" "$LN/tools/shares"; git init -q "$LN/staging/backups"; git init -q "$LN/tools/shares"; printf 'x\n' > "$LN/a.log"
cd "$V"; sh "$SH" build --logs "$LN" --run 2026-12-vid-plain > "$T/out" 2>&1 || fail "ViD's build with a plain logs folder failed"
for x in staging/backups tools/shares; do grep -qF "[\"logs/$x\", \"a clone, a checkout or a copy of code, or a folder that is not a record\"]" .vid/shares/2026-12-vid-plain/MANIFEST.json || fail "logs/$x's reason changed: $(grep -o "\"logs/$x\", \"[^\"]*\"" .vid/shares/2026-12-vid-plain/MANIFEST.json)"; done
echo 'share-devagent: ok'
