#!/bin/sh
# Purpose: selftest case — the read of what changed (READ-DELTA): after a whole read, github.sh round-read reads only the items GitHub
# says changed since and gives every line a whole read gives, in order, in both GitHub modes (GitHub auto's round read, GitHub manual's
# --bodies). On GitHub manual's toy and the fake gh, every item at a fixed update time and each change dating its item as GitHub does: a
# ticket with a tree two deep, an open ticket, one closed as completed and not accepted, one closed and accepted with a sub-issue, one at 98
# comments, an issue assigned to the owner, a watch issue, an open and a merged pull request. Through a series of changes — none, a new
# comment, an edited body, a label, a ticket closed then reopened, a new pull request and one merged, a new sub-issue (its parent's date
# untouched), an issue passing 100 comments, a push to an open pull request's branch dating nothing, a sub-issue the read before
# could not read (GitHub manual), an issue moved in from another
# repository (made before the read before), a ticket withdrawn (GitHub manual), an issue deleted and a ticket moved away — each read is
# compared with a whole read made at the same point (the kept read set aside): the same lines. Each read up to the push lists no open
# issues or pull requests and reads again no issue or pull request but those GitHub says changed (inside the overlap, the newest update
# before's too); the pushed branch's pull request is read again; each change after the push makes the read whole. A kept read of another
# form, one past its age and one lost each make the next read whole, and the read after a whole one is not whole. Env: CHECKS.
# selftest-reads: the files checks/github.sh, checks/selftest/fixtures/fake-gh — the read and the fake GitHub it reads
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_READ_TICKETS VID_READ_WHOLE_EVERY 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "read-delta-equal: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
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
  printf 'setup-answered key=github-mode value="%s" words="the toy" at=2026-11-19T09:00:00Z\n' "$1" >> .vid/plan/setup; printf 'gql2 same 1 2026-12-01T09:00:00Z\n' > .vid/tw/read-form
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
for FLAV in auto manual; do
  if [ "$FLAV" = auto ]; then FL=''; else FL=--bodies; fi
  T=$T0/$FLAV; mkdir -p "$T"; world "$FLAV"
  rd "$T/first"; whole "$T/first" || fail "$FLAV: the first read was not whole"; [ -s .vid/round/kept/meta ] || fail "$FLAV: the first read kept nothing"
  chk 'nothing new' delta 12
  com 4 1; at 4 2026-12-02T10:00:00Z; chk 'a new comment' delta '12 4'
  printf 'The work of Ticket B, edited.\n' > "$FAKEGH/issues/4/body"; at 4 2026-12-03T10:00:00Z; chk 'an edited body' delta 4
  printf 'vid:question\n' > "$FAKEGH/issues/9/labels"; at 9 2026-12-04T10:00:00Z; chk 'a label' delta '4 9'
  echo CLOSED > "$FAKEGH/issues/4/state"; at 4 2026-12-05T10:00:00Z; chk 'a ticket closed' delta '9 4'
  echo OPEN > "$FAKEGH/issues/4/state"; at 4 2026-12-06T10:00:00Z; chk 'the ticket reopened' delta 4
  pr 13 br-13 'ticket: #8'; at 13 2026-12-07T10:00:00Z; echo MERGED > "$FAKEGH/prs/11/state"; git -C "$T/code.git" rev-parse refs/heads/br-11 > "$FAKEGH/prs/11/headoid"
  git -C "$T/code.git" rev-parse refs/heads/main > "$FAKEGH/prs/11/merge"; at 11 2026-12-07T10:00:00Z; chk 'a new and a merged pull request' delta '4 11 13'
  mk 14 'A level 2, more' 2; at 14 2026-12-08T10:00:00Z; echo 2026-12-08T10:00:00Z > "$FAKEGH/issues/14/created"; chk 'a new sub-issue' delta '11 13 14'
  com 8 3; at 8 2026-12-09T10:00:00Z; chk 'an issue past 100 comments' delta '14 8'
  awk -F'\t' '$1 == "issue" && $2 == 8 { n = split($4, c, "\001"); print n }' "$T/d" | grep -qx 101 || fail "$FLAV: the issue's 101 comments are not all in its line"
  ( cd "$T/dev" && git checkout -q br-13 && g commit -q --allow-empty -m 'more work' && git push -q origin br-13 && git checkout -q main ) || fail 'no push'
  chk 'a push dating nothing' delta '8 13'; grep -qx q13 "$T/d.al" || fail "$FLAV: the pull request whose branch moved was not read again"
  if [ "$FLAV" = manual ]; then awk '{ print } $1 == "sub" && $4 == 7 { print "unread\tsub\t2\tno answer" }' .vid/round/kept/read > "$T/m" && grep -q '^unread' "$T/m" && cp "$T/m" .vid/round/kept/read || fail 'no unread sub-issue planted'
    chk 'a sub-issue unread before' delta '8 13'; fi
  mk 30 'Moved in'; echo 2026-10-01T09:00:00Z > "$FAKEGH/issues/30/created"; at 30 2026-12-10T10:00:00Z; chk 'an issue moved in' whole
  if [ "$FLAV" = manual ]; then printf 'withdrawn 8 decision=none at=2026-12-10T11:00:00Z\n' >> .vid/tw/log; chk 'a ticket withdrawn' whole; fi
  rm -rf "$FAKEGH/issues/9"; chk 'an issue deleted' whole
  rm -rf "$FAKEGH/issues/5"; chk 'a ticket moved away' whole
  # the kept read: of another form, past its age, lost — each makes the next read whole; the read after a whole one is not
  sed 's/^key [^ ]* /key d0 /' .vid/round/kept/meta > "$T/m" && cp "$T/m" .vid/round/kept/meta; rd "$T/x"; whole "$T/x" || fail "$FLAV: a kept read of another form was used"
  VID_READ_WHOLE_EVERY=0; export VID_READ_WHOLE_EVERY; rd "$T/x"; unset VID_READ_WHOLE_EVERY; whole "$T/x" || fail "$FLAV: a kept read past its age was used"
  rm -rf .vid/round/kept; rd "$T/x"; whole "$T/x" || fail "$FLAV: a lost kept read did not make the read whole"
  rd "$T/x"; ! whole "$T/x" || fail "$FLAV: the read after a whole one was whole again"
done
echo 'read-delta-equal: ok'
