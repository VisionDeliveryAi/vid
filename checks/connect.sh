#!/bin/sh
# Purpose: vid-connect's steps (GitHub manual, GM-1 S5; GM M16 steps 1 and 7, M17; GM-4 F2): the start and the end of a call, for every
# caller in every ticket mode (/vid run, /vid next, /vid mode and every direct call), and the run's start for /vid run alone. Run as
# the plugin's own copy, sh "${CLAUDE_PLUGIN_ROOT}/checks/connect.sh", from the project's top level, as refresh.sh is: every step
# before the refresh runs the plugin's own scripts, so nothing is committed before the lock is held (GM-4 F2's order: the mode, the
# repositories, the restore, the lock, the refresh). Slack is the skill's (a connector's tools, not a script).
#   start [--yes] [--run] [--state <owner/name>] [--take-over "<words>"]   the connect, one line each, in order: with --run in GitHub manual, refused
#                   first, naming /vid next, nothing restored, refreshed or written (GM-1 S1); with --state (an empty folder), the
#                   records restored from that state repository first (the plugin's github.sh state-restore <repo>); the mode: a
#                   project not in ticket mode, or planned by the old ticket mode, or recorded in the retired GitHub team (FB-1 C1) but
#                   in /vid mode's own call, refused, and in GitHub manual (GM M15) a project
#                   whose .vid/tw/settings names no state-repo: refused, naming it, so the lock and the saved records never go to the
#                   spec repository (RECORDS-REPO R1: nor, in GitHub auto, a project nothing of which was ever saved; one saved or approved before, with
#                   none, goes on (DEC-2: in GitHub manual with Slack set up `connect slack-direct:` is printed once, ever), and after access `connect records-place:` says who can open the spec repository its records are in;
#                   R2: right after the mode, a move of the records that stopped goes on, `connect records-move:`, github.sh state-move
#                   --start: its exit 4, one place whole, is said and the start goes on, any other ends it); with --run in GitHub manual refused, naming /vid next (GM-1 S1); the repositories (FB-2 A1): each
#                   of repo:, spec-repo: (both layouts, GM-4 J5; not with layout: one in GitHub manual, FB-3 B2) and state-repo: the settings name, with no `<key> <name> ` line in
#                   .vid/tw/log for the name they hold now, made private and empty or checked (github.sh code-setup, spec-setup
#                   --make-only, GM-2 T10, and state-setup), one `connect <key>:` line each; access checks the spec repository is
#                   private at every call; the records restored; the lock taken; the read the call
#                   before ended with, .vid/round/read, copied once to .vid/round/read.prev (GM-4 F3), before any read of the call;
#                   the refresh (refresh.sh beside this file; --yes passes the owner's yes to the local edits it lists); the notices
#                   (lib/wsl.sh notice, its line as it prints it); the commit checks (hooks, below, FB-1 A1); github.sh access; the contract's number on the labels, once a number
#                   and mode (github.sh contract-sync, `connect contract:`; one that fails ends the call, exit 1, the lock freed); then the stage, once (GM-4 F2, I4):
#                   without --run the call's, `stage name=replan state=start session=<s> records=29`, unless a stage holds plan.sh's
#                   gate on already (its session kept in .vid/connect-stage, so the end ends it; one a call that died left is ended
#                   first); with --run the run's start in its place (below). Each script the call runs finds the gate on, and opens
#                   none of its own. The refresh waiting on the owner (its exit 3) ends the call, the lock freed, exit 3; a no the
#                   owner gave (refresh-no) ends every start until a start with --yes, exit 3. A line not ready ends the call, the
#                   lock freed, exit 1. Ready: `connect: ready`, exit 0, the lock held
#                   SPEC-ON-GITHUB R1, R6: right after the lock, with a spec-home: in the settings: the spec's home made or checked while
#                   it is not in use (github.sh home-setup, its `connect spec-home:` line), and who is in charge (home_, who_): a start by
#                   another login than the one the records name last, or of a spec somebody opened elsewhere to plan it, ends with
#                   `connect in-charge: <login> is in charge since <date>; no lock is held`, exit 1, until --take-over brings the person's
#                   yes, in their words; a home whose delivery keeps its records elsewhere ends it naming that delivery; a login that cannot be
#                   read ends it. R8: with none, nothing is compared, and after access `connect home-place:` says where the spec is kept
#     --run         the run's start, /vid run's alone, after access: the run's stage, `stage name=run state=start session=<s>
#                   records=29`; the run state (RUN-STATE's run: active, unless a pause is recorded or a hold whose stage has closed,
#                   its stage-closed line in .vid/tw/handed; session: <s>; plan: required; and `run state=active` recorded when
#                   active); the watcher (checks/observe.sh start, then alive; not alive: `run: stopped the watcher is not running`,
#                   the records saved and the lock freed, exit 1); the context line and the plugins (checks/brief.sh context,
#                   plugins); the dev side's start (devagent-start.sh beside this file), each printed as it prints it. The skills the
#                   run invokes are the skill's. <s> is $CLAUDE_CODE_SESSION_ID
#   hooks           (FB-1 A1) the commit checks, run by start right after the refresh and the notices: with core.hooksPath set
#                   (ViD's or another tool's), nothing; unset, the project's courts present in checks/ run on the tree, in the
#                   hook's order (its line-endings check, eol.sh check, then placement, conformance, imports, seams, stages,
#                   inventory, census, design-cite, prd, harness);
#                   all passing, `git config core.hooksPath checks/hooks` and `connect hooks: the commit checks are on; …`; else
#                   one `connect hooks: the commit checks are off — refused by <court>: <its first line>` line per court that
#                   refuses (its first line of standard error, else of standard output), then `connect hooks: close these and the
#                   next call switches them on`. It never ends the call: exit 0. A refusal is kept in .vid/next/hooks-off, a key
#                   line (`key <HEAD> <cksum of git status --porcelain, git diff HEAD, git diff --cached and each untracked, not ignored file's
#                   cksum, .vid left out>`) then its lines; while
#                   the key is the same the kept lines are printed and no court runs; a pass removes the file
#   refresh-no "<the owner's words>"   the owner's no to the refresh, recorded in .vid/next/refresh-no: the one record of it; not recorded where checks/ came
#                   from a newer ViD (refresh.sh --newer), as this conversation is then the older one
#   FB-3 D2, the call's progress beside the chat (lib.sh prog): once the lock is held, start names the call's parts, but /vid run's
#                   start, which clears an earlier call's, and /vid mode's own call, whose parts mode.sh names; a start that ends after
#                   it leaves the part stopped, with what it needs; end clears them, a stop apart
#   end             the call's stage ended (when the start opened it), in GitHub manual the plan by team written (FP-P1 F-45: github.sh
#                   team-plan, its `team-plan made|written|unwritten` line as it prints it, a failure stopping nothing), the records saved
#                   and the lock freed, one line each; the lock is freed even when the save fails (exit 1)
#   SPEC-ON-GITHUB part 2, R18: in a spec folder (.vid/spec-folder, github.sh change-open), start and end are other calls. start: the home read
#                   again (github.sh change-who), the folder brought to its main while nothing in it would be lost, then the commit checks
#                   (hooks): no lock, no records, no refresh, nothing on GitHub written. `connect spec-folder: <home> at <commit, 12>; in charge: <login>`
#                   and `connect: ready`, before them why the folder stays where it is: work not handed in, commits of its own, or GitHub not
#                   read. Exit 1 when the two sides' ViD are too far apart, or for the start of a run, of /vid mode or of a restore. end: nothing, exit 0
# Call-cost part 6 (§4.5): in GitHub manual, start writes the call's start time in its scratch call's folder (`start <seconds>`), put
# in place once the lock is held, so a start refused at the lock leaves a running call as it was; end prints as its last line
# `call: took <m> min <s> s; <g> GitHub calls` (BL2-2's kept results are cut: no parts reused or differing are named), every end, a
# call whose moves were refused among them, its time and its count the folder's, set aside by the lock's free. connect.sh keeps no
# part of its own
# Call-cost part 4 (§4.4, C5, C6): the call's folder (lib.sh vcf, vcall). start fills its own scratch one (VID_CALL_DIR) while it connects,
# the sign-in checked once, the repositories' addresses read once, the state repository's heads read once by the restore for the take,
# and puts it in place as <git dir>/vid-call once the lock is held (one a call that died left replaced; /vid run's start puts none); every github.sh of the call then
# reads it. Each end that frees the lock (end, a start ended after the take) sets it aside first and removes it after the free, so a start
# of another session never finds it. <g>, its count of GitHub calls, the lock's free among them; `GitHub calls not counted` with no folder
# FP-P2 OW-5: the start, after the mode and before the repositories and the restore, rolls back a landing stopped from outside first
# (lib.sh landing_recover: land.sh recover when .vid/landing/ exists); a failed recovery ends the start with its line. Right after it,
# a project whose ignore files leave .vid/ unignored gets the line .vid/ in the repository's info/exclude, never in .gitignore and
# never in a commit. FP-P2 REC-2: the
# records line names .vid/replaced/<time> when the restore kept this folder's earlier records there.
# Usage: sh connect.sh start [--yes] [--run] [--state <owner/name>] [--take-over "<words>"] | hooks | refresh-no "<words>" | end
# serves: tickets
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
gh_() { sh checks/github.sh "$@"; }
say() { echo "connect $1: $(tail -n 1 "$W/o")"; }
SN=${CLAUDE_CODE_SESSION_ID:-connect-$$-$(date +%s)}; CS=.vid/connect-stage
# lfree_ <file> [<checks folder>]: the lock freed (the project's checks/github.sh lock-free, or the folder's, its words in the file), the call's folder set aside first (lib.sh vcall aside) and
# counting the free, once this process holds the lock (HELD: a start past its take, and the end), so a start refused at the lock never
# moves a running call's folder; LFC, the folder set aside (empty with none), for its count, removed by the caller
LFC=; HELD=''; lfree_() { LFC=''; [ -z "$HELD" ] || LFC=$(vcall aside 2>/dev/null) || LFC=''; VID_CALL_DIR=$LFC sh "${2:-checks}/github.sh" lock-free > "$1" 2>&1; }
# stend: the call's stage, when a connect opened it, ended
stend() { [ -s "$CS" ] || { rm -f "$CS"; return 0; }; _s=$(head -n 1 "$CS"); sh checks/event.sh "stage name=replan state=end session=$_s" > /dev/null 2>&1 || return 1; rm -f "$CS"; }
# FB-3 D2: MC, /vid mode's own call; OWN, this start named the parts; pstop [<what it needs>], the running part stopped, once
MC=''; case ${VID_CALLER:-} in mode|mode-auto) MC=1 ;; esac; OWN=''
pstop() { [ -z "$OWN" ] || prog stop "${1:-a look at the chat, which says why it stopped}"; OWN=''; }
pcall() { [ -z "$MC" ] || return 0; if [ -n "$RUN" ]; then [ ! -f .vid/face/wait ] || prog 'done'; return 0; fi
  set -- 'Connecting and checking the project'; [ "$(sh "$HERE/next.sh" own-work 2>/dev/null)" != on ] || set -- "$@" "ViD's own work"
  prog parts "$@" 'Reading GitHub' 'Working out what changed' 'Your list' 'Saving the records'; OWN=1; prog on 'Connecting and checking the project'; }
# stop_ <line>: a start ended once the lock is held: the line, the records saved, the lock freed, exit 1
stop_() { echo "$1"; pstop; trap 'rm -rf "$W"' EXIT; gh_ state-save > /dev/null 2>&1 || echo 'connect records: not saved'; lfree_ "$W/lf" || echo "connect lock: could not be freed: $(tail -n 1 "$W/lf")"; [ -z "$LFC" ] || rm -rf "$LFC"; exit 1; }
# hooks_ (FB-1 A1): the commit checks switched on once the project's courts pass on the tree, or what refuses while they do not
HO=.vid/next/hooks-off
# hkey: the tree's key, HEAD and a cksum of the status, the diff from HEAD, the staged diff and each untracked, not ignored file's own cksum, .vid
# left out; read with no optional lock, so no index write
hkey() { printf 'key %s %s\n' "$(git rev-parse -q --verify HEAD 2>/dev/null || echo none)" \
  "$({ git --no-optional-locks status --porcelain -- . ':(exclude).vid'; git --no-optional-locks diff HEAD -- . ':(exclude).vid'
    git --no-optional-locks diff --cached -- . ':(exclude).vid'
    git ls-files --others --exclude-standard -- . ':(exclude).vid' | while IFS= read -r _hu; do [ ! -f "$_hu" ] || printf '%s %s\n' "$(cksum < "$_hu")" "$_hu"; done; } 2>/dev/null | cksum | tr -d ' ')"; }
hooks_() { [ -z "$(git config --get core.hooksPath 2>/dev/null)" ] || return 0; _hf=''; _hk=$(hkey)
  if [ -s "$HO" ] && [ "$(head -n 1 "$HO")" = "$_hk" ]; then sed 1d "$HO"; return 0; fi   # nothing changed since the refusal: no court runs
  : > "$W/h.lines"
  # the pre-commit's line-endings check first (pre-commit:101), then its ten courts
  for _c in line-endings placement conformance imports seams stages inventory census design-cite prd harness; do
    _hs=checks/$_c.sh; _ha=''; [ "$_c" != line-endings ] || { _hs=checks/eol.sh; _ha=check; }; [ -f "$_hs" ] || continue
    _hr=0; sh "$_hs" $_ha > "$W/h.out" 2> "$W/h.err" < /dev/null || _hr=$?; [ "$_hr" != 0 ] || continue
    _hl=$(sed -n '/[^[:space:]]/{p;q;}' "$W/h.err"); [ -n "$_hl" ] || _hl=$(sed -n '/[^[:space:]]/{p;q;}' "$W/h.out"); [ -n "$_hl" ] || _hl="exit $_hr"
    echo "connect hooks: the commit checks are off — refused by $_c: $_hl" >> "$W/h.lines"; _hf=1; done
  if [ -n "$_hf" ]; then echo 'connect hooks: close these and the next call switches them on' >> "$W/h.lines"; cat "$W/h.lines"
    mkdir -p .vid/next && { echo "$_hk"; cat "$W/h.lines"; } | put "$HO" || :; return 0; fi
  rm -f "$HO"
  if git config core.hooksPath checks/hooks; then echo 'connect hooks: the commit checks are on; a commit made by hand now needs the message lines REQs:, Decisions: and Seams:'
  else echo 'connect hooks: the commit checks pass, but core.hooksPath could not be set; the next call tries again'; fi; }
# SPEC-ON-GITHUB R1, R6. huse: the home the settings name (HM) is in use, home-setup's or home-open's line in the log. ic_ <arguments>:
# github.sh in-charge, its line in $W/ic. who_: an open claim settled, then the sign-in's login against the record: the same, silent;
# another, the start ended, or the take-over written where the person's yes came with it (TO); no record, the login that started.
# home_: the home made or checked, once, between the two; a claim home-setup finds is settled and home-setup run again
HM=''; TO=''; huse() { awk -v n="$HM" '$1 == "spec-home" && tolower($2) == tolower(n) { f = 1 } END { exit !f }' .vid/tw/log 2>/dev/null; }
ic_() { sh "$HERE/github.sh" in-charge "$@" > "$W/ic" 2> "$W/ice"; }
who_() { ic_ --settle || :; read -r _wa _wl _ws _wr < "$W/ic" || _wa=''; _wn=''
  case $_wa in me) return 0 ;; none) _wn=1; ic_ --first || : ;;
    other) [ -n "$TO" ] || { echo "connect in-charge: $_wl is in charge since ${_ws%%T*}; no lock is held"; exit 1; }; _wn=1; ic_ --take "$TO" || : ;;
    runs) echo "connect in-charge: $_wl runs the delivery since ${_ws%%T*}: ask them for your change, or go on with it by /vid:vid-run $_wr; no lock is held"; exit 1 ;; esac
  read -r _wa _wl _ws < "$W/ic" || _wa=''
  [ -n "$_wn" ] && [ "$_wa" = me ] || { sed 's/^/    /' "$W/ice" >&2; echo 'connect in-charge: who is signed in to GitHub could not be read, or not recorded; no lock is held'; exit 1; }
  echo "connect in-charge: $_wl"; }
home_() { HM=$(skey spec-home); [ -n "$HM" ] || return 0   # with no home only vid.login is kept, by the access check (R7)
  if huse || [ -s .vid/tw/in-charge ] || [ -s .vid/home-claim ]; then who_; ! huse || return 0; fi
  _hn=''; [ -s .vid/tw/in-charge ] || _hn=1; _hr=0; sh "$HERE/github.sh" home-setup > "$W/o" 2>&1 || _hr=$?
  if [ "$_hr" != 0 ] && [ -s .vid/home-claim ]; then who_; _hn=''; _hr=0; sh "$HERE/github.sh" home-setup > "$W/o" 2>&1 || _hr=$?; fi
  [ "$_hr" = 0 ] || { sed 's/^/    /' "$W/o" >&2; echo 'connect spec-home: not ready; no lock is held'; exit 1; }; say spec-home
  _hh=0; [ ! -s .vid/tw/in-charge ] || _hh=1; who_; [ -z "$_hn" ] || [ "$_hh" -eq 0 ] || echo "connect in-charge: $_wl"; }
# stagel_: in GitHub auto a run state with no `stage:` line (one the switch to GitHub manual made) gets it after `run:`: the lowest stage of the cut, or the next
# while that one is closed and the cut has a next. Without it the stage never moves on at its close, and the third stage never starts
stagel_() { [ "$CM" = auto ] && grep -q '^run:' .vid/RUN-STATE.md && ! grep -q '^stage:' .vid/RUN-STATE.md || return 0
  _st=$(sh "$HERE/stages.sh" current 2>/dev/null) && [ -n "$_st" ] || { echo 'connect stage: the stage in work could not be read (checks/stages.sh), so RUN-STATE.md still names none'; return 0; }
  while grep -q "^stage-closed $_st " .vid/tw/handed 2>/dev/null; do _sn=$(sed -n '/^```vid-stages/,/^```$/p' STAGES.md 2>/dev/null | sed -n 's/^[[:space:]]*STAGE-0*\([0-9][0-9]*\)[[:space:]]*|.*/\1/p' | sort -n | awk -v n="$_st" '$1 + 0 > n + 0 { print; exit }')
    [ -n "$_sn" ] || break; _st=$_sn; done
  rs_edit awk -v n="$_st" '{ print } /^run:/ && !d { print "stage: " n; d = 1 }' || echo "connect stage: RUN-STATE.md could not be written, so it still names no stage"; }
# vidout_: a project whose ignore files leave .vid/ unignored (made before eol.sh wrote the line) gets .vid/ in the repository's own
# info/exclude, local and never committed, so ViD's local records stay out of a commit made by hand; .gitignore is not touched;
# an exclude file holding the line already gets no second (a negation in .gitignore outranks it, and stays the team's)
vidout_() { if ! git check-ignore -q --no-index .vid/ 2> /dev/null && _ex=$(git rev-parse --git-path info/exclude 2> /dev/null) && [ -n "$_ex" ]; then
    grep -qx '\.vid/' "$_ex" 2> /dev/null || { mkdir -p "$(dirname "$_ex")" && { [ ! -s "$_ex" ] || [ -z "$(tail -c 1 "$_ex")" ] || echo >> "$_ex"; } && printf '.vid/\n' >> "$_ex"; } || :; fi; }
# INIT-PHASES R8. view_: the overview page made again where something it shows changed; nothing said unless it could not be, and nothing stops for it
# A project that has no OVERVIEW.md, and no page made from one, costs no script start
view_() { [ -f OVERVIEW.md ] || [ -d .vid/pages/overview ] || return 0; sh "$HERE/overview.sh" page --if-changed 2> /dev/null || :; }
# SPEC-ON-GITHUB part 2, R18. specf_: a spec folder's whole start. The folder is moved only from a commit of the home's own: one its main
# holds, or the one this start put it on (refs/spec-home/at), which the planner may have put aside since. spwork: work not handed in, a line each
spwork() { git --no-optional-locks status --porcelain -uno -- . ':(exclude).vid'; git ls-files --others --exclude-standard -- ':(glob)*.md' design; }
specf_() { [ -z "$RUN$SR$TO$MC" ] || { echo 'connect spec-folder: this folder is for a change to the spec: the delivery is run from its own folder; nothing was done here'; exit 1; }
  vidout_; _sh=$(sed -n 's/^home: //p' .vid/spec-folder | head -n 1); _at() { git rev-parse --short=12 "$1"; }
  if sh "$HERE/github.sh" change-who > "$W/o" 2> "$W/e"; then _sm=refs/spec-home/main
    if [ -n "$(spwork)" ]; then echo "connect spec-folder: a change not handed in yet is here, so the folder stays at $(_at HEAD); the spec is at $(_at $_sm)"
    elif ! git merge-base --is-ancestor HEAD $_sm 2> /dev/null && [ "$(git rev-parse HEAD)" != "$(git rev-parse -q --verify refs/spec-home/at)" ]; then echo "connect spec-folder: commits made here are not in the spec, so the folder stays at $(_at HEAD); the spec is at $(_at $_sm)"
    elif git -c core.hooksPath=/dev/null reset -q --keep $_sm > "$W/o" 2>&1; then git update-ref refs/spec-home/at HEAD
    else echo "connect spec-folder: the folder could not be brought to the spec, so it stays at $(_at HEAD): $(tail -n 1 "$W/o")"; fi
  else _sw=$(tail -n 1 "$W/e" | sed 's/^ViD github: refused — //')
    case $_sw in *'update the plugin'*|*'it is updated first'*|*"ViD is updated first"*|'nobody is in charge'*) echo "connect spec-folder: $_sw; nothing was done here"; exit 1 ;; esac
    echo "connect spec-folder: GitHub could not be read, so the folder stays at $(_at HEAD) and nothing can be handed in yet: $_sw"; fi
  hooks_; _sl=$(sed -n 's/^in-charge \([^ ]*\) .*/\1/p' .vid/spec-folder | tail -n 1); echo "connect spec-folder: $_sh at $(_at HEAD); in charge: $_sl"; view_; echo 'connect: ready'; exit 0; }
# a folder the delivery made for one request of its own (ask.sh open; its .vid/spec-folder begins `asked:`) takes no start and no end: nothing here, no call to GitHub
case ${1:-} in start|end) [ ! -f .vid/spec-folder ] || ! grep -q '^asked: ' .vid/spec-folder || exit 0 ;; esac
case ${1:-} in
  start) shift; Y=''; RUN=''; SR=''
    while [ $# -gt 0 ]; do case $1 in --yes) Y=--yes ;; --run) RUN=1 ;; --state) [ $# -ge 2 ] || { sed -n 's/^# Usage: /usage: /p' "$0" >&2; exit 2; }; SR=$2; shift ;;
      --take-over) [ -n "$(printf %s "${2:-}" | tr -d '[:space:]')" ] || { sed -n 's/^# Usage: /usage: /p' "$0" >&2; exit 2; }; TO=$2; shift ;; *) sed -n 's/^# Usage: /usage: /p' "$0" >&2; exit 2 ;; esac; shift; done
    # SELF-UPDATE R7: the look for a new version of ViD, by the plugin's own copy alone, before anything else; it ends nothing
    [ ! -f "$HERE/../.claude-plugin/plugin.json" ] || sh "$HERE/update.sh" look 2> /dev/null || :
    [ ! -f .vid/spec-folder ] || specf_
    # FIX-BATCH-T2 (B-13): git on Windows refuses ViD's deep paths unless core.longpaths is true; set first, silently, before the restore
    # (its fast-forward writes the project's files) and the refresh (its add stages checks/); an unknown key to git elsewhere
    if git rev-parse --git-dir > /dev/null 2>&1 && [ "$(git config --bool --get core.longpaths 2>/dev/null || true)" != true ]; then git config core.longpaths true 2> /dev/null || :; fi
    # GM-1 S1, GM-4 F2: the run's start in GitHub manual refused first, before anything is restored, refreshed or written (a --state
    # folder, empty, has its mode only once restored: the mode step below refuses it there)
    if [ -n "$RUN" ] && manual; then echo 'connect mode: this project is in GitHub manual: call /vid next; nothing refreshed or written, no lock is held'; exit 1; fi
    # call-cost part 4: the call's folder, this start's own until the lock is held (VID_CALL_DIR, which github.sh reads: lib.sh vcf)
    mkdir "$W/call" && VID_CALL_DIR=$W/call && export VID_CALL_DIR || :
    CST=$(date +%s)   # call-cost part 6: the call's time, from here (written in the call's folder once the mode is known, after a restore)
    if [ -n "$SR" ]; then sh "$HERE/github.sh" state-restore "$SR" > "$W/o" 2>&1 || { sed 's/^/    /' "$W/o" >&2; echo "connect records: not restored from $SR; no lock is held"; exit 1; }; say records; fi
    # GM-4 F2's order: the mode, the repositories, the restore and the lock, each through the plugin's own copy, and only then the
    # refresh, so a start refused at any of them, or behind the saved records, or under another session's lock, commits nothing
    # the mode: ticket mode only; GM M15 in GitHub manual; the run's start not in GitHub manual (GM-1 S1)
    grep -q '^mode:[[:space:]]*tickets[[:space:]]*$' .vid/RUN-STATE.md 2>/dev/null || { echo 'connect mode: this project is not in ticket mode; no lock is held'; exit 1; }
    if [ -d .vid/tickets ] && [ ! -f .vid/tw/settings ]; then echo 'connect mode: This project was planned by the old ticket mode; re-plan it with /vid plan. No lock is held'; exit 1; fi
    # FB-1 C1: the old team mode is retired; only /vid mode's own call (VID_CALLER=mode) passes, to move the project over
    if [ "$(ghmode)" = team ] && [ "${VID_CALLER:-}" != mode ]; then echo 'connect mode: this project is recorded in GitHub team, which is retired: /vid mode manual moves it to GitHub manual; no lock is held'; exit 1; fi
    if manual; then
      [ -z "$RUN" ] || { echo 'connect mode: this project is in GitHub manual: call /vid next; no lock is held'; exit 1; }
    fi
    landing_recover   # FP-P2 OW-5: after the mode, before the restore: a landing stopped from outside rolled back first (lib.sh)
    # RECORDS-REPO R2: a move of the records that stopped goes on first, asking nobody; one that cannot yet, with one place whole and open
    # (exit 4), is said and the start goes on; between its two places (exit 1) nothing runs until it ends
    if mvup > /dev/null; then rc=0; sh "$HERE/github.sh" state-move --start > "$W/o" 2>&1 || rc=$?; [ "$rc" = 0 ] || sed 's/^/    /' "$W/o" >&2; say records-move
      case $rc in 0|4) ;; *) echo 'connect records-move: the move of the records did not end; no lock is held'; exit 1 ;; esac; fi
    # GM M15; RECORDS-REPO R1: and, in every ticket mode, a new project: one saved or approved with none is from before
    if [ -z "$(recrepo)" ]; then
      ! manual || { echo "connect mode: GitHub manual keeps ViD's lock and records in its own state repository (GM M15), and .vid/tw/settings names no state-repo: — answer it (sh checks/planner.sh setup state-repo <owner/name> --words \"<their words>\"); nothing restored, taken or saved"; exit 1; }
      # new only when nothing of it was ever saved: not from this folder, nor, read here, at the old place
      [ -f .vid/state-at ] || grep -q '^ratified ' .vid/plan/ratified 2>/dev/null || { _ol=$(sh "$HERE/github.sh" records-old 2> "$W/o") || { sed 's/^/    /' "$W/o" >&2; echo 'connect mode: whether this project saved records before could not be read; nothing restored, taken or saved'; exit 1; }; [ "$_ol" = saved ]; } || { echo "connect mode: ViD keeps its lock and records in a private repository of their own, and .vid/tw/settings names no state-repo: — answer it (sh checks/planner.sh setup state-repo <owner/name> --words \"<their words>\"); nothing restored, taken or saved"; exit 1; }
    fi
    vidout_
    # GM-2 T10, GM-4 F2; FB-2 A1: each repository the settings name and the log has no line for under the name they hold now (a renamed
    # one made too), made private and empty or checked: the code repository, the spec repository (both layouts, GM-4 J5; none with one repository in GitHub manual, FB-3 B2), the state repository
    for k in repo spec-repo state-repo; do if [ "$k" = state-repo ]; then n=$(recrepo); else n=$(skey "$k"); fi; [ -n "$n" ] || continue   # RECORDS-REPO R1: none, outside GitHub manual, when it is the spec repository
      [ "$k" != spec-repo ] || [ "$(skey layout)" != one ] || ! manual || continue   # FB-3 B2: kept in the project
      ! awk -v k="$k" -v n="$n" '$1 == k && $2 == n { f = 1 } END { exit !f }' .vid/tw/log 2>/dev/null || continue
      case $k in repo) a=code-setup ;; spec-repo) a='spec-setup --make-only' ;; *) a=state-setup ;; esac
      sh "$HERE/github.sh" $a > "$W/o" 2>&1 || { sed 's/^/    /' "$W/o" >&2; echo "connect $k: not ready; no lock is held"; exit 1; }; say "$k"; done
    [ -z "$MC" ] || prog now 'bringing the records up to date'   # before the lock only /vid mode's own call has parts of its own
    sh "$HERE/github.sh" state-restore > "$W/o" 2>&1 || { sed 's/^/    /' "$W/o" >&2; echo 'connect records: not restored; no lock is held'; exit 1; }; say records
    # from before the take, any end but the ready one frees the lock (lock-free frees this session's lock alone)
    trap 'pstop; lfree_ /dev/null "$HERE"; [ -z "$LFC" ] || rm -rf "$LFC"; rm -rf "$W"' EXIT; sigend
    [ -z "$MC" ] || prog now 'taking the turn'
    sh "$HERE/github.sh" lock-take > "$W/o" 2>&1 || { sed 's/^/    /' "$W/o" >&2; echo "connect lock: not taken ($(tail -n 1 "$W/o")); the call ends"; exit 1; }; say lock
    # call-cost part 4: the lock held, the call's folder put in place for every github.sh of the call (with none, the scratch one kept)
    # /vid run's start (--run) puts none in place: the run never ends by connect.sh end, and GitHub auto's round keeps its own (§4.4)
    CM=auto; if manual; then CM=manual; [ -n "$RUN" ] || [ ! -d "$W/call" ] || printf 'start %s\n' "$CST" > "$W/call/start" || :; fi
    HELD=1; if [ -z "$RUN" ] && [ -d "$W/call" ] && vcall start "$W/call"; then unset VID_CALL_DIR; fi
    home_   # SPEC-ON-GITHUB R1, R6: before anything else is done under the lock
    stagel_
    pcall
    # GM-4 F3 (I2): the read the call before ended with, once, before any read of this call
    if [ -f .vid/round/read ]; then put .vid/round/read.prev < .vid/round/read || { echo 'connect read: .vid/round/read.prev could not be written; the lock freed'; exit 1; }; fi
    # the refresh, under the lock: its no or its wait ends the call, the lock freed
    if [ -z "$Y" ] && [ -f .vid/next/refresh-no ]; then echo "connect refresh: the owner said no to the refresh ($(cat .vid/next/refresh-no)): checks/ needs it, so every call ends here until the owner's yes; the lock freed"; pstop "your yes to update the project's checks"; exit 3; fi
    prog now "checking the project's rules"
    rc=0; sh "$HERE/refresh.sh" $Y > "$W/o" 2>&1 || rc=$?
    if [ "$rc" = 3 ]; then sed 's/^/    /' "$W/o"; _nw=$(grep '^newer checks/' "$W/o" | head -n 1); echo "connect refresh: waits for the owner's yes to ${_nw:-the local edits listed above}; the lock freed"; pstop "your yes to update the project's checks"; exit 3; fi
    [ "$rc" = 0 ] || { sed 's/^/    /' "$W/o" >&2; echo "connect refresh: failed (exit $rc); the lock freed"; exit 1; }
    rm -f .vid/next/refresh-no; say refresh
    [ ! -f "$HERE/lib/wsl.sh" ] || sh "$HERE/lib/wsl.sh" notice 2>&1 || :
    hooks_   # FB-1 A1: the commit checks, on once they pass; it never ends the call
    prog now 'checking GitHub access'
    gh_ access > "$W/a" 2>&1; sed 's/^/connect /' "$W/a"
    if ! grep -qx 'access: ok' "$W/a"; then pstop "GitHub ready: the chat says what is missing"; trap 'rm -rf "$W"' EXIT; lfree_ "$W/o" || { echo "connect lock: could not be freed: $(tail -n 1 "$W/o")"; [ -z "$LFC" ] || rm -rf "$LFC"; exit 1; }; [ -z "$LFC" ] || rm -rf "$LFC"; echo 'connect: GitHub is not ready; the lock freed, the call ends'; exit 1; fi
    # the contract's number where the dev side reads it (github.sh contract-sync), once a number and mode; a call after that starts nothing for it
    contractat "$CM" || { gh_ contract-sync > "$W/o" 2>&1 || { sed 's/^/    /' "$W/o" >&2; stop_ "connect contract: contract $CONTRACT could not be put on the work labels ($(tail -n 1 "$W/o")); the call ends"; }; [ ! -s "$W/o" ] || say contract; }
    # RECORDS-REPO R1: a project from before, its records still in the spec repository: who can read them, and how to move them
    if [ -z "$(recrepo)" ] && ! mvup > /dev/null; then sh "$HERE/github.sh" records-place > "$W/o" 2>&1 && say records-place || :; fi
    [ -n "$HM" ] || { sh "$HERE/github.sh" home-place > "$W/o" 2> /dev/null && [ -s "$W/o" ] && say home-place; } || :   # SPEC-ON-GITHUB R8
    # DEC-2: GitHub manual with Slack set up: whether ViD may read the owner's direct messages, asked once, ever; no program started
    if [ "$CM" = manual ] && [ -f .vid/tw/settings ]; then _sc=''; _sd=''; while read -r _k _v; do case $_k in slack-channels:) _sc=$_v ;; slack-direct:) _sd=$_v ;; esac; done < .vid/tw/settings
      if [ -z "$_sd" ]; then case $_sc in ''|none) ;; *) echo 'slack-direct: asked' >> .vid/tw/settings; echo "connect slack-direct: ask the owner, this once: may ViD read the direct messages written to them on Slack?" ;; esac; fi; fi
    if [ -z "$RUN" ]; then
      # GM-4 F2 (I4): the call's stage, once, unless a stage holds the gate on; one a call that died left open is ended first
      stend || stop_ 'connect stage: the stage an earlier call left open could not be ended (checks/event.sh); the call ends'
      if sh checks/plan.sh gate > /dev/null 2>&1; then echo 'connect stage: a stage holds the gate on already; none opened'
      else sh checks/event.sh "stage name=replan state=start session=$SN records=29" > /dev/null 2>&1 || stop_ "connect stage: the call's stage could not be opened (checks/event.sh); the call ends"
        printf '%s\n' "$SN" | put "$CS" || stop_ "connect stage: $CS could not be written; the call ends"; echo "connect stage: the call's stage opened (session $SN)"; fi
    else
      # the run's start, /vid run's alone
      sh checks/event.sh "stage name=run state=start session=$SN records=29" > /dev/null 2>&1 || stop_ "connect run: the run's stage could not be opened (checks/event.sh); the run ends"
      echo "connect stage: the run's stage opened (session $SN)"
      HS=$(sed -n 's/^run:[[:space:]]*stopped owner asked to hold after stage \([0-9][0-9]*\).*/\1/p' .vid/RUN-STATE.md | head -n 1)
      KEEP=''; grep -q '^run:[[:space:]]*stopped owner asked to pause' .vid/RUN-STATE.md && KEEP=1
      # BL2-1 §11: closed once (any stage-closed line), not close-end.sh's newest candidate: the hold lets a reopened stage finish
      [ -z "$HS" ] || ! grep -q "^stage-closed $HS " .vid/tw/handed 2>/dev/null || KEEP=1
      rs_edit awk -v k="$KEEP" -v s="$SN" 'function put_(key, v) { if (!(key in d)) print key ": " v; d[key] = 1 }
        /^run:/ { if (k) print; else print "run: active"; d["run"] = 1; next } /^session:/ { put_("session", s); next } /^plan:/ { put_("plan", "required"); next }
        /^## / && !e { if (!("run" in d)) { print "run: active"; d["run"] = 1 } put_("session", s); put_("plan", "required"); e = 1 } { print }
        END { if (!e) { if (!("run" in d)) print "run: active"; put_("session", s); put_("plan", "required") } }' || stop_ 'connect run: RUN-STATE.md could not be written; the run ends'
      # a question said in a conversation that ended is said in this one: the one that is out goes back, first, among those a wait still names (queue.sh turn)
      _qd=.vid/decide/queue; if [ -s "$_qd/asking" ]; then { cat "$_qd/asking"; cat "$_qd/unsaid" 2>/dev/null || :; } | awk 'NF && !s[$0]++' > "$W/us" && put "$_qd/unsaid" < "$W/us" || echo "connect questions: the question that is out could not be put back to be said again ($_qd/unsaid)"; fi
      if [ -z "$KEEP" ]; then ev 'run state=active'; fi
      echo "connect run: $(sed -n 's/^run:[[:space:]]*//p' .vid/RUN-STATE.md | head -n 1), session $SN"
      sh checks/observe.sh start > "$W/o" 2>&1; sed 's/^/connect watcher: /' "$W/o"
      if ! sh checks/observe.sh alive > "$W/o" 2>&1; then sed 's/^/connect watcher: /' "$W/o"
        rs_edit sed 's/^run:.*/run: stopped the watcher is not running/' || :; stop_ 'connect watcher: not running: run: stopped the watcher is not running; the records saved, the lock freed'; fi
      sh checks/brief.sh context 2>&1 || :; sh checks/brief.sh plugins 2>&1 || :
      sh "$HERE/devagent-start.sh" 2>&1 || :
    fi
    view_; trap 'rm -rf "$W"' EXIT; trap - INT TERM; echo 'connect: ready'; exit 0 ;;
  hooks) hooks_; exit 0 ;;
  refresh-no) [ -n "${2:-}" ] || { echo 'usage: sh connect.sh refresh-no "<the owner'"'"'s words>"' >&2; exit 2; }
    # SELF-UPDATE R8: a no while checks/ came from a newer ViD ends this call alone: recorded, it would stop the newer conversations too
    _nw=$(sh "$HERE/refresh.sh" --newer 2> /dev/null) || _nw=''; [ -z "$_nw" ] || { echo "connect refresh: the owner said no; not recorded, as it is this conversation that is older ($_nw): open a new one"; exit 0; }
    mkdir -p .vid/next; printf '%s at=%s\n' "$2" "$(now)" > "$W/n"; put .vid/next/refresh-no < "$W/n"; echo 'connect refresh: the owner said no; recorded'; exit 0 ;;
  end) view_; [ ! -f .vid/spec-folder ] || exit 0   # R18: nothing was taken, so nothing is saved or freed
    rc=0; HELD=1; [ -n "$MC" ] || prog on 'Saving the records'
    # FP-P1 F-45 (§14 design 3): in GitHub manual, the plan by team written to the code repository's branch vid-plan before the save
    # (github.sh team-plan), its one line said; a failure stops nothing. Call-cost part 6 (K20): written before the stage's end is
    # recorded, so its list is the one the call's sort made (no write between them); its line said after the stage's, as before
    : > "$W/tp"; if manual; then gh_ team-plan > "$W/o" 2>&1 || { grep -q '^team-plan ' "$W/o" || { _tw=$(tail -n 1 "$W/o" | sed 's/^ViD github: refused — //'); echo "team-plan unwritten — ${_tw:-no reply}" > "$W/o"; }; }
      grep '^team-plan ' "$W/o" > "$W/tp" || :; fi
    if [ -s "$CS" ]; then if stend; then echo "connect stage: the call's stage ended"; else echo "connect stage: the end of the call's stage was not recorded"; rc=1; fi; fi
    while IFS= read -r _l; do printf '%s\n' "$_l"; done < "$W/tp"
    gh_ state-save > "$W/o" 2>&1 || { sed 's/^/    /' "$W/o" >&2; rc=1; }; say records
    # the call's last line, printed last, as before: its time and its GitHub calls (call-cost part 4) the folder's, set aside by the
    # lock's free (the free among them), so no other session's start reads or moves them; in GitHub manual alone (the folder's start)
    lfree_ "$W/o" || rc=1; say lock; _kl=''
    if [ -n "$LFC" ] && [ -d "$LFC" ]; then _g=$(grep -c . "$LFC/count" 2>/dev/null || :); _g="${_g:-0} GitHub calls"; _s=''; [ ! -f "$LFC/start" ] || read -r _sk _s < "$LFC/start" || :; rm -rf "$LFC"; else _g='GitHub calls not counted'; _s=''; fi
    if [ -n "$_s" ]; then _t=$(( $(date +%s) - _s )); [ "$_t" -ge 0 ] || _t=0; _kl=$(printf 'call: took %d min %d s; %s' $((_t / 60)) $((_t % 60)) "$_g"); fi
    # FB-3 D2: no parts left, a stop apart
    if [ -z "$MC" ] && [ -f .vid/face/wait ] && ! grep -q "^stop$(printf '\t')" .vid/face/wait; then if [ "$rc" = 0 ]; then prog 'done'; else prog stop 'a look at the chat: the records were not saved, or the lock not freed'; fi; fi
    [ -z "$_kl" ] || printf '%s\n' "$_kl"; exit "$rc" ;;   # the call's last line (call-cost part 6)
  *) sed -n 's/^# Usage: /usage: /p' "$0" >&2; exit 2 ;;
esac
