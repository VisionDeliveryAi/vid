#!/bin/sh
# Purpose: selftest case — LIVE-PANELS §7, one rebuild at a time in a watch folder, and a post said as soon as it is made, in GitHub auto and GitHub
# manual. Two refreshes at once: the second waits for the first, asks GitHub nothing meanwhile, and both end well with their file whole; a
# refresh that never got its turn says so and ends 1; a dead holder's lock is taken over. A post and a mark whose rebuild cannot run: the post made once, its line
# first, then the note that the cards were not made again, and exit 0; and the next refresh shows both. Needs jq (skips without it). Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
command -v jq > /dev/null 2>&1 || { echo 'watch-refresh-lock: needs jq'; exit 77; }
T=$(mktemp -d); PS=''; trap 'for p in $PS; do kill -9 "$p" 2>/dev/null || true; done; rm -rf "$T"' EXIT
fail() { echo "watch-refresh-lock: $*" >&2; for f in out a b; do [ ! -f "$T/$f" ] || { echo "--- $f" >&2; sed -n 1,20p "$T/$f" >&2; }; done; exit 1; }
WS=$CHECKS/watch.sh; . "$CHECKS/selftest/fixtures/watch-project.sh"; HOME=$T/home; mkdir -p "$HOME"; export HOME
wp_build; J=$T/w/.vid-watch/console.json; L=$T/w/.vid-watch/views.lock; FAKE_GH_LOGIN=ana-eng; export FAKE_GH_LOGIN
# the stand-in's gate: while $T/gate stands, the tickets' list waits, its start told in $T/at
mv "$T/bin/gh" "$T/bin/gh.fake"; cat > "$T/bin/gh" <<E
#!/bin/sh
case "\$*" in *'issues?labels='*ticket*) echo x >> "$T/at"; while [ -f "$T/gate" ]; do sleep 0.2; done ;; esac
exec "$T/bin/gh.fake" "\$@"
E
chmod +x "$T/bin/gh"
ws() { RC=0; ( cd "$T/w" && exec sh "$WS" "$@" ) > "$T/out" 2>&1 < /dev/null || RC=$?; }
upto() { n=0; until eval "$1"; do n=$((n + 1)); [ "$n" -lt "$2" ] || fail "$3"; sleep 0.2; done; }
whole() { jq -e '.format == 1 and (.cards | length) > 10' "$J" > /dev/null 2>&1 || fail "$1: the console's file is not whole"
  d=$T/w/.vid-watch/$(jq -r .cardsDir "$J"); for k in $(jq -r '.cards[].k' "$J"); do jq -e '.trace | length > 0' "$d/$k.json" > /dev/null 2>&1 || fail "$1: no whole trail $k in $d"; done; }
for M in auto manual; do
  sed "s/^mode: .*/mode: $M/" "$T/gh/issues/2/body" > "$T/b2"; cp "$T/b2" "$T/gh/issues/2/body"; rm -rf "$T/w/.vid-watch"; ws refresh; [ "$RC" = 0 ] || fail "($M) the first refresh ($RC)"
  # two at once
  : > "$T/at"; : > "$T/gate"; ( cd "$T/w" && exec sh "$WS" refresh ) > "$T/a" 2>&1 < /dev/null & A=$!; PS="$PS $A"; upto '[ -s "$T/at" ]' 600 "($M) the first never read"
  ( cd "$T/w" && exec sh "$WS" refresh ) > "$T/b" 2>&1 < /dev/null & B=$!; PS="$PS $B"; sleep 3
  [ "$(wc -l < "$T/at" | tr -d ' ')" = 1 ] || fail "($M) the second refresh read GitHub beside the first"; kill -0 "$B" 2>/dev/null || fail "($M) the second refresh did not wait"
  rm -f "$T/gate"; RA=0; wait "$A" || RA=$?; RB=0; wait "$B" || RB=$?; [ "$RA$RB" = 00 ] || fail "($M) two at once ended $RA and $RB"
  grep -q '^as of ' "$T/a" && grep -q '^as of ' "$T/b" || fail "($M) not both read"; whole "($M) two at once"; [ ! -d "$L" ] || fail "($M) a lock was left"
  # a live holder: no turn within the wait
  sleep 300 & H=$!; PS="$PS $H"; mkdir "$L"; LC_ALL=C TZ=UTC0 ps -o lstart= -p "$H" > "$L/stamp"; echo "$H" > "$L/pid"; VID_WATCH_WAIT=2; export VID_WATCH_WAIT; cp "$J" "$T/j0"
  ws refresh; [ "$RC" = 1 ] && grep -q 'another read of this folder still ran after 2 s' "$T/out" || fail "($M) a refresh with no turn ended $RC: $(cat "$T/out")"; cmp -s "$J" "$T/j0" || fail "($M) it changed the file"
  # the posts and the marks, their rebuild without a turn
  W0=$(cat "$T/gh/issues/22/comments"/* | grep -c '^checked: ac#4 doubt' || true)
  date -u '+%Y-%m-%dT%H:%M:%SZ' > "$T/gh/issues/22/updated"   # GitHub's own, at a comment
  ws post checked ac#4 doubt "read, $M"; [ "$RC" = 0 ] || fail "($M) a post whose rebuild could not run ended $RC: $(cat "$T/out")"; grep -v '^https://' "$T/out" > "$T/o" && mv "$T/o" "$T/out"   # gh's own line, the comment's address
  [ "$(sed -n 1p "$T/out")" = 'posted on the stage 1 log #22' ] || fail "($M) the post's line is not first: $(cat "$T/out")"
  sed -n 2p "$T/out" | grep -qx 'the cards were not made again (another read of this folder still ran after 2 s); the next refresh makes them' || fail "($M) the note is not said: $(cat "$T/out")"
  [ "$(cat "$T/gh/issues/22/comments"/* | grep -c '^checked: ac#4 doubt')" = $((W0 + 1)) ] || fail "($M) the check was not posted once"
  ws mark ac#4 size real; [ "$RC" = 0 ] && sed -n 1p "$T/out" | grep -q '^marked ac#4 (size real), in this watch folder alone$' && sed -n 2p "$T/out" | grep -q '^the cards were not made again (' || fail "($M) a mark whose rebuild could not run ended $RC: $(cat "$T/out")"
  # the holder dead: its lock is taken over, and the next refresh shows both
  kill "$H"; wait "$H" 2>/dev/null || true; ws refresh; [ "$RC" = 0 ] || fail "($M) a dead holder's lock was not taken over ($RC)"; unset VID_WATCH_WAIT
  [ "$(jq -r '.cards[] | select(.id == "ac#4") | .checkedState + " " + .size' "$J")" = 'doubt real' ] || fail "($M) the next refresh does not show the check and the mark: $(jq -c '.cards[] | select(.id == "ac#4")' "$J")"; whole "($M) after it"
done
echo 'watch-refresh-lock: ok'
