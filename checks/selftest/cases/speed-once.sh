#!/bin/sh
# Purpose: selftest case — one setup pass is enough for a feature that is rightly off (AUTO-START R1; devagent/dev-manager/dm.sh): after a hand-back with `needs`, `cap` or `memory`, however the
# pass worded it, dm.sh next prints no second setup line, with agents in a conversation and through the claude command. What a run shows again after a pass is due again. A pass for another cause
# keeps no key and counts as no try. A setup job note whose line is due no longer starts nothing.
# Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh — the scripts it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
T=$(cd "$(mktemp -d)" && pwd -P); L=''; trap '[ -z "$L" ] || kill "$L" 2>/dev/null || true; rm -rf "$T"' EXIT; fail() { echo "speed-once: $*" >&2; cat "$T/out" "$T/err" "$W"/speed* >&2 2>/dev/null || true; exit 1; }
. "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/speed-lib.sh"
sp_work; F='side by side'; E='several environments'
for r in 'needs cfg.txt' 'cap' 'memory — the engine has 8 GB' 'needs cfg.txt, which holds the one port'; do rm -rf "$W"/speed* "$W/agents"; rec 'split: none — cfg.txt'; pass - done "split: none — $r"; is ''; is ''; done
grep -q "^$F	off	needs cfg.txt, which holds the one port	record$" "$W/speed" || fail 'not off with its reason'
# the cap for environments; a higher cap calls for a new look, and its tries begin again
rec 'split: none — cap' 'max-environments: 2' 'environments-held: failed — one port'; pass - done 'split: none — cap' 'max-environments: 2' 'environments-held: cap'; is ''
rec 'split: none — cap' 'max-environments: 3' 'environments-held: cap'; nx; grep -qxF "setup $E — the record's line, run: or max-environments: changed after the last try" "$T/out" || fail 'a higher cap: no line'
# a run shows what is due; one pass, and it is over until a run shows it again
rm -rf "$W"/speed* "$W/agents"; rec 'split: files' 'together: 3' 'shares: x'; ran "$F" due '7 test files could not be sorted'; is "setup $F — 7 test files could not be sorted"; pass - 'looked at them' 'split: files' 'together: 3' 'shares: x'; is ''
ran "$F" due '2 test files could not be sorted'; is "setup $F (try 2 of 3) — 2 test files could not be sorted"
# the line at work: none beside it; a job note that is due no longer
begin; is ''; echo done > "$W/agents/$PA/handback"; sh "$DM" 'done' "$PA" 5 > /dev/null 2>&1; is ''; ! sh "$DM" start setup "$T/job" "$T/c" > /dev/null 2> "$T/err" || fail 'a pass started that nothing calls for'; grep -q 'due no longer' "$T/err" || fail 'the refusal does not say why'
# a pass for lost memory: no key, no try
rm -rf "$W"/speed* "$W/agents"; echo 'ticket: -' > "$T/job"; PA=$(sh "$DM" start setup "$T/job" "$T/c" 2>/dev/null | sed -n 1p); [ ! -f "$W/agents/$PA/speed" ] || fail 'a pass for another cause is taken for one of these'
rec 'split: files' 'together: none — needs cfg.txt'; echo x > "$W/agents/$PA/handback"; sh "$DM" 'done' "$PA" 5 > /dev/null 2>&1; is "setup $F — its reason was not looked at yet: needs cfg.txt"
# through the claude command: the same
rm -rf "$W"/speed* "$W/agents"; sed 's/^agents: .*/agents: command/' "$W/dm-note.txt" > "$T/x"; cp "$T/x" "$W/dm-note.txt"; M0=$(sed -n 's/^MODEL0=\([^ ]*\).*/\1/p' "$DM")
cat > "$T/bin/claude" <<C
#!/bin/sh
printf '{"type":"system","subtype":"init","model":"$M0"}\n'; sed 's/^split: .*/split: none — needs cfg.txt/' "$W/dev-setup.txt" > "$T/y"; cp "$T/y" "$W/dev-setup.txt"
printf '{"type":"result","subtype":"success","is_error":false,"duration_ms":7,"num_turns":3,"result":"done"}\n'
C
chmod +x "$T/bin/claude"; rec 'split: none — cfg.txt'; nx; cp "$T/out" "$T/job"; [ -s "$T/job" ] || fail 'no line'; PA=$(sh "$DM" start setup "$T/job" "$T/c" 2> "$T/err") || fail 'no start'; sh "$DM" wait "$PA" > /dev/null; sh "$DM" take "$PA" > "$T/done"; is ''; is ''
[ "$(cut -f1,2 "$W/speed.tries")" = "$F	1" ] || fail 'not one try'
echo 'speed-once: ok'
