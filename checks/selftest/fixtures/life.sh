# Purpose: selftest fixture — a ticket of the real writer taken through its reports and its decision, in GitHub auto and GitHub manual, on the ticket
# writer's toy (fixtures/tw-toy.sh) and the fake gh. Sourced with M (auto or manual) set by the case, which defines fail. Env: CHECKS.
# lf_toy <folder>: the toy there, T its scratch folder, in mode M, ROW-001 with failures (1) (2) and cases [1] [2] [3], the plan ratified, the
#   skeleton's round done (tw_skel). lf_ticket <step>: the step started and its ticket written and posted, N its number; lf_again: N's newest writing on disk
# lf_commit: a commit more, on main in GitHub manual, on the ticket's own pull request P in GitHub auto, every row red before it; C its name, H its 12 characters
# lf_report [<case>=<word>…]: a report at C, each case of the ticket green but those given, its faulted rows proven; and the ticket's review, nothing found
# lf_decide: the round's read, then ViD's decision at C, in $T/out; the evidence in $T/ev. lf_part <file> <part>: the lines of that part of `## Read this first`
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/results-reports.sh"
lf_toy() { T=$1; mkdir "$T"; tw_toy "$T/toy" > "$T/out" 2>&1 || fail 'no toy'
  [ "$M" = auto ] || { TW_WORDS='Yes, send it'; printf 'setup-answered key=github-mode value="manual" words="by hand" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup; }
  awk -F'|' -v OFS='|' '$1 == "ROW-001 " { $6 = " Each saved search gets one digest a day. Fails if (1) a job appears again in a later digest for the same search; (2) one search gets two digests on the same day. "; $0 = $0 " | cases: [1] two days in a row; [2] a job held over a day; [3] the mail service sends one digest twice" } { print }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
  g commit -qam 'ROW-001, its failures and cases'; lf_apply; tw_ratify 'Yes, publish it' || fail 'no ratification'; tw_skel || fail 'the skeleton round failed'; }
lf_apply() { [ "$M" = auto ] || git rev-parse HEAD > .vid/tw/applied; }
lf_ticket() { P=''; K=0; { sh "$CHECKS/github.sh" spec-export && sh "$CHECKS/github.sh" tw-sync; } > "$T/out" 2>&1 || fail 'no export'; tw_start "$1" || fail "$1 was not started"; tw_post step "$1" || fail "$1's ticket failed"; N=$TW_N; }
lf_commit() { b=main; [ "$M" = manual ] || b=t-$N; ( cd "$T/dev" && git checkout -q -B "$b" && echo "$N $(git rev-list --count HEAD)" >> more.txt && git add -A && g commit -qm "more of $N" && git push -q -f origin "$b" 2>/dev/null ) || fail 'no commit'
  if [ "$M" = auto ] && [ -z "$P" ]; then RED=$(git -C "$T/dev" rev-parse HEAD); P=$(gh pr create -R owner/code --head "$b" --base main --title "$b" --body "$(printf 'ticket: #%s\n\nDecisions: none' "$N")" | sed 's#.*/##'); lf_commit; return; fi
  C=$(git -C "$T/dev" rev-parse HEAD); H=$(printf %.12s "$C"); }
lf_send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; rr_git -C "$T/x" commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1" || fail "no report $1"; }
# lf_cases: `row|reg|flt <case>` for each row a test shows, regression row and faulted row of the ticket, a journey's by transition; `cov <rule> <its sites>`
lf_cases() { awk -F'|' 'function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s } function tn(l,   r, t, p) { p = index(l, "transitions:"); if (!p) return 0; r = " " substr(l, p + 12); while (index(r, " " (t + 1) ". ")) t++; return t }
    function out(w, i,   j) { if (!T[i]) print w, i; else for (j = 1; j <= T[i]; j++) print w, i "-T" j } function id_(a, b) { return a ~ /^[A-Z]+-[0-9]/ ? a : b }
    FILENAME == ARGV[1] { i = id_(tr($1), tr($2)); T[i] = tn($0); V[i] = tr($5); next } /^## / { s = substr($0, 4); next }
    s == "Rows" && /^> / { i = id_(tr(substr($1, 3)), tr($2)); o[++n] = i; if (i ~ /^RULE/) print "cov", i, tr($5) }
    s == "Rows" && / marks: / { split($0, w, " "); if ($0 ~ /owed-| seam/) X[w[2]] = 1 } s == "Regression rows" && /^- [A-Z]/ { split($0, w, " "); out("reg", w[2]); if (w[2] ~ /^RULE/) print "cov", w[2], V[w[2]] } s == "Faulted rows" && /^- [A-Z]/ { split($0, w, /[ :]/); print "flt", w[2] }
    END { for (i = 1; i <= n; i++) if (!(o[i] in X)) out("row", o[i]) }' INVENTORY.md ".vid/tw/out/issue-$N.md"; }
lf_report() { lf_cases > "$T/lc"; ROWS=$(sed -n 's/^row //p' "$T/lc"); g1=$(sed -n 's/^reg //p' "$T/lc" | head -n 1); _l=$*; for _c in $ROWS $(sed -n 's/^reg //p' "$T/lc"); do case " $_l" in *" $_c="*) ;; *) set -- "$@" "$_c=pass" ;; esac; done; K=$((K + 1))
  W=$(printf 'commit: %s\n' "$C"; sed -n 's/^cov /covers: /p' "$T/lc"); KP="$(for _r in $ROWS; do echo "$_r kept — seen"; done)"
  if [ "$M" = manual ]; then rr_put "m$N-$H-x$K" results.txt "by: A. Person
$W"; rr_put "m$N-$H-x$K" u.xml "$(rr_cases "$@")"; lf_send "m$N-$H-x$K"; mkdir -p ".vid/decide/review/grade-step-$N-$H-1"; printf 'by: GR\ncommit: %s\n%s\n' "$C" "$KP" > ".vid/decide/review/grade-step-$N-$H-1/grade.txt"; return; fi
  Q=pr-$P-$H-1; rr_put "$Q" results.txt "by: TM
$W"; rr_put "$Q" cases-chromium.xml "$(rr_cases "$@")"; for _f in $(sed -n 's/^flt //p' "$T/lc"); do rr_put "$Q" "faults/$_f/control.txt" "$g1"; case $_f in HOS*) _m="two&#10;vid-forbidden-effect: $_f" ;; *) _m=no ;; esac
    rr_put "$Q" "faults/$_f/cases-chromium.xml" "$(rr_cases "$_f=fail:$_m" "$g1=pass")"; done; lf_send "$Q"
  rr_put "red-$N-1" results.txt "$(printf 'by: TM\ncommit: %s\nrows: %s' "$RED" "$(echo $ROWS)")"; set --; for _r in $ROWS; do set -- "$@" "$_r=fail:a"; done; rr_put "red-$N-1" cases-chromium.xml "$(rr_cases "$@")"; lf_send "red-$N-1"
  rr_put "grade-pr-$P-$H-1" grade.txt "$(printf 'by: GR\ncommit: %s\n%s' "$C" "$KP")"; lf_send "grade-pr-$P-$H-1"; }
lf_decide() { if [ "$M" = manual ]; then set -- --ticket "$N" --at "$C"; else set -- --ticket "$N" --pr "$P" --head "$C"; fi; sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || fail 'the read failed'; sh "$CHECKS/github.sh" results-fetch > /dev/null 2>&1 || fail 'no fetch'
  sh "$CHECKS/results.sh" read "$@" > "$T/ev" 2> "$T/out" || fail 'the results could not be read'; sh "$CHECKS/decide.sh" decide "$@" > "$T/out" 2>&1 || fail 'the decision failed'; }
lf_part() { awk -v p="*$2*" '/^## / { s = ($0 == "## Read this first"); on = 0; next } s && $0 == p { on = 1; next } on && /^\*[A-Z]/ { exit } on && NF' "$1"; }
