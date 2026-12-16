#!/bin/sh
# Purpose: selftest case — the start and ViD's own records repository (RECORDS-REPO R1). On fixtures/records.sh's project in GitHub auto,
# no state-repo: set: with no approved plan and nothing saved (state-repo-saved has the saved one) the start is refused, naming the setting, with nothing restored, taken, pushed or made; with
# a plan approved before this release it goes on as before, its records and its lock at the spec repository, and prints one line after
# the access check naming who can open that repository (with the read failing, the line without names), asking nothing; a state-repo: naming
# the spec repository itself counts as none set. In GitHub manual the old refusal stands, whatever is approved, and no such line is
# printed; nor with a state-repo: set. Read: the collaborators' read passes the allow list for the spec repository alone, as a GET, inside
# its own subcommand. Env: CHECKS.
# selftest-reads: the files checks/github.sh — the script it reads by name
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"
fail() { echo "state-repo-auto-start: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
# a new project: refused
rr_project "$T/n" not; gh_wclear; find .vid -type f | sort | xargs cksum > "$T/b"
C start; [ "$RC" = 1 ] || fail "a project with no approved plan and no state-repo: started (exit $RC)"
grep -q '^connect mode: .*no state-repo:.*setup state-repo' "$T/out" || fail 'the refusal does not name the setting and how to answer it'
grep -q '^connect \(records\|lock\)' "$T/out" && fail 'the refused start restored or took the lock'
[ ! -s "$T/gh/writes" ] || fail "the refused start wrote to GitHub: $(cat "$T/gh/writes")"
find .vid -type f | sort | xargs cksum | cmp -s - "$T/b" || fail 'the refused start wrote in .vid/'
# the spec repository's own name counts as none set
echo 'state-repo: Owner/Code-Spec' >> .vid/tw/settings; C start; [ "$RC" = 1 ] && grep -q 'no state-repo:' "$T/out" || fail 'a state-repo: naming the spec repository is not read as none set'
# a project from before: the line, and the start goes on at the old place
rr_project "$T/o"; printf 'ana\nben\ncarl\n' > "$T/gh/collaborators"; C start; [ "$RC" = 0 ] && grep -qx 'connect: ready' "$T/out" || fail "an approved project from before this release did not start (exit $RC)"
L=$(grep '^connect records-place: ' "$T/out") && [ "$(printf '%s\n' "$L" | grep -c .)" = 1 ] || fail 'the start printed not one records-place line'
case $L in *'are in the spec repository owner/code-spec, which 3 accounts can open: ana, ben, carl.'*'for example owner/code-vid-state'*) ;; *) fail 'the line does not name who can open the records, or no example' ;; esac
[ "$(grep -n '^connect records-place' "$T/out" | cut -d: -f1)" -gt "$(grep -n '^connect access: ok' "$T/out" | cut -d: -f1)" ] || fail 'the line is not after the access check'
[ -n "$(rr_lock owner/code-spec)" ] || fail 'the lock is not at the spec repository'; C end; [ "$RC" = 0 ] && [ -n "$(rr_head owner/code-spec)" ] || fail 'the end did not save at the spec repository'
[ ! -d "$(rr_at owner/code-vid-state)" ] || fail 'a repository nobody named was made'
echo 'HTTP 403: Must have push access' > "$T/gh/collaborators-fail"; C start; [ "$RC" = 0 ] || fail 'with the accounts unread the start did not go on'
grep -q '^connect records-place: .*which everyone who can open that repository can read' "$T/out" || fail 'with the accounts unread the line does not say so'; C end
echo 'state-repo: Owner/Code-Spec' >> .vid/tw/settings; C start; [ "$RC" = 0 ] && grep -q '^connect records-place: ' "$T/out" || fail 'a state-repo: naming the spec repository ends an older project'"'"'s start, or hides the line'; C end
# with its own repository, no line; GitHub manual, the old refusal and no line
for b in records lock; do git --git-dir="$(rr_at owner/code-spec)" update-ref -d refs/heads/vid-state/$b; done   # the older project's, of this same toy GitHub
rr_project "$T/own"; echo 'state-repo: owner/vid-state' >> .vid/tw/settings; C start; [ "$RC" = 0 ] && ! grep -q 'records-place' "$T/out" || fail 'with a state-repo: set the start prints the line, or ends'; C end
rr_project "$T/m"; printf 'setup-answered key=github-mode value="manual" words="the toy" at=2026-11-03T12:00:00Z\n' >> .vid/plan/setup
C start; [ "$RC" = 1 ] && grep -q "GitHub manual keeps ViD's lock and records in its own state repository" "$T/out" && ! grep -q 'records-place' "$T/out" || fail 'in GitHub manual the refusal is not the one before'
# the allow list
G=$CHECKS/github.sh; [ "$(grep -c 'COLREAD=yes ghc' "$G")" = 1 ] && grep -q "^REPO=''.* COLREAD=''" "$G" || fail 'the collaborators'"'"' read has not one caller, or its switch can come from the environment'
echo 'state-repo-auto-start: ok'
