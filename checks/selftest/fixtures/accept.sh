# Purpose: selftest fixture — GitHub manual's step end (GM-4 4c: K2, E1 to E13), on the GitHub manual toy (fixtures/manual.sh) and
# the fake gh. Sourced once $T is made (Env: CHECKS, T); it sources planner-toy.sh, tickets.sh, manual.sh and results-reports.sh.
# ac_project <dir>: the toy there, entered, in GitHub manual (github-mode manual, .vid/tw/applied the spec's commit, every question the
#   owner's, the state repository made), DECISIONS.md holding D-001 (committed), RUN-STATE in ticket mode, the step ticket S02 published as #$AC_N (its writing in .vid/tw/out
#   quoting ROW-001 and ROW-012, engine alpha, asking for the Decisions section; a `published` log line at 2026-11-18T09:00:00Z), the lock taken by session ac; on the
#   code repository's main $AC_RED (the tests) and $AC_C (a later commit), and $AC_OFF on a side branch off main (pushed, never merged)
# ac_send <id>: the report folder $T/r/<id> pushed as vid-results/<id> to the code repository, committed at $AC_WHEN when set (a
#   git date, such as `@1700000000 +0000`)
# ac_red [<k>]: T2 red-$AC_N-<k> (1) at $AC_RED, both rows red. ac_head <commit> [<k>] [<case>…]: the head report
#   step-$AC_N-<commit12>-<k> (1), engine alpha, its cases (by default both rows passing). ac_grade <commit>: FB-3 A1.4, ViD's own review of
#   the ticket at it, the record .vid/decide/review/grade-step-$AC_N-<commit12>-1, both kept (or the lines given after the commit).
#   ac_sort <commit> <line>…: its sort's record. ac_good <commit>: the three, a ticket accepted at that commit. FB-3 A1.1: a commit's results
#   count at each commit that holds its very files, so every commit made here, a unit's and tk_dev's, holds a file of its own
# ac_report <id> <by> <commit> <file>=<case words>…: a report by anyone, with results files of any name, pushed
# ac_ask <commit>: the team's ask, a comment `vid: decide <commit>` on #$AC_N. ac_round <subcommand> [<argument>…]: round.sh, its output
#   in $T/out, its exit in RC. ac_last: the newest comment on #$AC_N. ac_comments: how many comments #$AC_N has
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
tk_dev() { _m=$1; shift; ( cd "$T/dev" && echo "$_m $(git rev-list --count HEAD)" > main.txt && git add main.txt && while [ $# -ge 2 ]; do mkdir -p "$(dirname "$1")"; printf '%s\n' "$2" > "$1"; git add "$1"; shift 2; done; g commit -q -m "$_m" && git push -q origin main 2>/dev/null ); }
ac_project() {
  mn_project "$1"; printf 'mode: tickets\nplan: required\nrun: waiting\n' > .vid/RUN-STATE.md
  printf 'setup-answered key=github-mode value="manual" words="the toy, manual" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
  printf '# DECISIONS\n\n## Log\n\n- **D-001** one font everywhere | why: brand | enforced: convention | scope: project\n' > DECISIONS.md; git add DECISIONS.md; git commit -qm 'decisions'
  git rev-parse HEAD > .vid/tw/applied; printf 'owner-questions: all\n' >> .vid/tw/settings; gh repo create owner/vid-state --private > /dev/null
  AC_N=$(gh_issue 'Step S02'); mkdir -p .vid/tw/out "$T/r"
  { mn_ticket "$AC_N" S02 step ROW-001 ROW-012; printf '\nDecisions: the pull request'"'"'s body holds a section that begins with the line Decisions:.\n\n## Engines\n\n- primary: alpha\n'; } > ".vid/tw/out/issue-$AC_N.md"   # FB-3 A1.2: its writing asks for the section
  printf 'published %s kind=step step=S02 rows=ROW-001,ROW-012 at=2026-11-18T09:00:00Z\n' "$AC_N" >> .vid/tw/log
  CLAUDE_CODE_SESSION_ID=ac; export CLAUDE_CODE_SESSION_ID; sh "$CHECKS/github.sh" lock-take ac > /dev/null 2>&1 || return 1
  tk_dev 'the tests'; AC_RED=$(git -C "$T/dev" rev-parse HEAD); tk_dev 'the step'; AC_C=$(git -C "$T/dev" rev-parse HEAD)
  ( cd "$T/dev" && git checkout -q -b side && echo side > side.txt && git add side.txt && g commit -q -m 'a side commit' && git push -q origin side 2>/dev/null && git checkout -q main ); AC_OFF=$(git -C "$T/dev" rev-parse side)
  gh_wclear; }
ac_send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A
  if [ -n "${AC_WHEN:-}" ]; then GIT_COMMITTER_DATE=$AC_WHEN GIT_AUTHOR_DATE=$AC_WHEN rr_git -C "$T/x" commit -qm "$1"; else rr_git -C "$T/x" commit -qm "$1"; fi
  git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
ac_red() { _i=red-$AC_N-${1:-1}; rr_put "$_i" results.txt "$(printf 'by: TM\ncommit: %s\nrows: ROW-001 ROW-012' "$AC_RED")"
  rr_put "$_i" cases-alpha.xml "$(rr_cases ROW-001=fail:no\ digest ROW-012=fail:no\ page)"; ac_send "$_i"; }
ac_head() { _c=$1; _k=${2:-1}; shift; [ $# -eq 0 ] || shift; _i=step-$AC_N-$(printf %s "$_c" | cut -c1-12)-$_k; [ $# -gt 0 ] || set -- ROW-001=pass ROW-012=pass
  rr_put "$_i" results.txt "$(printf 'by: TM\ncommit: %s\nengines: alpha\nenvironments: 1' "$_c")"; rr_put "$_i" cases-alpha.xml "$(rr_cases "$@")"; ac_send "$_i"; }
ac_grade() { _c=$1; shift; _i=.vid/decide/review/grade-step-$AC_N-$(printf %s "$_c" | cut -c1-12)-1; mkdir -p "$_i"; [ $# -gt 0 ] || set -- 'ROW-001 kept — seen' 'ROW-012 kept — seen'; { printf 'by: GR\ncommit: %s\n' "$_c"; printf '%s\n' "$@"; } > "$_i/grade.txt"; }
ac_sort() { _c=$1; shift; _i=.vid/decide/review/sort-step-$AC_N-$(printf %s "$_c" | cut -c1-12)-1; mkdir -p "$_i"; { printf 'by: SR\ncommit: %s\n' "$_c"; printf '%s\n' "$@"; } > "$_i/sorted.txt"; }
ac_report() { _i=$1; rm -rf "$T/r/$_i"; rr_put "$_i" results.txt "$(printf 'by: %s\ncommit: %s' "$2" "$3")"; shift 3; for _f; do rr_put "$_i" "${_f%%=*}" "$(rr_cases ${_f#*=})"; done; ac_send "$_i"; }
ac_good() { ac_red; ac_head "$1"; ac_grade "$1"; }
ac_ask() { printf 'vid: decide %s\nby: MR\n' "$1" > "$T/ask"; gh issue comment "$AC_N" -R owner/code --body-file "$T/ask" > /dev/null; }
ac_round() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
ac_comments() { ls "$FAKEGH/issues/$AC_N/comments" 2>/dev/null | grep -c . || true; }
ac_last() { cat "$FAKEGH/issues/$AC_N/comments/$(ls "$FAKEGH/issues/$AC_N/comments" | sort -n | tail -n 1)"; }
# ac_unit <branch> <description>: a unit's pull request from a branch off main, merged (the fake's --merge, a merge commit on main), its
#   number in AC_P; the dev clone's main brought up to it, AC_M its merge commit
ac_unit() { ( cd "$T/dev" && git checkout -q -B "$1" main && echo "$1 $2" > "unit-$1.txt" && git add "unit-$1.txt" && g commit -q -m "$1" && git push -q -f origin "$1" 2>/dev/null && git checkout -q main ); _h=$(git -C "$T/dev" rev-parse "$1")
  AC_P=$(gh pr create -R owner/code --head "$1" --base main --title "$1" --body "$2" | sed 's#.*/##'); gh pr merge "$AC_P" -R owner/code --merge --match-head-commit "$_h" > /dev/null
  ( cd "$T/dev" && git pull -q origin main 2>/dev/null ); AC_M=$(git -C "$T/dev" rev-parse main); }
# ac_plan: RUN-STATE's plan block, the toy's ($T/plan.blk, mn_project's), recorded (plan.sh change create, inside a call's stage), so the closes owed and
#   the writer read its steps
ac_plan() { { cat .vid/RUN-STATE.md; printf '\n## The plan\n\n```vid-plan\n'; cat "$T/plan.blk"; printf '```\n'; } > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md
  sh "$CHECKS/event.sh" 'stage name=replan state=start session=ac-plan records=29' > /dev/null 2>&1   # the call's stage, as vid-connect's start opens it
  sh "$CHECKS/plan.sh" change create 'the plan' --trigger initial --expect 'the skeleton first' > "$T/pc" 2>&1; _r=$?
  sh "$CHECKS/event.sh" 'stage name=replan state=end session=ac-plan' > /dev/null 2>&1; [ "$_r" = 0 ] || { cat "$T/pc" >&2; return 1; }; }
# ac_own <step> <row>…: before ac_plan, the plan's step holds those rows alone; the others it held go to one more step, built on it, as no row is dropped
ac_own() { _s=$1; shift; awk -v s="$_s" -v w=" $* " 'function pr(h, r) { sub(/rows: [^|]*/, "rows: " r " ", h); sub(/ +$/, "", h); print h }
    /^step / { r = $0; sub(/.*rows: /, "", r); sub(/ *[|].*/, "", r); n = split(r, a, " "); k = ""; ids++
      for (i = 1; i <= n; i++) { p = a[i]; e = 0; b = 0; if (index(p, "..")) { e = p; sub(/.*-/, "", e); sub(/[.][.].*/, "", p); b = p; sub(/.*-/, "", b); sub(/[0-9]*$/, "", p) }
        for (x = b + 0; x <= e + 0; x++) { q = e ? p sprintf("%03d", x) : p; if (!index(w, " " q " ")) k = k (k == "" ? "" : " ") q } }
      if ($2 == s) { rest = k; rl = $0; k = w; gsub(/^ | $/, "", k) } if (k != "") pr($0, k); next }
    /^needs / && !d { d = 1; if (rest != "") { sub(/^step [^ ]*/, "step S0" (ids + 1), rl); sub(/builds-on: [^|]*/, "builds-on: " s " ", rl); pr(rl, rest) } } { print }' "$T/plan.blk" > "$T/pb" && cat "$T/pb" > "$T/plan.blk"; }
# ac_true <ticket>: after ac_plan and the switch to GitHub auto, the ticket on record as the ticket writer logs one it publishes now: the plan ratified, the spec exported, the
#   repository synced, then its log line and its `sent` lines from the writer's own rewriting of it, so `writer.sh due` owes it nothing. Its rows in the log must be the
#   plan's (ac_own). Its writing in .vid/tw/out stays the case's own
ac_true() { grep -q '^engines ' .vid/tw/handed 2>/dev/null || printf 'engines alpha | stand-in: results reader\n' >> .vid/tw/handed
  if ! sh "$CHECKS/planner.sh" ratified > /dev/null 2>&1; then printf 'none\n' > "$T/none"; { sh "$CHECKS/planner.sh" review --in "$T/none" && sh "$CHECKS/planner.sh" page && sh "$CHECKS/planner.sh" ratify --words 'Yes, publish it'; } > "$T/tr" 2>&1 || { cat "$T/tr" >&2; return 1; }
    printf 'publish-approved words="Yes, publish it" at=2026-11-18T08:00:00Z\n' >> .vid/metrics-events; fi
  { sh "$CHECKS/github.sh" spec-export && sh "$CHECKS/github.sh" tw-sync; } > "$T/tr" 2>&1 || { cat "$T/tr" >&2; return 1; }
  _r=$(sed -n "s/^published $1 .*rows=\([^ ]*\).*/\1/p" .vid/tw/log | tail -n 1); awk -v n="$1" -v m="$(git --git-dir="$T/code.git" rev-parse main)" '$1 == "published" && $2 == n { $0 = $0 " base=" m } { print }' .vid/tw/log > "$T/tl"; cat "$T/tl" > .vid/tw/log
  _f=$(sh "$CHECKS/writer.sh" write amend "$1" 2> "$T/tr") || { cat "$T/tr" >&2; return 1; }; _f=${_f%.md}.meta
  awk -v n="$1" -v m="$(sed -n 1p "$_f")" '$1 == "published" && $2 == n { print "published " n " " m " at=2026-11-18T09:00:00Z"; next } { print }' .vid/tw/log > "$T/tl"; cat "$T/tl" > .vid/tw/log
  awk -v n="$1" '$1 == "sent" { print "sent " $2 " ticket=" n " hash=" $3 " at=2026-11-18T09:00:00Z" }' "$_f" >> .vid/tw/log; rm -f "${_f%.meta}.md" "$_f"
  [ "$(sed -n "s/^published $1 .*rows=\([^ ]*\).*/\1/p" .vid/tw/log)" = "$_r" ] || { echo "ac_true: the plan gives #$1 other rows than $_r" >&2; return 1; }; }
