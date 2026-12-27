#!/bin/sh
# Purpose: selftest case — the install of a new stable version (SELF-UPDATE-SPEC R4, R5), checks/update.sh on stand-ins (fixtures/update.sh). 16.0 goes to
# 17.0 with the hotfix 17.1 out, by itself and by `now`, and 17.1 is said at once. Every install that applies here is updated, each by its scope: the person's listed
# before this project's local one; another project's is left alone. One left behind is caught up; one that stays behind, though its command said it worked, is named,
# and then nothing is called installed and `newest` names nothing. A hotfix on main by mistake, or main behind its tag, installs nothing. An old conversation, whose
# folder is no longer the installed one, looks again the next day. Env: CHECKS.
# selftest-reads: the files checks/update.sh, checks/lib.sh, checks/net.sh — the script and what it loads
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/update.sh"
fail() { echo "update-install: $*" >&2; echo "printed: ${OUT:-}" >&2; cat "$T/err" "$T/calls" "$T/installs" >&2 2>/dev/null; exit 1; }
at() { awk -F'\t' -v s="$1" -v p="${2:--}" '$1 == s && $3 == p { sub(/^0\.26\.12\./, "", $2); print $2 }' "$T/installs"; }
NEW="update: $(up_v 17.0) is installed; this conversation goes on with $(up_v 16.0). The new one is used from your next conversation, or here once no step is under way: type /reload-plugins, then the ViD command again."
HOT="update: $(up_v 17.1) is a hotfix of the version you have; it is taken by hand"
mkdir -p "$T/p" "$T/q"; for x in p q; do "$UGIT" init -q "$T/$x"; done; cd "$T/p"
new() { up_new; up_tags 15.0 16.0 17.0 17.1; up_offer 17.0; up_at 2026-12-25T12:00; }
# the person's install alone, by itself and by now
for how in look now; do new; up_in user 16.0; [ "$how" = now ] || up 16.0 on yes; up 16.0 "$how"; [ "$RC" = 0 ] && [ "$OUT" = "$NEW
$HOT" ] || fail "16.0 with 17.0 and 17.1 out, $how ($RC)"; [ "$(at user)" = 17.0 ] || fail "$how installed $(at user)"; done
up 16.0 newest; [ "$OUT" = "$UC/$(up_v 17.0)" ] || fail 'newest does not name the new folder'; up 17.0 newest; [ -z "$OUT" ] || fail 'newest names its own version'
# the folder gone, though the list shows the version
mv "$UC/$(up_v 17.0)" "$T/gone"; up 16.0 newest; [ -z "$OUT" ] || fail 'newest names a folder that is not there'
# the same conversation the next day: its install found though its own folder is the old one; the next stable version is installed
new; up_in user 16.0; up 16.0 on yes; up 16.0 look; up_at 2026-12-26T12:00; : > "$T/calls"; up 16.0 look; [ -z "$OUT" ] && grep -q ls-remote "$T/calls" || fail 'the old conversation, nothing new the next day'
up_tags 16.0 17.0 17.1 18.0; up_offer 18.0; up_at 2026-12-27T12:00; up 16.0 look; case $OUT in "update: $(up_v 18.0) is installed; this conversation goes on with $(up_v 16.0)."*) ;; *) fail 'the old conversation did not install 18.0' ;; esac
# the person's install listed before this project's local one, and another project's
new; up_in user 16.0; up_in local 16.0 "$T/p"; up_in project 15.0 "$T/p"; up_in local 15.0 "$T/q"; up 16.0 now; case $OUT in "$NEW"*) ;; *) fail 'three installs that apply' ;; esac
[ "$(at user) $(at local "$T/p") $(at project "$T/p") $(at local "$T/q")" = '17.0 17.0 17.0 15.0' ] || fail "the installs: $(at user) $(at local "$T/p") $(at project "$T/p") $(at local "$T/q")"
up 16.0 status; case $OUT in *"$(up_v 17.0) (the person's), $(up_v 17.0) (this project's own, local), $(up_v 17.0) (this project's own, project)"*) ;; *) fail 'status does not name each install' ;; esac
# one left behind is caught up, by a conversation on the new version already
new; up_in user 17.0; up_in local 16.0 "$T/p"; up 17.0 now; [ "$OUT" = "update: $(up_v 17.0) is now in every install of ViD here
$HOT" ] && [ "$(at local "$T/p")" = 17.0 ] || fail 'the one left behind'; ! grep -q 'scope user' "$T/calls" || fail 'the one that had it was updated again'
# one that stays behind: its command says it worked, or fails; nothing is called installed
for x in stay fail; do for s in user local; do new; up_in user 16.0; up_in local 16.0 "$T/p"; echo "$s" > "$T/$x"; up 16.0 now
  case $OUT in "update: $(up_v 17.0) could not be installed: $([ $s = user ] && echo "the person's install" || echo "this project's own install (local)") is at $(up_v 16.0)"*) ;; *) fail "$x, $s" ;; esac
  [ "$x" = stay ] || case $OUT in *'no space left'*) ;; *) fail 'the reason is not said' ;; esac; case $OUT in *'is installed'*) fail "$x, $s: said to be installed" ;; esac
  up 16.0 newest; [ -z "$OUT" ] || fail "$x, $s: newest names a folder"; done; done
# main holds a hotfix, or lags its tag: nothing installed, said once
for o in 17.1 16.0; do new; up_in user 16.0; up_offer "$o"; up 16.0 on yes; up 16.0 look; [ "$OUT" = "update: $(up_v 17.0) is out, but the marketplace offers $(up_v "$o"), so nothing is installed" ] && [ "$(at user)" = 16.0 ] || fail "main at $o"
  up_at 2026-12-26T12:00; up 16.0 look; [ -z "$OUT" ] || fail "main at $o: said again the next day"; done
# main behind the newest tag and below one of the installs: that one is not taken down
new; up_tags 16.0 17.0 18.0; up_in user 18.0; up_in local 16.0 "$T/p"; up 16.0 now; [ "$OUT" = "update: $(up_v 18.0) is out, but the marketplace offers $(up_v 17.0), so nothing is installed" ] && [ "$(at user) $(at local "$T/p")" = '18.0 16.0' ] || fail 'an install above what is offered'
# in a git worktree of the project the project's own install is this one's
new; up_in local 16.0 "$T/p"; "$UGIT" -c user.name=a -c user.email=a@b commit -q --allow-empty -m a; "$UGIT" worktree add -q "$T/wt" 2> /dev/null; cd "$T/wt"; up 16.0 now; cd "$T/p"; [ "$(at local "$T/p")" = 17.0 ] || fail 'from a worktree'
echo 'update-install: ok'
