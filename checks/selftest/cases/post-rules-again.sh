#!/bin/sh
# Purpose: selftest case — the team's rules discovered again (BL2-3 §7). On GitHub manual's toy, with no record of the team's rules
# `next.sh triggers` warns once that none is on record, and the read makes none of the rules' calls. With a record of two sources,
# each read makes one tree GET a main commit and record (none while both stand), and nothing is said while nothing changed; a file of
# no rule changed on main says nothing; a source changed, one gone and a candidate new on main are each named by one warning line,
# at every call until the record changes. While ViD's own publish is open, a check that failed on it is named; on a team's own
# publish (by=hand) it is not read. A read that fails leaves .vid/round/rules as it was; GitHub auto says nothing. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "post-rules-again: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
mn_project "$T/p"
{ printf 'mode: tickets\nplan: required\nrun: waiting\n\n## The plan\n\n```vid-plan\n'; cat "$T/plan.blk"; printf '```\n'; } > .vid/RUN-STATE.md
printf 'setup-answered key=github-mode value="manual" words="the toy, manual" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
mkdir -p .vid/tw/out .vid/decide .vid/next; : > .vid/tw/handed; : > .vid/tw/log; echo "$AP" > .vid/tw/applied
tk_dev 'the team files' CONTRIBUTING.md 'Every pull request has a Summary section.' .github/workflows/ci.yml 'run: sh scripts/check-pr.sh' app.txt 'the app'
rd_() { RC=0; sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next.sh read exited $RC ($1)"; }
tr_() { sh "$CHECKS/next.sh" triggers > "$T/L" 2> "$T/out" || fail "next.sh triggers failed ($1)"; cp "$T/L" "$T/out"; }
W="^warning${TB}rules${TB}-${TB}"
none() { tr_ "$1"; [ "$(grep -c "^warning${TB}rules$TB" "$T/L")" = 1 ] && grep -q "${W}none${TB}-${TB}the team's rules for ViD's posts are not on record: /vid mode manual reads them$" "$T/L" || fail "no one line says the rules are not on record ($1)"; }
quiet() { tr_ "$1"; ! grep -q "^warning${TB}rules$TB" "$T/L" || fail "a rules line is shown ($1)"; }
said() { tr_ "$1"; [ "$(grep -c "^warning${TB}rules$TB" "$T/L")" = 1 ] && grep -q "${W}changed${TB}$2${TB}the team's rules may have changed: /vid mode manual reads them again$" "$T/L" || fail "the line does not name $2 alone ($1)"; }
trees() { grep -c 'recursive=1' "$FAKEGH/log" || true; }
calls() { grep -c 'recursive=1\|rules/branches\|label list\|statusCheckRollup' "$FAKEGH/log" || true; }
id() { git -C "$T/code.git" rev-parse "main:$1"; }
# no record: one line, and the read makes none of the rules' calls
: > "$FAKEGH/log"; rd_ 'no record'; [ "$(calls)" = 0 ] || fail 'with no record and no publish of ViD open, the read makes a call of the rules'; none 'no record'
# a record of the two sources: nothing said, one tree GET a main and record
printf 'source\tCONTRIBUTING.md\t%s\nsource\t.github/workflows/ci.yml\t%s\nrule\tpr\tsection\tSummary\tCONTRIBUTING.md\n' "$(id CONTRIBUTING.md)" "$(id .github/workflows/ci.yml)" > .vid/tw/post-rules
rd_ 'a record'; [ "$(trees)" = 1 ] || fail 'a record and no comparison yet: not one tree GET'; quiet 'a record, nothing changed'
rd_ 'main unmoved'; [ "$(trees)" = 1 ] || fail 'main and the record unmoved, the tree was read again'; quiet 'main unmoved'
tk_dev 'a file of no rule' app.txt 'the app, changed'; rd_ 'a file of no rule'; [ "$(trees)" = 2 ] || fail 'main moved and the tree was not read once'; quiet 'a file of no rule changed'
# a source changed: named, at every call while the record stands
tk_dev 'the guide changed' CONTRIBUTING.md 'Every pull request has a Summary and a Risk section.'; rd_ 'a source changed'; said 'a source changed' 'CONTRIBUTING.md'
rd_ 'again'; [ "$(trees)" = 3 ] || fail 'main unmoved, the tree was read again'; said 'the next call' 'CONTRIBUTING.md'
# a source gone and a candidate new
( cd "$T/dev" && git rm -q .github/workflows/ci.yml && mkdir -p .github && printf '## Summary\n' > .github/PULL_REQUEST_TEMPLATE.md && git add -A && g commit -qm 'the team moves its rules' && git push -q origin main 2>/dev/null )
rd_ 'gone and new'; said 'gone and new' '.github/PULL_REQUEST_TEMPLATE.md, .github/workflows/ci.yml, CONTRIBUTING.md'
# the record taken up again (setup post-rules once more): one tree GET, nothing said
printf 'source\tCONTRIBUTING.md\t%s\nsource\t.github/PULL_REQUEST_TEMPLATE.md\t%s\n' "$(id CONTRIBUTING.md)" "$(id .github/PULL_REQUEST_TEMPLATE.md)" > .vid/tw/post-rules
n=$(trees); rd_ 'the record again'; [ "$(trees)" = $((n + 1)) ] || fail 'the record changed and the tree was not read once'; quiet 'the record again'
# ViD's own publish open with a failed check: named; the team's own (by=hand): not read
( cd "$T/dev" && git checkout -q -b vid-spec/0123456789ab && printf 'spec\n' > spec.md && git add spec.md && g commit -qm 'the spec' && git push -q origin vid-spec/0123456789ab 2>/dev/null && git checkout -q main )
P=$(gh pr create -R owner/code --head vid-spec/0123456789ab --base main --title 'docs: the spec' --body 'the spec' | sed 's#.*/##'); H=$(git -C "$T/code.git" rev-parse vid-spec/0123456789ab)
printf '901 1 %s lint%%20check pull_request completed failure\n902 1 %s build pull_request completed success\n' "$H" "$H" > "$FAKEGH/runs"
L="spec-published pr=$P export=0123456789ab path=docs/specs stamp=- at=2026-11-20T09:00:00Z"; printf '%s words="put it there"\n' "$L" > .vid/tw/log
rd_ "ViD's publish open"; grep -qx "rules-check-failed${TB}#$P${TB}lint check" .vid/round/rules || fail 'the failed check is not kept'
said "ViD's publish, a check failed" "checks failed on #$P: lint check"
printf '%s by=hand words="put it there"\n' "$L" > .vid/tw/log; : > "$FAKEGH/log"; rd_ "the team's own publish"; ! grep -q statusCheckRollup "$FAKEGH/log" || fail "the checks of the team's own publish are read"; quiet "the team's own publish"
printf '%s words="by=hand in the words"\n' "$L" > .vid/tw/log; rd_ "ViD's publish again"; said "ViD's publish again" "checks failed on #$P: lint check"
# a read that fails leaves the file as it was
cp .vid/round/rules "$T/kept"; mkdir -p "$T/wh"; printf '#!/bin/sh\nfor a; do case $a in statusCheckRollup) echo "HTTP 502: the read the case makes fail" >&2; exit 1 ;; esac; done\nexec "%s" "$@"\n' "$T/bin/gh" > "$T/wh/gh"; chmod +x "$T/wh/gh"
echo '903 1 '"$H"' types pull_request completed failure' >> "$FAKEGH/runs"; OP=$PATH; PATH="$T/wh:$PATH"; rd_ 'a failed read'; PATH=$OP
cmp -s "$T/kept" .vid/round/rules || fail 'a failed read changed .vid/round/rules'
# GitHub auto: nothing said
printf 'setup-answered key=github-mode value="auto" words="the toy, auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup; rm -f .vid/tw/post-rules; rd_ 'GitHub auto'; quiet 'GitHub auto'
echo 'post-rules-again: ok'
