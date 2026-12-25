# Purpose: start a command in a session of its own, sourced by run.sh, dm.sh and deploy.sh. Its process leads its own group, so a stop by
# that group reaches it and all it started, and it does not end with the session or app that started it. A shell's own job control gives
# neither where sh is dash and there is no terminal; it is the way left only where setsid and perl are both missing.
# own <command …>: in the background, P its pid and its group's; redirections given at the call are the command's
# shellcheck shell=sh disable=SC2034
own() { if command -v setsid > /dev/null 2>&1; then setsid "$@" &
  elif command -v perl > /dev/null 2>&1; then perl -e 'use POSIX (); POSIX::setsid(); exec @ARGV or exit 127' "$@" &
  else set -m; "$@" & set +m; fi; P=$!; }
