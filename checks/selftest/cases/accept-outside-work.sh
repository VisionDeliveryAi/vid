#!/bin/sh
# Purpose: selftest case — a ticket is accepted outside ViD only at a commit that holds its work (PH-9): round.sh accept <n> <commit> --outside,
# in GitHub manual and then GitHub auto, on the fake gh (fixtures/ask-pull.sh). Its pull request open, a draft too: refused, naming it, and no
# record changed; closed unmerged: recorded. Merged at M: a commit of main before M refused, naming M, no record changed; M recorded, and a
# later commit for another. A squash: recorded at its merge. In GitHub manual: a pull request that names a sub-issue, refused; the pull
# requests' list failing, then the sub-issues' read: refused in their own words, no record changed, and recorded once both are read. Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/ask-pull.sh"
fail() { echo "accept-outside-work: $MD: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
MD=manual; W='our own team accepted it'; D=.vid/decide
ac_project "$T/p" || fail 'the toy could not be made'; ac_plan || fail 'the plan could not be recorded'
printf 'engines alpha | stand-in: owner at 2026-11-18T09:00:00Z, words "alpha"\n' >> .vid/tw/handed
c12() { printf %.12s "$1"; }; mkdir -p $D
w0_() { find .vid/decide .vid/tw -type f ! -path '*/tmp.*' -exec cksum {} + | grep -vE '/(unit-merges|unit-asks|pr-asks|merged-prs|refused|flags|accepted-log)$' | sort | cksum; }
tkt() { N=$(gh_issue "Step $1"); { mn_ticket "$N" "$1" step "$2"; printf '\n## Engines\n\n- primary: alpha\n'; } > ".vid/tw/out/issue-$N.md"; printf 'published %s kind=step step=%s rows=%s at=2026-11-18T09:00:00Z\n' "$N" "$1" "$2" >> .vid/tw/log; }
body() { printf 'ticket: #%s\n\nDecisions: none' "$1"; }
main() { git -C "$T/dev" rev-parse main; }
# no <words> <commit>: refused in those words, whole, and no record changed. yes <commit>: recorded there
no() { _w0=$(w0_); ac_round accept "$N" "$2" --outside "$W"; [ "$RC" = 0 ] && grep -qxF "refused #$N $1" "$T/out" || fail "not refused so (exit $RC): $1"; [ "$(w0_)" = "$_w0" ] && ! grep -q "^step-$N-" $D/merged-prs || fail "a record changed by a refusal: $1"; }
yes() { ac_round accept "$N" "$1" --outside "$W"; [ "$RC" = 0 ] && grep -qxF "accepted #$N $(c12 "$1"), outside ViD, by the owner's words" "$T/out" || fail "not recorded at $(c12 "$1") (exit $RC)"; awk -F'\t' -v n="$N" -v c="$1" '$2 == n && $4 == c { f = 1 } END { exit !f }' $D/merges || fail 'its merge line is not there'; }
open_w() { echo "its pull request #$AP_P is open and $(c12 "$1") does not hold its work: merge it, then accept at its merge; or close it, if the work came another way"; }
merged_w() { echo "$(c12 "$1") does not hold its pull request #$AP_P, merged at $(c12 "$AP_M"): accept at that commit or a later one"; }
scenes() { C=$(main)
  tkt S03 ROW-006; ap_pull "$MD-one" "$(body "$N")"; no "$(open_w "$C")" "$C"
  echo true > "$FAKEGH/prs/$AP_P/draft"; no "$(open_w "$C")" "$C"; echo CLOSED > "$FAKEGH/prs/$AP_P/state"; yes "$C"
  tkt S03 ROW-007; B=$(main); ap_pull "$MD-two" "$(body "$N")"; ap_merge "$AP_P"; no "$(merged_w "$B")" "$B"; yes "$AP_M"
  tkt S03 ROW-010; B=$(main); ap_pull "$MD-three" "$(body "$N")"; ap_merge "$AP_P"; tk_dev 'later'; no "$(merged_w "$B")" "$B"; yes "$(main)"
  tkt S04 ROW-009; B=$(main); ap_pull "$MD-four" "$(body "$N")"; ap_squash "$AP_P"; no "$(merged_w "$B")" "$B"; yes "$AP_M"; }
ac_round accept "$AC_N" "$AC_C" --outside ''   # the files a first call makes
scenes
# GitHub manual: the work under a sub-issue; a read that failed is no proof that no pull request names the ticket
C=$(main); tkt S04 ROW-011; K=$(ap_child "$N"); ap_pull sub-one "$(body "$K")"; no "$(open_w "$C")" "$C"
U='its pull requests could not be read from GitHub now: accept again at the next step'
tkt S04 ROW-018; K=$(ap_child "$N"); echo 'HTTP 502: Bad Gateway' > "$FAKEGH/pr-list-fail"; no "$U" "$C"; grep -q '^unread	round	' .vid/round/read || fail 'the toy read did not fail'; rm "$FAKEGH/pr-list-fail"
printf 'gql1 differs 1 2026-11-18T09:00:00Z\n' > .vid/tw/read-form   # the form with a GET a ticket, which the toy can fail for one
echo 'HTTP 502: Bad Gateway' > "$FAKEGH/issues/$N/sub-fail"; no "$U" "$C"; grep -q "^unread	sub	$N	" .vid/round/read || fail 'the toy sub-issue read did not fail'; rm "$FAKEGH/issues/$N/sub-fail"; yes "$C"
MD=auto; printf 'setup-answered key=github-mode value="auto" words="to auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup; scenes
exit 0
