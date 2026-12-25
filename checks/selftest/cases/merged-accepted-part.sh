#!/bin/sh
# Purpose: selftest case — a journey accepted at a merge reaches the record admission reads, whatever its other parts read
# (checks/decide.sh merged --pr), on the results reader's made-up reports. A row whose own line reads accepted while its later parts read
# passing is written `row <id> accepted`, in either order; one whose parts all read passing, and stood in no other state, writes nothing, as
# before; an owed part makes the row owed and a part that is a known limit a known limit, whether it stands first, in the middle or last, and a
# failing one keeps the row off the record. Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tickets.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "merged-accepted-part: $*" >&2; cat .vid/tw/handed "$T/out" >&2 2>/dev/null; exit 1; }
RS=$CHECKS/results.sh; DS=$CHECKS/decide.sh; rr_project; : > .vid/RUN-STATE.md; printf 'repo: owner/code\nlabels-prefix:\n' > .vid/tw/settings
git init -q --bare "$T/code.git"; gh_fake; mv "$T/bin/gh" "$T/bin/gh-fake"
cat > "$T/bin/gh" <<'G'
#!/bin/sh
case "$1 $2 ${7:-}" in 'pr view labels') echo; exit 0 ;; 'pr view body') printf 'ticket: #x\n\nDecisions: none\n'; exit 0 ;; esac
exec "$(dirname "$0")/gh-fake" "$@"
G
chmod +x "$T/bin/gh"; mkdir -p "$T/gh/issues/3/comments" "$T/gh/prs/4/comments" .vid/round .vid/plan; echo OPEN > "$T/gh/issues/3/state"
echo 3 > "$T/w/n3"; git -C "$T/w" add -A; rr_git -C "$T/w" commit -qm n3; C3=$(git -C "$T/w" rev-parse HEAD); git -C "$T/w" push -q "$T/p/.vid/code" main; h=$(printf %.12s "$C3")
A=pr-4-$h-1; rr_put "$A" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$C3")"; rr_put "$A" cases-alpha.xml "$(rr_cases $RR_ALL)"; rr_send "$A"
sh "$RS" read --ticket 3 --pr 4 --head "$C3" > /dev/null 2>&1 || fail 'the read failed'; sh "$DS" decide --ticket 3 --pr 4 --head "$C3" > "$T/out" 2>&1 || fail 'decide failed'
# the decision's rows, planted: l <row> <base> <state>, a line of them
l() { printf '%s\t%s\t%s\t%s\tproven\n' "$1" "$2" "$3" "$3"; }
{ l ROW-101 ROW-101 accepted; l ROW-101-T2 ROW-101 passing; l ROW-101-T3 ROW-101 passing
  l ROW-102-T1 ROW-102 passing; l ROW-102-T2 ROW-102 accepted; l ROW-102-T3 ROW-102 passing
  l ROW-103-T1 ROW-103 passing; l ROW-103-T2 ROW-103 passing
  l ROW-104-T1 ROW-104 accepted; l ROW-104-T2 ROW-104 passing; l ROW-104-T3 ROW-104 owed
  l ROW-105-T1 ROW-105 accepted; l ROW-105-T2 ROW-105 failing; l ROW-105-T3 ROW-105 passing
  l ROW-106-T1 ROW-106 owed; l ROW-106-T2 ROW-106 passing; l ROW-106-T3 ROW-106 accepted
  l ROW-107-T1 ROW-107 passing; l ROW-107-T2 ROW-107 owed; l ROW-107-T3 ROW-107 accepted
  l ROW-108-T1 ROW-108 passing; l ROW-108-T2 ROW-108 accepted; l ROW-108-T3 ROW-108 owed
  l ROW-109-T1 ROW-109 'known limit'; l ROW-109-T2 ROW-109 passing; l ROW-109-T3 ROW-109 accepted
  l ROW-110-T1 ROW-110 passing; l ROW-110-T2 ROW-110 'known limit'; l ROW-110-T3 ROW-110 accepted
  l ROW-111-T1 ROW-111 passing; l ROW-111-T2 ROW-111 accepted; l ROW-111-T3 ROW-111 'known limit'; } > ".vid/decide/pr-4-$h.rows"
sh "$DS" merged --pr 4 > "$T/out" 2>&1 || fail 'the merge is not recorded'
is() { x=$(sed -n "s/^row $1 \([^ |]*\).*/\1/p" .vid/tw/handed 2>/dev/null | tail -n 1); [ "$x" = "$2" ] || fail "$1 is on the record as '$x', not '$2'"; }
is ROW-101 accepted; is ROW-102 accepted; is ROW-103 ''; is ROW-104 owed; is ROW-105 ''
is ROW-106 owed; is ROW-107 owed; is ROW-108 owed; is ROW-109 known-limit; is ROW-110 known-limit; is ROW-111 known-limit
exit 0
