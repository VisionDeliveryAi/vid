#!/bin/sh
# Purpose: selftest fixture — a DevAgent's work folder for the cases on what keeps test files from running side by side (AUTO-START R1), sourced by them after tickets.sh and
# agent-lib's kind of fake: $T/code.git with main ($T/s its clone; cfg.txt, the file a reason names), $W with its job note, a dev setup record, clones/dm. Env: T, CHECKS.
#   sp_work [command]      makes it, agents: conversation unless said
#   rec <line>…            the record's own lines, after repo:, engines:, environments: 1 and run:
#   main_ <text>           cfg.txt so changed, on main; head_ [<n>] a head report of pull request n on GitHub, or of two
#   nx; is <lines>         `next`, its setup lines alone, in $T/out
#   pass <third word of done, or -> <hand-back, or -> [<record line>…]   one setup pass of a conversation, its job note the setup lines that stand; PA its id
DM=$CHECKS/../devagent/dev-manager/dm.sh; W=$T/work; DM_WORK=$W; DM_SPEED_TICK=0; DEVAGENT_ENVIRONMENTS=$T/slots; HOME=$T/home; XDG_CONFIG_HOME=$T/cfg; export DM_WORK DM_SPEED_TICK DEVAGENT_ENVIRONMENTS HOME XDG_CONFIG_HOME; mkdir -p "$HOME" "$XDG_CONFIG_HOME"
sg() { git -c user.email=a@b -c user.name=a "$@"; }
sp_work() { git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" symbolic-ref HEAD refs/heads/main; git -C "$T/s" remote add origin "$T/code.git"; main_ one; gh_fake
  mkdir -p "$W/tickets" "$W/clones"; git clone -q "$T/code.git" "$W/clones/dm"; git clone -q "$T/code.git" "$T/c"
  printf 'repo: owner/code\nlabels-prefix: \nwork: %s\nagents: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\n' "$W" "${1:-conversation}" > "$W/dm-note.txt"; }
rec() { printf 'repo: %s\nengines: a\nenvironments: 1\nrun: %s\n' "$T/code.git" "${RUNL:-true}" > "$W/dev-setup.txt"; [ $# = 0 ] || printf '%s\n' "$@" >> "$W/dev-setup.txt"; }
main_() { echo "$1" > "$T/s/cfg.txt"; git -C "$T/s" add cfg.txt; sg -C "$T/s" commit -qm "$1"; git -C "$T/s" push -q origin main; }
head_() { for x in "${@:-1 2}"; do for y in $x; do git -C "$T/s" push -q origin "main:refs/heads/vid-results/pr-$y-aaaaaaaaaaaa-1"; done; done; }
nx() { sh "$DM" next > "$T/all" 2> "$T/err" || fail 'next failed'; grep '^setup ' "$T/all" > "$T/out" || true; }
is() { nx; [ "$(cat "$T/out")" = "$1" ] || { echo "wanted: $1" >&2; fail 'next printed the wrong setup lines'; }; }
begin() { nx; { printf 'ticket: -\n'; cat "$T/out"; } > "$T/job"; PA=$(sh "$DM" start setup "$T/job" "$T/c" 2> "$T/err" | sed -n 1p); [ -d "$W/agents/$PA" ] || fail "no setup started: $(cat "$T/err")"; }
pass() { begin; p_w=$1; [ "$2" = - ] || echo "$2" > "$W/agents/$PA/handback"; shift 2; [ $# = 0 ] || rec "$@"; if [ "$p_w" = - ]; then sh "$DM" 'done' "$PA" 5; else sh "$DM" 'done' "$PA" 5 "$p_w"; fi > "$T/done" 2> "$T/err" || fail 'done failed'; }
# ran <feature> <state> <why>: what run.sh leaves of a long run
ran() { { grep -v "^$1	" "$W/speed" 2>/dev/null || true; printf '%s\t%s\t%s\trun\n' "$1" "$2" "$3"; } > "$T/x"; cp "$T/x" "$W/speed"; }
