#!/bin/sh
# Purpose: selftest fixture — the call-cost design's counters and its project generator (CALL-COST-DESIGN §3.2, §10.1, §10.2).
# Sourced (Env: CHECKS, T). Brings form.sh (with tw-toy.sh, planner-toy.sh, tickets.sh).
#
# The counters. cc_shims <dir> makes a folder of shims, one per counted program, each adding one line to $CC_LOG and then
# running the real one; cc_run puts it first on PATH. The units (§3.2), counted by cc_run over one command:
#   G  GitHub calls: each fake gh call (a line of $FAKEGH/log) and each git ls-remote, fetch, push or clone (the state and spec
#      repositories are git remotes)
#   W  writes: the lines of $FAKEGH/writes (each gh call that writes, each ref pushed to a repository the fake serves)
#   X  ViD script starts: each `sh <…>/checks/<name>.sh`
#   N  process starts of the counted programs (the shell, git, awk, sed, grep, cat, sort, tr, cut, head, tail, wc, the hashers…)
#   D  derivations of the spec model: each start of prd.sh with --effective, of stages.sh, of planner.sh, and of
#      writer.sh inputs; and each `model` line lib.sh writes to $VID_COUNT_D when it works a part out (none at the base)
#   H  whole GitHub reads: each github.sh round-read started outside another (a read nested in a read is the same read), a
#      read of named tickets alone (--tickets, or the scoped read part 2 asks by VID_READ_TICKETS, when github.sh's rscope_ok would
#      take it: the call's read there, not older than read.prev, its round part read) not counted
# The fake gh runs with the shims off PATH, so its own work is never counted as ViD's.
#
# cc_run <label> <command…>: runs the command (its output in $T/cc.out, $T/cc.err, its exit in CC_RC) and prints one line,
#   `<label> G=<g> W=<w> X=<x> N=<n> D=<d> H=<h> s=<seconds>`; the line also goes to $CC_TABLE when set
# cc_get <unit> <line>: the count of one unit in a cc_run line
#
# The generator (§10.2). cc_size <k> sets the sizes of scale k (a small project at 1, twice it at 2); cc_gen <dir> builds a
# GitHub manual project of the sizes set, in <dir> (entered), on the fake gh: the planner's toy grown by CC_STEPS steps of
# CC_ROWS rows each over stages 1 to 4 and 40 requirements, the form fixture's manual setup (fm_toy), the first CC_PUB steps
# published, the first CC_CLOSED of them closed on GitHub and accepted outside ViD (round.sh accept --tickets … --outside), CC_SUBS
# sub-issues spread over the published tickets (an open ticket's first two closed, the rest open and assigned), CC_CLAIM
# `vid: claimed` comments, one issue assigned to the owner, then CC_RESTATE rows restated and CC_ADDN rows added after the
# applied commit, the plugin's checks/ brought in by the refresh, as every project carries it, and the call's read made. Every
# issue has a fixed update time, as GitHub's stays when nothing changes.
#   CC_PATH=real publishes each step through the one ticket path, `github.sh tw-hand publish <step> --words`, as the owner's
#   call does: its whole read and its save each time, so its time grows with the square of the tickets.
#   CC_PATH=direct (the default) writes each step through the same writer and post, `github.sh tw-publish <step> --words`
#   after the export and the sync (fm_post's way), with no read or save of its own between publishes; the records are saved
#   once at the end. The fidelity case shows a call prints the same lines on a project built each way.
# Sizes: cc_size 1 → 4 steps of 6 rows, 4 published (1 closed), 5 sub-issues; cc_size 2 → twice each. cc_size big → the
# real project's size (§1): 41 steps, 461 generated rows, 44 published (6 closed), 250 sub-issues, 10 claims.
. "$CHECKS/selftest/fixtures/form.sh"

CC_PROGS='sh git awk sed grep cat sort tr cut head tail wc uniq paste comm join diff cmp find xargs mkdir rm cp mv ls date shasum cksum md5 openssl perl python3 jq'
cc_shims() {
  CC_SHIMS=$1; mkdir -p "$CC_SHIMS"
  for _p in $CC_PROGS; do _r=$(command -v "$_p" 2>/dev/null) || continue; case $_r in /*) ;; *) continue ;; esac
    case $_p in
      sh) printf '#!/bin/sh\n# Purpose: call-cost counter shim for sh: a ViD script start logged with its first arguments\ncase ${1:-} in */checks/*.sh|checks/*.sh) _s=${1##*/}\n  if [ "$_s" = github.sh ] && [ "${2:-}" = round-read ] && [ -z "${CC_RR:-}" ]; then _sc=; if [ -n "${VID_READ_TICKETS:-}" ] && [ -s .vid/round/read ] && [ -z "$(command -p find .vid/round/read.prev -newer .vid/round/read 2>/dev/null)" ] && ! command -p grep -q "^unread\tround\t" .vid/round/read; then _sc=--tickets; fi\n    case " $* $_sc " in *" --tickets "*) ;; *) printf "h\\n" >> "$CC_LOG"; CC_RR=1; export CC_RR ;; esac; fi\n  _k=; if [ "$_s" = planner.sh ] && [ -n "${VIDK_BASE:-}" ] && [ -z "${VIDK_OFF:-}" ] && [ "${3:-}" != --added ] && [ "$(pwd -P)" = "${VIDK_TOP:-}" ]; then case ${2:-} in rows|steps|teams) _k=k ;; esac; fi\n  _m=; [ -z "${VIDM_IN:-}" ] || _m=m\n  printf "x\\t%%s\\t%%s\\t%%s\\t%%s\\t%%s\\t%%s\\n" "$_s" "${2:-}" "${3:-}" "${4:-}" "$_k" "$_m" >> "$CC_LOG" ;; esac\nprintf "n\\tsh\\n" >> "$CC_LOG"\nexec %s "$@"\n' "$_r" ;;
      git) sed "s|@REAL@|$_r|" <<'GITSHIM'
#!/bin/sh
# Purpose: call-cost counter shim for git: a transfer with GitHub logged as a GitHub call, a transfer between local repositories not:
# GitHub is a network address or a repository the fake GitHub serves ($FAKEGH/remote, $FAKEGH/repos/*/remote); a remote's name is
# read through `git remote get-url`, none meaning origin
_R='@REAL@'; _s=; _t=; _C=; _k=; _np=0
for _a in "$@"; do
  if [ -z "$_s" ]; then
    if [ -n "$_k" ]; then [ "$_k" != C ] || _C=$_a; _k=; _np=$((_np + 1)); continue; fi
    case $_a in -C) _k=C ;; -c|--git-dir|--work-tree|--namespace) _k=1 ;; -*) ;; *) _s=$_a; continue ;; esac; _np=$((_np + 1)); continue; fi
  if [ -n "$_k" ]; then _k=; continue; fi
  case $_a in -o|-b|-c|-j|--depth|--branch|--origin|--reference|--upload-pack|--config|--filter|--jobs|--server-option) _k=1 ;; -*) ;; *) _t=$_a; break ;; esac
done
_canon() { if [ -d "$1" ]; then (cd "$1" && pwd -P); else printf '%s\n' "${1%/}"; fi; }
# _url <name> <git's own arguments>: the remote's address, read with the options git was given before its subcommand (-C, -c,
# --git-dir), so a remote set by -c alone is found
_url() { _nm=$1; shift; _i=0; _tt=$#; while [ "$_i" -lt "$_tt" ]; do [ "$_i" -ge "$_np" ] || set -- "$@" "$1"; shift; _i=$((_i + 1)); done
  "$_R" "$@" ls-remote --get-url "$_nm" 2>/dev/null; }
case $_s in ls-remote|fetch|push|clone)
  [ -n "$_t" ] || _t=origin; _u=$_t
  case $_t in *://*|*@*:*|/*|.*) ;; *) _u=$(_url "$_t" "$@") || _u=$_t ;; esac
  _u=${_u#file://}; _g=
  case $_u in https://*|http://*|ssh://*|git://*|*@*:*) _g=1 ;;
    *) case $_u in /*) ;; *) [ -z "$_C" ] || _u=$_C/$_u ;; esac; _u=$(_canon "$_u")
      for _f in "${FAKEGH:-/nonexistent}/remote" "${FAKEGH:-/nonexistent}"/repos/*/remote; do [ -f "$_f" ] || continue; _v=
        IFS= read -r _v < "$_f" || [ -n "$_v" ] || continue; [ "$(_canon "$_v")" != "$_u" ] || { _g=1; break; }; done ;; esac
  [ -z "$_g" ] || printf "g\tgit %s\n" "$_s" >> "$CC_LOG" ;; esac
printf "n\tgit\n" >> "$CC_LOG"
exec "$_R" "$@"
GITSHIM
;;
      *) printf '#!/bin/sh\n# Purpose: call-cost counter shim\nprintf "n\\t%s\\n" >> "$CC_LOG"\nexec %s "$@"\n' "$_p" "$_r" ;;
    esac > "$CC_SHIMS/$_p"; chmod +x "$CC_SHIMS/$_p"; done
  # the fake gh, run with the shims off PATH: its own work is the fake's, not ViD's
  _g=$(command -v gh 2>/dev/null) || _g=''
  if [ -n "$_g" ]; then printf '#!/bin/sh\n# Purpose: call-cost counter shim for the fake gh\nPATH=$CC_PATH0; export PATH\nexec %s "$@"\n' "$_g" > "$CC_SHIMS/gh"; chmod +x "$CC_SHIMS/gh"; fi
}
cc_hz() { perl -MTime::HiRes=time -e 'printf "%.2f", time'; }
cc_get() { printf '%s\n' "$2" | tr ' ' '\n' | sed -n "s/^$1=//p"; }
cc_run() {
  _lb=$1; shift; CC_LOG=$T/cc.log; export CC_LOG; : > "$CC_LOG"; _g0=$(cat "$FAKEGH/log" 2>/dev/null | wc -l); _w0=$(cat "$FAKEGH/writes" 2>/dev/null | wc -l)
  VID_COUNT_D=$T/cc.d; FAKEGH_PAGES=$T/cc.pages; export VID_COUNT_D FAKEGH_PAGES; : > "$VID_COUNT_D"; : > "$FAKEGH_PAGES"
  CC_PATH0=$PATH; export CC_PATH0; _t0=$(cc_hz); CC_RC=0
  if [ -n "${CC_NOCOUNT:-}" ]; then "$@" > "$T/cc.out" 2> "$T/cc.err" || CC_RC=$?; else PATH="$CC_SHIMS:$PATH" "$@" > "$T/cc.out" 2> "$T/cc.err" || CC_RC=$?; fi
  _t1=$(cc_hz); unset CC_RR 2>/dev/null || :
  _g=$(( $(cat "$FAKEGH/log" 2>/dev/null | wc -l) - _g0 + $(grep -c '^g	' "$CC_LOG" || true) + $(awk '{ k += $1 } END { print k + 0 }' "$FAKEGH_PAGES") )); _w=$(( $(cat "$FAKEGH/writes" 2>/dev/null | wc -l) - _w0 ))
  _x=$(grep -c '^x	' "$CC_LOG" || true); _n=$(grep -c '^n	' "$CC_LOG" || true); _h=$(grep -c '^h$' "$CC_LOG" || true)
  # D (§3.2, one part worked out): with the spec model (part 5: lib.sh's mkept) its own lines, and each prd.sh --effective started
  # outside a part it works out (a site that reads no model); before it, each start of a script that works a part out
  if grep -q '^mkept()' "$CHECKS/lib.sh" 2>/dev/null; then _da='$1 == "x" && $7 != "m" && $2 == "prd.sh" && ($3 == "--effective" || $4 == "--effective" || $5 == "--effective") { k++ } END { print k + 0 }'
  else _da='$1 == "x" && (($2 == "prd.sh" && ($3 == "--effective" || $4 == "--effective" || $5 == "--effective")) || $2 == "stages.sh" || ($2 == "planner.sh" && $6 != "k") || ($2 == "writer.sh" && $3 == "inputs")) { k++ } END { print k + 0 }'; fi
  _d=$(( $(awk -F'\t' "$_da" "$CC_LOG") + $(grep -c '^model ' "$VID_COUNT_D" || true) ))
  CC_LINE="$_lb G=$_g W=$_w X=$_x N=$_n D=$_d H=$_h s=$(echo "$_t1 - $_t0" | bc) rc=$CC_RC"
  echo "$CC_LINE"; [ -z "${CC_TABLE:-}" ] || echo "$CC_LINE" >> "$CC_TABLE"; }

# ---- the generator ----
cc_size() { case $1 in
    big) CC_STEPS=41; CC_ROWS=461; CC_PUB=44; CC_CLOSED=6; CC_SUBS=250; CC_CLAIM=10; CC_RESTATE=3; CC_ADDN=2 ;;
    *) CC_STEPS=$((4 * $1)); CC_ROWS=$((24 * $1)); CC_PUB=$((4 * $1)); CC_CLOSED=$1; CC_SUBS=$((5 * $1)); CC_CLAIM=$1; CC_RESTATE=1; CC_ADDN=1 ;; esac
  export CC_STEPS CC_ROWS CC_PUB CC_CLOSED CC_SUBS CC_CLAIM CC_RESTATE CC_ADDN; }
CC_NOUNS='ledger badge calendar export profile archive tag notice report filter folder reminder summary bookmark comment draft'
CC_VERBS='shows keeps sorts counts lists marks saves names dates groups'
CC_MODS='ledger badges calendar exporter profiles archive tags notices'
cc_word() { echo $1 | awk -v i="$2" '{ print $((i % NF) + 1) }'; }
# cc_extend: in the toy's folder, the spec grown (40 requirements over four features, stages 3 and 4, eight modules, CC_ROWS rows
# in CC_STEPS steps S06…, a chain from S02, each step's stage by its place in the chain), its plan block holding the new steps
cc_extend() {
  i=101; : > "$T/cc-reqs"; while [ $i -le 140 ]; do
    if [ $i -le 115 ]; then f=FEAT-01; elif [ $i -le 125 ]; then f=FEAT-02; elif [ $i -le 133 ]; then f=FEAT-04; else f=FEAT-05; fi
    n=$(cc_word "$CC_NOUNS" $i); v=$(cc_word "$CC_VERBS" $i)
    printf 'REQ-%s | functional | T2 | The %s page %s each saved %s of a subscriber in the order chosen. | fail-if: a saved %s is missing from the %s page, or shown out of the chosen order | serves: subscribers find their own %ss again | authority: authoritative | source: thesis | phase: pilot | feature: %s\n' "$i" "$n" "$v" "$n" "$n" "$n" "$n" "$f" >> "$T/cc-reqs"
    i=$((i + 1)); done
  awk -v R="$T/cc-reqs" '/^FEAT-03 \|/ { print; print "FEAT-04 | G1 | the shared archive"; print "FEAT-05 | G2 | the reminders and summaries"; next }
    /^INV-002 \|/ && !d { print; while ((getline l < R) > 0) print l; d = 1; next } { print }' PRD.md > "$T/cc-x" && cat "$T/cc-x" > PRD.md
  awk '/^STAGE-2 \|/ { print; print "STAGE-3 | The shared archive | features: FEAT-04"; print "STAGE-4 | Reminders and summaries | features: FEAT-05"; next } { print }' STAGES.md > "$T/cc-x" && cat "$T/cc-x" > STAGES.md
  printf '\n## Stage 3 — The shared archive\n\n- **Outcome:** a subscriber keeps and shares an archive of past digests.\n- **In:** the archive.\n- **Out:** nothing else waits.\n- **What proves it done:** the archive rows.\n\n## Stage 4 — Reminders and summaries\n\n- **Outcome:** a subscriber gets reminders and a weekly summary.\n- **In:** reminders and summaries.\n- **Out:** nothing else waits.\n- **What proves it done:** the reminder rows.\n' >> STAGES.md
  for m in $CC_MODS; do printf '| %s | the %s | %s | %s | none |\n' "$m" "$m" "$m" "$m" >> ARCHITECTURE.md; done
  NS=$CC_STEPS; BASE=$((CC_ROWS / NS)); EXTRA=$((CC_ROWS % NS)); : > "$T/cc-rows"; : > "$T/cc-steps"; : > "$T/cc-needs"; r=21; j0=0
  while [ $j0 -lt "$NS" ]; do s=$((j0 + 6)); k=$BASE; [ "$j0" -ge "$EXTRA" ] || k=$((BASE + 1)); st=$((1 + j0 * 4 / NS))
    case $st in 1) lo=101; hi=115 ;; 2) lo=116; hi=125 ;; 3) lo=126; hi=133 ;; *) lo=134; hi=140 ;; esac
    sid=$(printf 'S%02d' $s); rows=''; j=0
    while [ $j -lt $k ]; do id=$(printf 'ROW-%03d' $r); q=$((lo + (r % (hi - lo + 1)))); n=$(cc_word "$CC_NOUNS" $r); v=$(cc_word "$CC_VERBS" $((r / 3))); n2=$(cc_word "$CC_NOUNS" $((r * 7)))
      printf '%s | behavior | REQ-%s | subscriber | n/a | The %s list %s every %s a subscriber saved, with its %s beside it. Fails if a saved %s is missing from the list or its %s is wrong. | REQ-%s | owed: spec-only — first stage | origin: REQ-%s\n' "$id" "$q" "$n" "$v" "$n" "$n2" "$n" "$n2" "$q" "$q" >> "$T/cc-rows"
      rows="$rows $id"; r=$((r + 1)); j=$((j + 1)); done
    if [ $s = 6 ]; then b=S02; else b=$(printf 'S%02d' $((s - 1))); fi; m1=$(cc_word "$CC_MODS" $s); m2=$(cc_word "$CC_MODS" $((s + 3)))
    printf 'step %s | name: the %s and %s step %s | modules: %s %s | builds-on: %s | rows:%s | lane: devagent\n' "$sid" "$m1" "$m2" "$s" "$m1" "$m2" "$b" "$rows" >> "$T/cc-steps"
    printf 'needs%s | -\n' "$rows" >> "$T/cc-needs"; j0=$((j0 + 1)); done
  awk -v N="$T/cc-rows" '/^ROW-020 \|/ { print; while ((getline l < N) > 0) print l; next } { print }' INVENTORY.md > "$T/cc-x" && cat "$T/cc-x" > INVENTORY.md
  awk -v S="$T/cc-steps" -v N="$T/cc-needs" '/^step S05 / { print; while ((getline l < S) > 0) print l; next }
    /^needs ROW-017 / { print; while ((getline l < N) > 0) print l; next } { print }' .vid/RUN-STATE.md > "$T/cc-x" && cat "$T/cc-x" > .vid/RUN-STATE.md
}
# the planner toy's pt_toy, its plan's record held back until the spec is grown (a scratch copy of planner-toy.sh with it renamed)
sed 's/^pt_toy() {/cc_pt_toy0() {/' "$CHECKS/selftest/fixtures/planner-toy.sh" > "$T/cc-pto.sh"; . "$T/cc-pto.sh"
CC_DEFER=''
pt_record() { [ -n "$CC_DEFER" ] && return 0; sh "$CHECKS/plan.sh" change create 'the first plan' --trigger initial --expect 'the skeleton ticket goes first' > "$T/cc-rec" 2>&1 || { cat "$T/cc-rec" >&2; return 1; }; }
pt_placed() { [ -n "$CC_DEFER" ] && return 0; mkdir -p "$1"; printf 'placed round=1 listed=%s right=%s stands=0 partly=0 refuted=0 unjudged=0 at=2026-11-03T09:00:00Z\n' "${CC_LISTED:-33}" "${CC_LISTED:-33}" > "$1/result"; }
pt_toy() { [ -n "${CC_STEPS:-}" ] || { cc_pt_toy0 "$1"; return; }; CC_DEFER=1; cc_pt_toy0 "$1"; CC_DEFER=''; cc_extend; CC_LISTED=$(grep -c '^ROW-\|^rule \|^hostility \|^seam \|^difference ' INVENTORY.md); pt_placed .vid/plan/placement; pt_record || return 1; }
cc_ph() { [ -z "${CC_TRACE:-}" ] || echo "$(date +%T) $*" >> "$CC_TRACE"; }
cc_fail() { echo "call-cost generator: $*" >&2; [ ! -f "$T/cc-o" ] || tail -n 20 "$T/cc-o" >&2; return 1; }
cc_gen() {
  : "${CC_STEPS:?cc_size first}"; unset VID_CALLER 2>/dev/null || :
  CLAUDE_CODE_SESSION_ID=${CLAUDE_CODE_SESSION_ID:-call-cost}; export CLAUDE_CODE_SESSION_ID
  cc_ph start; fm_toy "$1" > "$T/cc-o" 2>&1 || { cc_fail 'the toy could not be made'; return 1; }; cc_ph toy
  printf 'unverified-rows=1000\n' > .vid/budget   # rule A holds no admission, as the real project's held none
  sh "$CHECKS/plan.sh" change other 'the budget raised to 1000 unverified rows' --trigger initial --expect 'the same steps' > "$T/cc-o" 2>&1 || { cc_fail 'the budget change was refused'; return 1; }
  tw_ratify 'Yes, publish it' || { cc_fail 'the ratification failed'; return 1; }
  : > "$T/cc-reg"; s=1
  while [ $s -le "$CC_PUB" ]; do sid=$(printf 'S%02d' $s); RC=0
    if [ "${CC_PATH:-direct}" = real ]; then sh "$CHECKS/github.sh" tw-hand publish "$sid" --words "Yes, publish $sid" > "$T/cc-o" 2>&1 || RC=$?
    else { sh "$CHECKS/github.sh" spec-export && sh "$CHECKS/github.sh" tw-sync && sh "$CHECKS/github.sh" tw-publish "$sid" --words "Yes, publish $sid"; } > "$T/cc-o" 2>&1 || RC=$?; fi
    n=$(sed -n 's/^ViD github: [a-z]* ticket #\([0-9]*\).*/\1/p' "$T/cc-o" | tail -n 1)
    [ "$RC" = 0 ] && [ -n "$n" ] || { cc_fail "the publish of $sid exited $RC"; return 1; }
    echo "$n $sid" >> "$T/cc-reg"; cc_ph "published $sid"; [ $s -gt "$CC_CLOSED" ] || tw_close "$n"; s=$((s + 1)); done
  if [ "${CC_PATH:-direct}" != real ]; then { sh "$CHECKS/github.sh" lock-take "$CLAUDE_CODE_SESSION_ID" && sh "$CHECKS/github.sh" state-save && sh "$CHECKS/github.sh" lock-free; } > "$T/cc-o" 2>&1 || { cc_fail 'the records could not be saved'; return 1; }; fi
  cc_ph saved
  CL=$(awk -v c="$CC_CLOSED" 'NR <= c { printf "%s ", $1 }' "$T/cc-reg")
  if [ -n "$CL" ]; then
    sh "$CHECKS/github.sh" lock-take "$CLAUDE_CODE_SESSION_ID" > "$T/cc-o" 2>&1 || { cc_fail 'no lock for the acceptances'; return 1; }
    sh "$CHECKS/round.sh" accept --tickets "$CL" --outside 'Accepted, the team showed each one working' > "$T/cc-o" 2>&1 || { cc_fail 'the acceptances were refused'; return 1; }
    ! grep -q '^refused' "$T/cc-o" || { cc_fail 'an acceptance was refused'; return 1; }
    sh "$CHECKS/github.sh" lock-free > /dev/null 2>&1 || :
    awk -v c="$CC_CLOSED" 'NR <= c { print $2 }' "$T/cc-reg" | while read -r sid; do tw_hand "closed $sid"; done; fi
  cc_ph accepted
  OPEN=$(awk -v c="$CC_CLOSED" 'NR > c { print $1 }' "$T/cc-reg"); ALL=$(cut -d' ' -f1 "$T/cc-reg"); NP=$(echo $ALL | wc -w | tr -d ' '); k=0
  while [ $k -lt "$CC_SUBS" ]; do p=$(echo $ALL | awk -v i="$k" '{ print $((i % NF) + 1) }'); _w=$(cc_word "$CC_NOUNS" $k)
    c=$(gh_issue "Piece $((k / NP + 1)) of #$p: the $_w part"); gh_sub "$p" "$c"
    if printf '%s\n' "$OPEN" | grep -qxF "$p"; then if [ $((k / NP)) -lt 2 ]; then gh_attr "$c" state CLOSED; else gh_attr "$c" assignees dev-one; fi
    else gh_attr "$c" state CLOSED; fi; k=$((k + 1)); done
  k=0; for n in $OPEN; do [ $k -lt "$CC_CLAIM" ] || break; d=$FAKEGH/issues/$n/comments; mkdir -p "$d" "$FAKEGH/issues/$n/cat"
    j=$(( $(ls "$d" | grep -c . || true) + 1 )); printf 'vid: claimed by the team\n\nWe start on it now.\n' > "$d/$j"; printf '2026-11-20T09:00:00Z\n' > "$FAKEGH/issues/$n/cat/$j"; k=$((k + 1)); done
  q=$(gh_issue 'Question: which order for the archive list?'); gh_attr "$q" assignees toy
  for _i in "$FAKEGH"/issues/*; do [ -f "$_i/updated" ] || echo 2026-12-01T00:00:00Z > "$_i/updated"; done; gh_wclear
  for n in $(echo $OPEN | tr ' ' '\n' | head -n "$CC_RESTATE"); do sid=$(awk -v n="$n" '$1 == n { print $2 }' "$T/cc-reg")
    r=$(sh "$CHECKS/plan.sh" parse 2>/dev/null | awk -F'\t' -v s="$sid" '$1 == "row" && $3 == s && $2 ~ /^ROW-/ { print $2; exit }'); [ -n "$r" ] || continue
    awk -v r="$r" 'index($0, r " ") == 1 { sub(/ Fails if /, " It holds across a restart. Fails if ") } { print }' INVENTORY.md > "$T/cc-x" && cat "$T/cc-x" > INVENTORY.md; done
  last=$(grep -o '^ROW-[0-9]*' INVENTORY.md | sort | tail -n 1 | cut -c5-); a=0
  while [ $a -lt "$CC_ADDN" ]; do last=$(printf '%03d' $(( $(echo "$last" | sed 's/^0*//') + 1 ))); id="ROW-$last"; q=$(printf 'REQ-1%02d' $((a + 1)))
    l="$id | behavior | $q | subscriber | n/a | The ledger list keeps a subscriber's order after a sign-out. Fails if the order is lost after a sign-out. | $q | owed: spec-only — first stage | origin: $q"
    prev=$(grep -o '^ROW-[0-9]*' INVENTORY.md | sort | tail -n 1); awk -v p="$prev" -v l="$l" '{ print } index($0, p " ") == 1 { print l }' INVENTORY.md > "$T/cc-x" && cat "$T/cc-x" > INVENTORY.md; a=$((a + 1)); done
  git add INVENTORY.md; g commit -qm 'the spec: rows restated and added after the tickets were written' || { cc_fail 'the spec change could not be committed'; return 1; }
  sh "$CHECKS/refresh.sh" --yes > "$T/cc-o" 2>&1 || { cc_fail "the project's checks/ could not be brought to the plugin's"; return 1; }   # a project carries checks/, as a real one does
  cc_ph "subs and spec"
  sh "$CHECKS/next.sh" read > "$T/cc-o" 2>&1 || { cc_fail 'the read failed'; return 1; }
}

# ---- the operations (§3.4), as the vid-next skill runs them ----
# cc_call <label> [<move>…]: one /vid next call, each part counted on its own line `<label>:<part> …` and the call's sum as
# `<label> …` (seconds summed): the mode, the connect's start, own work's switch, the read, the lines, the show (next-move.sh call,
# with the moves given), the sort's scripted parts (queue.sh open, and sorted --line; the sorting itself is the model's), the connect's end. The call's lines in $T/cc-call/<part>.out
cc_call() {
  _cl=$1; shift; rm -rf "$T/cc-call"; mkdir -p "$T/cc-call"; : > "$T/cc-sum"
  _cp() { _pp=$1; shift; cc_run "$_cl:$_pp" "$@" > /dev/null; cp "$T/cc.out" "$T/cc-call/$_pp.out"; cp "$T/cc.err" "$T/cc-call/$_pp.err"; echo "$CC_LINE" >> "$T/cc-sum"; echo "$CC_LINE"; }
  _cp mode sh "$CHECKS/devagent-start.sh" mode
  _cp connect-start sh "$CHECKS/connect.sh" start
  _cp own-work sh "$CHECKS/next.sh" own-work
  _cp read sh "$CHECKS/round.sh" read
  _cp lines sh "$CHECKS/next.sh" triggers --short
  _cp show sh "$CHECKS/next-move.sh" call "$@"
  _cp sort-open sh "$CHECKS/queue.sh" open
  _cp sort-line sh "$CHECKS/queue.sh" sorted --line
  _cp connect-end sh "$CHECKS/connect.sh" end
  CC_LINE=$(awk -v l="$_cl" '{ for (i = 2; i <= NF; i++) { split($i, a, "="); if (a[1] == "rc") { if (a[2] != 0) s["rc"] = a[2]; else if (!("rc" in s)) s["rc"] = 0 } else s[a[1]] += a[2]; if (!(a[1] in o)) { o[a[1]] = ++k; n[k] = a[1] } } }
    END { printf "%s", l; for (i = 1; i <= k; i++) printf " %s=%s", n[i], (n[i] == "s" ? sprintf("%.2f", s[n[i]]) : s[n[i]]); print "" }' "$T/cc-sum")
  echo "$CC_LINE"; [ -z "${CC_TABLE:-}" ] || echo "$CC_LINE" >> "$CC_TABLE"; }
# cc_own <label>: ViD's own work in GitHub manual (step 2 of the skill), with nothing owed: round.sh step, counted, in a call after the call's
# read, own work on in the owner's words; a call whose step is not counted goes before it, for what own work finds the first time. Stage 0,
# whose steps the generator closed, is owed its ask until a later stage's candidate covers it: one is put on record first. A step that prints
# more than its progress and `idle` owed something, and fails. The last operation of a project, whose records it changes; its lines: $T/cc.out
cc_own() { _ol=$1; tw_hand 'candidate 1'; sh "$CHECKS/next-move.sh" call own-work on 'Yes, do your own work' > "$T/cc-o" 2>&1 && [ "$(sh "$CHECKS/next.sh" own-work)" = on ] || { cc_fail 'own work could not be turned on'; return 1; }
  for _ow in first counted; do { sh "$CHECKS/connect.sh" start && sh "$CHECKS/round.sh" read; } > "$T/cc-o" 2>&1 || { cc_fail "own work's $_ow call could not be read"; return 1; }
    if [ $_ow = first ]; then sh "$CHECKS/round.sh" step > "$T/cc-o" 2>&1 || { cc_fail "own work's first step failed"; return 1; }; else cc_run "$_ol" sh "$CHECKS/round.sh" step
      ! grep -vE '^(progress: .*|idle)$' "$T/cc.out" >&2 || { cc_fail 'own work owed something (the lines above)'; return 1; }; fi
    sh "$CHECKS/connect.sh" end > "$T/cc-o" 2>&1 || { cc_fail "own work's $_ow call could not be ended"; return 1; }; done }
# cc_tn <step>: the ticket number of a published step
cc_tn() { awk -v s="$1" '$2 == s { print $1 }' "$T/cc-reg"; }
# cc_amend <from> <to>: a recorded plan change moving the first ROW row of step <from> into step <to> (both published, open, of one
# stage), so the writer owes both tickets an amendment
cc_amend() { _r=$(sh "$CHECKS/plan.sh" parse 2>/dev/null | awk -F'\t' -v s="$1" '$1 == "row" && $3 == s && $2 ~ /^ROW-/ { print $2; exit }')
  sed -e "s/^\(step $1 .*rows:.*\) $_r /\1 /" -e "s/^\(step $2 .*rows:\) /\1 $_r /" .vid/RUN-STATE.md > "$T/cc-x" && cat "$T/cc-x" > .vid/RUN-STATE.md
  sh "$CHECKS/plan.sh" change rows "$2 takes $_r" --trigger owner-answer --evidence "ticket:$(cc_tn "$2")" --expect 'the ticket changes its tests' > "$T/cc-o" 2>&1 || { cc_fail "the plan change moving $_r was refused"; return 1; }; }
# cc_drop2 <n>: the team takes the last two ROW tests off ticket n's body on GitHub; their ids in CC_DROP
cc_drop2() { _b=$FAKEGH/issues/$1/body
  CC_DROP=$(awk '/^## Tests/ { t = 1; next } /^## / { t = 0 } t && /^ROW-/ { print }' "$_b" | head -n 1 | tr ',' '\n' | tr -d ' ' | grep '^ROW-' | tail -n 2 | tr '\n' ' ')
  for _d in $CC_DROP; do sed "s/, $_d\$//; s/, $_d,/,/" "$_b" > "$_b.x" && mv "$_b.x" "$_b"; done; date -u '+%Y-%m-%dT%H:%M:%SZ' > "$FAKEGH/issues/$1/updated"; }   # READ-DELTA: dated when changed, as GitHub dates it

# ---- GitHub auto (§8.2): the round on the writer's toy grown, as round-large-quick grows it ----
# cc_ga <k>: the toy of closes.sh (stage 1's four tickets merged) grown by 10k steps S100… of 20 rows each over stages 1 to 3 (a
# chain from S04; STAGE-3 holds REQ-006, REQ-010 and REQ-011, their rows moved out of S04 into S06), the plan ratified; the first
# 5k new steps' tickets merged (real commits), each row accepted or (every third) owed, every seventh failing, and 230k landed
# lines over their rows; the results fetched and the round read made. cc_ga 10 is AC-4's project: 2,000 rows, 50 merged, 2,300
# landed. Needs closes.sh's and results-reports.sh's helpers (sourced here) and a fail function.
cc_ga() {
  . "$CHECKS/selftest/fixtures/results-reports.sh"; . "$CHECKS/selftest/fixtures/closes.sh"
  _ns=$((10 * $1)); _nr=$((_ns * 20)); _nm=$((5 * $1)); _nl=$((230 * $1)); CL_NOASK=1 cl_toy
  awk -v n="$_nr" '{ print } /^rule \| RULE-005 / { for (i = 1000; i < 1000 + n; i++) print "ROW-" i " | behavior | REQ-001 | anonymous | n/a | Synthetic row " i ". Fails if it does not hold. | REQ-001 | owed: spec-only — first stage | origin: REQ-001" }' INVENTORY.md > "$T/g" && cat "$T/g" > INVENTORY.md
  awk -v ns="$_ns" '{ print } /^STAGE-2 \|/ { print "STAGE-3 | More digest | features: -"; print "split: REQ-006 REQ-010 REQ-011 -> STAGE-3" }
    /^row: ROW-004 -> STAGE-0$/ { for (s = 0; s < ns; s++) for (j = 0; j < 20; j++) print "row: ROW-" (1000 + s * 20 + j) " -> STAGE-" (1 + int(s * 3 / ns)) }' STAGES.md > "$T/g" && cat "$T/g" > STAGES.md
  awk -v ns="$_ns" '/^step S04 / { print "step S04 | name: limits, backups, failures and the data move | modules: digest ingest | builds-on: S02 S03 | rows: ROW-009 DIF-001 RULE-004 | lane: devagent"; next }
    /^step S05 / { print; print "step S06 | name: the later limits | modules: digest | builds-on: S04 | rows: ROW-002 ROW-011 ROW-018 HOS-003 | lane: devagent"
      for (s = 0; s < ns; s++) { r = ""; for (j = 0; j < 20; j++) r = r " ROW-" (1000 + s * 20 + j); print "step S" (100 + s) " | name: synthetic " s " | modules: digest | builds-on: " (s ? "S" (99 + s) : "S04") " | rows:" r " | lane: devagent" } next }
    /^needs ROW-002 ROW-009 / { print "needs ROW-009 DIF-001 RULE-004 | -"; print "needs ROW-002 ROW-011 ROW-018 HOS-003 | -"; next }
    /^needs ROW-017 \| -$/ { print; for (s = 0; s < ns; s++) { r = ""; for (j = 0; j < 20; j++) r = r " ROW-" (1000 + s * 20 + j); print "needs" r " | -" } next } { print }' .vid/RUN-STATE.md > "$T/g" && cat "$T/g" > .vid/RUN-STATE.md
  g add -A && g commit -qm 'the large toy' && pt_record && tw_ratify 'Yes, publish it' || { cc_fail 'the large plan was not ratified'; return 1; }
  n=$(( $(ls "$T/gh/issues" | sort -n | tail -n 1) + 1 ))
  sh "$CHECKS/plan.sh" parse 2>/dev/null | awk -F'\t' '$1 == "row" && $3 ~ /^S1[0-9][0-9]$/ { R[$3] = R[$3] (R[$3] == "" ? "" : ",") $2 } $1 == "step" && $2 ~ /^S1[0-9][0-9]$/ { O[++k] = $2 } END { for (i = 1; i <= k; i++) print O[i], R[O[i]] }' | head -n "$_nm" > "$T/st"
  while read -r s rows; do printf 'published %s kind=step step=%s rows=%s at=2026-11-09T10:00:00Z\n' "$n" "$s" "$rows" >> .vid/tw/log
    gh issue create -R $R --title "t$n" --body b --label ticket > /dev/null; tw_close "$n"
    _mc=$(cd "$T/dev" && g commit -q --allow-empty -m "m$n" && git rev-parse HEAD); printf '%s\t%s\t%s\t%s\n' "$((n + 1000))" "$n" "$_mc" "$_mc" >> .vid/decide/merges; echo "$((n + 1000))" >> .vid/decide/merged-prs
    i=0; for r in $(echo "$rows" | tr , ' '); do i=$((i + 1)); if [ $((i % 3)) = 0 ]; then echo "row $r owed | stand-in: the self-test"; else echo "row $r accepted | stand-in: the self-test"; fi; done >> .vid/tw/handed
    echo "closed $s | stand-in: the self-test" >> .vid/tw/handed; n=$((n + 1)); done < "$T/st"
  cut -d' ' -f2 "$T/st" | tr , '\n' > "$T/lr"
  awk -v m="$_nl" 'NR == FNR { R[NR] = $1; n = NR; next } END { for (i = 0; i < m; i++) printf "%s %012x 2026-11-%02dT10:00:00Z\n", R[1 + i % n], i, 10 + i % 18 }' "$T/lr" /dev/null > .vid/decide/landed
  awk 'NR % 7 == 0' "$T/lr" | while read -r r; do echo "row $r failing | stand-in: the self-test"; done >> .vid/tw/handed
  # the decisions of every merge on record, as decisions.sh record leaves them: the fake GitHub has none of these pull requests, and a step
  # would ask for each one's description again, every time; and GitHub auto the recorded mode, so each save makes and posts ViD's console
  awk -F'\t' '{ print "decisions-recorded pr=" $1 " n=none at=2026-11-09T10:00:00Z" }' .vid/decide/merges >> .vid/metrics-events
  printf 'setup-answered key=github-mode value="auto" words="DevAgent works them" at=2026-11-03T10:00:00Z\n' >> .vid/plan/setup
  # and ViD's one offer of automated mode made and answered long since (AUTO-START R9): a step makes it once a project, so it is no part of what a step costs
  mkdir -p .vid/decide/queue; printf '1\t2026-11-03T10:00:00Z\tnothing\tMay I run in automated mode?\tauto\n' > .vid/decide/queue/own; printf '2026-11-03T10:05:00Z\town:1\tno\task me\towner\tanswered\n' > .vid/decide/queue/answers
  ( cd "$T/dev" && git push -q origin main ) || { cc_fail 'the merges were not pushed'; return 1; }; sh "$GS" tw-sync > /dev/null 2>&1; fetch
  for _i in "$FAKEGH"/issues/*; do [ -f "$_i/updated" ] || echo 2026-12-01T00:00:00Z > "$_i/updated"; done
  sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/cc-o" 2>&1 || { cc_fail 'no lock'; return 1; }; }
# cc_round <label>: GitHub auto's round operations, each counted: close.sh owed and why, round.sh step, one idle wait tick (round.sh wait with
# a wait of 0 seconds: exactly one read, whatever the clock), round.sh next, round.sh next again right after it, and ViD's console alone
# (next-page.sh console), as each save of the round makes it. The wait's line is one tick and the wait's own start and end: the console made
# once as it starts and the lock renewed once as it ends (a script start and the one write), however many ticks a wait of nine minutes has
# (the stage's ask, close.sh ask --stage, needs a project whose stage is due: part 8 adds it)
cc_round() { _cl=$1
  cc_run "$_cl:close-owed" sh "$CHECKS/close.sh" owed; cc_run "$_cl:close-why" sh "$CHECKS/close.sh" why
  cc_run "$_cl:step" sh "$CHECKS/round.sh" step
  VID_WAIT_TICK=1 VID_WAIT_MAX=0 cc_run "$_cl:wait-tick" sh "$CHECKS/round.sh" wait
  cc_run "$_cl:next" sh "$CHECKS/round.sh" next; cc_run "$_cl:next-again" sh "$CHECKS/round.sh" next; cc_run "$_cl:console" sh "$CHECKS/next-page.sh" console; }

# ---- the budget court (§10.3) ----
# The budgets file: `<operation> <unit> <at size 1> <slope>` a line (# comments): the count at size 1 at most <at size 1>, and the
# count at size 2 less the count at size 1 at most <slope>; a slope of 0 says constant: the two sizes' counts equal.
# cc_court <budgets> <counts at size 1> <counts at size 2>: one line `over <operation> <unit>: <why>` for each budget not kept (a
# count over it, a constant that differs, a slope passed, an operation missing from a size's counts, or failed: its rc not 0), and
# a last line `budgets: <k> kept, <m> over`; exit 1 when any is over
cc_court() { awk -v C1="$2" -v C2="$3" 'function rd(f, s,   l, a, i, b, n) { while ((getline l < f) > 0) { n = split(l, a, " "); for (i = 2; i <= n; i++) { split(a[i], b, "="); V[s, a[1], b[1]] = b[2] } O[s, a[1]] = 1 } }
    BEGIN { rd(C1, 1); rd(C2, 2) }
    /^#/ || NF < 4 { next }
    { op = $1; u = $2; k++
      if (!((1, op) in O) || !((2, op) in O)) { print "over " op " " u ": the operation is missing from a size'"'"'s counts"; bad++; next }
      if (V[1, op, "rc"] != 0 || V[2, op, "rc"] != 0) { if (!(op in RC)) { print "over " op " " u ": it failed (rc " V[1, op, "rc"] " at size 1, " V[2, op, "rc"] " at size 2)"; RC[op] = 1 } bad++; next }
      a = V[1, op, u] + 0; b = V[2, op, u] + 0; d = b - a
      if (a > $3 + 0) { print "over " op " " u ": " a " at size 1, over its budget " $3; bad++; next }
      if ($4 + 0 == 0 && d != 0) { print "over " op " " u ": constant by its budget, but " a " at size 1 and " b " at size 2"; bad++; next }
      if (d > $4 + 0) { print "over " op " " u ": grew by " d " from size 1 to size 2, over its slope " $4; bad++; next } }
    END { print "budgets: " (k - bad) " kept, " bad + 0 " over"; exit bad > 0 }' "$1"; }
# cc_budgets <counts at size 1> <counts at size 2>: budget lines from counts, for the units G W X N D H: each count at size 1 and
# each growth rounded up to the next ten (0 stays 0: constant; a count that falls at size 2 gets 10), N given 5 in 100 more
# first, its count moving a little with timing (never constant)
cc_budgets() { awk 'function up(v) { return v <= 0 ? 0 : int((v + 9) / 10) * 10 }
    NR == FNR { for (i = 2; i <= NF; i++) { split($i, b, "="); A[$1, b[1]] = b[2] } O[++k] = $1; next }
    { for (i = 2; i <= NF; i++) { split($i, b, "="); B[$1, b[1]] = b[2] } }
    END { n = split("G W X N D H", U, " "); for (j = 1; j <= k; j++) for (i = 1; i <= n; i++) { a = A[O[j], U[i]] + 0; d = B[O[j], U[i]] - a
        if (U[i] == "N") { d = (d < 0 ? 0 : d) + a * 0.05 + 1; a = a * 1.05 } else if (d < 0) d = 1
        printf "%s %s %d %d\n", O[j], U[i], up(a), up(d) } }' "$1" "$2"; }
