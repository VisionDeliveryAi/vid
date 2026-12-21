#!/bin/sh
# Purpose: selftest case — in GitHub manual a ticket closed and accepted is never read again (READ-DELTA). On the toy and the fake gh of
# read-delta-equal: ticket 6 closed with a sub-issue and accepted (.vid/decide/merges), ticket 5 closed as completed and not accepted,
# ticket 4 open. The first read (whole) reads them all; after it no read — of what changed, nor a whole one as the safety net — asks
# GitHub for ticket 6 or its sub-issue (no alias t6, s6, c6, i6), even once both are commented, and each gives ticket 6's lines and its
# sub-issue's as the first read gave them. Ticket 5, unchanged, is not read again; ticket 4, once closed, is read (its comments in its
# issue line), then, once past the overlap, not again until GitHub says it changed. A read with the kept read lost reads ticket 6 again. Env: CHECKS.
# selftest-reads: the files checks/github.sh, checks/selftest/fixtures/fake-gh — the read and the fake GitHub it reads
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_READ_TICKETS VID_READ_WHOLE_EVERY 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "read-delta-accepted: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
# mk <n> <title> [<parent>]: an issue in the fake's folder, open, dated at the base; com <n> <k>: k comments more; at <n> <UTC>: its date
mk() { d=$FAKEGH/issues/$1; mkdir -p "$d/comments"; printf '%s' "$2" > "$d/title"; printf 'The work of %s.\n\nIts second paragraph.\n' "$2" > "$d/body"; echo OPEN > "$d/state"
  echo toy > "$d/author"; echo 2026-11-01T09:00:00Z > "$d/updated"; [ -z "${3:-}" ] || printf '%s' "$3" > "$d/parent"; [ "$(cat "$FAKEGH/next" 2>/dev/null || echo 0)" -ge "$1" ] || echo "$1" > "$FAKEGH/next"; }
com() { d=$FAKEGH/issues/$1; [ -d "$d" ] || d=$FAKEGH/prs/$1; k=$(ls "$d/comments" | grep -c . || true); i=1; while [ "$i" -le "$2" ]; do printf 'Comment %s on #%s\nits second line\n' "$((k + i))" "$1" > "$d/comments/$((k + i))"; i=$((i + 1)); done; }
at() { d=$FAKEGH/issues/$1; [ -d "$d" ] || d=$FAKEGH/prs/$1; echo "$2" > "$d/updated"; }
# pr <n> <branch> <body first line>: an open pull request on a pushed branch
pr() { ( cd "$T/dev" && git checkout -q -b "$2" main && g commit -q --allow-empty -m "work on $2" && git push -q origin "$2" && git checkout -q main ) || fail "no branch $2"
  d=$FAKEGH/prs/$1; mkdir -p "$d/comments"; echo "pull request $1" > "$d/title"; printf '%s\nmore of it\n' "$3" > "$d/body"; echo "$2" > "$d/head"; echo main > "$d/base"
  echo OPEN > "$d/state"; echo false > "$d/draft"; echo dev > "$d/author"; echo 2026-11-01T09:00:00Z > "$d/updated"; [ "$(cat "$FAKEGH/next")" -ge "$1" ] || echo "$1" > "$FAKEGH/next"; }
# rd <out>: the read, its gh calls in <out>.log and its batched aliases in <out>.al
rd() { : > "$FAKEGH/log"; : > "$FAKEGH/gql-aliases"; RC=0; sh "$CHECKS/github.sh" round-read $FL > "$1" 2> "$T/err" || RC=$?; cp "$FAKEGH/log" "$1.log"; tr ' ' '\n' < "$FAKEGH/gql-aliases" | grep . | sort -u > "$1.al" || :
  [ "$RC" = 0 ] || { cp "$T/err" "$T/out"; fail "$FLAV: round-read $FL exited $RC"; }; }
whole() { grep -qE '^gh (issue list -R owner/code --state open|pr list -R owner/code --state open --limit 200)' "$1.log"; }
# chk <label> <delta|whole> [<numbers it may read again>]: the read, then a whole read at the same point with the kept read set aside: the
# same lines; a delta read lists no open items and reads again (aliases i<n>, q<n>) no item but those named
chk() { rd "$T/d"; rm -rf "$T/kept"; cp -R .vid/round/kept "$T/kept"; rm -rf .vid/round/kept; rd "$T/w"; rm -rf .vid/round/kept; cp -R "$T/kept" .vid/round/kept
  cmp -s "$T/d" "$T/w" || { diff "$T/w" "$T/d" > "$T/out" || :; fail "$FLAV, $1: the read of what changed gives other lines than a whole read (< whole, > it)"; }
  if [ "$2" = delta ]; then ! whole "$T/d" || { grep -E '^gh (issue|pr) list' "$T/d.log" > "$T/out"; fail "$FLAV, $1: the read listed every open item"; }
    for a in $(grep -E '^[iq][0-9]+$' "$T/d.al" || :); do case " ${3:-} " in *" ${a#?} "*) ;; *) echo "$a" > "$T/out"; fail "$FLAV, $1: the read read again an item GitHub did not say changed" ;; esac; done
  else whole "$T/d" || { cp "$T/d.log" "$T/out"; fail "$FLAV, $1: the read was not whole"; }; fi
  [ -s "$T/w" ] || fail "$FLAV, $1: an empty read"; }
world() {
  mn_project "$T/p"; printf 'mode: tickets\nplan: required\nrun: waiting\n' > .vid/RUN-STATE.md
  printf 'setup-answered key=github-mode value="%s" words="the toy" at=2026-11-19T09:00:00Z\n' "$1" >> .vid/plan/setup; printf 'gql1 same 1 2026-12-01T09:00:00Z\n' > .vid/tw/read-form
  mkdir -p .vid/decide; : > .vid/tw/log; echo 0 > "$FAKEGH/next"
  mk 1 'Ticket A'; mk 2 'A level 1' 1; mk 3 'A level 2' 2; mk 4 'Ticket B'; mk 5 'Ticket C'; echo CLOSED > "$FAKEGH/issues/5/state"; com 5 3
  mk 6 'Ticket D'; echo CLOSED > "$FAKEGH/issues/6/state"; mk 7 'D child' 6; mk 8 'Ticket E'; com 8 98
  mk 9 'A question for the owner'; printf 'toy\n' > "$FAKEGH/issues/9/assignees"; printf 'Which port?\n\nThe service one.\n' > "$FAKEGH/issues/9/body"
  mk 10 'A finding'; printf 'vid:watch\n' > "$FAKEGH/issues/10/labels"
  pr 11 br-11 'ticket: #1'; com 11 2; pr 12 br-12 'ticket: #4'; ( cd "$T/dev" && git merge -q --no-ff -m 'merge 12' br-12 && git push -q origin main ) || fail 'no merge'
  git -C "$T/code.git" rev-parse refs/heads/br-12 > "$FAKEGH/prs/12/headoid"; git -C "$T/code.git" rev-parse refs/heads/main > "$FAKEGH/prs/12/merge"; echo MERGED > "$FAKEGH/prs/12/state"
  for n in 1 4 5 6 8; do printf 'published %s kind=step step=S%s rows=ROW-001 at=2026-11-01T09:00:00Z\n' "$n" "$n" >> .vid/tw/log; done
  printf '12\t6\t%s\t2026-11-02T09:00:00Z\n' "$(cat "$FAKEGH/prs/12/merge")" > .vid/decide/merges
  at 12 2026-12-01T09:00:00Z   # the newest update, read again by each read inside the overlap
}
FLAV=manual; FL=--bodies; T=$T0/manual; mkdir -p "$T"; world manual
TB=$(printf '\t')
six() { grep -E "^(ticket|body)${TB}6${TB}|^sub${TB}6${TB}|^unread${TB}[a-z]+${TB}6${TB}" "$1"; }
no() { for a; do ! grep -qx "$a" "$T/r.al" || { cp "$T/r.al" "$T/out"; fail "$L: the read asked GitHub for $a"; }; done; }
rd "$T/first"; whole "$T/first" || fail 'the first read was not whole'; six "$T/first" > "$T/six"
grep -q "^sub${TB}6${TB}6${TB}7${TB}" "$T/six" || { cp "$T/first" "$T/out"; fail 'the first read holds no line of the accepted ticket'"'"'s sub-issue'; }
grep -qx t6 "$T/first.al" || fail 'the first read did not read the accepted ticket'
L='nothing new'; rd "$T/r"; ! whole "$T/r" || fail "$L: a whole read"; no t6 s6 c6 i6 t5 s5 c5 i5 t4; six "$T/r" | cmp -s - "$T/six" || fail "$L: the accepted ticket's lines changed"
com 6 1; at 6 2026-12-02T10:00:00Z; com 7 1; at 7 2026-12-02T10:00:00Z
L='the accepted ticket commented'; rd "$T/r"; ! whole "$T/r" || fail "$L: a whole read"; no t6 s6 c6 i6 t5 c5; six "$T/r" | cmp -s - "$T/six" || fail "$L: the accepted ticket's lines changed"
L='the safety net'; VID_READ_WHOLE_EVERY=0; export VID_READ_WHOLE_EVERY; rd "$T/r"; unset VID_READ_WHOLE_EVERY; whole "$T/r" || fail "$L: not whole"; no t6 s6 c6 i6
six "$T/r" | cmp -s - "$T/six" || fail "$L: the accepted ticket's lines changed"
echo CLOSED > "$FAKEGH/issues/4/state"; at 4 2026-12-03T10:00:00Z
L='ticket 4 closed'; rd "$T/r"; ! whole "$T/r" || fail "$L: a whole read"; grep -qx t4 "$T/r.al" || fail "$L: the closed ticket was not read"
grep -q "^issue${TB}4${TB}" "$T/r" || { cp "$T/r" "$T/out"; fail "$L: no issue line with its comments"; }; no t6 s6 i6
at 9 2026-12-04T10:00:00Z; rd "$T/r"   # ticket 4 still inside the overlap
L='after ticket 4 closed'; rd "$T/r"; no t4 t6 s6; grep -q "^issue${TB}4${TB}" "$T/r" || fail "$L: the closed ticket's issue line is gone"
com 4 1; at 4 2026-12-05T10:00:00Z; L='ticket 4 commented'; rd "$T/r"; grep -qx t4 "$T/r.al" || fail "$L: the changed closed ticket was not read"; no t6 s6
rm -rf .vid/round/kept; L='the kept read lost'; rd "$T/r"; whole "$T/r" && grep -qx t6 "$T/r.al" || fail "$L: the accepted ticket was not read"
echo 'read-delta-accepted: ok'
