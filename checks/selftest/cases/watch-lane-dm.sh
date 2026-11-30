#!/bin/sh
# Purpose: selftest case — ENGINEERS-WATCH EW-0, DevAgent's side, on the stand-in GitHub: DevAgent's two open-issue reads a limit can cut
# leave the watch issues out (`--search "-label:<prefix>watch"`, the label quoted when it holds `:`). Behind 250 newer open watch issues,
# each with a `Question:` comment, a `XX: ` comment and a `vid: claimed` line, a nameless DevAgent's next (empty prefix) and a named one's
# (prefix vid:) still list their ticket, and nothing else; with 1,100 newer open watch issues, a stop posts `vid: stopped` on the marked
# ticket and on no watch issue. Each of the three is red on its own before EW-0 (the ticket cut from that read's limit). Skips where
# devagent/ is absent. Env: CHECKS.
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "watch-lane-dm: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; G1=$FAKEGH; g() { gh "$@" > /dev/null; }
cm() { printf '%s\n' "$2" > "$T/c"; g issue comment "$1" -R owner/code --body-file "$T/c"; }
# mkw <first> <last> <label>: open watch issues, made in the stand-in's folder as its issue create makes them, each with three comments
mkw() { i=$1; while [ "$i" -le "$2" ]; do d=$FAKEGH/issues/$i; mkdir -p "$d/comments"; printf 'watch %s' "$i" > "$d/title"; printf 'vid: watch finding\nkind: question\n' > "$d/body"
    echo OPEN > "$d/state"; echo eve > "$d/author"; printf '%s\n' "$3" > "$d/labels"; printf 'Question: is this read? %s\n' "$i" > "$d/comments/1"; printf 'XX: a note\n' > "$d/comments/2"
    printf 'vid: claimed\nby: DM\n' > "$d/comments/3"; i=$((i + 1)); done; echo "$2" > "$FAKEGH/next"; }
heads() { for k in $(ls "$FAKEGH/issues/$1/comments" 2>/dev/null | sort -n); do head -n 1 "$FAKEGH/issues/$1/comments/$k"; done; }
# a nameless DevAgent (a job note, empty prefix): its ticket, #1, behind 250 newer watch issues
W=$T/w0; mkdir -p "$W"; printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 3600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$W" > "$W/dm-note.txt"
g issue create -R owner/code --title t1 --body x --label ticket; mkw 2 251 watch
RC=0; DM_WORK=$W sh "$DM" next > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the nameless next failed ($RC)"
[ "$(cat "$T/out")" = 'claim 1' ] || fail "a nameless next behind 250 newer watch issues did not print claim 1 alone"
grep -F 'issue list' "$FAKEGH/log" | grep -qF -- '--search -label:watch' || fail "the nameless next's issue list does not search -label:watch: $(grep -F 'issue list' "$FAKEGH/log" | tail -n 1)"
# a named DevAgent (the registry, prefix vid:), in a stand-in GitHub of its own: its ticket, #2, behind 250 newer watch issues
mkdir -p "$T/gh2"; echo owner/code > "$T/gh2/repo"; echo "$T/code.git" > "$T/gh2/remote"; FAKEGH=$T/gh2; export FAKEGH
printf 'vid: registry\nlabels-prefix: vid:\ndevagent-form: 1\ndevagent: toy-a | token: toy-a | engineer: ann | time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit: 500\n' > "$T/reg"
g issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label vid:registry; g issue create -R owner/code --title t2 --body x --label vid:ticket,vid:dev-toy-a
mkw 3 252 vid:watch
mkdir -p "$T/wa"; RC=0; (cd "$T/wa" && sh "$DM" here owner/code toy-a) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here owner/code toy-a failed ($RC)"
RC=0; (cd "$T/wa" && DM_WORK=$T/wa sh "$DM" next) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the named next failed ($RC)"
[ "$(cat "$T/out")" = 'claim 2' ] || fail "a named next behind 250 newer watch issues did not print claim 2 alone"
grep -F 'issue list' "$FAKEGH/log" | grep -qF -- '--search -label:"vid:watch"' || fail "the named next's issue list does not search -label:\"vid:watch\": $(grep -F 'issue list' "$FAKEGH/log" | tail -n 1)"
# the stop, back on the nameless one's GitHub: its marked ticket behind 1,100 newer watch issues
FAKEGH=$G1; export FAKEGH; cm 1 "$(printf 'vid: claimed\nby: DM')"; mkw 252 1101 watch
mkdir -p "$W/clones"; git clone -q "$T/code.git" "$W/clones/dm"
RC=0; DM_WORK=$W sh "$DM" stopped 'the stop of the case' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "stopped failed ($RC)"
[ "$(heads 1 | grep -c '^vid: stopped ' || true)" = 1 ] || fail "the marked ticket behind 1,100 newer watch issues got $(heads 1 | grep -c '^vid: stopped ' || true) stop comments, not 1"
for n in 2 600 1101; do ! heads "$n" | grep -q '^vid: stopped' || fail "a stop was said on the watch issue #$n"; done
exit 0
