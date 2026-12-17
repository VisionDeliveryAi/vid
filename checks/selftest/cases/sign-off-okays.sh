#!/bin/sh
# Purpose: selftest case — each sign-off of a deploy gate holds its own okay alone (docs/specs/R12-SMALL-SPEC.md, P8-4), checks/close.sh owed and deploy on stage 1's toy and
# the fake gh, in GitHub auto and in GitHub manual, where the spec at the applied commit is the one read. Gate 2, unsigned: no staging okay, and `deploy staging` names who
# signs what. Gate 1: no rehearsal okay, and no production okay. Gate 3: the rehearsal goes, and neither the production okay nor `deploy production` does, the owner's yes
# given or not. Each goes once the row is signed, and, in GitHub manual, only once the signature is applied. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}" "$T.k" "$T.m"' EXIT
fail() { echo "sign-off-okays ($MD): $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
MD=auto; . "$CHECKS/selftest/fixtures/sign-off.sh"
W='ROW-099 waits for the records owner to sign the signed release form'
man() { [ "$MD" = manual ]; }; ap() { ! man || so_apply; }
# put <gate> [<date>]: the row at that gate, as the team has it; late <gate> <owed line>: in GitHub manual a signature not applied yet lets nothing go
put() { so_row ROW-099 "$@"; ap; }
late() { ! man || { so_row ROW-099 "$1" 2026-12-10; cs owed; no "$2"; }; }
deploys() { RC=0; sh "$CS" deploy "$@" > "$T/out" 2>&1 || RC=$?; }
refused() { _rw=$1; shift; k0=$(ls "$G/issues" | grep -c .); a0=$(grep -c . .vid/decide/queue/answers || :); deploys "$@"; [ "$RC" = 1 ] && grep -qxF "refused $_rw$W" "$T/out" || fail "deploy $* is not refused for the sign-off"
  [ "$(ls "$G/issues" | grep -c .)" = "$k0" ] && [ "$(grep -c . .vid/decide/queue/answers || :)" = "$a0" ] || fail "deploy $* posted or recorded something"; }
ok_cl; cp -pR "$T" "$T.m"
for MD in auto manual; do cd /; rm -rf "${T:?}"; cp -pR "$T.m" "$T"; cd "$T/toy"; ! man || te_manual
  # the staging okay: gate 2 alone
  cs owed; ok '^okay staging 1$'; for n in 1 3; do put "/vid deploy gate $n"; cs owed; ok '^okay staging 1$'; done; put 'stage 1'; cs owed; ok '^okay staging 1$'
  put '/vid deploy gate 2'; cs owed; no '^okay staging'; refused 'staging: stage 1: ' staging; refused 'staging: stage 1: ' staging 1
  late '/vid deploy gate 2' '^okay staging'; put '/vid deploy gate 2' 2026-12-10; cs owed; ok '^okay staging 1$'
  # the rehearsal okay: gate 1 alone
  mkdir -p "$K/d1" "$K/cs" "$K/cr"; : > "$K/d1/passed"; : > "$K/cs/passed"; : > "$K/cs/done"; printf 'issue\t89\ncommit\t%s\nasked\t2026-11-09T11:30:00Z\n' "$X" > "$K/d1/ask"; tw_hand "stage-closed 1 | stand-in: RM at $(printf %.12s "$X") candidate ${K##*/}"
  for n in 2 3; do put "/vid deploy gate $n"; cs owed; ok '^okay rehearsal 1$'; done; put '/vid deploy gate 1'; cs owed; no '^okay rehearsal'; cs okay --rehearsal 1; [ "$RC" != 0 ] || fail 'the rehearsal okay was posted'
  late '/vid deploy gate 1' '^okay rehearsal'; put '/vid deploy gate 1' 2026-12-10; cs owed; ok '^okay rehearsal 1$'
  # the production okay: gates 1 and 3. Before the yes, `deploy production` is refused for it, and records no yes; the owner's yes given, the okay still waits
  reh 1; cs owed; ok '^okay production 1$'; put '/vid deploy gate 2'; cs owed; ok '^okay production 1$'
  for n in 1 3; do put "/vid deploy gate $n"; cs owed; no '^okay production'; cs okay --production 1; [ "$RC" != 0 ] || fail 'the production okay was posted'
    cp .vid/decide/queue/answers "$T/an"; grep -v 'production:' "$T/an" > .vid/decide/queue/answers || :; refused 'production: ' production 'deploy it'; cat "$T/an" > .vid/decide/queue/answers
    late "/vid deploy gate $n" '^okay production'; put "/vid deploy gate $n" 2026-12-10; cs owed; ok '^okay production 1$'; done
done
echo 'sign-off-okays: ok'
