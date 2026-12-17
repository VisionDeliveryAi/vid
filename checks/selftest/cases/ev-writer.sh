#!/bin/sh
# Purpose: selftest case — one writer for events on the ticket side (0.26.10.28.4, 9.3 R1, M1). lib.sh's ev writes through the event.sh beside it, at the
# run's home, even from a folder below it; when event.sh fails, ev says so and writes nothing past it. land.sh's publish-approved and end.sh's run
# state=complete go through ev, and no ticket script appends to .vid/metrics-events itself,
# by its path or by a variable set to it (planted ones are found). github.sh and job.sh call the event.sh beside themselves,
# job.sh keeping its fallback. Env: CHECKS.
# selftest-reads: the whole tree — the close-*.sh parts and the scripts that write the events, every line
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "ev-writer: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
# through event.sh, at the run's home, from a folder below it
mkdir -p "$T/p/checks" "$T/p/sub" "$T/p/.vid"; cd "$T/p"; git init -q; cp "$CHECKS/event.sh" "$CHECKS/lib.sh" checks/; : > .vid/RUN-STATE.md
cd sub; ( HERE=$T/p/checks; . "$HERE/lib.sh"; ev 'round-error step=x count=1' ) 2> "$T/out" || fail 'ev failed'; cd ..
grep -q '^round-error step=x count=1 at=' .vid/metrics-events || fail "ev did not write at the run's home"; [ ! -e sub/.vid ] || fail 'ev wrote in the working folder, not the home'
# a failing event.sh: said, nothing written past it
mkdir -p "$T/f/checks" "$T/f/.vid"; cd "$T/f"; printf '#!/bin/sh\nexit 1\n' > checks/event.sh; cp "$CHECKS/lib.sh" checks/
( HERE=$T/f/checks; . "$HERE/lib.sh"; ev 'round-error step=y count=1' ) 2> "$T/out" || fail 'ev stopped its caller'
grep -q 'the event was not recorded, event.sh failed: round-error step=y count=1' "$T/out" || fail 'a failing event.sh was not said'; [ ! -s .vid/metrics-events ] || fail 'ev wrote past a failing event.sh'
# no ticket script appends to the events itself; land's and end's lines go through ev
# FB-2 C3: close.sh's parts, by glob, with it
CP=$(for f in "$CHECKS"/close-*.sh; do b=${f##*/}; printf '%s ' "${b%.sh}"; done)
# appends <file>: a line, comments apart, that names the events and holds a `>>` or a `tee`, or one that appends to a variable the file sets to their path
appends() { ! grep -v '^ *#' "$1" | grep 'metrics-events' | grep -qE '>>|(^|[^A-Za-z_-])tee ' || return 0
  for v in $(grep -v '^ *#' "$1" | grep -oE '[A-Za-z_][A-Za-z0-9_]*="?[^ ";]*metrics-events' | cut -d= -f1 | sort -u); do ! grep -v '^ *#' "$1" | grep -qE "(>>|tee -a) *\"?[\$][{]?$v([^A-Za-z0-9_]|\$)" || return 0; done; return 1; }
for s in close $CP decide end github grade land lib planner queue refresh results round walk writer; do ! appends "$CHECKS/$s.sh" || fail "$s.sh appends to .vid/metrics-events itself"; done
for l in 'echo x >> .vid/metrics-events' 'echo x >>"$H/.vid/metrics-events"' '{ echo x; } 2>/dev/null >> ".vid/metrics-events"; echo y > "$U"' 'echo x | tee -a .vid/metrics-events' 'EV=.vid/metrics-events; echo x >> "$EV"' 'EV="$H/.vid/metrics-events"; echo x >>${EV}'; do
  { cat "$CHECKS/close-end.sh"; printf '%s\n' "$l"; } > "$T/planted.sh"; appends "$T/planted.sh" || fail "a planted append is not found: $l"; done
grep -qF 'ev "publish-approved words=\"$WORDS\""' "$CHECKS/land.sh" && grep -qF "ev 'run state=complete'" "$CHECKS/end.sh" || fail "land.sh's or end.sh's line does not go through ev"
# beside themselves: github.sh through lib.sh's ev; job.sh by its own path, its fallback kept
! grep -q 'sh checks/event.sh' "$CHECKS/github.sh" "$CHECKS/job.sh" || fail 'github.sh or job.sh still calls checks/event.sh from the working folder'
grep -qF 'ev() { sh "$(cd "$(dirname "$0")" && pwd)/event.sh" "$1" >/dev/null 2>&1 ||' "$CHECKS/job.sh" || fail "job.sh does not call the event.sh beside itself"
echo 'ev-writer: ok'
