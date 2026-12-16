# Purpose: selftest fixture — ViD's task tickets (writer.sh write task, github.sh tw-hand task and tw-task) on the messages' toy. Sourced once
# $T is made (Env: CHECKS, T, fail()); it sources tell.sh (te_toy and its helpers).
# tk_toy <dir>: te_toy there, two engines declared, ROW-003 and ROW-004 accepted as the skeleton's close leaves them, ROW-006 accepted and a
#   known limit, ROW-011 accepted and deploy-owed; tk_proved: the one unnamed DevAgent shown to read messages (a note on #1, taken)
# tk_file <key> <serves> <task line> <done line>…: the task's file, its why one quoted line that names a file
# tk_do <argument>…: github.sh, its output in $T/out, its exit in RC; tk_ok the same, a failure the case's. tk_n <key>: its ticket's number
# tk_body <n>: the ticket as GitHub holds it. tk_lab <n>: its labels
. "$CHECKS/selftest/fixtures/tell.sh"
tk_toy() { te_toy "$1"; tw_hand 'engines chromium firefox'; for _r in ROW-003 ROW-004 ROW-011; do tw_hand "row $_r accepted"; done; tw_hand 'row ROW-006 known-limit'; }
tk_proved() { words 'The staging site may be used.'; tl_ok post 1 note --file "$T/w"; say 1 'DM: taken "vid: tell 1 — note"'; rd step; tl_ok read; }
tk_file() { _k=$1; _s=$2; _t=$3; shift 3; mkdir -p .vid/tw/tasks; { printf 'task: %s\nserves: %s\nwhy:\n> the deploy said: deploy/web/host.sh stopped at its second step\ndone when:\n' "$_t" "$_s"; for _d; do printf -- '- %s\n' "$_d"; done; } > ".vid/tw/tasks/$_k.md"; }
tk_do() { RC=0; sh "$CHECKS/github.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
tk_ok() { tk_do "$@"; [ "$RC" = 0 ] || fail "github.sh $* exited $RC"; }
tk_n() { awk -v k="key=$1" '$1 == "published" { for (i = 3; i <= NF; i++) if ($i == k) print $2 }' .vid/tw/log | tail -n 1; }
tk_body() { cat "$G/issues/$1/body"; }
tk_lab() { labs "$1"; }
# tk_names: DevAgents a and b, with no lane, and s the stage holder, each declared on the registry issue, routing begun
tk_names() { printf 'devagent: a | lanes: - | engineer: eng-a\ndevagent: b | lanes: - | engineer: eng-b\ndevagent: s | lanes: devagent | stage | engineer: eng-s\n' >> .vid/tw/settings
  rd step; _rn=$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log); [ -n "$_rn" ] || fail 'no registry issue'; for _x in a b s; do say "$_rn" "vid: devagent $_x | engineer: eng-$_x"; done; rd step; grep -q '^routing stage=s ' .vid/tw/log || fail 'routing did not begin'; }
