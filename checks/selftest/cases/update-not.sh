#!/bin/sh
# Purpose: selftest case — where ViD does not update itself (SELF-UPDATE-SPEC R5 to R7, section 4), checks/update.sh on stand-ins (fixtures/update.sh). A higher
# contract number waits for a person, whose `now` takes it; held at a hotfix or at a tag, one of two installs held, from a local folder and in Codex nothing is
# installed, by `now` neither, and a newer stable version is said once, with why; no claude command, no network, a list that cannot be read, a folder that
# cannot be written: one line or none, exit 0, nothing installed. Env: CHECKS.
# selftest-reads: the files checks/update.sh, checks/lib.sh, checks/net.sh — the script and what it loads
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'chmod u+w "$T/config/vid" 2>/dev/null || :; rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/update.sh"
fail() { echo "update-not: $*" >&2; echo "printed: ${OUT:-}" >&2; cat "$T/err" "$T/calls" "$T/installs" >&2 2>/dev/null; exit 1; }
none() { ! grep -q 'plugin update' "$T/calls" || fail "$1: something was installed"; [ "$RC" = 0 ] || fail "$1: exit $RC"; }
mkdir -p "$T/p"; "$UGIT" init -q "$T/p"; cd "$T/p"
new() { up_new; up_tags 16.0 17.0 17.1 18.0; up_offer 18.0; up_at 2026-12-25T12:00; }
next() { up_at 2026-12-26T12:00; }
# twice <version> <a text that is in the line> <what>: said the first day and not the second, when status still has it, nothing installed
twice() { up "$1" on yes; up "$1" look; case $OUT in *"$2"*) ;; *) fail "$3" ;; esac; [ "$(printf '%s\n' "$OUT" | grep -c .)" = 1 ] || fail "$3: more than one line"; none "$3"; next; up "$1" look; [ -z "$OUT" ] || fail "$3: said again"; up "$1" status; case $OUT in *'the last look, '*"$2"*) ;; *) fail "$3: the next day status no longer says it" ;; esac; }
# the contract number
N=$(sed -n 's/^CONTRACT=\([0-9]*\).*/\1/p' "$CHECKS/lib.sh"); new; up_offer 18.0 $((N + 1)); up_in user 16.0; twice 16.0 "$(up_v 18.0) changes how ViD and DevAgent talk. On each computer that runs DevAgent take it first with /vid:vid-update now" 'a higher contract number'
up 16.0 now; case $OUT in "update: $(up_v 18.0) is installed;"*) ;; *) fail 'now, with a higher contract number' ;; esac
# held at 17.1, and at a tag; one of two installs held
new; up_in user 17.1; twice 17.1 "$(up_v 18.0) is out; this ViD is held at $(up_v 17.1), so it does not update itself; on each computer that runs DevAgent" 'held at a hotfix'; up 17.1 now; none 'now, held at a hotfix'; case $OUT in *'is held at'*) ;; *) fail 'now, held, says nothing' ;; esac
up 17.1 status; case $OUT in *"held at $(up_v 17.1)"*) ;; *) fail 'status does not say that it is held' ;; esac
new; up_in user 16.0; echo "v$(up_v 16.0)" > "$T/ref"; twice 16.0 "this ViD is held at $(up_v 16.0)" 'held at a tag'
new; up_in user 16.0; up_in local 17.1 "$T/p"; twice 16.0 "this ViD is held at $(up_v 17.1)" 'one of two installs held'
new; up_tags 17.0 17.1 17.2; up_in user 17.1; twice 17.1 "$(up_v 17.2), a hotfix of the version you have, is out; this ViD is held" 'a second hotfix'
# from a local folder, and in Codex
yes_() { mkdir -p "$UU"; printf 'on\tx\tyes\n' > "$UU/answer"; }
new; up_plugin "$T/local/vid" "$(up_v 16.0)"; yes_; RC=0; OUT=$(sh "$T/local/vid/checks/update.sh" look 2> "$T/err") || RC=$?; none 'a local folder'; case $OUT in *"this ViD comes from $T/local/vid, so it does not update itself"*) ;; *) fail 'a local folder' ;; esac
new; X=$T/codex/plugins/cache/vid/vid/$(up_v 16.0); up_plugin "$X" "$(up_v 16.0)"; yes_; RC=0; OUT=$(sh "$X/checks/update.sh" look 2> "$T/err") || RC=$?; none Codex; case $OUT in *"$(up_v 18.0) is out; in Codex ViD does not update itself"*'trust the hook of ViD again'*'runs DevAgent'*) ;; *) fail Codex ;; esac
OUT=$(sh "$X/checks/update.sh" newest); [ -z "$OUT" ] || fail 'newest in Codex'
# no claude command: a PATH of links to the system's own programs, without one
new; up_in user 16.0; mkdir -p "$T/sys"; for f in /bin/* /usr/bin/*; do case ${f##*/} in claude) ;; *) [ -e "$T/sys/${f##*/}" ] || ln -s "$f" "$T/sys/${f##*/}" ;; esac; done
mv "$UB/claude" "$T/claude.away"; OP=$PATH; PATH=$UB:$T/sys; twice 16.0 'there is no claude command on this computer' 'no claude command'; PATH=$OP; mv "$T/claude.away" "$UB/claude"
# no network; the list unread; each once a day, tomorrow again
new; up_in user 16.0; echo 'fatal: Could not resolve host' > "$T/net"; up 16.0 on yes; up 16.0 look; [ "$OUT" = 'update: could not look today: fatal: Could not resolve host' ] || fail 'no network'; none 'no network'; up 16.0 look; [ -z "$OUT" ] || fail 'no network: looked twice a day'
next; mv "$T/net" "$T/net.away"; echo x > "$T/badlist"; up 16.0 look; case $OUT in 'update: could not look today: the list of installs could not be read'*) ;; *) fail 'the list unread' ;; esac; none 'the list unread'
# a folder that cannot be written: no question, no look
if [ "$(id -u)" != 0 ]; then new; up_in user 16.0; mkdir -p "$T/config/vid"; chmod a-w "$T/config/vid"; up 16.0 look; [ -z "$OUT" ] && [ "$RC" = 0 ] && [ ! -s "$T/calls" ] || fail 'a folder that cannot be written'
  up 16.0 on yes; case $OUT in *'could not be written'*) ;; *) fail 'an answer that cannot be written' ;; esac; chmod u+w "$T/config/vid"; fi
echo 'update-not: ok'
