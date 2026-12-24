#!/bin/sh
# Purpose: a process group of its own for what DevAgent leaves running, loaded (`.`) by dm.sh, run.sh and deploy.sh. `own` first, in the shell that
# starts it, then `grp <command…> &`: the background process becomes the command, its pid the group's. The shell's job control makes the group
# where `set -m` works. A dash with no terminal refuses it (Debian, Ubuntu, a tool that runs commands with none): there setsid does, else perl's.
# serves: dev side
own() { OG=''; set -m 2>/dev/null || true; case $- in *m*) return 0 ;; esac
  if command -v setsid > /dev/null 2>&1; then OG=setsid; elif command -v perl > /dev/null 2>&1; then OG=perl; fi; }
grp() { case $OG in setsid) exec setsid "$@" ;; perl) exec perl -e 'use POSIX (); POSIX::setsid(); exec @ARGV or exit 127' "$@" ;; *) exec "$@" ;; esac; }
