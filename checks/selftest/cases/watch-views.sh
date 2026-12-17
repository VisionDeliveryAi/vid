#!/bin/sh
# Purpose: selftest case — BL2-1 D3.1-D3.3: `watch.sh views`, run in ViD's folder .vid/face/devagents/ (its watch note repo: alone), on
# watch-cards' fixture (fixtures/watch-project.sh) from the stand-in GitHub alone: one view per DevAgent the registry names (s.json,
# t.json), each refresh's console file for that DevAgent read by its engineer, cards aside; nothing posted and no file of the code or the
# export read; a second views with nothing changed makes only the key's two reads, but every comment is read again 24 hours after the
# last whole read; a new comment with no branch moved re-reads that
# issue's comments alone; --every holds a read; a lock held by a live process reads nothing, one of a dead process is taken over; a
# failed read keeps the views, says `views unread — <why>` and keeps it in `why` until the next good read, one whose second view fails
# to build every view file and the last read as they were; a DevAgent work folder
# beside it changes nothing. LIVE-PANELS §5: a view branch alone changing, two reads and nothing more; --only makes that DevAgent's view and no
# other, the same one; --kept leaves the 24 hours' whole read alone. Needs jq (skips without it). Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
command -v jq > /dev/null 2>&1 || { echo 'watch-views: needs jq'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "watch-views: $*" >&2; [ ! -f "$T/out" ] || sed -n 1,30p "$T/out" >&2; exit 1; }
WS=$CHECKS/watch.sh; [ -f "$WS" ] || fail 'there is no checks/watch.sh'
. "$CHECKS/selftest/fixtures/watch-project.sh"; HOME=$T/home; mkdir -p "$HOME"; export HOME
wp_build
# the stand-in GitHub's one read the fake does not serve, the key's newest change (sorted by update, one item); fail-key and fail-list
# make the key's read, or the tickets' list, fail as GitHub's would
mv "$T/bin/gh" "$T/bin/gh.fake"
cat > "$T/bin/gh" <<EOF
#!/bin/sh
case "\$*" in
  *'issues?state=all&sort=updated&direction=desc&per_page=1'*) printf 'gh %s\n' "\$*" >> "\$FAKEGH/log"; [ ! -f "\$FAKEGH/fail-key" ] || { echo 'HTTP 502: Bad Gateway' >&2; exit 1; }
    cat "\$FAKEGH"/issues/*/updated "\$FAKEGH"/prs/*/updated 2>/dev/null | sort | tail -n 1; exit 0 ;;
  *'issues?labels='*ticket*) [ ! -f "\$FAKEGH/fail-list" ] || { printf 'gh %s\n' "\$*" >> "\$FAKEGH/log"; echo 'HTTP 502: Bad Gateway' >&2; exit 1; } ;;
esac
exec "$T/bin/gh.fake" "\$@"
EOF
chmod +x "$T/bin/gh"
V=$T/p/.vid/face/devagents; mkdir -p "$V"; printf 'repo: owner/code\n' > "$V/watch-note.txt"
vw() { RC=0; ( cd "$V" && sh "$WS" views "$@" ) > "$T/out" 2>&1 < /dev/null || RC=$?; }
mark() { GL=$(wc -l < "$T/gh/log"); GT=$(wc -l < "$T/gitlog"); }
since() { sed -n "$((GL + 1)),\$p" "$T/gh/log" > "$T/ghnew"; sed -n "$((GT + 1)),\$p" "$T/gitlog" > "$T/gitnew"; }
# the first read: one view per registered DevAgent
mark; vw; [ "$RC" = 0 ] || fail "views exited $RC"
grep -qx 'views 2 as of 20[0-9-]*T[0-9:]*Z' "$T/out" || fail "views did not say its views and time: $(cat "$T/out")"
[ -f "$V/s.json" ] && [ -f "$V/t.json" ] || fail "no view for each registered DevAgent: $(ls "$V")"
jq -e . "$V/s.json" > /dev/null && jq -e . "$V/t.json" > /dev/null || fail 'a view does not parse'
[ ! -f "$V/why" ] || fail 'a good read left a why'
# nothing posted, and nothing read of the code or the export
[ ! -s "$T/gh/writes" ] || fail "views wrote to GitHub: $(cat "$T/gh/writes")"
if grep -E '^gh (issue (create|comment|edit|close)|pr (comment|create|merge|edit)|label)|-X (POST|PATCH|PUT|DELETE)' "$T/gh/log"; then fail 'views made a call that writes'; fi
if grep -e '--git-dir=.vid-watch/code.git' "$T/gitlog" | grep 'refs/heads/main\|refs/watch/spec' >&2; then fail 'views fetched main or the export'; fi
grep -E ' (show|cat-file -e) ' "$T/gitlog" | sed -n 's/.* refs\/[^ :]*:\([^ ]*\).*/\1/p' | sort -u > "$T/paths"
while IFS= read -r p; do case "$p" in
  */results.txt|*/grade.txt|*/sorted.txt|*/report.txt|*/staging.txt|agents.txt|known-limits.txt|dm-report.txt|live.txt|runs.txt|tickets/[0-9]*.txt) ;;
  *) fail "views asked git for a file outside the reports and the notes' records: $p" ;; esac; done < "$T/paths"
# each view is refresh's for that DevAgent read by its engineer, cards aside
cmpv() { ( cd "$2" && FAKE_GH_LOGIN=$3 sh "$WS" refresh ) > "$T/out" 2>&1 < /dev/null || fail "refresh as $3 failed"
  D='del(.written, .cards, .cardsDir, .cardsMore, .counts.newForYou)'; jq -S "$D" "$2/.vid-watch/console.json" > "$T/a"; jq -S "$D" "$V/$1.json" > "$T/b"
  cmp -s "$T/a" "$T/b" || { diff "$T/a" "$T/b" | head -n 20 >&2; fail "the view $1.json is not $3's refresh, cards aside"; }
  [ "$(jq '.cards | length' "$V/$1.json")" = 0 ] || fail "the view $1.json carries cards"; }
cmpv s "$T/w" ana-eng; wp_note ben-eng t "$T/wb"; cmpv t "$T/wb" ben-eng
[ "$(jq -r .name "$V/s.json")" = s ] && [ "$(jq -r .login "$V/s.json")" = ana-eng ] && [ -n "$(jq -r .notes.saved "$V/s.json")" ] || fail 'the view of s is not DevAgent s as ana-eng reads it, with its notes saved'
# a second views, nothing changed: the key's two reads alone
mark; vw; since; [ "$RC" = 0 ] && grep -qx 'views unchanged' "$T/out" || fail "views with nothing changed did not say unchanged: $(cat "$T/out")"
[ "$(wc -l < "$T/ghnew" | tr -d ' ')" = 1 ] && grep -q 'sort=updated' "$T/ghnew" || fail "views with nothing changed made gh calls beyond the key: $(cat "$T/ghnew")"
[ "$(wc -l < "$T/gitnew" | tr -d ' ')" = 1 ] && grep -q 'ls-remote' "$T/gitnew" || fail "views with nothing changed made git calls beyond the key: $(cat "$T/gitnew")"
# a DevAgent's posted view alone came, then changed: the key's two reads alone
for k in 1 2; do VC=$("$WP_GIT" -C "$T/code.git" -c user.name=dev -c user.email=dev@selftest.invalid commit-tree "$("$WP_GIT" -C "$T/code.git" rev-parse 'refs/heads/main^{tree}')" -m "dev view $k"); "$WP_GIT" -C "$T/code.git" update-ref refs/heads/vid-dev/view-s "$VC"
  mark; vw; since; [ "$RC" = 0 ] && grep -qx 'views unchanged' "$T/out" && [ "$(wc -l < "$T/ghnew" | tr -d ' ')$(wc -l < "$T/gitnew" | tr -d ' ')" = 11 ] || fail "a view branch alone, time $k, made more than the key's two reads: $(cat "$T/out" "$T/ghnew" "$T/gitnew")"; done
# --only: that DevAgent's view alone, as the read of both made it; --kept: no whole read at 24 hours; a name no one has: none
V2=$T/only; mkdir -p "$V2"; cp "$V/watch-note.txt" "$V2/"; vo() { RC=0; ( cd "$V2" && sh "$WS" views "$@" ) > "$T/out" 2>&1 < /dev/null || RC=$?; }
vo --only s; [ "$RC" = 0 ] && grep -q '^views 1 as of ' "$T/out" && [ -f "$V2/s.json" ] && [ ! -f "$V2/t.json" ] || fail "--only s ($RC): $(cat "$T/out"; ls "$V2")"
for f in "$V/s.json" "$V2/s.json"; do jq -S 'del(.written)' "$f" > "$T/$(basename "$(dirname "$f")").one"; done; cmp -s "$T/devagents.one" "$T/only.one" || fail "--only's view is not the view of both: $(diff "$T/devagents.one" "$T/only.one" | head -n 5)"
echo $(($(date +%s) - 86401)) > "$V2/.vid-watch/read/cfull"; mark; vo --only s --kept; since; [ "$RC" = 0 ] && grep -qx 'views unchanged' "$T/out" && [ "$(wc -l < "$T/ghnew" | tr -d ' ')" = 1 ] || fail "--kept made the 24 hours' whole read: $(cat "$T/out")"
echo 2026-11-19T10:00:00Z > "$T/gh/issues/10/updated"; mark; vo --kept --only s; since; [ "$RC" = 0 ] && [ "$(grep -c '/comments' "$T/ghnew")" = 1 ] || fail "--kept read more comments than the changed one's: $(grep '/comments' "$T/ghnew")"
mark; vo --only s; since; [ "$(grep -c '/comments' "$T/ghnew")" -gt 5 ] || fail "after --kept the whole read is owed no more"; vw
vo --only t; [ "$RC" = 0 ] && grep -q '^views 1 as of ' "$T/out" && [ "$(jq -r .name "$V2/t.json")" = t ] || fail "--only t after --only s, nothing changed, made no view of t: $(cat "$T/out")"
vo --only 'S x'; [ "$RC" != 0 ] && grep -q 'usage: views' "$T/out" || fail 'a token of no right form was taken'
# nothing changed, the last whole read of the comments 24 hours old: every comment read again
echo $(($(date +%s) - 86401)) > "$V/.vid-watch/read/cfull"; grep -o 'repos/owner/code/issues/[0-9]*/comments' "$T/gh/log" | sort -u > "$T/call"
mark; vw; since; [ "$RC" = 0 ] && grep -q '^views 2 as of ' "$T/out" || fail "views with the whole read 24 hours old did not read: $(cat "$T/out")"
grep -o 'repos/owner/code/issues/[0-9]*/comments' "$T/ghnew" | sort -u > "$T/creads"; [ -s "$T/call" ] && cmp -s "$T/call" "$T/creads" || fail "views 24 hours after the whole read did not read every comment again: $(cat "$T/creads")"
# a new comment, no branch moved: that issue's comments alone read again, and the view shows it
wp_comment 12 dev-bot 2026-11-20T10:00:00Z 'Question: S1.2 — may a shared list be shared again?
BU asked; default: no'
echo 2026-11-20T10:00:00Z > "$T/gh/issues/12/updated"
mark; vw; since; [ "$RC" = 0 ] && grep -q '^views 2 as of ' "$T/out" || fail "views after a new comment did not read: $(cat "$T/out")"
grep -o 'repos/owner/code/issues/[0-9]*/comments' "$T/ghnew" | sort -u > "$T/creads"
[ "$(cat "$T/creads")" = repos/owner/code/issues/12/comments ] || fail "views read comments beyond the changed issue's: $(cat "$T/creads")"
jq -r '.questions[].text' "$V/t.json" | grep -q 'may a shared list be shared again' || fail "t's view does not show the new question"
[ "$(jq '.questions | length' "$V/s.json")" -ge 2 ] || fail "s's view lost its questions kept from the last read"
# --every holds a read
echo 2026-11-20T11:00:00Z > "$T/gh/issues/10/updated"
mark; vw --every 300; since; [ "$RC" = 0 ] && grep -qx 'views unchanged' "$T/out" || fail "--every did not hold a read: $(cat "$T/out")"
[ ! -s "$T/ghnew" ] && [ ! -s "$T/gitnew" ] || fail "--every held views but it read: $(cat "$T/ghnew" "$T/gitnew")"
# a lock held by a live process: nothing read; a dead process's lock taken over
mkdir "$V/.vid-watch/views.lock"; echo $$ > "$V/.vid-watch/views.lock/pid"; LC_ALL=C TZ=UTC0 ps -o lstart= -p $$ > "$V/.vid-watch/views.lock/stamp"
mark; vw; since; [ "$RC" = 0 ] && grep -q '^views unchanged' "$T/out" || fail "views did not hold for the lock: $(cat "$T/out")"
[ ! -s "$T/ghnew" ] && [ ! -s "$T/gitnew" ] || fail "views read while another held the lock: $(cat "$T/ghnew" "$T/gitnew")"
sh -c 'echo $$ > "$1"' sh "$T/deadpid"; echo "$(cat "$T/deadpid")" > "$V/.vid-watch/views.lock/pid"
vw; [ "$RC" = 0 ] && grep -q '^views 2 as of ' "$T/out" || fail "views did not take over a dead process's lock: $(cat "$T/out")"
[ ! -d "$V/.vid-watch/views.lock" ] || fail 'views left its lock'
# a failed read keeps the views and says why, until the next good read
cp "$V/s.json" "$T/s.before"; touch "$T/gh/fail-list"; echo 2026-11-20T12:00:00Z > "$T/gh/issues/10/updated"
vw; [ "$RC" = 1 ] || fail "a failed read exited $RC"
grep -q '^views unread — .*HTTP 502' "$T/out" || fail "a failed read did not say views unread with GitHub's words: $(cat "$T/out")"
cmp -s "$T/s.before" "$V/s.json" || fail 'a failed read changed a view'
grep -q '^views unread — ' "$V/why" || fail 'the failed read is not kept in why'
vw --every 300; grep -q '^views unread — ' "$V/why" || fail 'why was dropped before a good read'
rm -f "$T/gh/fail-list"; vw; [ "$RC" = 0 ] && grep -q '^views 2 as of ' "$T/out" || fail "views after the failure did not read: $(cat "$T/out")"
[ ! -f "$V/why" ] || fail 'a good read kept the why'
# both DevAgents' data changed and the second view's build fails (an awk before the real one fails t's build alone): exit 1 with its
# line, and every view file and the last read as they were, byte for byte
RAWK=$(command -v awk); cp "$V/s.json" "$T/s.before"; cp "$V/t.json" "$T/t.before"; cp -R "$V/.vid-watch/read" "$T/read.before"
cat > "$T/bin/awk" <<EOF
#!/bin/sh
case " \$* " in *' MODE_=views '*'/da/t/meta '*) echo 'awk: the build of t failed' >&2; exit 2 ;; esac
exec "$RAWK" "\$@"
EOF
chmod +x "$T/bin/awk"; wp_comment 12 dev-bot 2026-11-20T12:30:00Z 'Question: S1.2 — may a shared list be renamed?
BU asked; default: no'
wp_comment 10 dev-bot 2026-11-20T12:31:00Z 'Question: S1.1 — may a list hold a thousand items?
BU asked; default: yes'
echo 2026-11-20T12:30:00Z > "$T/gh/issues/12/updated"; echo 2026-11-20T12:31:00Z > "$T/gh/issues/10/updated"
vw; rm -f "$T/bin/awk"; [ "$RC" = 1 ] && grep -q '^views unread — the view of DevAgent t could not be built' "$T/out" || fail "a failed second view's build did not end 1 with its line ($RC): $(cat "$T/out")"
cmp -s "$T/s.before" "$V/s.json" && cmp -s "$T/t.before" "$V/t.json" || fail 'a failed view build changed a view file'
diff -r "$T/read.before" "$V/.vid-watch/read" > "$T/rdiff" 2>&1 || fail "a failed view build changed the last read: $(head -n 5 "$T/rdiff")"
vw; [ "$RC" = 0 ] && grep -q '^views 2 as of ' "$T/out" || fail "views after the failed build did not read: $(cat "$T/out")"
! cmp -s "$T/s.before" "$V/s.json" && ! cmp -s "$T/t.before" "$V/t.json" || fail "the read after the failed build did not change both views: nothing is proved"
# a failed key read is said the same way
touch "$T/gh/fail-key"; vw; [ "$RC" = 1 ] && grep -q '^views unread — ' "$T/out" || fail "a failed key read was not said: $(cat "$T/out")"; rm -f "$T/gh/fail-key"
# a DevAgent work folder beside it, with other data: nothing of it in the views
WK=$T/p/.vid/face/devagent-work; mkdir -p "$WK/agents/1" "$WK/runs/r1"; printf 'state\tworking\t2026-11-20T12:00:00Z\t-\nagent\tBU\t12\t2026-11-20T12:00:00Z\n' > "$WK/live.txt"
cp "$WK/live.txt" "$T/p/.vid/face/live.txt"; echo 2026-11-20T13:00:00Z > "$T/gh/issues/10/updated"
vw; [ "$RC" = 0 ] || fail "views beside a work folder exited $RC"
for f in s t; do [ "$(jq '[.agents[] | select(.min == "running")] | length' "$V/$f.json")" = 0 ] && ! jq -r '.now[]' "$V/$f.json" | grep -q '^DevAgent ' || fail "the view $f.json took a work folder's data"; done
echo 'watch-views: ok'
