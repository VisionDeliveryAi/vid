#!/bin/sh
# Purpose: selftest case — an answer of ViD's is read before an agent that writes is briefed (PT-20), DevAgent's side, on the fake gh. While an
# `RM:` answer to a question of the ticket, or of its pull request, has no `DM: taken`, `start` of a test author, a builder or a fixer on that
# ticket is refused, naming the answer, and leaves no agent, unless the job note quotes the answer's first line whole; a grader's starts, the
# answer kept from it; another ticket's builder starts; with the answer taken it starts. ViD's word that a question waits on its user is no
# answer. Comments that cannot be read hold nothing, and that is said. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "dm-start-answer: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main HEAD:refs/heads/t-1; }
gh_fake; g() { gh "$@" > /dev/null; }
W=$T/w; mkdir -p "$W/tickets" "$W/c"; printf 'repo: owner/code\nlabels-prefix: vid:\nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$W" > "$W/dm-note.txt"
cm() { _k=$1; _n=$2; shift 2; printf '%s\n' "$@" > "$T/b"; g "$_k" comment "$_n" -R owner/code --body-file "$T/b"; }
# go <role> <n> [<more of the job note>]: start; no <role> <n> <what> [<more>]: refused, naming the answer A, no agent left
go() { printf 'ticket: %s\nrows: none\n%s\n' "$2" "${3:-the job}" > "$T/j"; RC=0; DM_WORK=$W sh "$DM" start "$1" "$T/j" "$W/c" > "$T/out" 2>&1 || RC=$?; }
yes_() { go "$1" "$2" "${4:-}"; [ "$RC" = 0 ] || fail "$3: refused ($RC)"; DM_WORK=$W sh "$DM" stop "$(sed -n 1p "$T/out")" > /dev/null 2>&1 || :; }
no() { _b=$(ls "$W/agents" 2>/dev/null | wc -l); go "$1" "$2" "${4:-}"; [ "$RC" != 0 ] && grep -qF "$A" "$T/out" || fail "$3: started, or the answer is not named ($RC)"; [ "$(ls "$W/agents" 2>/dev/null | wc -l)" = "$_b" ] || fail "$3: an agent's folder was left"; }
for n in 1 2; do g issue create -R owner/code --title "t$n" --body x --label vid:ticket; done; g pr create -R owner/code --head t-1 --base main --title x --body 'ticket: #1'   # 3
Q='Question: ROW-010 — may the page say "back" and keep its list?'; A="RM: $Q"
yes_ builder 1 'no question yet'
cm issue 1 "$Q" 'by: TA'; yes_ builder 1 'a question with no answer'
cm issue 1 'RM: this question waits on the owner (Q4); go on with what it does not block.'; yes_ builder 1 'a question passed on'
cm issue 1 "$A" '' 'No: the list is loaded afresh.'
for r in test-author builder fixer; do no "$r" 1 "a $r, the answer not read"; done
no builder 1 'the question alone quoted' "$Q"
yes_ builder 1 'the answer quoted in the job note' "$A

No: the list is loaded afresh."
yes_ grader 1 'a grader'; ! grep -qF "$A" "$W"/agents/grader-*/note || fail 'the answer is in the grader'"'"'s job note'
yes_ builder 2 "another ticket's builder"
cm issue 1 "DM: taken \"$A\"" 'by: DM'; yes_ builder 1 'the answer taken'
# on the ticket's pull request, and taken on the ticket
Q='Question: architecture — the list becomes a module?'; A="RM: $Q"; cm pr 3 "$Q" 'by: BU'; cm pr 3 "$A" '' 'No.'; no fixer 1 "an answer on the pull request"
cm issue 1 "DM: taken \"$A\"" 'by: DM'; yes_ fixer 1 'taken on the ticket'
# a tab and a backslash in the answer's line are the ones the job note holds
Q=$(printf 'Question: use\ta \\t cache?'); A="RM: $Q"; cm issue 1 "$Q" 'by: BU'; cm issue 1 "$A" '' 'Yes.'; yes_ builder 1 'a quoted answer with a tab and a backslash' "$A"; go builder 1; [ "$RC" != 0 ] || fail 'that answer not quoted: started'; cm issue 1 "DM: taken \"$A\"" 'by: DM'; yes_ builder 1 'that answer taken'
# not readable: nothing is held, and it is said
cm issue 1 'Question: one more?' 'by: TM'; A='RM: Question: one more?'; cm issue 1 "$A" '' 'Yes.'; no builder 1 'one more'
printf '#!/bin/sh\necho "HTTP 502" >&2; exit 1\n' > "$T/bin/gh"; go builder 1; [ "$RC" = 0 ] && grep -q 'could not be read' "$T/out" || fail "comments that cannot be read held the start, or were not said ($RC)"
exit 0
