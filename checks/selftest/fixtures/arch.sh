# Purpose: selftest fixture — the toys of a question on the architecture (ADR-1b), one a GitHub mode. Sourced by the arch-* cases once $T0, their
# scratch folder, is made (Env: CHECKS, T0, and fail, their own). ar_toy auto|manual: the toy of that mode in $T0/<mode>, entered, T its folder: the
# writer's toy with its skeleton round done (tw-toy.sh), or the switched toy with S01's ticket taken over (manual.sh), where a stage is open, so the
# gate is on; DECISIONS.md holding its lines; CK, the scripts under test, $CHECKS unless a case made a copy. MODE, the mode; TK, the ticket merged.
#   ar_merge <p> <line>…    pull request <p> of ticket TK merged with those decisions, its line in .vid/decide/merges
#   ar_rec                  decisions.sh record: $T/out, RC
#   ar q|a|d <args…>        queue.sh, architecture.sh, decisions.sh: $T/out, RC
#   ar_move <from> <to>     the module table's line: the saved searches leave module <from> for <to> in ARCHITECTURE.md's tree copy
#   ar_seam                 the mail provider's seam row changed in INVENTORY.md's tree copy: one test is reset
#   ar_ask <ids> [<args…>]  ask decision over the tree's change, a review that found nothing
#   ar_clean                fails unless the spec files are as HEAD holds them; ar_drafts, how many drafts were ever made
#   ar_copy <name>          $T0/ck, a copy of the scripts, CK set to it, its <name> moved to <name>.real: the case writes a stand-in that dies
#   has <words>, hasno <words>: $T/out holds that text, or not
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/tw-toy.sh"
TAB=$(printf '\t'); CK=$CHECKS; VID_LAND_QUIET=1; export VID_LAND_QUIET; PATH0=$PATH
ar_toy() { MODE=$1; T=$T0/$1; mkdir -p "$T"; PATH=$PATH0; CK=$CHECKS; cd "$T"
  if [ "$1" = auto ]; then tw_toy "$T/toy" && tw_skel || fail "$1: the toy could not be made: $(tail -n 3 "$T/sk" 2> /dev/null)"; TK=$TW_N
    mkdir -p .vid/tell; printf 'taken 1 at=2026-12-01T09:00:00Z\n' >> .vid/tell/log   # its DevAgent reads ViD's messages, so a task goes out
  else mn_project "$T/toy"; TK=$(gh_issue 'Skeleton'); mn_ticket "$TK" S01 skeleton ROW-003 ROW-004 > "$T/t1"; gh_writing "$TK" "$T/t1" body 2; printf '%s S01\n' "$TK" > "$T/register"
    mn_switch --applied "$AP" --words 'yes, ratify'; [ "$MN_RC" = 0 ] || { cat "$T/mo" >&2; fail "$1: the switch exited $MN_RC"; }
    printf 'stage name=replan state=start session=call records=29 at=%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/metrics-events; tw_hand 'engines chromium firefox'; fi
  git config user.email vid@selftest; git config user.name vid; printf 'none\n' > "$T/rv"; mkdir -p .vid/decide/queue
  [ -f DECISIONS.md ] || { printf '# DECISIONS\n\n- **D-001** one font everywhere | why: brand | enforced: convention | scope: project\n' > DECISIONS.md; git add DECISIONS.md; git commit -qm 'the decisions'; git rev-parse HEAD > .vid/tw/applied; }
  sh "$CK/plan.sh" gate > "$T/out" 2>&1 || fail "$1: the gate is off"; gh_wclear; }
ar_merge() { _p=$1; shift; mkdir -p "$T/gh/prs/$_p/comments"; { printf 'ticket: #%s\n\nDecisions:\n' "$TK"; for _l; do printf -- '- %s\n' "$_l"; done; } > "$T/gh/prs/$_p/body"
  echo MERGED > "$T/gh/prs/$_p/state"; echo "t-$_p" > "$T/gh/prs/$_p/head"; echo false > "$T/gh/prs/$_p/draft"
  printf '%s\t%s\t%s\t%s\n' "$_p" "$TK" 0123456789abcdef0123456789abcdef01234567 fedcba9876543210fedcba9876543210fedcba98 >> .vid/decide/merges; }
ar_rec() { RC=0; sh "$CK/decisions.sh" record > "$T/out" 2>&1 || RC=$?; }
ar() { case $1 in q) _s=queue ;; a) _s=architecture ;; d) _s=decisions ;; esac; shift; RC=0; sh "$CK/$_s.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
ar_move() { awk -F'|' -v OFS='|' -v a="$1" -v b="$2" 'function tr(s) { gsub(/^ +| +$/, "", s); return s } /^\|/ && tr($2) == a { $4 = " none " } /^\|/ && tr($2) == b { $4 = " saved searches " } { print }' ARCHITECTURE.md > "$T/am"; ! cmp -s "$T/am" ARCHITECTURE.md || fail "$MODE: the module table did not change"; cat "$T/am" > ARCHITECTURE.md; }
ar_seam() { sed 's/^\(seam | SEAM-001 | [^|]*\) |/\1, through the mail module |/' INVENTORY.md > "$T/am"; ! cmp -s "$T/am" INVENTORY.md || fail "$MODE: no seam row changed"; cat "$T/am" > INVENTORY.md; }
ar_ask() { _i=$1; shift; ar q ask decision 'The team moved the saved searches to the mail module. The architecture says the digest owns them.' --for "$_i" --review "$T/rv" "$@"; }
ar_clean() { [ -z "$(git status --porcelain -- PRD.md INVENTORY.md ARCHITECTURE.md DECISIONS.md BASELINE.md PLAN.md)" ] || fail "$MODE: $1 left the tree changed: $(git status --porcelain | head -n 3)"; }
ar_drafts() { ls .vid/decide/drafts 2> /dev/null | grep -cE '^[0-9]+$' || true; }
ar_copy() { rm -rf "$T0/ck"; mkdir -p "$T0/ck"; for _f in "$CHECKS"/*; do case $_f in */selftest) ;; *) cp -R "$_f" "$T0/ck/" ;; esac; done; CK=$T0/ck; mv "$CK/$1" "$CK/$1.real"; }
has() { grep -qF -- "$1" "$T/out" || fail "$MODE: ${2:-no line}: $1"; }; hasno() { ! grep -qF -- "$1" "$T/out" || fail "$MODE: ${2:-a line it must not hold}: $1"; }
# ar_deploy <stage> <okay> <decision line>…: a passed staging deploy's report, read already, holding those decision: lines
ar_deploy() { _g=$1; _o=$2; shift 2; _r=deploy-$_o-1; rm -rf "$T/rep"; mkdir -p "$T/rep/$_r" ".vid/decide/stage/$_g/1/d1"; { printf 'by: DP\noutcome: passed\n'; for _l; do printf 'decision: %s\n' "$_l"; done; } > "$T/rep/$_r/report.txt"
  [ -f .vid/code/HEAD ] || { rm -rf .vid/code; git init -q --bare .vid/code; }; git init -q "$T/rep"; git -C "$T/rep" add -A; g -C "$T/rep" commit -qm "$_r"; git -C "$T/rep" push -q -f "$PWD/.vid/code" "HEAD:refs/heads/vid-results/$_r"
  printf 'issue\t%s\ncommit\tx\n' "$_o" > ".vid/decide/stage/$_g/1/d1/ask"; printf 'd1\tpassed\t1\n' > ".vid/decide/stage/$_g/1/d1/read"; }
# ar_doc: the modules HEAD's ARCHITECTURE.md gives the saved searches to
ar_doc() { git show HEAD:ARCHITECTURE.md | awk -F'|' '$4 ~ /saved searches/ { gsub(/[` ]/, "", $2); print $2 }' | paste -sd ' ' -; }
