#!/bin/sh
# Purpose: selftest case — an event is not lost when the current folder cannot be read (PH-10), checks/event.sh run from a removed folder, under each
# shell there is of sh, bash and dash. From a project's own copy of checks/, the event is in that project's .vid/metrics-events, one line
# ending at=<UTC>, whatever its mode; a stage start has the project's run id. From a copy with no project above it, the plugin's, it is refused with
# `not recorded: the project's folder could not be read`, exit 1, nothing written beside it. A folder that can be read again a moment later is used, not
# the script's. Nothing is ever written at the machine's root. The wait is shortened by VID_EVENT_WAIT, a second when unset. Env: CHECKS.
# selftest-reads: the files checks/event.sh — the script it reads by name
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'cd /; rm -rf "$T"' EXIT
fail() { echo "event-no-folder: $*" >&2; cat "$T/out" >&2 2>/dev/null || true; exit 1; }
root() { if [ -e /.vid ]; then cksum /.vid/metrics-events 2>/dev/null || echo there; else echo none; fi; }
R0=$(root); export VID_EVENT_WAIT=0
P=$T/proj; mkdir -p "$P/.vid" "$T/plug"; cp -R "$CHECKS" "$P/checks"; cp -R "$CHECKS" "$T/plug/checks"; rm -rf "$P/checks/selftest" "$T/plug/checks/selftest"
( cd "$P" && git init -q && git -c user.name=t -c user.email=t@t commit -q --allow-empty -m base )
# ev <shell> <checks> <line>: the script run by that shell from a folder that is removed under it
ev() { mkdir "$T/gone"; RC=0; ( cd "$T/gone" && rmdir "$T/gone" && exec "$1" "$2/event.sh" "$3" ) > "$T/out" 2>&1 || RC=$?; }
k=0; for s in sh bash dash; do command -v "$s" > /dev/null 2>&1 || continue
  for m in 'run: active' 'mode: tickets'; do k=$((k + 1)); printf '%s\n' "$m" > "$P/.vid/RUN-STATE.md"
    ev "$s" "$P/checks" "incident n=$k words"; [ "$RC" = 0 ] || fail "$s, $m: the event is lost ($RC)"
    [ "$(grep -cE "^incident n=$k words at=[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z\$" "$P/.vid/metrics-events" 2>/dev/null)" = 1 ] || fail "$s, $m: the event is not in the project's record: $(cat "$P/.vid/metrics-events" 2>/dev/null || echo none)"; done
  ev "$s" "$T/plug/checks" 'incident lost'; [ "$RC" = 1 ] && grep -qx "event.sh: not recorded: the project's folder could not be read" "$T/out" || fail "$s: with no project above the script ($RC)"
  [ ! -e "$T/plug/.vid" ] || fail "$s: the refused event made a .vid/ beside the script"; done
[ "$(wc -l < "$P/.vid/metrics-events" | tr -d ' ')" = "$k" ] || fail "$k events, $(wc -l < "$P/.vid/metrics-events") lines"
printf 'run: active\n' > "$P/.vid/RUN-STATE.md"; ev sh "$P/checks" 'stage name=develop state=start'; tail -n 1 "$P/.vid/metrics-events" | grep -qE '^stage name=develop state=start run=[^ ]+ at=' || fail "a stage start has no run id: $(tail -n 1 "$P/.vid/metrics-events")"
# a folder read again a moment later: the folder the event is made in, by a stand-in git that fails twice, and a pwd that cannot answer
Q=$T/other; mkdir -p "$Q/.vid" "$T/b"; printf 'run: active\n' > "$Q/.vid/RUN-STATE.md"; git init -q "$Q"; RG=$(command -v git)
cat > "$T/b/git" <<SH
#!/bin/sh
if [ "\$*" = 'rev-parse --show-toplevel' ]; then n=\$(cat "$T/n" 2>/dev/null || echo 0); echo \$((n + 1)) > "$T/n"; [ "\$n" -ge 2 ] || exit 128; echo "$Q"; exit 0; fi
exec "$RG" "\$@"
SH
chmod +x "$T/b/git"; n0=$(wc -l < "$P/.vid/metrics-events"); mkdir "$T/gone"; RC=0; ( cd "$T/gone" && rmdir "$T/gone" && PATH=$T/b:$PATH exec sh "$P/checks/event.sh" 'incident again' ) > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -q '^incident again at=' "$Q/.vid/metrics-events" 2>/dev/null && [ "$(wc -l < "$P/.vid/metrics-events")" = "$n0" ] || fail "a folder that can be read again ($RC): $(cat "$Q/.vid/metrics-events" 2>/dev/null || echo 'no event there')"
[ "$(root)" = "$R0" ] || fail "something was written at the machine's root"
grep -qF '${VID_EVENT_WAIT:-1}' "$CHECKS/event.sh" || fail 'the wait is not a second'
echo "event-no-folder: ok ($k)"
