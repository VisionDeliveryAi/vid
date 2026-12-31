#!/bin/sh
# Purpose: ViD event helper (v0.9.5 3.11, R11) — the one way a session
# writes an event. Appends its argument to .vid/metrics-events as one line
# ending ` at=<UTC>` (YYYY-MM-DDTHH:MM:SSZ), creating .vid/ when it is
# missing. A reader takes a line's LAST `at=` token, since a free-text event
# may carry the string itself. The skills name this helper at every event
# instruction; the skills that can run before a project's checks/ exists
# (vid-create-prd, vid-init's own start, vid-design and vid-test-inventory)
# call the plugin's copy, sh "${CLAUDE_PLUGIN_ROOT}/checks/event.sh". The
# record contract is RECORDS.md, at the version checks/records-version's records: line names.
# v0.9.6.2 (3.1, R1): the line goes to the run's HOME's .vid/metrics-events
# — this worktree's top level when it holds .vid/RUN-STATE.md, else the path
# its .vid/home names (when that path holds a run), else this worktree's top
# level; outside a repository, this directory — so a builder worktree's
# events land where the home's readers look. On a line starting `stage `
# that carries `state=start`, the run id (checks/run.sh id beside this
# script: .vid/run made or renewed) is added as ` run=<id>` before the
# ` at=`, which stays the last token.
# Refuses an empty event and one spanning lines (the second line would carry
# no time). Usage: sh checks/event.sh '<type> <field>=<value> …'
# PH-10: when the current folder cannot be read (a synced folder, for a moment), it is tried again, up to five times, a second apart; then
# the folder above this script's own checks/ is the project's, if it holds .vid/RUN-STATE.md; else the event is refused in words, exit 1.
# Nothing is ever written at the machine's root. VID_EVENT_WAIT, the seconds between two tries, is the self-test's.
# serves: both (0.26.10.28.4, M9)
set -eu
L=${1:-}
[ $# -eq 1 ] && [ -n "$L" ] || { echo "ViD event: usage — sh checks/event.sh '<type> <field>=<value> …' (one quoted argument)" >&2; exit 2; }
case "$L" in *'
'*) echo 'ViD event: refused — an event is one line; this one spans several.' >&2; exit 2 ;; esac
_sd=$(dirname "$0")
_t=$_sd/lib/tool.sh; [ ! -f "$_t" ] || . "$_t"   # which tool this is, and in Codex the conversation's name (SPEC-ON-CODEX R1)
# in Codex a `session=` the skills' own line left empty, wherever it stands in the event, gets that name
if [ "${vid_tool:-}" = codex ]; then case " $L " in *' session= '*) L=$(printf '%s\n' "$L" | S=$CLAUDE_CODE_SESSION_ID awk '{ s = $0 " "; o = ""; while (i = index(s, " session= ")) { o = o substr(s, 1, i) "session=" ENVIRON["S"]; s = substr(s, i + 9) } s = o s; print substr(s, 1, length(s) - 1) }') ;; esac; fi
# top: the repository's top level, else this folder; nothing when neither can be read (one shell's pwd then says so with success)
top() { _t=$(git rev-parse --show-toplevel 2>/dev/null || pwd -P 2>/dev/null) && [ -d "$_t" ] && printf '%s\n' "$_t"; }
lost() { echo "event.sh: not recorded: the project's folder could not be read" >&2; exit 1; }
TOP=$(top) || TOP=''; _n=0
while [ -z "$TOP" ] && [ "$_n" -lt 5 ]; do _n=$((_n + 1)); sleep "${VID_EVENT_WAIT:-1}"; TOP=$(top) || TOP=''; done
if [ -z "$TOP" ]; then
  TOP=$(cd "$_sd/.." 2>/dev/null && pwd -P) && [ -f "$TOP/.vid/RUN-STATE.md" ] && cd "$TOP" || lost
  _sd=$TOP/checks
fi
H=$TOP
if [ ! -f "$TOP/.vid/RUN-STATE.md" ] && [ -f "$TOP/.vid/home" ]; then
  _h=$(sed -n 1p "$TOP/.vid/home")
  if [ -n "$_h" ] && [ -f "$_h/.vid/RUN-STATE.md" ]; then H=$_h; fi
fi
# v0.9.7.0.1 (3.1, R4): the plan.sh beside this script resolves the home
# (home-of); missing, older, or any exit but 0 keeps the lookup above
_pl="$_sd/plan.sh"
if [ -f "$_pl" ]; then
  _prc=0; _ph=$(sh "$_pl" home-of 2>/dev/null) || _prc=$?
  if [ "$_prc" -eq 0 ] && [ -n "$_ph" ] && [ -d "$_ph" ]; then H=$_ph
  elif [ "$_prc" -eq 3 ]; then echo "ViD event: note — $_ph; written here, at $H." >&2; fi
fi
[ "$H" != / ] || lost
mkdir -p "$H/.vid"
RUN=''
case "$L" in
  'stage '*)
    if printf '%s\n' "$L" | tr ' ' '\n' | grep -qx 'state=start'; then
      _r="$_sd/run.sh"
      if [ -f "$_r" ]; then RUN=$(cd "$H" && sh "$_r" id 2>/dev/null || true); fi
    fi ;;
esac
if [ -n "$RUN" ]; then L="$L run=$RUN"; fi   # fields: stage run=
# REQUIRED-STEPS: an init begun by this ViD says so in its start, and what its method requires is asked of it, at its end and at a cut of one stage too
_rs=$_sd/readings.sh; _ro=''; case "$L" in 'stage name=init '*) case " $L " in *' state=start '*) _ro=start ;; *' state=end '*) _ro=end ;; esac ;; 'stage-cut '*) case " $L " in *' n=1 '*) _ro=one ;; esac ;; esac
if [ -n "$_ro" ] && [ -f "$_rs" ]; then
  if [ "$_ro" = start ]; then case " $L " in *' readings='*) ;; *) L="$L yeses=1 readings=1" ;; esac   # fields: stage readings= yeses=
  elif ! (cd "$H" && sh "$_rs" step "$_ro") >&2; then echo 'ViD event: refused — nothing recorded' >&2; exit 1; fi
fi
printf '%s at=%s\n' "$L" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> "$H/.vid/metrics-events"
