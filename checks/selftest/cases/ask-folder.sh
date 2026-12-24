#!/bin/sh
# Purpose: selftest case — the folder a request is worked out in (docs/specs/THREE-LAYERS-2-SPEC.md, R4 and R5's refusals), in both GitHub modes. Outside the project, the
# spec at HEAD with PLAN.md, no remote, nothing of ViD's records but ticket mode, GitHub manual's form, the closed stages, `asked: <K>` and the request with every
# word added since: no plan block, no ticket, no log, no lock, and no word of the project's address in its git. A draft is made there with no change to the
# project. connect.sh start and end end at once, 0, with no call to GitHub; a hand-in, a hand-in's yes and a request made there are refused. One at a time: the second is
# refused, naming the first; the one that is out gets a new folder, the old one gone, but not while its answer waits. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "ask-folder: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask.sh"
for m in auto manual; do as_toy $m; mkdir -p .vid/tw; echo 'stage-closed 0 | the round' >> .vid/tw/handed; H0=$(git rev-parse HEAD); echo 'x' > .vid/secret; as_rq fix 'own:4' 'own:4'; AS new "$T/rq"; K=1; AS again 1 'and in green too'; [ "$(cat "$T/out")" = 'ask-due 1 — fix what the item says' ] || fail "$m: again"
  as_rq fix 'own:5' 'own:5'; AS new "$T/rq"; find .vid -type f ! -path '.vid/tw/asks/*' | sort | xargs cksum > "$T/s0"; as_folder
  case $F in "$P"/*) fail "$m: the folder is in the project" ;; esac; [ "$(git -C "$F" rev-parse HEAD)" = "$H0" ] && [ -z "$(git -C "$F" remote)" ] && [ -z "$(git -C "$F" status --porcelain)" ] && [ -f "$F/PLAN.md" ] || fail "$m: not the spec at HEAD, alone"
  ! grep -rqsF "$P" "$F/.git" --include=config --include=FETCH_HEAD --include='*.url' || fail "$m: the project's address is in its git"; ! git -C "$F" push -q > /dev/null 2>&1 || fail "$m: a push went out"
  (cd "$F" && find .vid -type f | sort) > "$T/l"; printf '%s\n' .vid/RUN-STATE.md .vid/asked/request .vid/plan/setup .vid/spec-folder .vid/tw/handed | cmp -s - "$T/l" || { cp "$T/l" "$T/out"; fail "$m: more, or less, of the records"; }
  [ "$(cat "$F/.vid/spec-folder")" = 'asked: 1' ] && [ "$(cat "$F/.vid/RUN-STATE.md")" = 'mode: tickets' ] && grep -q '^stage-closed 0 ' "$F/.vid/tw/handed" && grep -q '^want: ' "$F/.vid/asked/request" && grep -q 'and in green too' "$F/.vid/asked/request" || fail "$m: what the folder says"
  # its own calls there: nothing starts, nothing is handed in, no request
  : > "$T/gh/log"; cd "$F"; for c in 'start fix' end; do RC=0; sh "$CHECKS/connect.sh" $c > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && [ ! -s "$T/out" ] && [ ! -s "$T/gh/log" ] || fail "$m: connect.sh $c there (exit $RC)"; done
  for c in 'hand-in 1' 'yes 1 yes'; do RC=0; sh "$CHECKS/change.sh" $c > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] && grep -q 'made by the delivery for one request' "$T/out" && [ ! -s "$T/gh/log" ] || fail "$m: change.sh $c there (exit $RC)"; done; AS list; [ "$RC" = 1 ] || fail "$m: a request's call there"; cd "$P"
  # a draft made there changes nothing here
  as_does "ch_row 'with no sign-in' 'at once, with no sign-in'" "$W"; [ "$(git rev-parse HEAD)" = "$H0" ] && find .vid -type f ! -path '.vid/tw/asks/*' | sort | xargs cksum | cmp -s - "$T/s0" || fail "$m: the project changed"; as_clean 'the writer'
  # one at a time
  AS open 2; [ "$RC" = 1 ] && grep -q 'request 1 is worked on' "$T/err" || fail "$m: two at once (exit $RC)"; AS open 1; [ "$RC" = 1 ] && grep -q 'take 1' "$T/err" && [ -d "$F" ] || fail "$m: sent again over an answer that waits"
  rm "$F/.vid/asked/answer"; F0=$F; as_folder; [ "$F" != "$F0" ] && [ ! -d "$F0" ] && [ "$(as_st 1)" = out ] || fail "$m: sent again, the old folder stays"; AS here 1; [ ! -d "$F" ] || fail "$m: over, and its folder stays"; K=2; as_folder; AS open 9; [ "$RC" = 1 ] || fail "$m: a request that is not there"
  AS here 2; as_clean 'the requests'; done
