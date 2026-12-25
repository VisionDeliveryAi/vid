#!/bin/sh
# Purpose: selftest case — the newest merge in one git command (CALL-COST-DESIGN K12, §8.2 "The newest merge", §3.3 C4; call-cost part 8).
# On the closes toy (fixtures/closes.sh, stage 1's four tickets merged, no ask yet) and branching histories pushed to the code repository,
# a stage's candidate (close.sh ask --stage 1, its commit file) and a step close's commit (close.sh ask S02, its ask's commit line, S02's
# step ticket and three fix tickets) are the same commit as the pairwise rule they replace gives over the same list (worked out here, a
# merge-base --is-ancestor a pair): one merge holding the others (a merge commit of a branch, listed first); two branches never merged
# (none holds the other: the last listed; at a step close the newest by date of the step's own); commit dates out of order (the descendant's committer date years older); a merge missing from
# .vid/code (the last listed; at a step close that merge, not seen yet, so the newest); duplicates; a single merge. A PATH shim counts the git merge-base starts: for a list of distinct merges one,
# --independent, where the pairwise rule ran M(M-1) (the step close: one in all; the stage: one --independent, and its --is-ancestor starts
# at most one a ticket, the full run's rows' own), none for the stage's single merge. Env: CHECKS.
# selftest-reads: the files checks/selftest/fixtures/closes.sh — the toy and its helpers
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
. "$CHECKS/selftest/fixtures/closes.sh"
fail() { echo "close-merge-order: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
CL_NOASK=1 cl_toy
# the histories, in the developer's clone: cm <branch> <date> <message>, a commit on the branch, its id in $CM
cm() { ( cd "$T/dev" && git checkout -q "$1" && GIT_COMMITTER_DATE="$2" GIT_AUTHOR_DATE="$2" git -c user.name=a -c user.email=a@b commit -q --allow-empty -m "$3" ) && CM=$(git -C "$T/dev" rev-parse HEAD); }
H0=$(git -C "$T/dev" rev-parse main)
for b in side bx by bq bz; do git -C "$T/dev" branch -q "$b" "$H0"; done
cm main 2026-11-20T10:00:00Z p1; P1=$CM; git -C "$T/dev" branch -q -f side "$P1"; cm side 2026-11-20T11:00:00Z s1; S1=$CM
cm main 2026-11-20T12:00:00Z p2; P2=$CM
( cd "$T/dev" && git checkout -q main && GIT_COMMITTER_DATE=2026-11-20T13:00:00Z GIT_AUTHOR_DATE=2026-11-20T13:00:00Z git -c user.name=a -c user.email=a@b merge -q --no-ff -m mg side ); MG=$(git -C "$T/dev" rev-parse HEAD)
cm bx 2026-11-21T10:00:00Z x; X1=$CM; cm by 2026-11-21T11:00:00Z y; Y1=$CM
cm bq 2030-01-01T00:00:00Z q0; Q0=$CM; cm bq 2001-01-01T00:00:00Z q1; Q1=$CM   # the descendant's date years before its parent's
cm bz 2026-11-22T10:00:00Z z; Z1=$CM   # never pushed: not in .vid/code
( cd "$T/dev" && git checkout -q main && git push -q origin main side bx by bq ) || fail 'the histories were not pushed'
fetch; for c in "$P1" "$S1" "$P2" "$MG" "$X1" "$Y1" "$Q0" "$Q1"; do git --git-dir=.vid/code cat-file -e "$c^{commit}" 2>/dev/null || fail "$c is not in .vid/code"; done
! git --git-dir=.vid/code cat-file -e "$Z1^{commit}" 2>/dev/null || fail 'the missing merge is in .vid/code'
# the pairwise rule, as close-candidate.sh and close-step.sh ran it, over a list
pair() { last=''; for c in $1; do a=1; for o in $1; do [ "$o" = "$c" ] || git --git-dir=.vid/code merge-base --is-ancestor "$o" "$c" 2>/dev/null || a=''; done; [ -z "$a" ] || last=$c; done
  [ -n "$last" ] || last=$(printf '%s\n' $1 | tail -n 1); echo "$last"; }
# the shim: every git merge-base start logged
mkdir -p "$T/shim"; RG=$(command -v git); printf '#!/bin/sh\ncase " $* " in *" merge-base "*) printf "%%s\\n" "$*" >> "%s" ;; esac\nexec "%s" "$@"\n' "$T/mb" "$RG" > "$T/shim/git"; chmod +x "$T/shim/git"
cx() { : > "$T/mb"; RC=0; PATH="$T/shim:$PATH" sh "$CS" "$@" > "$T/out" 2>&1 || RC=$?; }
cp .vid/tw/handed "$T/h0"; cp .vid/decide/merges "$T/m0"
# the stage: tickets 2 to 5's merges set in this order (the merges kept, in order: the list newest_merge reads)
stage() { want=$1; shift; awk -F'\t' -v OFS='\t' -v L="$*" 'BEGIN { n = split(L, c, " ") } { i++; $3 = c[i]; $4 = c[i]; print }' "$T/m0" > .vid/decide/merges
  rm -rf .vid/decide/stage/1; cat "$T/h0" > .vid/tw/handed; ref=$(pair "$*"); [ "$ref" = "$want" ] || fail "the pairwise rule gives $ref, not $want, over: $*"
  cx ask --stage 1; [ "$RC" = 0 ] || fail "the stage ask failed ($RC) over: $*"; got=$(cat .vid/decide/stage/1/1/commit)
  [ "$got" = "$ref" ] || fail "the candidate is $got, the pairwise rule's $ref, over: $*"
  d=$(printf '%s\n' "$@" | sort -u | wc -l | tr -d ' '); i=$(grep -c -- '--independent' "$T/mb" || true)
  pm=$(awk -v L=" $* " '$0 ~ /--is-ancestor/ { n = split($0, w, " "); a = w[n - 1]; b = w[n]; if (index(L, " " a " ") && index(L, " " b " ")) k++ } END { print k + 0 }' "$T/mb")
  if [ "$d" -gt 1 ]; then [ "$i" = 1 ] || fail "the candidate took $i merge-base --independent starts, not 1, over: $*"; else [ "$i" = 0 ] || fail "a single merge started git merge-base --independent"; fi
  a=$(grep -c -- '--is-ancestor' "$T/mb" || true); [ "$a" -le 4 ] || fail "the stage ask started git merge-base --is-ancestor $a times, over one a ticket (4), over: $*"
  echo "stage: $d distinct of $# merges, --independent $i, --is-ancestor $(grep -c -- '--is-ancestor' "$T/mb" || true) (between merges, the C3 rows' own: $pm)"; }
stage "$MG" "$MG" "$P1" "$S1" "$P2"      # one merge holds the others, listed first
stage "$Y1" "$X1" "$Y1" "$X1" "$Y1"      # two branches never merged: the last listed
stage "$Q1" "$Q1" "$Q0" "$Q0" "$Q0"      # dates out of order: the descendant
stage "$P1" "$MG" "$Z1" "$P2" "$P1"      # a merge missing from .vid/code: the last listed
stage "$MG" "$P2" "$MG" "$P1" "$MG"      # duplicates around the holder
stage "$P1" "$P1" "$P1" "$P1" "$P1"      # a single merge: no git merge-base
# the step close: S02's step ticket (#3) and three fix tickets, their merges in the list close.sh ask reads (tix's order, kept here)
cp "$T/m0" .vid/decide/merges; cp .vid/tw/log "$T/l0"; for n in 6 7 8; do case $n in 6) fr=ROW-006 ;; 7) fr=ROW-002 ;; 8) fr=ROW-003 ;; esac; tk "$n" fix S02 "$fr" ''; tw_close "$n"; echo "$((n + 20))" >> .vid/decide/merged-prs; printf '%s\t%s\t%s\t%s\n' "$((n + 20))" "$n" "$H0" "$H0" >> .vid/decide/merges; done
cp .vid/decide/merges "$T/m1"; cp .vid/tw/handed "$T/h1"
order=$(awk -v s="step=S02" '$1 == "published" { k = ""; f = 0; for (i = 3; i <= NF; i++) { if ($i == s) f = 1; if ($i ~ /^kind=/) k = substr($i, 6) } if (f) K[$2] = k } $1 == "withdrawn" { delete K[$2] } END { for (n in K) print n, K[n] }' .vid/tw/log | cut -d' ' -f1 | paste -sd ' ' -)
[ "$(echo $order | wc -w | tr -d ' ')" = 4 ] || fail "S02 does not hold four tickets: $order"
# step <want> <m1> <m2> <m3> <m4>: the merges of the list in tix's order, m1 the first; the step ticket (#3) takes <want> (any: m4; the newest by date is
# asked) in its place, and each fix ticket holds a row of its own (an earlier step's), so S02's ROW-001 is asked; a close with no
# row to run asks nothing (no commit kept).
# The merges of the other steps' tickets that hold the rows it asks are in the list too (docs/specs/STEP-TESTS-SPEC.md, R8), older and held by these: one start at most, always one
step() { want=$1; w3=$want; [ "$want" != any ] || w3=$5; i=1; : > "$T/ms"; for n in $order; do eval "m=\${$((i + 1))}"; [ "$n" != 3 ] || m=$w3; printf '%s\t%s\n' "$n" "$m" >> "$T/ms"; i=$((i + 1)); done
  awk -F'\t' -v OFS='\t' -v MS="$T/ms" 'BEGIN { while ((getline l < MS) > 0) { split(l, f, "\t"); M[f[1]] = f[2] } } ($2 in M) { $3 = $4 = M[$2] } { print }' "$T/m1" > .vid/decide/merges
  L=$(cut -f2 "$T/ms" | paste -sd ' ' -)
  rm -rf .vid/decide/close/S02; cat "$T/h1" > .vid/tw/handed; ref=$(pair "$L"); case $want in any) case " $L " in *" $Z1 "*) ref=$Z1 ;; *) ref=$(git --git-dir=.vid/code rev-list --no-walk $L | head -n 1) ;; esac ;; *) [ "$ref" = "$want" ] || fail "the pairwise rule gives $ref, not $want, over: $L" ;; esac
  cx ask S02; [ "$RC" = 0 ] || fail "the step close's ask failed ($RC) over: $L"; got=$(sed -n 's/^commit\t//p' .vid/decide/close/S02/1/ask)
  [ "$got" = "$ref" ] || fail "the step close's commit is $got, not $ref, over: $L"
  d=$(printf '%s\n' $L | sort -u | wc -l | tr -d ' '); m=$(grep -c . "$T/mb" || true); w=1
  [ "$m" = "$w" ] || fail "the step close started git merge-base $m times, not $w, over: $L ($(cat "$T/mb" | tr '\n' ';'))"
  echo "step: $d distinct of 4 merges, git merge-base $m (the pairwise rule's M(M-1): $((d * (d - 1))))"; }
step "$MG" "$P1" "$MG" "$S1" "$P2"       # one holds the others
step any "$X1" "$Y1" "$X1" "$Y1"         # two branches never merged: the newest
step any "$Y1" "$X1" "$Y1" "$X1"         # and in the other order
step "$Q1" "$Q0" "$Q1" "$Q0" "$Q0"       # dates out of order
step any "$Z1" "$MG" "$Z1" "$P1"         # a merge missing from .vid/code: that one
step any "$P1" "$Z1" "$Z1" "$MG"         # and listed before another
step "$P2" "$P2" "$P2" "$P2" "$P2"       # a single merge
echo 'close-merge-order: ok'
