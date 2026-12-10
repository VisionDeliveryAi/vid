#!/bin/sh
# Purpose: selftest case — a test ViD's own review asked for and the team did not add is said at the next decision, on GitHub manual's
# toy and the fake gh (fixtures/accept.sh), the scene of manual-review-requests.sh: the review's sort asks `ROW-001 test it` and the
# decision at commit A posts `request ROW-001 — …`, with no `request not met` line at its own decision. The evidence at A names each case
# of each row, `case TAB <row> TAB <name>`, one line a distinct name, a name with a comma whole. A later decision says
# `request not met — ROW-001: no test was added since <A12> (<words>)` when every case naming ROW-001 there was there at A (B: the same
# cases), and its word is as without it (accepted); no such line when a case naming ROW-001 was added (C), when one was removed and
# another added, the same count (D), or when the case `ROW-001-a,ROW-001-b` was replaced by `ROW-001-a` and `ROW-001-b` (E); never for a
# requested row the ticket does not hold (ROW-099). A decision owed again at the request's own commit posts nothing and decides the same.
# Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0
. "$CHECKS/selftest/fixtures/accept.sh"
fail() { echo "request-not-met: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
WORDS='add a test that a second digest is refused'
for s in B C D E; do
  cd "$T0"; T=$T0/$s; mkdir "$T"; ac_project "$T/p" || fail "$s: the toy could not be made"
  A=$AC_C; a12=$(printf %s "$A" | cut -c1-12)
  ac_report "unit-a" 'A. Person' "$A" 'u.xml=ROW-001-one=pass ROW-001-a,ROW-001-b=pass ROW-012=pass'; ac_ask "$A"
  ac_grade "$A" 'ROW-001 breached test — it checks nothing' 'ROW-012 kept — seen'; ac_sort "$A" "ROW-001 test it — $WORDS" 'ROW-099 test it — a row the ticket no longer holds'
  ac_round accept "$AC_N"; grep -qx "decided #$AC_N $a12 ticket: not yet" "$T/out" || fail "$s: the request did not hold the decision at A"
  EA=".vid/results/step-$AC_N-$a12.txt"
  grep -qxF "case	ROW-001	ROW-001-one" "$EA" && grep -qxF "case	ROW-001	ROW-001-a,ROW-001-b" "$EA" && grep -qxF "case	ROW-012	ROW-012" "$EA" \
    && [ "$(grep -c "^case	ROW-001	" "$EA")" = 2 ] || fail "$s: the evidence at A does not name each case of each row, one line a name"
  ! grep -q '^request not met' ".vid/decide/step-$AC_N-$a12.txt" || fail "$s: the request's own decision says it not met"
  cp ".vid/decide/step-$AC_N-$a12.txt" "$T/da"; c1=$(ac_comments)   # a decision owed again at the same commit: posts nothing, decides the same
  ac_round accept "$AC_N" "$A"; [ "$RC" = 0 ] && [ "$(ac_comments)" = "$c1" ] && cmp -s "$T/da" ".vid/decide/step-$AC_N-$a12.txt" && ! grep -q 'request not met' "$T/out" && ! grep -q '^request not met' ".vid/decide/step-$AC_N-$a12.txt" \
    && ! ac_last | grep -q '^request not met' || fail "$s: the request's own commit, decided again, says it not met"
  case $s in
    B) C='ROW-001-one=pass ROW-001-a,ROW-001-b=pass ROW-012=pass' ;;
    C) C='ROW-001-one=pass ROW-001-a,ROW-001-b=pass ROW-001-new=pass ROW-012=pass' ;;
    D) C='ROW-001-two=pass ROW-001-a,ROW-001-b=pass ROW-012=pass' ;;
    E) C='ROW-001-one=pass ROW-001-a=pass ROW-001-b=pass ROW-012=pass' ;;
  esac
  tk_dev "commit $s"; H=$(git -C "$T/dev" rev-parse HEAD); h12=$(printf %s "$H" | cut -c1-12)
  ac_report "unit-$s" 'A. Person' "$H" "u.xml=$C"; ac_ask "$H"; ac_round accept "$AC_N"
  grep -qx "accepted #$AC_N $h12" "$T/out" || fail "$s: the decision at $s is not accepted"
  DF=".vid/decide/step-$AC_N-$h12.txt"; [ -f "$DF" ] || fail "$s: no decision at $s"
  [ "$(sed -n 2p "$DF")" = 'ticket: accepted' ] || fail "$s: the word at $s is not accepted"
  if [ "$s" = B ]; then
    grep -qxF "request not met — ROW-001: no test was added since $a12 ($WORDS)" "$DF" && [ "$(grep -c '^request not met' "$DF")" = 1 ] \
      || fail "B: the same cases, and no request not met line, or more than one"
    ac_last | grep -qxF "request not met — ROW-001: no test was added since $a12 ($WORDS)" || fail 'B: the posted decision does not say it'
  else ! grep -q '^request not met' "$DF" || fail "$s: a case naming ROW-001 was added, and the line says it was not"; fi
done
exit 0
