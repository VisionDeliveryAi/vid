#!/bin/sh
# Purpose: selftest case — an ask at a head replaced since ViD read GitHub is not decided there (AD-4), in both GitHub modes, on GitHub
# manual's toy and the fake gh (fixtures/ask-pull.sh). The read of the step holds an ask at a pull request's head; before its turn comes
# a commit is pushed (the fake gh pushes it right after that read): `not decided: pull request #<p> has a newer head than <c12>`, nothing
# posted, no decision on record, also when another branch still holds the old head. The next step reads the new head; with no push its ask is decided. Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/ask-pull.sh"
fail() { echo "ask-head-moved: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
D=.vid/decide
ac_project "$T/p" || fail 'the toy could not be made'; ac_own S03 ROW-001 ROW-012; ac_plan || fail 'the plan could not be recorded'
# the round's own fetch of the reports, after its read, is where the commit lands: $T/push names the branch, once
mkdir "$T/chk"; cp -R "$CHECKS/." "$T/chk/"; mv "$T/chk/github.sh" "$T/chk/github-real.sh"
cat > "$T/chk/github.sh" <<G
#!/bin/sh
sh "$T/chk/github-real.sh" "\$@"; r=\$?
[ "\$1" != results-fetch ] || [ ! -f "$T/push" ] || { b=\$(cat "$T/push"); rm -f "$T/push"; cd "$T/dev" && git checkout -q "\$b" && echo later >> later.txt && git add -A && git -c user.name=a -c user.email=a@b.c commit -qm later && git push -q origin "\$b" 2> /dev/null; git checkout -q main; }
exit \$r
G
round() { RC=0; sh "$T/chk/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
moved() { grep -qx "not decided: pull request #$P has a newer head than $h" "$T/out" && ! grep -q '^decided\|^accepted' "$T/out" && [ "$(ap_replies "$P")" = 0 ] && ! ls $D/*-"$h".txt > /dev/null 2>&1 || fail "$1: a replaced head is decided"; }
# GitHub manual: the ask on the step's own pull request
ap_pull own "$(printf 'ticket: #%s\n\nDecisions: none' "$AC_N")"; P=$AP_P; H=$AP_H; h=$AP_h; ap_rep "$P" "$H"; ac_grade "$H"; ap_ask "$P" "$H"
echo own > "$T/push"; round accept "$AC_N" "$h"; moved manual
git -C "$T/dev" rev-parse own > "$T/h"; [ "$(cat "$T/h")" != "$H" ] || fail 'manual: the scene pushed nothing'
H=$(cat "$T/h"); h=$(printf %.12s "$H"); ap_rep "$P" "$H"; ap_ask "$P" "$H"; round accept "$AC_N" "$h"; grep -q "^decided #$AC_N $h ticket: " "$T/out" && [ "$(ap_replies "$P")" = 1 ] || fail 'manual: the new head is not decided'
# GitHub auto: the step's own asks
printf 'setup-answered key=github-mode value="auto" words="auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup; printf 'engines alpha | stand-in: results reader\n' >> .vid/tw/handed
N=$(gh_issue 'Step S03'); { mn_ticket "$N" S03 step ROW-001 ROW-012; printf '\n## Engines\n\n- primary: alpha\n\n## Faulted rows\n\nnone\n'; } > ".vid/tw/out/issue-$N.md"; printf 'published %s kind=step step=S03 rows=ROW-001,ROW-012 at=2026-11-18T09:00:00Z\n' "$N" >> .vid/tw/log; ac_true "$N" || fail 'the ticket could not be put on record as published'
ap_pull t3 "$(printf 'ticket: #%s\n\nDecisions: none' "$N")"; P=$AP_P; H=$AP_H; h=$AP_h; ap_ask "$P" "$H"
# as GitHub has it, the pull request's own ref beside the branches: another branch still at the old head keeps no decision alive
git -C "$T/code.git" branch -q keep "$H"; mkdir -p "$T/code.git/hooks"; printf '#!/bin/sh\nwhile read -r o n r; do [ "$r" != refs/heads/t3 ] || git update-ref refs/pull/%s/head "$n"; done\n' "$P" > "$T/code.git/hooks/post-receive"; chmod +x "$T/code.git/hooks/post-receive"; git -C "$T/code.git" update-ref "refs/pull/$P/head" "$H"
echo t3 > "$T/push"; round accept "$N"; moved auto
H=$(git -C "$T/dev" rev-parse t3); h=$(printf %.12s "$H"); ap_ask "$P" "$H"; round accept "$N"; grep -q "^decided $P $h ticket: not yet" "$T/out" && [ "$(ap_replies "$P")" = 1 ] || fail 'auto: the new head is not decided'
exit 0
