#!/bin/sh
# Purpose: selftest case — the answer to a technical design's question (TECH-DESIGN §8), checks/queue.sh answer in GitHub auto and in GitHub
# manual, on a ticket-mode toy and the fake gh. Where a mark of .vid/plan/ready (a `design` finding) has `question own:<id>` for its newest
# settlement: `--by RM` and `--by stand-in` are refused and nothing is recorded; in automated mode an answer in the owner's place is refused; the owner's prints one line,
# `door: /vid:vid-tech-design <step> <k> — <whose>: <words>`, and no /vid fix line. An ordinary question, one of a finding of another kind, and
# one a mark was settled to before its newest settlement print the /vid fix line as before, taken by any answerer. Nothing is posted. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "design-answer: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t'); QS=$CHECKS/queue.sh; gh_fake
for M in auto manual; do P=$T/p-$M; mkdir -p "$P"; cd "$P"; git init -q; : > "$FAKEGH/writes"
  mkdir -p .vid/plan .vid/tw .vid/round; printf 'run: active\nsession: S1\nmode: tickets\nplan: required\nstage: 1\n\n## Open product questions\n\n## Notes\n' > .vid/RUN-STATE.md
  printf 'setup-answered key=github-mode value="%s" words="the toy, %s" at=2026-11-19T09:00:00Z\n' "$M" "$M" > .vid/plan/setup
  [ "$M" = auto ] || printf 'owner-questions: all\n' > .vid/tw/settings
  # ask <words>: I its id, N its Q line
  ask() { sh "$QS" ask own "$1" --gates ROW-002 > "$T/out" 2>&1 || fail "$M: ask own was refused"; I=$(sed -n 's/^asked Q[0-9]* own \([0-9A-Za-z-]*\)$/\1/p' "$T/out"); N=$(sed -n 's/^asked \(Q[0-9]*\) own .*/\1/p' "$T/out"); [ -n "$I" ] || fail "$M: no id"; }
  an() { RC=0; sh "$QS" answer "$@" > "$T/out" 2>&1 || RC=$?; }
  is() { [ "$RC" = 0 ] && grep -qxF "$2" "$T/out" && [ "$(grep -c '^door: ' "$T/out")" = 1 ] || fail "$M, $1: not the one line: $2"; }
  ask 'How should we do this: the mails?'; A=$I; AN=$N; ask 'How should we do this: the feed?'; B=$I; BN=$N; ask 'How should we do this: the index?'; C=$I; CN=$N
  ask 'Which currency?'; DN=$N; ID=$I; ask 'Which time zone?'; EN=$N; IE=$I; ask 'How should we do this: the index, in another way?'; G=$I
  { echo 'finding S02 1 number ROW-002 | product | a value the spec does not give'; echo "settled S02 1 question own:$IE at=x | asked"
    echo 'finding S02 2 design ROW-002 | once | "nothing is sent twice" (REQ-001) | none | S03 | how?'; echo 'finding S03 1 design ROW-003 ROW-004 | owner | "work the feed out" (owner) | none | S04 | how?'
    echo "settled S02 2 question own:$A at=x | asked"; echo "settled S03 1 question own:$B at=x | asked"
    echo 'finding S04 7 design ROW-005 | size | "a million a day" (REQ-002) | none | S05 | how?'; echo "settled S04 7 question own:$C at=x | asked"; echo "settled S04 7 question own:$G at=x | asked again"; } > .vid/plan/ready
  for b in RM stand-in; do an "$AN" --by "$b" 'yes, by REQ-001'; [ "$RC" != 0 ] || fail "$M: --by $b answered a design's question"; grep -q "the owner's alone (no --by $b); nothing recorded" "$T/out" || fail "$M: the refusal of --by $b does not say whose it is"
    ! grep -q "own:$A" .vid/decide/queue/answers 2>/dev/null || fail "$M: --by $b was recorded"; done
  an "$AN" 'Yes, do it that way'; is owner "door: /vid:vid-tech-design S02 2 — the owner: Yes, do it that way"
  an "$DN" --by RM 'the euro'; is ordinary "door: /vid fix — ViD, by the spec answered ViD's question own:$ID: the euro · draft with that answer"
  echo 'answers: auto 2026-11-20T09:00:00Z' >> .vid/RUN-STATE.md; an "$BN" --by delegate 'yes'; [ "$RC" != 0 ] || fail "$M: a design was answered in the owner's place"; an "$BN" yes; is 'the second design' "door: /vid:vid-tech-design S03 1 — the owner: yes"
  awk -F'\t' -v k="own:$B" '$2 == k && $5 == "owner" { f = 1 } END { exit !f }' .vid/decide/queue/answers || fail "$M: the owner's answer is not recorded as theirs"
  an "$EN" 'the reader'"'"'s'; is 'a finding of another kind' "door: /vid fix — the owner answered ViD's question own:$IE: the reader's · draft with that answer"
  an "$CN" 'the old way'; is 'a question asked again since' "door: /vid fix — the owner answered ViD's question own:$C: the old way · draft with that answer"
  [ ! -s "$FAKEGH/writes" ] || { cp "$FAKEGH/writes" "$T/out"; fail "$M: something was posted to GitHub"; }
  cd "$T"; done
echo 'design-answer: ok'
