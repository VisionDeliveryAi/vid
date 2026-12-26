#!/bin/sh
# Purpose: selftest case — DevAgent's `run.sh ready` reads only (the testing strategy, amendment 1, R): on a ticket with gaps and on a complete
# one, it starts no run, no agent and no gh call, pushes nothing (origin's branches as they were), writes nothing in the work folder, and
# leaves nothing in the temporary space; main and the head are fetched into that space, and the merge tried there. Skips where devagent/ is absent. Env: CHECKS.
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RUN=$CHECKS/../devagent/test-manager/run.sh
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "ready-reads-only: $*" >&2; cat "$T/out" "$T/calls" >&2 2>/dev/null; exit 1; }
RG=$(command -v git); rr_project; W=$T/work; mkdir -p "$W/tickets" "$T/bin" "$T/tmp"; printf 'repo: %s/p/.vid/code\n' "$T" > "$W/dev-setup.txt"
awk '{ print } $0 == "## Roles" { print ""; print "- T5 (GR, SR): at the ticket'"'"'s first head alone, two graders." }' .vid/tw/out/issue-3.md > "$W/tickets/3-plain.md"
# every git call is written down, then run; claude and gh only write down that they were called
printf '#!/bin/sh\necho "git $*" >> "%s/calls"\nexec "%s" "$@"\n' "$T" "$RG" > "$T/bin/git"
for p in claude gh; do printf '#!/bin/sh\necho "%s $*" >> "%s/calls"\nexit 0\n' "$p" "$T" > "$T/bin/$p"; done; chmod +x "$T/bin/"*
snap() { { git --git-dir="$T/p/.vid/code" for-each-ref --format='%(refname) %(objectname)'; ( cd "$W" && find . -print | sort | while read -r f; do [ -d "$f" ] && echo "$f/" || echo "$f $(cksum < "$f")"; done ); } > "$T/snap.$1"; }
rd() { : > "$T/calls"; snap a; RC=0; PATH="$T/bin:$PATH" TMPDIR="$T/tmp" sh "$RUN" ready --setup "$W/dev-setup.txt" --ticket 3 --pr 4 --head "$RR_H" > "$T/out" 2>&1 || RC=$?; snap b
  [ "$RC" = "$1" ] || fail "exit $RC, not $1"; cmp -s "$T/snap.a" "$T/snap.b" || fail 'origin or the work folder changed'
  ! grep -Eq '^(claude|gh) ' "$T/calls" || fail 'an agent or gh was called'; ! grep -Eq '^git .*(push|clone|commit|update-ref)( |$)' "$T/calls" || fail 'a git call that writes or starts'
  grep -q '^git ' "$T/calls" || fail 'no git call was seen: the check did not run through the stub'
  [ -z "$(ls -A "$T/tmp")" ] || fail "left in the temporary space: $(ls -A "$T/tmp")"; [ ! -d "$W/runs" ] && [ ! -d "$W/agents" ] || fail 'a run or an agent folder was made'; }
rr_good; rd 1; grep -q "^gap " "$T/out" || fail "no gap line with exit 1"
H=$RR_H12; A=pr-4-$H-2; mkdir -p "$T/r/$A"; cp "$T/r/pr-4-$H-1/results.txt" "$T/r/pr-4-$H-1/cases-alpha.xml" "$T/r/$A/"
for r in ROW-002-T1 HOS-001; do rr_put "$A" "faults/$r/control.txt" ROW-001; rr_put "$A" "faults/$r/cases-alpha.xml" "$(rr_cases "$r=fail:x&#10;vid-forbidden-effect: $r" ROW-001=pass)"; done; rr_send "$A"
rd 0; [ "$(cat "$T/out")" = ready ] || fail 'the complete set is not ready'
grep -Eq "^git .*fetch .*refs/heads/main:refs/heads/main $RR_H" "$T/calls" && grep -Eq '^git .*merge-tree' "$T/calls" || fail 'the merge with main was not tried'
echo 'ready-reads-only: ok'
