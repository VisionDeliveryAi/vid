#!/bin/sh
# Purpose: selftest fixture — ViD's own records repository (docs/specs/RECORDS-REPO-SPEC.md). Sourced after planner-toy.sh, tickets.sh and
# manual.sh (Env: CHECKS, T).
# rr_project <dir> [<approved|not>]: manual.sh's toy there, in GitHub auto, as a project from before this release: its plan approved (or
#   not), no state-repo: in .vid/tw/settings or .vid/plan/setup, the three repositories' names less that one in .vid/tw/log, and, of its records, a note in
#   .vid/tell/ and papers in .vid/next/papers/; entered. Saved nowhere yet
# rr_saved: its records saved at the spec repository, as a project that ran holds them; the records branch there
# C <connect.sh's arguments>: connect.sh, its exit in RC, its output in $T/out; G <github.sh's arguments>: github.sh, the same
# rr_at <owner/name>: that repository's folder; rr_head <owner/name> [<branch>]: its branch's commit (vid-state/records), or nothing
# rr_lock <owner/name>: the session its lock names, or nothing; rr_free <owner/name>: its lock branch removed, as a lock freed
# rr_files <owner/name> <folder>: the files of its records branch, laid out in the folder; rr_same <before> <after>: the records of one
#   beside the other's, file by file, each difference printed: every file of <before> in <after> with the same bytes, but the four that
#   only grow (tw/log, tw/settings, plan/setup, metrics-events), which must open with what they held, and the bundle, which must hold the
#   same refs
# rr_stopper: a git on PATH that counts the pushes made and, at the one $T/stop names (`before <n>` or `after <n>`), kills every process
#   between it and the case, as a lost machine does; RR_TOP the case's pid; a fetch that names what $T/nofetch holds fails, as with no network. rr_stop <before|after> <n>: that stop set, the count from 0, each push listed in $T/stop.log; with no
#   arguments, none
rr_project() {
  mn_project "$1"; printf 'mode: tickets\nplan: required\nrun: waiting\n' > .vid/RUN-STATE.md
  grep -v '^state-repo:' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; grep -v 'key=state-repo ' .vid/plan/setup > "$T/s" && cat "$T/s" > .vid/plan/setup
  printf 'setup-answered key=github-mode value="auto" words="DevAgent works them" at=2026-11-03T10:00:00Z\n' >> .vid/plan/setup
  [ "${2:-approved}" = not ] || printf 'ratified hash=0123456789ab plan=0123456789ab at=2026-11-03T11:00:00Z words=Yes, publish it\n' > .vid/plan/ratified
  printf 'repo owner/code exists at=2026-11-03T11:00:00Z\nspec-repo owner/code-spec exists at=2026-11-03T11:00:00Z\n' >> .vid/tw/log
  mkdir -p .vid/tell .vid/next/papers; printf 'a note on a person\n' > .vid/tell/ana.md; printf 'a draft kept\n' > .vid/next/papers/draft.md; }
rr_at() { printf '%s\n' "$T/gh/repos/$(printf %s "$1" | tr / %)/remote.git"; }
rr_head() { git --git-dir="$(rr_at "$1")" rev-parse -q --verify "refs/heads/${2:-vid-state/records}" 2>/dev/null || true; }
rr_lock() { git --git-dir="$(rr_at "$1")" show refs/heads/vid-state/lock:lock 2>/dev/null | sed -n 's/^session: //p'; }
rr_free() { git --git-dir="$(rr_at "$1")" update-ref -d refs/heads/vid-state/lock; }
rr_files() { rm -rf "$2"; mkdir -p "$2"; git --git-dir="$(rr_at "$1")" archive refs/heads/vid-state/records | tar -x -C "$2"; }
C() { RC=0; sh "$CHECKS/connect.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
G() { RC=0; sh "$CHECKS/github.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
rr_saved() { G lock-take rr-first; [ "$RC" = 0 ] && G state-save && [ "$RC" = 0 ] && G lock-free && [ "$RC" = 0 ] || return 1; rm -f .vid/lock-session; }
rr_same() { ( cd "$1" && find . -type f | sed 's|^\./||' | sort ) | while IFS= read -r _f; do
    [ -f "$2/$_f" ] || { echo "$_f is missing"; continue; }
    case $_f in tw/log|tw/settings|plan/setup|metrics-events) head -c "$(wc -c < "$1/$_f")" "$2/$_f" | cmp -s - "$1/$_f" || echo "$_f does not open with what it held" ;;
      home.bundle) git bundle list-heads "$1/$_f" | sort > "$T/rs1"; git bundle list-heads "$2/$_f" | sort > "$T/rs2"; cmp -s "$T/rs1" "$T/rs2" || echo "$_f holds other refs" ;;
      *) cmp -s "$1/$_f" "$2/$_f" || echo "$_f differs" ;; esac; done; }
rr_stopper() { RR_TOP=$$; export RR_TOP; _rg=$(command -v git); mkdir -p "$T/stopbin"
  cat > "$T/stopbin/git" <<EOF
#!/bin/sh
# the self-test's git: the pushes counted, the act killed at the one named
[ ! -s "$T/nofetch" ] || case " \$* " in *" fetch "*"\$(cat "$T/nofetch")"*) echo 'fatal: unable to access it' >&2; exit 128 ;; esac
case " \$* " in *' push -q -f '*) exec "$_rg" "\$@" ;; *' push '*) [ -s "$T/stop" ] || exec "$_rg" "\$@" ;; *) exec "$_rg" "\$@" ;; esac
n=\$((\$(cat "$T/stop.n" 2>/dev/null || echo 0) + 1)); echo \$n > "$T/stop.n"; echo "\$n \$*" >> "$T/stop.log"; read -r w k < "$T/stop"
die() { echo "\$*" >> "$T/stop.hit"; : > "$T/stop"; q=\$PPID; l=''; while [ "\$q" != "\$RR_TOP" ] && [ "\$q" -gt 1 ]; do l="\$l \$q"; q=\$(ps -o ppid= -p "\$q" | tr -d ' '); done; kill -9 \$l; exit 1; }
[ "\$n" != "\$k" ] || [ "\$w" != before ] || die "before \$k: \$*"
"$_rg" "\$@"; r=\$?
[ "\$n" != "\$k" ] || [ "\$w" != after ] || die "after \$k: \$*"
exit \$r
EOF
  chmod +x "$T/stopbin/git"; PATH="$T/stopbin:$PATH"; export PATH; }
rr_stop() { rm -f "$T/stop.n" "$T/stop.hit" "$T/stop.log"; if [ $# -gt 0 ]; then echo "$1 $2" > "$T/stop"; else : > "$T/stop"; fi; }
