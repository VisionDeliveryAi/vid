#!/bin/sh
# Purpose: selftest case — LIVE-PANELS §5, a named DevAgent posts its view, on watch-cards' fixture (DevAgents s and t of owner/code): after a step of a
# conversation the branch vid-dev/view-<token> holds one commit with no parent and one file, view.json, the view watch.sh makes of that
# DevAgent alone, read by the panel's own rules (format 1, its name, written); nothing changed, nothing pushed; a second step within the
# minute starts none; a change is posted, again one commit with no parent; at a stop, with one under way too, the last view says stopped
# with the stop's words; the name dropped, in a conversation and in the loop, the branch goes, and stays where another folder posted since; a loop's halt posts stopped;
# a push refused five times is one line of dm-report.txt, and the post that goes through says nothing; a first read longer than a step's limit gets the longer one; a stop waits for a view under way and for its last one no longer than their limits, and not at all
# while the first read has not ended: that one is stopped, no view is posted, and one line says so; no main, no branch and no
# read; no token, or no claim standing, no view. The panel's own reading (hooks/face/) draws what was posted. GitHub auto alone: there is no DevAgent in GitHub manual. Skips where devagent/ is absent and without jq. Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh — the script whose model line it reads by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
command -v jq > /dev/null 2>&1 || { echo 'dm-view: needs jq'; exit 77; }
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh; T=$(cd "$(mktemp -d)" && pwd -P)
# what this case started is stopped by its recorded pids alone, a view with its own group, so that none outlives the fake gh on PATH
trap 'for p in $(cat "$T"/w*/view/run/pid 2>/dev/null); do kill -TERM -"$p" 2>/dev/null || true; done; for p in $(cat "$T"/w*/dm-loop.pid "$T"/w*/view/run/pid "$T/stalls" 2>/dev/null | grep -E "^[0-9]+$"); do kill -TERM "$p" 2>/dev/null || true; done; sleep 1; rm -rf "$T"' EXIT
fail() { echo "dm-view: $*" >&2; for f in "$T/out" "$T"/w*/dm-report.txt; do [ ! -f "$f" ] || { echo "--- $f" >&2; tail -n 12 "$f" >&2; }; done; exit 1; }
. "$CHECKS/selftest/fixtures/watch-project.sh"; CLAUDE_BIN=$(command -v claude || echo none); HOME=$T/home; mkdir -p "$HOME"; export HOME; wp_build; CG=$T/code.git
# the stand-in's gate: while $T/gate stands, the views' read of the tickets' list waits; a claude that does nothing, for the loop: its pass lasts while $T/pass stands, since passes that end at once halt the loop before the case does
mv "$T/bin/gh" "$T/bin/gh.fake"; cat > "$T/bin/gh" <<E
#!/bin/sh
case "\$*" in *'issues?labels='*ticket*) echo x >> "$T/reads"; echo \$\$ >> "$T/stalls"; n=0; while [ -f "$T/gate" ] && [ "\$n" -lt 600 ]; do sleep 0.2; n=\$((n + 1)); done ;; esac
exec "$T/bin/gh.fake" "\$@"
E
FC_MODEL0=$(sed -n 's/^MODEL0=\([^ ]*\).*/\1/p' "$DM"); export FC_MODEL0; printf '#!/bin/sh\nPASS=%s\n' "$T/pass" > "$T/bin/claude"; cat >> "$T/bin/claude" <<'E'
case "$1 ${2:-}" in 'auth --help') printf 'Commands:\n  status [options]  Show authentication status\n'; exit 0 ;; 'auth status') echo '{"loggedIn": true}'; exit 0 ;; esac
printf '{"type":"system","subtype":"init","model":"%s"}\n' "$FC_MODEL0"
n=0; while [ -f "$PASS" ] && [ "$n" -lt 3000 ]; do sleep 0.2; n=$((n + 1)); done
printf '{"type":"result","subtype":"success","is_error":false,"duration_ms":1000,"num_turns":1,"result":"nothing to do"}\n'
E
printf '#!/bin/sh\necho stub\n' > "$T/bin/docker"; chmod +x "$T/bin/gh" "$T/bin/claude" "$T/bin/docker"; : > "$T/reads"
V=refs/heads/vid-dev/view-s; tip() { git -C "$CG" rev-parse -q --verify "${1:-$V}" 2>/dev/null || true; }
upto() { n=0; until eval "$1"; do n=$((n + 1)); [ "$n" -lt "$2" ] || fail "$3"; sleep 0.5; done; }
at() { D=$T/$1; shift; RC=0; (cd "$D" && DM_WORK=$D sh "$DM" "$@") > "$T/out" 2>&1 < /dev/null || RC=$?; }
idle() { upto "[ ! -d '$T/$1/view/run' ]" 400 "a view of $1 never ended"; }
vj() { git -C "$CG" show "$V:view.json" 2>/dev/null | jq -r "$1"; }
one() { [ "$(git -C "$CG" rev-list --count "$V")" = 1 ] && [ "$(git -C "$CG" ls-tree -r --name-only "$V")" = view.json ] || fail "$1: the branch is not one commit of one file"; }
drop() { grep -v "^devagent: $1 " "$T/gh/issues/1/body" > "$T/rb"; cp "$T/gh/issues/1/body" "$T/rb.was"; cp "$T/rb" "$T/gh/issues/1/body"; }; back() { cp "$T/rb.was" "$T/gh/issues/1/body"; }
DM_VIEW=3600; DM_VIEW_WAIT=240; DM_VIEW_LAST=240; export DM_VIEW DM_VIEW_WAIT DM_VIEW_LAST   # a stop's own two limits, long until step 9: a busy machine is no failure
# 1. posted after a step
mkdir -p "$T/ws"; at ws here owner/code s; [ "$RC" = 0 ] || fail "here ($RC)"; at ws next; [ "$RC" = 0 ] || fail "next ($RC)"
upto '[ -n "$(tip)" ]' 240 'no view was posted after a step'; idle ws; one 'the first'; C1=$(tip)
[ "$(vj '[.format, .name, .login, (.cards | length)] | map(tostring) | join(" ")')" = '1 s ana-eng 0' ] && vj .written | grep -Eqx '[0-9-]{10}T[0-9:]{8}Z' || fail "the view is not DevAgent s's: $(vj '{format, name, login, written}')"
vj '.now[]' | grep -q '^DevAgent waiting since ' || fail "the view does not say the DevAgent waits: $(vj .now)"; [ "$(vj '.tickets | length')" -gt 1 ] || fail 'the view holds no tickets'
! git -C "$CG" for-each-ref --format='%(refname)' | grep -q 'vid-dev/view-t' || fail "another DevAgent's view was posted"; [ ! -f "$T/ws/view/t.json" ] || fail 'more than its own view was made'
# 2. none within the minute; nothing changed, nothing pushed
R1=$(wc -l < "$T/reads"); N1=$(cat "$T/ws/view/next"); at ws next; sleep 2; idle ws; [ "$(cat "$T/ws/view/next")" = "$N1" ] || fail 'a second view was started within its minute'
DM_VIEW=0; echo 0 > "$T/ws/view/next"; at ws next; idle ws; [ "$(wc -l < "$T/reads")" = "$R1" ] || fail 'with nothing changed GitHub was read again whole'; [ "$(tip)" = "$C1" ] || fail 'with nothing changed a view was pushed'
# 3. a change
wp_comment 10 dev-bot 2026-11-20T10:00:00Z 'Question: S1.1 — may a list hold a thousand items?
BU asked; default: yes'; echo 2026-11-20T10:00:00Z > "$T/gh/issues/10/updated"
at ws next; upto '[ "$(tip)" != "$C1" ]' 240 'a change was not posted'; idle ws; one 'the second'; vj '.questions[].text' | grep -q 'a thousand items' || fail 'the view lacks the new question'; git -C "$CG" show "$V:view.json" > "$T/view2"
# 4. a push refused five times: one line; then one that goes through says nothing and ends it
printf '#!/bin/sh\ncase $1 in refs/heads/vid-dev/view-*) echo x >> "%s"; echo "views are not allowed here"; exit 1 ;; esac\n' "$T/refused" > "$CG/hooks/update"; chmod +x "$CG/hooks/update"; : > "$T/refused"; C2=$(tip)
for k in 1 2 3 4 5; do wp_comment 10 dev-bot "2026-11-20T11:0$k:00Z" "Question: S1.1 — the question $k?"; echo "2026-11-20T11:0$k:00Z" > "$T/gh/issues/10/updated"; at ws next; upto "[ \$(wc -l < '$T/refused') -ge $k ]" 240 "the push $k was not tried"; idle ws; done
[ "$(grep -c "DevAgent's view could not be posted: views are not allowed here; it is tried again" "$T/ws/dm-report.txt")" = 1 ] || fail 'five refused pushes are not one line'; [ "$(tip)" = "$C2" ] && [ "$(cat "$T/ws/view/fails")" = 5 ] || fail 'the five were not counted'
rm -f "$CG/hooks/update"; at ws next; upto '[ "$(tip)" != "$C2" ]' 240 'the post after the refusals did not go through'; idle ws; [ ! -f "$T/ws/view/fails" ] && [ "$(grep -c "DevAgent's view" "$T/ws/dm-report.txt")" = 1 ] || fail 'a post that went through did not end it, or said a line'
# 5. a stop, one view under way: it is waited for, and the last view says stopped
echo 2026-11-20T12:00:00Z > "$T/gh/issues/10/updated"; R0=$(wc -l < "$T/reads"); : > "$T/gate"; at ws next; upto '[ $(wc -l < "$T/reads") -gt $R0 ]' 240 'no view was under way'
( cd "$T/ws" && DM_WORK=$T/ws exec sh "$DM" stopped "the user's stop" ) > "$T/out" 2>&1 < /dev/null & P=$!; upto 'grep -q "^state.stopped" "$T/ws/live.txt"' 240 'the stop did not write live.txt'; sleep 1
[ -d "$T/ws/view/run" ] || fail 'the view under way was not waited for'; rm -f "$T/gate"; RC=0; wait "$P" || RC=$?; [ "$RC" = 0 ] || fail "stopped ($RC)"; one 'the last'
vj '.now[]' | grep -q "^DevAgent stopped at .*: the user's stop" || fail "after the stop the view says: $(vj .now)"; [ ! -f "$T/ws/dm-claimed" ] && [ ! -d "$T/ws/view/run" ] || fail 'the stop left a claim or a view under way'
# 6. the name dropped, in a conversation: the branch goes; posted since by another folder, it stays
DM_VIEW=3600; at ws next; idle ws; [ -n "$(tip)" ] || fail 'no view before the end'; drop s; at ws next; grep -q '^end ' "$T/out" || fail "the dropped name gave no end: $(cat "$T/out")"; [ -z "$(tip)" ] || fail 'the name dropped, its view stays'; back
rm -f "$T/ws/view/next"; at ws next; upto '[ -n "$(tip)" ]' 240 'no view once the name is back'; idle ws
O=$(git -C "$CG" -c user.name=o -c user.email=o@selftest.invalid commit-tree "$V^{tree}" -m "another folder's"); git -C "$CG" update-ref "$V" "$O"; drop s; at ws next; grep -q '^end ' "$T/out" || fail 'the dropped name gave no end'; [ "$(tip)" = "$O" ] || fail "another folder's view was taken away"
! grep -q 'could not be taken away' "$T/ws/dm-report.txt" || fail "another folder's view kept was said as a failure"; back
# the name dropped while the first view is being pushed: the end waits for it, then takes it away; a view's folder left by one gone is taken over
git -C "$CG" update-ref -d "$V"; rm -rf "$T/ws/view"; mkdir -p "$T/ws/view/run"; sh -c 'echo $$' > "$T/ws/view/run/pid"; echo gone > "$T/ws/view/run/at"
printf '#!/bin/sh\ncase $1 in refs/heads/vid-dev/view-*) echo x >> "%s"; n=0; while [ -f "%s" ] && [ $n -lt 300 ]; do sleep 0.2; n=$((n + 1)); done ;; esac\n' "$T/pushes" "$T/hold" > "$CG/hooks/update"; chmod +x "$CG/hooks/update"; : > "$T/pushes"; : > "$T/hold"
at ws next; upto '[ -s "$T/pushes" ]' 240 'no view took over the folder of one gone'; [ -z "$(tip)" ] || fail 'the push was not held'; drop s
( cd "$T/ws" && DM_WORK=$T/ws exec sh "$DM" next ) > "$T/out" 2>&1 < /dev/null & P=$!; upto 'grep -q "^end " "$T/ws/dm-outcome.txt" || grep -q "^end" "$T/ws/dm-outcome.txt"' 240 'no end'; sleep 2; rm -f "$T/hold"; wait "$P" || true
[ -s "$T/pushes" ] && [ -z "$(tip)" ] || fail 'the name dropped during the first push, its view stays'; rm -f "$CG/hooks/update"; back
# 7. the loop, DevAgent t: a view at its ticks; a halt posts stopped; the name dropped takes it away
V=refs/heads/vid-dev/view-t; DM_VIEW=1; DM_TICK=1; DM_FIRST=1; export DM_TICK DM_FIRST; mkdir -p "$T/wt"; : > "$T/pass"; at wt up owner/code t; [ "$RC" = 0 ] || fail "up ($RC)"
upto '[ -n "$(tip)" ]' 300 'the loop posted no view'; LP=$(sed -n 1p "$T/wt/dm-loop.pid"); [ "$(vj .name)" = t ] || fail "the loop's view is not t's"
echo enough > "$T/wt/dm-stop"; upto '! kill -0 "$LP" 2>/dev/null' 400 'the loop did not stop'; vj '.now[]' | grep -q '^DevAgent stopped at .*: the stop file: enough' || fail "after the halt the view says: $(vj .now)"; rm -f "$T/wt/dm-stop"
at wt up owner/code t 'the loop again'; [ "$RC" = 0 ] || fail "up again ($RC)"; LP=$(sed -n 1p "$T/wt/dm-loop.pid"); upto 'vj ".now[]" | grep -q "^DevAgent w"' 300 'the loop again posted no view'
drop t; rm -f "$T/pass"; upto '! kill -0 "$LP" 2>/dev/null' 400 'the loop runs on after its name was dropped'; [ -z "$(tip)" ] || fail "the name dropped in the loop, its view stays"; back; DM_VIEW=3600
# 8. the limits: the first read gets the longer one, a later one its own; a read stopped is said once with it
V=refs/heads/vid-dev/view-s; git -C "$CG" update-ref -d "$V"; rm -rf "$T/ws/view"; : > "$T/gate"; DM_VIEW_TIME=2; DM_VIEW_WHOLE=40; export DM_VIEW_TIME DM_VIEW_WHOLE
at ws next; sleep 6; [ -d "$T/ws/view/run" ] || fail 'the first read was stopped at the limit of a later one'; rm -f "$T/gate"; upto '[ -n "$(tip)" ]' 100 'the first read was not posted'; idle ws
: > "$T/gate"; echo 2026-11-20T13:00:00Z > "$T/gh/issues/10/updated"; rm -f "$T/ws/view/next"; at ws next; idle ws; grep -q "DevAgent's view could not be posted: GitHub was not read within 2 s; it is tried again" "$T/ws/dm-report.txt" || fail 'a read past its limit is not said'; rm -f "$T/gate"; unset DM_VIEW_TIME DM_VIEW_WHOLE
# 9. a stop is short. GitHub answers nothing: at its two limits, the one under way is stopped and the last view given up, said once
# quick <what>: the stop, timed from live.txt's word of it, its notes' save before that left out; what was under way is gone
quick() { P0=$(cat "$T/ws/view/run/pid" 2>/dev/null || true); [ -n "$P0" ] || fail "$1: no view was under way"; : > "$T/ws/dm-report.txt"
  ( cd "$T/ws" && DM_WORK=$T/ws exec sh "$DM" stopped "the user's stop" ) > "$T/out" 2>&1 < /dev/null & P=$!; upto 'sed -n 1p "$T/ws/live.txt" | grep -q "stopped"' 240 "$1: the stop did not write live.txt"; S0=$(date +%s); RC=0; wait "$P" || RC=$?; SEC=$(($(date +%s) - S0))
  [ "$RC" = 0 ] && [ -f "$T/gate" ] && [ "$SEC" -le 40 ] || fail "$1: the stop ended $RC, $SEC s after live.txt said it"; ! kill -0 "$P0" 2>/dev/null && [ ! -d "$T/ws/view/run" ] || fail "$1: the view under way runs on"
  [ "$(grep -c "DevAgent's view" "$T/ws/dm-report.txt")" = 1 ] || fail "$1: not one line"; }
under() { R0=$(wc -l < "$T/reads"); rm -f "$T/ws/view/next" "$T/ws/view/fails"; at ws next; upto '[ $(wc -l < "$T/reads") -gt $R0 ] && [ -s "$T/ws/view/run/pid" ]' 240 "$1"; }
: > "$T/gate"; echo 2026-11-20T14:00:00Z > "$T/gh/issues/10/updated"; under 'no view was under way at the limits'; C3=$(tip); DM_VIEW_WAIT=2; DM_VIEW_LAST=4
quick 'at the limits'; grep -q "DevAgent's view could not be posted: GitHub was not read within 4 s" "$T/ws/dm-report.txt" || fail 'the last view given up is not said'; [ "$(tip)" = "$C3" ] || fail 'a view was posted at the limits'
# the first read under way, nothing kept: its own limits would hold it for minutes, and the stop does not wait for them
unset DM_VIEW_WAIT DM_VIEW_LAST; rm -rf "$T/ws/view"; under 'no first read was under way'
quick 'the first read under way'; [ "$SEC" -le 25 ] || fail "a stop waited $SEC s for a first read"; grep -q "DevAgent's view does not say this stop: its first read of GitHub had not ended" "$T/ws/dm-report.txt" || fail 'the stop during a first read is not said'
[ "$(tip)" = "$C3" ] || fail 'a view was posted from a read not whole'; rm -f "$T/gate"
# 9. no claim standing, no view; no token, no view; no main, no branch and no read
rm -f "$T/ws/dm-claimed"; git -C "$CG" update-ref -d "$V"; R0=$(wc -l < "$T/reads"); rm -rf "$T/ws/view"; ( cd "$T/ws" && DM_WORK=$T/ws sh "$DM" view ) > "$T/out" 2>&1 && fail 'dm.sh view ran by hand'; [ ! -d "$T/ws/view" ] || fail 'no claim, and a view folder'
M0=$(git -C "$CG" rev-parse refs/heads/main); at ws next; idle ws; upto '[ -n "$(tip)" ]' 240 'no view with the claim back'; git -C "$CG" update-ref -d "$V"; rm -rf "$T/ws/view"; rm -f "$T/ws/clones/dm/.git/dm-main"; git -C "$CG" update-ref -d refs/heads/main; R0=$(wc -l < "$T/reads")
at ws next; sleep 3; idle ws; [ -z "$(tip)" ] && [ "$(wc -l < "$T/reads")" = "$R0" ] || fail 'with no main, a view was read or posted'; git -C "$CG" update-ref refs/heads/main "$M0"
printf '# registry gone\n' > "$T/gh/issues/1/body"; : > "$T/gh/issues/1/labels"; mkdir -p "$T/wn"; printf 'repo: owner/code\nlabels-prefix: vid:\nwork: %s\ntime-limit: 3600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$T/wn" > "$T/note"
RC=0; ( cd "$T/wn" && sh "$DM" here "$T/note" ) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here with a job note ($RC)"; at wn next; [ "$RC" = 0 ] || fail "next of a DevAgent with no name ($RC)"; sleep 2; [ ! -d "$T/wn/view" ] || fail 'a DevAgent with no token made a view'
# the panel's own reading of the posted view: hooks/face/github.ts and consolemodel.ts, run on the second post's bytes
F=$CHECKS/../hooks/face; if [ ! -f "$F/github.ts" ] || ! command -v "$CLAUDE_BIN" > /dev/null 2>&1; then echo 'dm-view: ok (the panel'"'"'s own reading not run: it needs hooks/face/ and claude)'; exit 0; fi
mkdir -p "$T/vid"; cp -R "$CHECKS/../hooks" "$CHECKS/../.claude-plugin" "$T/vid/"; rm -f "$T/vid/.claude-plugin/marketplace.json"; find "$T/vid/hooks" -name '*.test.ts*' -exec rm -f {} +
{ printf 'export const ref = "%s"\nexport const text: string = ' "$V"; jq -n --rawfile c "$T/view2" '$c'; } > "$T/vid/hooks/face/made.ts"
cat > "$T/vid/hooks/face/made.test.tsx" <<'E'
import { expect, test } from 'claude-code/testing'
import { parseConsole } from './consolemodel'
import { devShown, tokenOf } from './github'
import { ref, text } from './made'

test('made: the panel draws the view DevAgent posted', async () => {
  const c = parseConsole(text)
  expect(c.problem).toBe('')
  const v = c.value!
  expect(ref).toBe(`refs/heads/vid-dev/view-${tokenOf('s')}`)
  const g: any = { list: { s: 'x' }, views: { s: { file: v } } }
  const d = devShown(g, { kind: 'dev', name: 's', login: 'ana-eng', code: 'owner/code' } as any, null)!
  expect([d.name, d.viewOnly, d.written]).toEqual(['s', true, v.written])
  expect(d.written).toMatch(/^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ$/)
  expect(d.now[0]).toMatch(/^DevAgent waiting since /)
  expect(d.tickets.length).toBeGreaterThan(1)
  expect(d.tickets.every(t => t.rungs.length === 11)).toBe(true)
  expect(d.questions.some(q => q.text.includes('a thousand items'))).toBe(true)
})
E
set +e; ( cd "$T/vid" && "$CLAUDE_BIN" plugin test "$T/vid" ) > "$T/out" 2>&1 < /dev/null; RC=$?; set -e
[ "$RC" = 0 ] && grep -q '^(pass) made: ' "$T/out" || fail "the panel's own reading: exit $RC"
echo 'dm-view: ok, the panel'"'"'s own reading with it'
