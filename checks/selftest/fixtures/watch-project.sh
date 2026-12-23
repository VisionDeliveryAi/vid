# Purpose: selftest fixture — ENGINEERS-WATCH EW-1 to EW-3 and EW-6's file: a made-up recorded project on the stand-in GitHub for
# checks/watch.sh's cases (watch-cards, watch-trace, watch-act, watch-console). Sourced (Env: CHECKS, T). Made-up data alone.
# wp_build: the fake gh (fixtures/fake-gh) first on PATH serving owner/code from $T/code.git, and a git that logs each call, and each file asked through cat-file --batch, to
#   $T/gitlog; the code repository's main (the export at spec, a file of code), the skeleton S0.1 (ticket #3, merged #4, a head
#   report with a stand-in), S1.0 (#6, merged #7), S1.1 (#10, open #11 of DevAgent s: two heads, a section of two lines and a dropped
#   commit line, a head decision with a known limit, a grade, a sort report), S1.2 (#12, open #13 of DevAgent t: three heads, each
#   not yet, a grade with two rowless findings, one the same as #11's); a staging report on okay #9; DevAgent s's notes; the registry
#   (#1), the board (#2, mode auto, team lead lead-eng), the logs of two logins (#20 ben-eng's, #22 ana-eng's); the watch folder $T/w
#   with ana-eng's watch note (DevAgent s). The flags the fixture builds, a card set each: 1 si ROW-1@#4, si ROW-1@#9, ac#4; 2 ac#11
#   ROW-4; 3 q#10:2, D-002; 4 ac#11.1, ac#13.1 (ac#11.2 a near one); 5 D-003; 6 pr#11.2; 7 pr#11.3; 8 ac#13.
# wp_note <login> <devagent> [<folder>]: a watch folder's note.
# wp_comment <n> <author> <time> <body>: a comment on issue or pull request n, as the fake keeps it.
# wp_head <pr> <time> <message>: one more commit on the pull request's branch, pushed (a new head); prints it.
WP_GIT=$(command -v git)
wpg() { _t=$1; shift; GIT_COMMITTER_DATE="$_t" GIT_AUTHOR_DATE="$_t" "$WP_GIT" -C "$T/dev" -c user.name=dev -c user.email=dev@selftest.invalid "$@"; }
wpc() { _t=$1; shift; wpg "$_t" commit -q --allow-empty "$@"; }
wp_note() { mkdir -p "${3:-$T/w}"; printf 'repo: owner/code\nlogin: %s\ndevagent: %s\nenvironment: the toy stack, started by hand\n' "$1" "$2" > "${3:-$T/w}/watch-note.txt"; }
# wp_issue <n> <OPEN|CLOSED> <labels, comma-joined> <author> <title> <body file>
wp_issue() { _d=$T/gh/issues/$1; mkdir -p "$_d/comments"; echo "$2" > "$_d/state"; printf '%s\n' "$3" | tr ',' '\n' | grep . > "$_d/labels" || : > "$_d/labels"
  echo "$4" > "$_d/author"; printf '%s' "$5" > "$_d/title"; cp "$6" "$_d/body"; echo 2026-11-10T09:00:00Z > "$_d/updated"; }
wp_comment() { _d=$T/gh/issues/$1; [ -d "$_d" ] || _d=$T/gh/prs/$1; mkdir -p "$_d/comments" "$_d/cby" "$_d/cat"; _k=$(( $(ls "$_d/comments" | grep -c . || true) + 1 ))
  printf '%s\n' "$4" > "$_d/comments/$_k"; echo "$2" > "$_d/cby/$_k"; echo "$3" > "$_d/cat/$_k"
  # FX-3: the item dated by its comment, as GitHub dates it, unless it holds a later date: a read of what changed sees it
  { cat "$_d/updated" 2>/dev/null; echo "$3"; } | sort | tail -n 1 > "$_d/updated.x" && mv "$_d/updated.x" "$_d/updated"; }
# wp_pr <n> <branch> <OPEN|MERGED> <body file> [<merge commit>]
wp_pr() { _d=$T/gh/prs/$1; mkdir -p "$_d/comments"; echo "$2" > "$_d/head"; echo main > "$_d/base"; echo "$3" > "$_d/state"; echo false > "$_d/draft"
  cp "$4" "$_d/body"; printf '%s' "the pull request $1" > "$_d/title"; echo 2026-11-10T09:00:00Z > "$_d/updated"; [ -z "${5:-}" ] || echo "$5" > "$_d/merge"; }
wp_head() { "$WP_GIT" -C "$T/dev" checkout -q "$(cat "$T/gh/prs/$1/head")"; wpc "$2" -m "$3"; "$WP_GIT" -C "$T/dev" push -q origin "$(cat "$T/gh/prs/$1/head")" 2>/dev/null
  "$WP_GIT" -C "$T/dev" rev-parse HEAD; "$WP_GIT" -C "$T/dev" checkout -q main; }
# wp_report <id> <file> <content>: a report's file on its branch vid-results/<id>, in its folder <id>/, committed at WP_RDATE
# (2026-11-18T09:00:00Z when unset)
wp_report() { if "$WP_GIT" -C "$T/dev" rev-parse -q --verify "refs/heads/vid-results/$1" > /dev/null; then "$WP_GIT" -C "$T/dev" checkout -q "vid-results/$1"
  else "$WP_GIT" -C "$T/dev" checkout -q --orphan "vid-results/$1"; "$WP_GIT" -C "$T/dev" rm -rqf --cached . > /dev/null 2>&1 || true; fi
  mkdir -p "$T/dev/$1"; printf '%s\n' "$3" > "$T/dev/$1/$2"; "$WP_GIT" -C "$T/dev" add "$1/$2"
  wpc "${WP_RDATE:-2026-11-18T09:00:00Z}" -m "report $1"; "$WP_GIT" -C "$T/dev" push -q origin "vid-results/$1" 2>/dev/null; "$WP_GIT" -C "$T/dev" checkout -q -f main; "$WP_GIT" -C "$T/dev" clean -qfd; }
wp_body() { printf '%s\n' "$@" > "$T/b.$WPB"; echo "$T/b.$WPB"; WPB=$((WPB + 1)); }
# wp_ticket <n> <OPEN|CLOSED> <holder token> <step> <stage> <modules> <builds-on> <rows> <module table row> [<extra body lines>…]
wp_ticket() { _n=$1 _s=$2 _h=$3 _st=$4 _sg=$5 _m=$6 _b=$7 _r=$8 _mt=$9; shift 9
  { printf '# Step ticket %s: the step %s\n\n## Header\n\n- number: %s\n- kind: step\n- step: %s\n- stage: %s\n- rows: %s\n\n' "$_st" "$_st" "$_n" "$_st" "$_sg" "$_r"
    printf '## The step\n\n> step %s | the step %s | modules: %s | builds-on: %s\n>\n> | Module | Owns | Dependents |\n> |---|---|---|\n> %s\n\n## Rows\n\n' "$_st" "$_st" "$_m" "$_b" "$_mt"
    for _x in $_r; do printf '> %s | a promise of %s\n- %s marks: none\n' "$_x" "$_x" "$_x"; done
    printf '\n## Requirements\n\n> REQ-%s | a requirement of %s\n' "$_n" "$_st"; for _l in "$@"; do printf '%s\n' "$_l"; done; } > "$T/tb"
  wp_issue "$_n" "$_s" "vid:ticket,vid:dev-$_h" dev-bot "Step $_st" "$T/tb"; }
wp_build() { WPB=1
  mkdir -p "$T/bin" "$T/gh"; cp "$CHECKS/selftest/fixtures/fake-gh" "$T/bin/gh"; chmod +x "$T/bin/gh"
  cat > "$T/bin/git" <<E
#!/bin/sh
printf '%s\\n' "\$*" >> "$T/gitlog"
case "\$*" in *'cat-file --batch') while IFS= read -r l; do echo "batch show \$l" >> "$T/gitlog"; echo "\$l"; done | "$WP_GIT" "\$@"; exit ;; esac
exec "$WP_GIT" "\$@"
E
  chmod +x "$T/bin/git"
  PATH="$T/bin:$PATH"; FAKEGH=$T/gh; export PATH FAKEGH; echo owner/code > "$T/gh/repo"; echo "$T/code.git" > "$T/gh/remote"
  "$WP_GIT" init -q --bare "$T/code.git"; "$WP_GIT" -C "$T/code.git" symbolic-ref HEAD refs/heads/main; "$WP_GIT" init -q "$T/dev"
  "$WP_GIT" -C "$T/dev" remote add origin "$T/code.git"; "$WP_GIT" -C "$T/dev" checkout -q -b main; mkdir -p "$T/dev/spec" "$T/dev/src"
  printf '# Toy — DECISIONS\n\n## Log\n\n%s\n%s\n%s\n%s\n' \
    '- **D-001** a list holds at most 500 items | why: A-001 | enforced: ROW-3 | applies-to: ROW-3' \
    '- **D-002** lists are shown newest first | why: no hint was given, so the common order | enforced: convention | applies-to: lists | origin: proposal' \
    '- **D-003** every page is served at one address | why: A-002 | enforced: convention | scope: project' \
    "- **D-004** serve pages from one process | why: the skeleton's one start | enforced: ticket 3 | applies-to: core | origin: dev-side" > "$T/dev/spec/DECISIONS.md"
  printf 'difference | DIF-1 | mail sender | a local file | the real mail service\n' > "$T/dev/spec/TEST-DIFFERENCES.md"
  printf 'the code of the toy, which the watch never reads\n' > "$T/dev/src/app.txt"
  "$WP_GIT" -C "$T/dev" add -A; wpc 2026-11-01T09:00:00Z -m 'the toy and its export'
  # S0.1, the skeleton: #3, merged #4 (one commit, its Decisions line, Role: BU)
  "$WP_GIT" -C "$T/dev" checkout -q -b s0-1; wpc 2026-11-11T09:00:00Z -m 'the skeleton' -m "Decisions: serve pages from one process | why: the skeleton's one start
Role: BU"; H4=$("$WP_GIT" -C "$T/dev" rev-parse HEAD); "$WP_GIT" -C "$T/dev" push -q origin s0-1 2>/dev/null
  "$WP_GIT" -C "$T/dev" checkout -q main; wpg 2026-11-12T09:00:00Z merge -q --no-ff s0-1 -m 'Merge #4'; M4=$("$WP_GIT" -C "$T/dev" rev-parse HEAD)
  # S1.0: #6, merged #7
  "$WP_GIT" -C "$T/dev" checkout -q -b s1-0; wpc 2026-11-13T09:00:00Z -m 'reading a list' -m 'Decisions: none
Role: BU'; H7=$("$WP_GIT" -C "$T/dev" rev-parse HEAD); "$WP_GIT" -C "$T/dev" push -q origin s1-0 2>/dev/null
  "$WP_GIT" -C "$T/dev" checkout -q main; wpg 2026-11-14T09:00:00Z merge -q --no-ff s1-0 -m 'Merge #7'; M7=$("$WP_GIT" -C "$T/dev" rev-parse HEAD)
  "$WP_GIT" -C "$T/dev" push -q origin main 2>/dev/null
  # S1.1: #10, open #11: the test author's commit, then two heads; the first head's Decisions line is dropped by the second
  "$WP_GIT" -C "$T/dev" checkout -q -b s1-1; wpc 2026-11-15T08:00:00Z -m 'the tests of S1.1' -m 'Decisions: none
Role: TA'; TA11=$("$WP_GIT" -C "$T/dev" rev-parse HEAD)
  wpc 2026-11-15T09:00:00Z -m 'lists in a file' -m 'Decisions: keep lists in one file | why: simpler
Role: BU'; C1=$("$WP_GIT" -C "$T/dev" rev-parse HEAD)
  wpc 2026-11-16T09:00:00Z -m 'lists in a table' -m 'Decisions: keep lists in one table | why: one query per page
Decisions: retry a failed save once
Role: BU'; C2=$("$WP_GIT" -C "$T/dev" rev-parse HEAD); "$WP_GIT" -C "$T/dev" push -q origin s1-1 2>/dev/null
  # S1.2: #12, open #13: three heads, each not yet
  "$WP_GIT" -C "$T/dev" checkout -q main; "$WP_GIT" -C "$T/dev" checkout -q -b s1-2
  wpc 2026-11-15T09:00:00Z -m 'share, first' -m 'Decisions: none
Role: BU'; D1=$("$WP_GIT" -C "$T/dev" rev-parse HEAD)
  wpc 2026-11-16T09:00:00Z -m 'share, second' -m 'Decisions: none
Role: FX'; D2=$("$WP_GIT" -C "$T/dev" rev-parse HEAD)
  wpc 2026-11-17T09:00:00Z -m 'share, third' -m 'Decisions: none
Role: FX'; D3=$("$WP_GIT" -C "$T/dev" rev-parse HEAD); "$WP_GIT" -C "$T/dev" push -q origin s1-2 2>/dev/null
  "$WP_GIT" -C "$T/dev" checkout -q main
  C1S=$(printf '%s' "$C1" | cut -c1-12); C2S=$(printf '%s' "$C2" | cut -c1-12); H4S=$(printf '%s' "$H4" | cut -c1-12); D1S=$(printf '%s' "$D1" | cut -c1-12)
  # the registry and the board
  wp_issue 1 OPEN vid:registry vid-bot 'ViD registry' "$(wp_body 'vid: registry' 'labels-prefix: vid:' 'devagent-form: 1' \
    'devagent: s | token: s | engineer: ana-eng | stage | time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit: 500' \
    'devagent: t | token: t | engineer: ben-eng | time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit: 500')"
  wp_issue 2 OPEN vid:watch vid-bot 'ViD watch board' "$(wp_body 'vid: watch board' 'labels-prefix: vid:' 'mode: auto' 'as-of: 2026-11-28T05:00:00Z' \
    'spec: owner/code spec' 'watcher: ana-eng | devagent: s | modules: lists | project: yes' 'watcher: ben-eng | devagent: t | modules: share' \
    'team-lead: lead-eng' 'run: ViD publishes each step as a ticket, two DevAgents build them, and ViD accepts each head' \
    'counts: stage 1 of 0-2 | stages closed 1 of 3 | steps closed 2 of 5 | tickets 4 (2 open) | merged 2 | rows accepted 4 | waiting 1 | devagents s t' \
    'now: S1.1 on #10, its head asked' 'now: S1.2 on #12, building' 'next: S1.3 once S1.1 merges' \
    'stage: 0 | the skeleton | closed | 6 | one step; staging walked' 'stage: 1 | lists | building | 1 | four steps; two merged' \
    'step: S0.1 | stage 0 | the skeleton | modules: core | builds-on: - | wave 1 | closed | #3 | #4' \
    'step: S1.0 | stage 1 | read a list | modules: lists | builds-on: S0.1 | wave 1 | merged | #6 | #7' \
    'step: S1.1 | stage 1 | make a list | modules: lists | builds-on: S1.0 | wave 2 | asking | #10 | #11' \
    'step: S1.2 | stage 1 | share a list | modules: share | builds-on: S1.1 | wave 3 | building | #12 | #13' \
    'step: S1.3 | stage 1 | sort a list | modules: lists | builds-on: S1.1 | wave 3 | after | #- | #-' \
    'question: Q1 | May a list be empty? | an empty list is kept' 'question: Q2 | How long may a title be? | waiting' \
    'done: 2026-11-12T09:00:00Z | S0.1 merged' 'done: 2026-11-14T09:00:00Z | S1.0 merged')"
  # the tickets
  wp_ticket 3 CLOSED s S0.1 '0, the skeleton' core - ROW-1 '| core | the pages | lists share |'
  wp_ticket 6 CLOSED s S1.0 '1, lists' lists S0.1 ROW-2 '| lists | the lists | share |'
  wp_ticket 10 OPEN s S1.1 '1, lists' lists S1.0 'ROW-3 ROW-4' '| lists | the lists | share |' '' 'The answers they cite:' '' '> A-001 | a list holds at most 500 items' '' \
    '## Decisions' '' '> - **D-001** a list holds at most 500 items | why: A-001 | enforced: ROW-3 | applies-to: ROW-3' \
    '> - **D-002** lists are shown newest first | why: no hint was given, so the common order | enforced: convention | applies-to: lists | origin: proposal'
  wp_ticket 12 OPEN t S1.2 '1, lists' share S1.1 ROW-5 '| share | sharing a list | - |'
  wp_comment 3 dev-bot 2026-11-11T08:00:00Z 'vid: claimed s'; wp_comment 6 dev-bot 2026-11-13T08:00:00Z 'vid: claimed s'
  wp_comment 10 dev-bot 2026-11-15T07:00:00Z 'vid: claimed s'
  wp_comment 10 dev-bot 2026-11-15T10:00:00Z 'Question: S1.1 — how many lists may a person keep?
TA asked; default: no limit, the work goes on with none'
  wp_comment 10 dev-bot 2026-11-15T11:00:00Z 'Question: S1.1 — may two lists share a title?
BU asked; default: yes'
  wp_comment 10 vid-bot 2026-11-16T08:00:00Z 'RM: Question: S1.1 — may two lists share a title?
Yes: titles may repeat.'
  wp_comment 10 dev-bot 2026-11-17T08:00:00Z 'vid: notes not saved s — a record over 1 MB was left out: tickets/10.txt'
  wp_comment 12 dev-bot 2026-11-15T07:00:00Z 'vid: claimed t'
  # the pull requests
  wp_pr 4 s0-1 MERGED "$(wp_body 'ticket: #3' '' 'Decisions:' "- serve pages from one process | why: the skeleton's one start")" "$M4"
  wp_comment 4 vid-bot 2026-11-12T08:00:00Z "vid: decision $H4
ticket: accepted
ROW-1 accepted"
  wp_pr 7 s1-0 MERGED "$(wp_body 'ticket: #6' '' 'Decisions: none')" "$M7"
  wp_comment 7 vid-bot 2026-11-14T08:00:00Z "vid: decision $H7
ticket: accepted
ROW-2 accepted"
  wp_pr 11 s1-1 OPEN "$(wp_body 'ticket: #10' '' 'Decisions:' '- keep lists in one table | why: one query per page' '- retry a failed save once')"
  wp_comment 11 dev-bot 2026-11-16T10:00:00Z "vid: decide $C2"
  wp_comment 11 vid-bot 2026-11-16T12:00:00Z "vid: decision $C2
ticket: accepted
ROW-3 accepted
ROW-4 known limit"
  wp_pr 13 s1-2 OPEN "$(wp_body 'ticket: #12' '' 'Decisions: none')"
  for _h in "$D1 2026-11-15T12:00:00Z" "$D2 2026-11-16T12:00:00Z" "$D3 2026-11-17T12:00:00Z"; do set -- $_h
    wp_comment 13 vid-bot "$2" "vid: decision $1
ticket: not yet
ROW-5 failing, a product failure — its test failed"; done
  wp_issue 9 CLOSED vid:deploy vid-bot 'Staging okay' "$(wp_body 'okay: staging' "commit: $M7")"
  # the logs of two logins
  wp_issue 20 OPEN vid:watch ben-eng 'watch log ben-eng stage 1' "$(wp_body 'vid: watch log ben-eng stage 1')"
  wp_comment 20 ben-eng 2026-11-18T10:00:00Z 'checked: si ROW-1@#4 doubt — the local mail file may hide a bounce'
  wp_issue 22 OPEN vid:watch ana-eng 'watch log ana-eng stage 1' "$(wp_body 'vid: watch log ana-eng stage 1')"
  wp_comment 22 ana-eng 2026-11-18T11:00:00Z "checked: D-001 fine — the limit is the spec's own"
  echo 22 > "$T/gh/next"
  # the reports, each on its branch vid-results/<id>
  wp_report "pr-4-$H4S-1" results.txt "by: TM
commit: $H4
engines: shell
environments: 1
stand-in: mail sender — a local file — the real mail service"
  wp_report red-10-1 results.txt "by: TM
commit: $TA11
rows: ROW-3 ROW-4"
  wp_report "pr-11-$C1S-1" results.txt "by: TM
commit: $C1"
  wp_report "pr-11-$C2S-1" results.txt "by: TM
commit: $C2"
  wp_report "grade-pr-11-$C1S-1" grade.txt "by: GR
commit: $C1
ROW-3 kept — the list is made
ROW-4 breached product — a list of 500 items takes 9 seconds
finding: bug high — a list title over 200 characters is cut with no word to the user — the list page — make a list with a long title
finding: bug low — a list title over 200 characters is cut with no word to the user. — the list page — paste a long title"
  wp_report "sort-pr-11-$C1S-1" sorted.txt "by: SR
commit: $C1
ROW-4 prove it real — the delay shows only with real data — ROW-4 breached product — a list of 500 items takes 9 seconds"
  wp_report "grade-pr-13-$D1S-1" grade.txt "by: GR
commit: $D1
ROW-5 breached product — a shared list opens for anyone
finding: bug medium — a list title over 200 characters is cut with no word to the user — the share page — share a list with a long title
finding: rule — a shared list never shows its owner's address"
  wp_report deploy-9-1 report.txt "by: DP
commit: $M7
outcome: passed
decision: keep staging up between deploys | why: the walk needs it"
  wp_report deploy-9-1 staging.txt "staging: http://localhost:8080
seam: ROW-1 stand-in — no mail account on staging
differs: none
seed: synthetic"
  # DevAgent s's notes, with a record ViD never reads (the plain ticket) and a file of code under checkout/
  "$WP_GIT" -C "$T/dev" checkout -q --orphan vid-dev/notes-s; "$WP_GIT" -C "$T/dev" rm -rqf --cached . > /dev/null 2>&1 || true
  ( cd "$T/dev" && rm -rf spec src && mkdir -p tickets checkout && printf 'TA\t10\tclaude-opus-5-5\t600\t40\nBU\t10\tclaude-opus-5-5\t1320\t80\nBU\t6\tclaude-opus-5-5\t900\t60\ttime-limit\n' > agents.txt
    printf 'ROW-4 — a list of 500 items is slow\n' > known-limits.txt; printf 'pass 1: claim 10\n' > dm-report.txt; printf 'the plain ticket\n' > tickets/10-plain.md
    printf 'claimed\nenvironment: the toy stack up\ntests first: %s\nred run: red-10-1\nbuilder: %s\ntests untouched: yes\nworkaround: the mail sender writes a file\n' "$TA11" "$C2" > tickets/10.txt
    printf 'the code\n' > checkout/app.txt; "$WP_GIT" add -A )
  wpc 2026-11-18T12:00:00Z -m 'dev notes'; "$WP_GIT" -C "$T/dev" push -q origin vid-dev/notes-s 2>/dev/null; "$WP_GIT" -C "$T/dev" checkout -q -f main
  wp_note ana-eng s; WP_C1=$C1 WP_C2=$C2 WP_D1=$D1 WP_D3=$D3 WP_H4=$H4 WP_TA11=$TA11; export WP_C1 WP_C2 WP_D1 WP_D3 WP_H4 WP_TA11; : > "$T/gitlog"; : > "$T/gh/log"; }
