#!/bin/sh
# Purpose: DevAgent's network calls, each with a time limit and one more try. Loaded (`.`) by dm.sh, run.sh and deploy.sh, after their
# low-speed lines, which end a transfer that stops moving but not a call that never moves at all (a connection that says nothing, a
# credential helper that waits). It defines `git` and `gh` as functions of the loading script: every gh call, and git's ls-remote,
# fetch, push, pull and clone, run through net_call; every other git call runs as it is. The programs the script starts are not touched.
#   Limits, in seconds: ls-remote and gh DM_NET (120); fetch, push, pull, and a clone the caller marks NET_K=move, DM_NET_MOVE (600);
#   a clone DM_NET_LONG (3600). Past it the call and what it started are stopped (TERM, then KILL 2 s later) and the call is run once
#   more; a second stop is final, exit 124, NETW its words. `gh issue comment` is never run again (a post may have landed). Each
#   try's output is kept apart and only the try that ended is given back, when it ends. With NET_U (a time, in seconds since 1970)
#   no call runs past it, named NET_UB in the words; with NET_R1 set, no call is run a second time.
#   net_say <words>: how a stop is said, on standard error unless the loading script defines its own after loading this file.
#   net_has <program>: the program is on PATH (command -v alone finds these functions).
#   NET_L, when set, is the limit of every call, in place of its kind's own (0.26.12.12.0, PH-1).
#   NET_D, when set, is a folder the loading script removes at its end: the calls' outputs are kept there and left to that removal.
# ViD keeps a copy of this file beside its own scripts, byte for byte, for its own calls, since a project holds those scripts alone:
# a change to one is made in both.
# The env names above are the self-test's, like dm.sh's DM_TICK.
# serves: dev side
NETW=''; NET_U=''; NET_UB=''; NET_US=''; NET_R1=''; NET_K=''; NET_L=''; NET_D=''; NETN=${NETN:-devagent}
# net_say writes to the stderr the script was started with (fd 9, opened here), so a call site's own 2>/dev/null, there to drop
# git's or gh's words, never hides a stop line; dm.sh replaces it with its report's and its replay's. Every process the scripts leave
# running closes fd 9 (9>&-), so none holds the caller's stderr open
exec 9>&2
net_say() { echo "$NETN: $1" >&9; }
net_has() { ( unset -f "$1" 2>/dev/null; command -v "$1" ) > /dev/null 2>&1; }
net_tree() { echo "$1"; for net_q in $(pgrep -P "$1" 2>/dev/null); do net_tree "$net_q"; done; }
# in a subshell with the shell's own field splitting: its lists are split by spaces and newlines, whatever IFS the loading script set
net_kill() { ( unset IFS; net_l=$(net_tree "$1"); kill -TERM $net_l 2>/dev/null || true; net_i=0
  while [ "$net_i" -lt 4 ]; do net_a=''; for net_q in $net_l $(for net_q in $net_l; do net_tree "$net_q"; done); do ! kill -0 "$net_q" 2>/dev/null || net_a="$net_a $net_q"; done
    [ -n "$net_a" ] || exit 0; net_l=$net_a; sleep 0.5; net_i=$((net_i + 1)); done
  for net_q in $net_l; do net_l="$net_l $(net_tree "$net_q")"; done; kill -KILL $net_l 2>/dev/null || true ) }
# net_call <what> <short|move|long> <command…>
net_call() { net_w=$1; net_k=$2; shift 2; NETW=''; net_n=0
  case $net_k in long) net_s=${DM_NET_LONG:-3600} ;; move) net_s=${DM_NET_MOVE:-600} ;; *) net_s=${DM_NET:-120} ;; esac; net_s=${NET_L:-$net_s}
  while :; do net_m=$net_s
    if [ -n "$NET_U" ]; then net_r=$((NET_U - $(date +%s)))
      if [ "$net_r" -le 0 ]; then NETW="${NET_UB:-the time} ran out before $net_w"; [ -n "$NET_US" ] || net_say "$NETW; left for the next save"; NET_US=1; return 124; fi
      [ "$net_r" -ge "$net_m" ] || net_m=$net_r; fi
    net_o=$(mktemp "${NET_D:-${TMPDIR:-/tmp}}/devagent-net.XXXXXX") || return 1; [ ! -f "$net_o.stop" ] || rm -f "$net_o.stop"
    "$@" > "$net_o" < /dev/null 9>&- &
    net_p=$!
    ( t=0; while kill -0 "$net_p" 2>/dev/null; do if [ "$t" -ge "$net_m" ]; then : > "$net_o.stop"; net_kill "$net_p"; exit 0; fi; sleep 1; t=$((t + 1)); done ) > /dev/null 2>&1 < /dev/null 9>&- &
    # a signal the loading script traps ends a wait early: the call is waited for again while it lives
    net_d=$!; while :; do net_c=0; wait "$net_p" 2> /dev/null || net_c=$?; kill -0 "$net_p" 2> /dev/null || break; done
    # the watcher stopped by KILL, which a TERM the caller ignores (a halt) cannot hold back
    if [ ! -f "$net_o.stop" ]; then kill -KILL "$net_d" 2> /dev/null || true; wait "$net_d" 2> /dev/null || true; [ ! -s "$net_o" ] || cat "$net_o"; [ -n "$NET_D" ] || rm -f "$net_o"; return "$net_c"; fi
    wait "$net_d" 2>/dev/null || true; rm -f "$net_o" "$net_o.stop"; net_n=$((net_n + 1))
    case $net_w in 'gh issue comment') NETW="$net_w gave no answer in $net_m s: not tried again, as it may have been posted"; net_say "$NETW"; return 124 ;; esac
    if [ -n "$NET_R1" ]; then NETW="$net_w gave no answer in $net_m s: given up"; net_say "$NETW"; return 124; fi
    if [ "$net_n" -ge 2 ]; then NETW="$net_w gave no answer in $net_m s, twice: given up"; net_say "$NETW"; return 124; fi
    net_say "$net_w gave no answer in $net_m s; trying once more"; done; }
git() { net_g=''; net_x=''; for net_a in "$@"; do if [ -n "$net_x" ]; then net_x=''; continue; fi; case $net_a in -C|-c) net_x=1 ;; -*) ;; *) net_g=$net_a; break ;; esac; done
  case $net_g in ls-remote) net_call "git $net_g" short command git "$@" ;; fetch|push|pull) net_call "git $net_g" move command git "$@" ;;
    clone) net_call "git $net_g" "${NET_K:-long}" command git "$@" ;; *) command git "$@" ;; esac; }
gh() { case ${1:-} in api) net_call 'gh api' short command gh "$@" ;; *) net_call "gh ${1:-} ${2:-}" short command gh "$@" ;; esac; }
