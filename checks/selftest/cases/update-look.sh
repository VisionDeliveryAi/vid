#!/bin/sh
# Purpose: selftest case — when ViD looks for a new version of itself (SELF-UPDATE-SPEC R1 to R4), checks/update.sh on stand-ins (fixtures/update.sh). The
# question once for a computer, and not once more after a restart; with no answer, or a no, nothing is read; with a yes, nothing before 10:00 Central European
# time and a look from then on, in summer and in winter; one look a day for a project, of two at once one; versions compared as numbers; a hotfix said once.
# A project's copy refuses, and wrong use alone gives another exit than 0. Env: CHECKS.
# selftest-reads: the files checks/update.sh, checks/lib.sh, checks/net.sh — the script and what it loads
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/update.sh"
fail() { echo "update-look: $*" >&2; echo "printed: ${OUT:-}" >&2; cat "$T/err" "$T/calls" >&2 2>/dev/null; exit 1; }
is() { [ "$RC" = 0 ] && [ "$OUT" = "$1" ] || fail "$2 ($RC): not: $1"; }
calls() { grep -c "${1:-.}" "$T/calls" || :; }
mkdir -p "$T/p/sub" "$T/q"; "$UGIT" init -q "$T/p"; "$UGIT" init -q "$T/q"; cd "$T/p"
up_new; up_in user 16.0; up_tags 9.0 16.0; up_offer 16.0; up_at 2026-12-25T12:00
# the question, once, and not where no conversation is there to put it; nothing read before an answer, nor after a no
RC=0; OUT=$(unset CLAUDECODE; sh "$UC/$(up_v 16.0)/checks/update.sh" look 2> "$T/err") || RC=$?; is '' 'a look in a terminal'
up 16.0 look; is 'update: ask' 'the first start'; up 16.0 look; is '' 'a second start asked again'
up 16.0 status; printf '%s\n' "$OUT" | grep -qx 'update: the question whether ViD may update itself on this computer is open' || fail 'status does not say that the question is open'
: > "$T/calls"; up 16.0 look; [ "$(calls)" = 0 ] || fail 'with no answer something was read'
up 16.0 off 'no, thank you'; [ "$RC" = 0 ] || fail off; up 16.0 look; is '' 'after a no'; [ "$(calls)" = 0 ] || fail 'after a no something was read'
up 16.0 on 'yes, please	do'; up 16.0 status; printf '%s\n' "$OUT" | grep -q '^update: the answer is on, since [0-9-]*: "yes, please do"$' || fail 'the answer is not kept with its words'
# the hour, in winter (09:00 UTC) and in summer (08:00 UTC)
for x in '2026-12-26T08:59 no' '2026-12-26T09:00 yes' '2026-12-27T22:59 yes' '2027-07-01T07:59 no' '2027-07-01T08:00 yes'; do up_at "${x% *}"; : > "$T/calls"; up 16.0 look; is '' "with nothing new at ${x% *}"
  [ "$(calls ls-remote)" = "$([ "${x#* }" = yes ] && echo 1 || echo 0)" ] || fail "at ${x% *} UTC: $(calls ls-remote) looks, not as ${x#* } says"; done
# one a day for a project, from a folder in it too; another project looks for itself; the next day once more; of three at once one
: > "$T/calls"; up 16.0 look; (cd sub && sh "$UC/$(up_v 16.0)/checks/update.sh" look); [ "$(calls)" = 0 ] || fail 'a second look the same day'
cd "$T/q"; up 16.0 look; [ "$(calls ls-remote)" = 1 ] || fail 'another project did not look for itself'; cd "$T/p"
up_at 2027-07-02T09:00; : > "$T/calls"; for i in 1 2 3; do sh "$UC/$(up_v 16.0)/checks/update.sh" look > "$T/o$i" 2>&1 & done; wait; [ "$(calls ls-remote)" = 1 ] || fail "of three at once $(calls ls-remote) looked"
[ "$(ls "$UU/day")" = 2027-07-02 ] || fail "the days before are kept: $(ls "$UU/day")"
# 9.0 is lower than 16.0; 16.10 is higher than 16.9, and a hotfix, said once
up_tags 9.0 16.0 16.9 16.10; up_at 2027-07-03T09:00; up 16.0 look; is "update: $(up_v 16.10) is a hotfix of the version you have; it is taken by hand" 'a hotfix'
up_at 2027-07-04T09:00; up 16.0 look; is '' 'the same hotfix said again'; up_tags 16.0 16.10 16.11; up_at 2027-07-05T09:00; up 16.0 look; case $OUT in *16.11*) ;; *) fail 'a later hotfix was not said' ;; esac
! grep -q 'plugin update' "$T/calls" || fail 'a hotfix was installed'
up 16.0 now; case $OUT in *"$(up_v 16.11) is a hotfix"*"$(up_v 16.0) is the newest stable version"*) ;; *) fail 'now, with a hotfix out' ;; esac
# a project's copy, and wrong use
mkdir -p "$T/p/checks"; cp "$CHECKS/update.sh" "$CHECKS/lib.sh" "$CHECKS/net.sh" "$T/p/checks/"; RC=0; sh checks/update.sh look > "$T/o" 2>&1 || RC=$?; [ "$RC" = 2 ] && [ "$(grep -c . "$T/o")" = 1 ] && grep -q "a project's copy" "$T/o" || fail "a project's copy did not refuse in one line"
for a in '' 'on' 'on|  ' 'look|x' 'other'; do if ( IFS='|'; set -f; set -- $a; sh "$UC/$(up_v 16.0)/checks/update.sh" "$@" > /dev/null 2>&1 ); then fail "taken: update.sh $a"; fi; done
# with the self-test's CHECKS and no stand-ins it does nothing
mv "$UU" "$T/before"; ( unset VID_UPDATE_TEST; sh "$UC/$(up_v 16.0)/checks/update.sh" look ) > "$T/o"; [ ! -s "$T/o" ] && [ ! -e "$UU" ] || fail 'under the self-test, with no stand-ins, it asked'
echo 'update-look: ok'
