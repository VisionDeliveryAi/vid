#!/bin/sh
# Purpose: selftest case — the run manager's cost is read when its session wrote no `session` event (brief.sh mgr_transcript), as
# when develop runs on in the session that created the project. The brief-write fixture with bw_builder and bw_return; RUN-STATE's
# `session: S9`; metrics-events with no `session` line for S9 and an `agent-start session=S9 … transcript=<file>` (the parent's
# transcript, a path holding a space, quoted), the transcript holding two calls: (a) `brief.sh return` writes `manager-cost calls=2`
# (not unknown) and the manager's usage line `calls=2`. (b) In a fresh copy, a `session id=S9 … transcript=<another file>` line too
# (one call there), and a later agent-start naming the first file: the session event's transcript is read, `calls=1`. Env: CHECKS.
# selftest-reads: its fixture alone — the brief-write toy and made-up transcripts
set -eu
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT
. "$CHECKS/selftest/fixtures/brief-write.sh"
fail() { echo "manager-cost-no-session-event: $*" >&2; cat "$T/out" >&2 2>/dev/null; grep -E '^(manager-cost|usage|session|agent-start) ' .vid/metrics-events >&2 2>/dev/null; exit 1; }
mc() { printf '{"type":"assistant","timestamp":"%s","message":{"model":"claude-opus-5-5","id":"%s","role":"assistant","usage":{"input_tokens":%s,"cache_creation_input_tokens":0,"cache_read_input_tokens":0,"output_tokens":1}}}\n' "$2" "$3" "$4" >> "$1"; }
# go <dir>: the fixture there, a return file ready; M the manager's transcript (two calls), M2 another (one call)
go() { T=$1; mkdir -p "$T"; bw_plugin; bw_repo "$T/repo"; bw_builder; bw_return || fail 'bw_return'; B=$(bw_out)
  M="$T/the manager.jsonl"; M2=$T/other.jsonl
  mc "$M" 2026-12-01T00:00:01.000Z msg_1 100; mc "$M" 2026-12-01T00:00:02.000Z msg_2 200; mc "$M2" 2026-12-01T00:00:03.000Z msg_9 7
  printf 'run: active\nsession: S9\nplan: required\n' > .vid/RUN-STATE.md
  bw_agent a1 edit
  printf 'brief: %s\nagent: a1\nbranch: b\ncommit: %s\nROW-101 | pass | %s\nROW-102 | not | none | not built\n' "$B" "$(git rev-parse HEAD)" "$GREEN" > "$T/r1.return.md"; }
ret() { sh checks/brief.sh return "$T/r1.return.md" > "$T/out" 2>&1 || fail 'return refused'; grep '^manager-cost ' .vid/metrics-events | tail -n 1; }
# (a) no session event: the newest agent-start of the session names the transcript
go "$T0/a"; printf 'agent-start session=S9 agent=a0 type=general-purpose transcript="%s" at=2026-12-01T00:00:00Z\n' "$M" >> .vid/metrics-events
! grep -q '^session ' .vid/metrics-events || fail '(a) the fixture wrote a session event'
L=$(ret); case "$L" in 'manager-cost calls=2 '*) ;; *) fail "(a) with no session event the manager's cost reads: $L" ;; esac
grep -q '^usage agent=manager session=S9 .* calls=2 input=300 ' .vid/metrics-events || fail "(a) the manager's usage is not its transcript's: $(grep '^usage agent=manager' .vid/metrics-events || echo none)"
# (b) a session event too: its transcript is read, whatever agent-start follows
cd "$T0"; go "$T0/b"
printf 'session id=S9 source=startup transcript=%s vid=x at=2026-12-01T00:00:00Z\n' "$M2" >> .vid/metrics-events
printf 'agent-start session=S9 agent=a0 type=general-purpose transcript="%s" at=2026-12-01T00:00:05Z\n' "$M" >> .vid/metrics-events
L=$(ret); case "$L" in 'manager-cost calls=1 '*) ;; *) fail "(b) with a session event the manager's cost reads: $L" ;; esac
exit 0
