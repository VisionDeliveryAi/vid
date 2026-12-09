#!/bin/sh
# Purpose: selftest case — the go-live note every project's README holds from /vid init (templates/README.golive.md, before any mode
# is chosen) says nothing false in any of the three modes: its lead does not claim that /vid deploy enforces items in every mode
# (it names local auto wherever it names /vid deploy or what is enforced); its item 5 does not say deploys happen from the owner's
# hands or not from a session, and says what holds everywhere: no agent holds production credentials of its own, and nothing
# reaches production without the owner's own yes. Skips where the template and the release set are both absent (a project's
# layout). Env: CHECKS.
# selftest-reads: the files templates/README.golive.md — the go-live note
set -eu
fail() { echo "golive-note: $*" >&2; exit 1; }
R=$CHECKS/..; G=$R/templates/README.golive.md
if [ ! -f "$G" ]; then [ -f "$R/docs/PUBLISH-SET" ] || { echo 'needs templates/README.golive.md'; exit 77; }; fail 'the release set is here and the go-live note is not'; fi
lead=$(awk '/^## / { s = 1; next } s && /^1\. / { exit } s' "$G" | tr '\n' ' ')
item5=$(awk '/^5\. / { p = 1 } p && /^6\. / { exit } p' "$G" | tr '\n' ' ')
[ -n "$item5" ] || fail 'the note has no item 5'
if printf '%s' "$lead" | grep -qiE '/vid[: -]*deploy|enforced'; then printf '%s' "$lead" | grep -qi 'local auto' || fail "the lead claims /vid deploy enforces items in every mode: $lead"; fi
printf '%s' "$item5" | grep -qiE 'from your hands|not from a session|owner'"'"'s hands' && fail "item 5 says deploys happen from the owner's hands or not from a session: $item5"
printf '%s' "$item5" | grep -qi 'production credentials' || fail "item 5 does not say no agent holds production credentials of its own: $item5"
printf '%s' "$item5" | grep -qiE 'own yes' || fail "item 5 does not say nothing reaches production without the owner's own yes: $item5"
exit 0
