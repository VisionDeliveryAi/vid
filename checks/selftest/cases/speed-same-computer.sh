#!/bin/sh
# Purpose: selftest case — what one work folder of this computer has proved, another of the same repository is told of (AUTO-START R3; devagent/dev-manager/dm.sh): the due line ends `· proved in
# <folder>` when a work folder that shares the places of this computer (.asked) has the feature on; not one of another repository, not one where it is off or due, not itself, not one that is gone; a mark left by a real ask of run.sh is read as well.
# Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh, devagent/test-manager/run.sh — the scripts it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
T=$(cd "$(mktemp -d)" && pwd -P); L=''; trap '[ -z "$L" ] || kill "$L" 2>/dev/null || true; rm -rf "$T"' EXIT; fail() { echo "speed-same-computer: $*" >&2; cat "$T/out" "$T/err" "$W"/speed* >&2 2>/dev/null || true; exit 1; }
. "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/speed-lib.sh"
sp_work; F='side by side'; rec 'split: none — cfg.txt'; B="setup $F — the record says split: none — cfg.txt"; is "$B"
oth() { mkdir -p "$T/$1" "$T/slots/.asked"; printf 'repo: %s\n' "$2" > "$T/$1/dev-setup.txt"; printf '%s\t%s\tx\trun\n' "$F" "$3" > "$T/$1/speed"; echo "$T/$1" > "$T/slots/.asked/$1"; }
echo "$W" > "$T/x"; mkdir -p "$T/slots/.asked"; cp "$T/x" "$T/slots/.asked/me"; oth a "$T/another.git" on; oth b "$T/code.git" due; echo "$T/gone" > "$T/slots/.asked/gone"; is "$B"
oth c "$T/code.git" on; is "$B · proved in $T/c"; pass - x; is "setup $F (try 2 of 3) — the record says split: none — cfg.txt · proved in $T/c"; [ "$(cut -f3 "$W/speed")" = 'the record says split: none — cfg.txt' ] || fail 'the folder is in the kept words'
grep -qF "· proved in $T/c" "$W/agents/$PA/note" || fail 'the pass is not told the folder'
# the mark as run.sh itself leaves it
rm -rf "$T/slots" "$W"/speed* "$W/agents"; mkdir -p "$T/c/runs/x"; is "$B"; echo 'max-environments: 2' > "$T/cap"; sh "$CHECKS/../devagent/test-manager/run.sh" slot take "$T/cap" x run "$T/c/runs/x" || fail 'the ask was refused'; is "$B · proved in $T/c"
echo 'speed-same-computer: ok'
