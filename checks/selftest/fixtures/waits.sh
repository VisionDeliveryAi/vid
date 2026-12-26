# Purpose: selftest fixture — GitHub auto's round with tickets that are owed an update, for step-waits-update and next-stops-to-decide (WAITS-SPEC,
# part 2). On GitHub manual's toy switched to auto (fixtures/ask-pull.sh), each ticket on record as the ticket writer logs one (ac_true), so what is owed is
# worked out by `writer.sh due` itself: wt_owe makes a ticket's record older than the spec, as a landing does. Scripted is the posting alone, in a copy of the
# scripts in $T/chk: its `github.sh tw-act <kind> <n>` puts that record right again and writes `<kind> <n>` in $T/acted, or refuses it while <n> stands in
# $T/refuse, and first runs $T/hook-<n>, once; its `writer.sh gate` says $T/gate while that stands; the spec's export, the plan's sync and a new ticket do
# nothing. The rest is real: the read, what is owed, the asks, the decisions, the records and their save.
# wt_project: the toy. The first ticket, #$AC_N, is of a step whose rows went to another, so a `withdraw` is owed. wt_ticket <name> [<n>]: a published ticket (a new
#   one, or <n>) and its pull request; its number N_<name>, the pull request P_<name>, its head H_<name>, twelve characters of it h_<name>.
# wt_owe amend|note <n>…: owed now. wt_paid: nothing of that is owed. rd <verb> …: round.sh, its words in $T/out, its exit in RC.
# wt_rule <pull request>: an answer of the owner's about it, so its decided head is decided again. dl <pull request>: how many decisions it has on record
# Env: CHECKS, T.
. "$CHECKS/selftest/fixtures/ask-pull.sh"
D=.vid/decide
wt_project() { ac_project "$T/p" && ac_own S03 ROW-001 ROW-012 && ac_plan || return 1; mkdir "$T/chk"; cp -R "$CHECKS/." "$T/chk/"; mv "$T/chk/github.sh" "$T/chk/github-real.sh"; mv "$T/chk/writer.sh" "$T/chk/writer-real.sh"; : > "$T/acted"; : > "$T/refuse"
  cat > "$T/chk/writer.sh" <<G
#!/bin/sh
case \${1:-} in gate) [ ! -f "$T/gate" ] || { cat "$T/gate"; exit 1; } ;; *) exec sh "$T/chk/writer-real.sh" "\$@" ;; esac
G
  cat > "$T/chk/github.sh" <<G
#!/bin/sh
case \$1 in spec-export|tw-handovers) exit 0 ;; tw-sync) echo 'ViD github: open tickets '; exit 0 ;; tw-publish) echo 'not tested here' ; exit 3 ;;
  tw-act) shift; [ ! -f "$T/hook-\$2" ] || { mv "$T/hook-\$2" "$T/hook"; sh "$T/hook"; }
    ! grep -qx "\$2" "$T/refuse" || { echo 'the ticket holds a word the check refuses' >&2; exit 4; }
    if [ "\$1" = withdraw ]; then echo "withdrawn \$2 at=2026-11-20T09:00:00Z" >> .vid/tw/log; else sh "$T/paid" "\$2"; fi; echo "\$1 \$2" >> "$T/acted"; echo "ViD github: amended ticket #\$2"; exit 0 ;; esac
exec sh "$T/chk/github-real.sh" "\$@"
G
  cat > "$T/paid" <<'G'
#!/bin/sh
awk -v n="${1:-}" '/^sent .* hash=older / && (n == "" || $3 == "ticket=" n) { next } $1 == "published" && (n == "" || $2 == n) { sub(/ qhash=older-/, " qhash=") } { print }' .vid/tw/log > .vid/tw/log.n && cat .vid/tw/log.n > .vid/tw/log; rm -f .vid/tw/log.n
G
  printf 'setup-answered key=github-mode value="auto" words="auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup; printf 'engines alpha | stand-in: results reader\n' >> .vid/tw/handed; }
wt_ticket() { _n=${2:-}; if [ -z "$_n" ]; then _n=$(gh_issue "Ticket $1"); { mn_ticket "$_n" S03 step ROW-001 ROW-012; printf '\n## Engines\n\n- primary: alpha\n\n## Faulted rows\n\nnone\n'; } > ".vid/tw/out/issue-$_n.md"
    printf 'published %s kind=step step=S03 rows=ROW-001,ROW-012 at=2026-11-18T09:00:00Z\n' "$_n" >> .vid/tw/log; ac_true "$_n" || return 1; fi
  ap_pull "$1" "$(printf 'ticket: #%s\n\nDecisions: none' "$_n")"; eval "N_$1=$_n; P_$1=$AP_P; H_$1=$AP_H; h_$1=$AP_h"; }
wt_owe() { _k=$1; shift; for _n in "$@"; do case $_k in amend) echo "sent ROW-012 ticket=$_n hash=older at=2026-11-19T09:00:00Z" >> .vid/tw/log ;;
    note) awk -v n="$_n" '$1 == "published" && $2 == n { sub(/ qhash=/, " qhash=older-") } { print }' .vid/tw/log > "$T/tl"; cat "$T/tl" > .vid/tw/log ;; esac; done; }
wt_paid() { sh "$T/paid"; }
wt_rule() { mkdir -p $D/queue; printf '2026-11-12T00:00:00Z\tquestion:%s:%s\t-\tthe answer\towner\tanswered\n' "$1" "$(date +%s)$$" >> $D/queue/answers; }
rd() { RC=0; sh "$T/chk/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
dl() { [ -f $D/log ] || { echo 0; return 0; }; awk -F'\t' -v p="$1" '$2 == p' $D/log | wc -l | tr -d ' '; }
