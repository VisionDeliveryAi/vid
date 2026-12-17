#!/bin/sh
# Purpose: selftest case — a deploy's decision that was replaced since does not come back (ADR-1b §2.5). DevAgent's deployer copies its standing
# record's decision: lines into every report. deploy-11-1 states A and B, recorded D-002 and D-003, n=2; D-002 is then marked replaced by a
# decision of ViD's (`| replaced-by: D-004 |`, incorporate.sh's mark), and D-003 by two; deploy-12-1 states A and B again: nothing recorded, no
# commit, `n=0`. deploy-14-1 states A in other words: that line is recorded, n=1. Runs on the decision toy, in GitHub auto and, its settings
# saying so, in GitHub manual. Env: CHECKS.
set -eu
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; PATH0=$PATH
fail() { echo "dp-r2-deploy-replaced: $*" >&2; cat "$T/out" >&2 2> /dev/null; exit 1; }
rep() { rm -rf "$T/x"; mkdir -p "$T/x/deploy-$2-1" ".vid/decide/stage/$1/1/d1"; printf 'by: DP\noutcome: passed\n%s\n' "$3" > "$T/x/deploy-$2-1/report.txt"; git init -q "$T/x"; git -C "$T/x" add -A; g -C "$T/x" commit -qm r; git -C "$T/x" push -q "$T/v/.vid/code" "HEAD:refs/heads/vid-results/deploy-$2-1"
  printf 'issue\t%s\ncommit\tx\n' "$2" > ".vid/decide/stage/$1/1/d1/ask"; printf 'd1\tpassed\t1\n' > ".vid/decide/stage/$1/1/d1/read"; }
for M in auto manual; do T=$T0/$M; mkdir -p "$T"; PATH=$PATH0; . "$CHECKS/selftest/fixtures/dp-record.sh"; git init -q --bare .vid/code
  [ "$M" = auto ] || { mkdir -p .vid/plan; printf 'setup-answered key=github-mode value="manual" words="the toy" at=2026-11-16T00:00:00Z\n' >> .vid/plan/setup; }
  A='decision: the staging seed is the synthetic set | why: no customer data on staging'; B='decision: sessions live in the data store | why: one store'
  rep 1 11 "$(printf '%s\n%s' "$A" "$B")"; dpr_rec; [ "$RC" = 0 ] && grep -q '^decisions-recorded deploy=deploy-11-1 n=2 at=' .vid/metrics-events || fail "$M: the first report was not recorded"
  sed 's/^\(- \*\*D-002\*\* .*\) | why:/\1 | replaced-by: D-004 | why:/; s/^\(- \*\*D-003\*\* .*\) | why:/\1 | replaced-by: D-004, D-005 | why:/' DECISIONS.md > "$T/d"; cat "$T/d" > DECISIONS.md; [ "$(grep -c replaced-by DECISIONS.md)" = 2 ] || fail "$M: the toy's marks"
  printf -- '- **D-004** the staging seed is a copy of the live set | why: the owner said no | enforced: own:7 | scope: project\n- **D-005** sessions live in memory | why: the owner said no | enforced: own:8 | scope: project\n' >> DECISIONS.md; git add DECISIONS.md; g commit -q --no-verify -m 'replaced'
  H0=$(git rev-parse HEAD); rep 2 12 "$(printf '%s\n%s' "$A" "$B")"; dpr_rec; [ "$RC" = 0 ] || fail "$M: record exited $RC"
  [ "$(git rev-parse HEAD)" = "$H0" ] || fail "$M: a replaced decision was recorded again: $(git show HEAD:DECISIONS.md | tail -n 2)"
  grep -q '^decisions-recorded deploy=deploy-12-1 n=0 at=' .vid/metrics-events || fail "$M: the second report's event: $(tail -n 1 .vid/metrics-events)"
  rep 3 14 'decision: the staging seed is the synthetic set, renewed nightly | why: no customer data on staging'; dpr_rec; grep -q '^decisions-recorded deploy=deploy-14-1 n=1 at=' .vid/metrics-events || fail "$M: a new decision was not recorded"
done
exit 0
