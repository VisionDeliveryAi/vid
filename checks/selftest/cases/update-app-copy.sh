#!/bin/sh
# Purpose: selftest case — ViD's own update without `claude` on the PATH (AUTO-START-SPEC R6), checks/update.sh on stand-ins (fixtures/update.sh). The desktop app's
# copy, the file CLAUDE_CODE_EXECPATH names, in a folder with spaces, does the look, the install, `status` and `newest`; the one on the PATH goes first. With no
# yes nothing is installed or read. The file gone, not executable, a folder, not a whole path, or the variable not set: each new stable version is said once, with what to type, nothing
# is installed; a hotfix once; held stays held. An install that fails on two days is said on both, with what to do; `now` does not promise tomorrow. The person's
# real answer, real plugins and real folders are never reached. Env: CHECKS.
# selftest-reads: the files checks/update.sh, checks/lib.sh, checks/net.sh — the script and what it loads
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
RA=${XDG_CONFIG_HOME:-${HOME:-/-}/.config}/vid/update/answer; RP=${CLAUDE_CONFIG_DIR:-${HOME:-/-}/.claude}/plugins; real() { cksum "$RA" "$RP/installed_plugins.json" "$RP/known_marketplaces.json" 2> /dev/null || :; }; REAL=$(real)
. "$CHECKS/selftest/fixtures/update.sh"
fail() { echo "update-app-copy: $*" >&2; echo "printed: ${OUT:-}" >&2; cat "$T/err" "$T/calls" "$T/installs" >&2 2>/dev/null; exit 1; }
at() { awk -F'\t' '$1 == "user" { sub(/^0\.26\.12\./, "", $2); print $2 }' "$T/installs"; }
idle() { ! grep -q 'plugin update\|marketplace update' "$T/calls" && [ "$(at)" = 16.0 ] || fail "$1: something was installed"; [ "$RC" = 0 ] || fail "$1: exit $RC"; }
mkdir -p "$T/p"; "$UGIT" init -q "$T/p"; cd "$T/p"; up_bare; OP=$PATH; PATH=$BARE
! command -v claude > /dev/null 2>&1 || fail 'the PATH still has a claude'
# the app's copy: it says where it would write, then does as the stand-in does
APP="$T/The App/claude code/claude"; mkdir -p "${APP%/*}"; printf '#!/bin/sh\necho "app $HOME $XDG_CONFIG_HOME $CLAUDE_CONFIG_DIR" >> "%s"\nexec "%s" "$@"\n' "$T/app" "$T/claude.away" > "$APP"; chmod +x "$APP"
new() { up_new; : > "$T/app"; up_in user 16.0; up_tags 16.0 17.0; up_offer 17.0; up_at 2026-12-25T12:00; CLAUDE_CODE_EXECPATH=$APP; export CLAUDE_CODE_EXECPATH; }
NEW="update: $(up_v 17.0) is installed; this conversation goes on with $(up_v 16.0). The new one is used from your next conversation, or here once no step is under way: type /reload-plugins, then the ViD command again."
OUTW="update: $(up_v 17.0) is out. ViD found no claude command here, so it cannot update itself. Type /plugin, open Marketplaces, update ViD's, then type /reload-plugins. On each computer that runs DevAgent, take it there first."
# no yes: nothing read, nothing installed, with no answer and after a no
new; up 16.0 look; idle 'no answer'; [ ! -s "$T/app" ] && [ ! -s "$T/calls" ] || fail 'with no answer something was read'; up 16.0 off no; up_at 2026-12-26T12:00; up 16.0 look; idle 'a no'; [ -z "$OUT" ] && [ ! -s "$T/app" ] || fail 'after a no something was read'
# a yes: by the look, and by now
for how in look now; do new; [ "$how" = now ] || up 16.0 on yes; up 16.0 "$how"; [ "$RC" = 0 ] && [ "$OUT" = "$NEW" ] && [ "$(at)" = 17.0 ] || fail "through the app's copy, $how ($RC)"; [ -s "$T/app" ] || fail "$how did not use the app's copy"; done
up 16.0 newest; [ "$OUT" = "$UC/$(up_v 17.0)" ] || fail "newest, through the app's copy"
up 16.0 status; case $OUT in *"installed, from the marketplace vid: $(up_v 17.0) (the person's)"*) ;; *) fail "status, through the app's copy" ;; esac
[ "$(sort -u "$T/app")" = "app $T/home $T/config $T/claude" ] || fail "the app's copy ran on other folders than the case's: $(sort -u "$T/app")"
# held stays held through it
new; echo "v$(up_v 16.0)" > "$T/ref"; up 16.0 on yes; up 16.0 look; idle 'held'; case $OUT in *"this ViD is held at $(up_v 16.0), so it does not update itself"*) ;; *) fail 'held, through the copy' ;; esac
# the PATH's own goes first
new; cp "$T/claude.away" "$UB/claude"; up 16.0 now; [ "$OUT" = "$NEW" ] && [ ! -s "$T/app" ] || fail "the app's copy was used beside a claude on the PATH"; rm -f "$UB/claude"
# neither there: said once for each version, nothing installed
printf '#!/bin/sh\n' > "$T/plain"
for x in "$T/The App/gone" "$T/plain" "$T/The App" 'claude' ''; do new; CLAUDE_CODE_EXECPATH=$x; [ -n "$x" ] || unset CLAUDE_CODE_EXECPATH; up 16.0 on yes; up 16.0 look; idle "the variable '$x'"; [ "$OUT" = "$OUTW" ] || fail "the variable '$x': its words"
  up_at 2026-12-26T12:00; up 16.0 look; [ -z "$OUT" ] || fail "the variable '$x': said again the next day"; done
up_tags 16.0 17.0 18.0; up_at 2026-12-27T12:00; up 16.0 look; idle 'the next version'; case $OUT in "update: $(up_v 18.0) is out. ViD found no claude command here"*) ;; *) fail 'the next version was not said' ;; esac
up 16.0 now; case $OUT in "update: $(up_v 18.0) is out. ViD found"*) ;; *) fail 'now says nothing' ;; esac
! grep -q '^claude' "$T/calls" || fail 'a claude command ran'; up 16.0 newest; [ -z "$OUT" ] && [ "$RC" = 0 ] || fail 'newest with no command'
up_new; up_in user 16.0; up_tags 16.0 16.1; up 16.0 now; idle 'a hotfix'; case $OUT in *"$(up_v 16.1) is a hotfix of the version you have; it is taken by hand"*"$(up_v 16.0) is the newest stable version"*) ;; *) fail 'now, with a hotfix out and no command' ;; esac
up_new; up_in user 16.1; up_tags 16.1 17.0; up 16.1 on yes; up 16.1 look; case $OUT in *"$(up_v 17.0) is out; this ViD is held at $(up_v 16.1), so it does not update itself"*) ;; *) fail 'held at a hotfix, no command' ;; esac
# held by its marketplace at a tag, read without a command; another marketplace's tag is not ViD's
km() { mkdir -p "$T/claude/plugins"; printf '{\n  "other": {\n    "source": {\n      "source": "github",\n      "repo": "a/b"%s\n    },\n    "installLocation": "/x"\n  },\n  "vid": {\n    "source": {\n      "source": "github",\n      "repo": "example/vid"%s\n    },\n    "installLocation": "/y"\n  }\n}\n' "$1" "$2" > "$T/claude/plugins/known_marketplaces.json"; }
new; unset CLAUDE_CODE_EXECPATH; km '' ',"ref": "v1"'; up 16.0 on yes; up 16.0 look; idle 'held at a tag, no command'; case $OUT in *"this ViD is held at $(up_v 16.0), so it does not update itself"*) ;; *) fail 'held at a tag, no command' ;; esac
new; unset CLAUDE_CODE_EXECPATH; km ',"ref": "v1"' ''; up 16.0 now; [ "$OUT" = "$OUTW" ] || fail "another marketplace's tag"; rm -f "$T/claude/plugins/known_marketplaces.json"
# another project's newer install, or its hotfix, in the same cache is not this one's
for v in 17.0 16.1; do new; unset CLAUDE_CODE_EXECPATH; up_in local "$v" /elsewhere; up 16.0 on yes; up 16.0 look; [ "$OUT" = "$OUTW" ] || fail "another project's $v hides the new version"; done
# an install that fails, two days: said on both, with what to do
new; up 16.0 on yes; echo user > "$T/fail"; for d in 25 26; do up_at "2026-12-${d}T12:00"; up 16.0 look; [ "$(at)" = 16.0 ] && [ "$RC" = 0 ] || fail "a failing install, the $d"
  case $OUT in "update: $(up_v 17.0) could not be installed: "*'no space left. ViD tries again tomorrow. To try now: /vid:vid-update now. By hand: /plugin.') ;; *) fail "a failing install, the $d: its words" ;; esac; done
up 16.0 now; case $OUT in *tomorrow*) fail 'now promises tomorrow' ;; *'could not be installed'*) ;; *) fail 'now, a failing install' ;; esac
rm -f "$T/fail"; up_at 2026-12-27T12:00; up 16.0 look; [ "$OUT" = "$NEW" ] || fail 'the day after, the install'
PATH=$OP; [ "$(real)" = "$REAL" ] || fail "the person's real answer or plugins changed"
echo 'update-app-copy: ok'
