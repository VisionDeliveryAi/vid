#!/bin/sh
# Purpose: selftest case — LIVE-PANELS §5, a read that is stopped goes on where it was, on watch-cards' fixture, in GitHub auto and in GitHub manual:
# an engineer's first refresh, and a DevAgent's first `views --only`, each stopped part way twice (killed, as a panel past its limit does), then one
# that ends. A read stopped leaves no console, no view and no read. The next asks GitHub for none of the comments and the commits it has, but for those
# of an issue that changed since; the calls in all are one whole read's and a handful; the console, the view and the records are, byte for byte but
# for their times, those of one read in one go; what was kept is gone once the read is whole, and is not taken 24 hours after it began.
# The calls are counted from the stand-in's log. Needs jq (skips without it). Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
command -v jq > /dev/null 2>&1 || { echo 'watch-read-resume: needs jq'; exit 77; }
T=$(mktemp -d); PS=''; trap 'rm -f "$T/left"; for p in $PS; do kill -9 "$p" 2>/dev/null || true; done; sleep 1; rm -rf "$T"' EXIT
fail() { echo "watch-read-resume: $*" >&2; for f in out own; do [ ! -f "$T/$f" ] || { echo "--- $f" >&2; tail -n 40 "$T/$f" | paste -sd ' ' - | cut -c1-1500 >&2; }; done; exit 1; }
WS=$CHECKS/watch.sh; . "$CHECKS/selftest/fixtures/watch-project.sh"; HOME=$T/home; mkdir -p "$HOME"; export HOME; wp_build; FAKE_GH_LOGIN=ana-eng; export FAKE_GH_LOGIN
# the stand-in: every call in $T/calls, each issue's comments and each pull request's commits asked in $T/own (`c <n>`, `p <n>`); while $T/left stands,
# it holds how many of those are still answered, and the next one waits, told in $T/at
mv "$T/bin/gh" "$T/bin/gh.fake"; cat > "$T/bin/gh" <<E
#!/bin/sh
echo x >> "$T/calls"; o=''
case "\$*" in *'/comments --paginate'*) o="c \$(printf '%s' "\$2" | sed 's#.*issues/##; s#/.*##')" ;; 'pr view '*commits*) o="p \$3" ;; esac
if [ -n "\$o" ]; then echo "\$o" >> "$T/own"
  if [ -f "$T/left" ]; then k=\$(cat "$T/left"); if [ "\$k" -gt 0 ]; then echo \$((k - 1)) > "$T/left"; else echo x >> "$T/at"; while [ -f "$T/left" ]; do sleep 0.2; done; exit 1; fi; fi; fi
exec "$T/bin/gh.fake" "\$@"
E
chmod +x "$T/bin/gh"; n0() { : > "$T/calls"; : > "$T/own"; }
go() { F=$1; shift; n0; ( cd "$F" && sh "$WS" "$@" ) > "$T/out" 2>&1 < /dev/null || fail "($M, $*) the read failed"; }
# stopped <folder> <how many answered> <args…>: the read started, stopped by its pid at the next one; $T/had gains those it was answered
stopped() { F=$1; k=$2; shift 2; n0; : > "$T/at"; echo "$k" > "$T/left"; ( cd "$F" && exec sh "$WS" "$@" ) > "$T/out" 2>&1 < /dev/null & A=$!; PS="$PS $A"
  n=0; until [ -s "$T/at" ]; do n=$((n + 1)); [ "$n" -lt 900 ] && kill -0 "$A" 2>/dev/null || fail "($M, $*) the read never came to its call $k"; sleep 0.2; done
  kill -9 "$A"; wait "$A" 2>/dev/null || true; rm -f "$T/left"; head -n "$k" "$T/own" >> "$T/had"; CALLS=$((CALLS + $(wc -l < "$T/calls")))
  [ ! -e "$F/.vid-watch/console.json" ] && [ ! -e "$F/s.json" ] && [ ! -e "$F/.vid-watch/read" ] || fail "($M, $*) a read stopped left a console, a view or a read"; }
D=0
for M in auto manual; do sed "s/^mode: .*/mode: $M/" "$T/gh/issues/2/body" > "$T/b2"; cp "$T/b2" "$T/gh/issues/2/body"
  for H in refresh 'views --only s'; do D=$((D + 1)); W=$T/w$D; wp_note ana-eng s "$W"; [ "$H" = refresh ] || printf 'repo: owner/code\n' > "$W/watch-note.txt"; CALLS=0; : > "$T/had"
    stopped "$W" 6 $H; n=$(wc -l < "$T/had"); stopped "$W" 7 $H; [ -z "$(sort "$T/had" | uniq -d)" ] || fail "($M, $H) the second asked again for what the first had: $(sort "$T/had" | uniq -d)"
    # an issue whose comments it has changes before the third
    X=$(sed -n 's/^c \(1[02]\)$/\1/p' "$T/had" | head -n 1); [ -n "$X" ] || fail "($M, $H) neither #10 nor #12 was read by the two: $(paste -sd , - < "$T/had")"
    wp_comment "$X" dev-bot "2026-11-2${D}T10:00:00Z" "Question: S1.1 — is this change, $D, seen?
BU asked; default: yes"; echo "2026-11-2${D}T10:00:00Z" > "$T/gh/issues/$X/updated"
    go "$W" $H; CALLS=$((CALLS + $(wc -l < "$T/calls"))); [ "$(sort "$T/own" "$T/had" | uniq -d)" = "c $X" ] || fail "($M, $H) not the changed #$X alone was asked again: $(sort "$T/own" "$T/had" | uniq -d | paste -sd , -)"
    [ ! -e "$W/.vid-watch/part" ] || fail "($M, $H) what was kept stays once the read is whole"
    O=$T/o$D; wp_note ana-eng s "$O"; cp "$W/watch-note.txt" "$O/"; go "$O" $H; ONE=$(wc -l < "$T/calls"); OWN=$(wc -l < "$T/own")
    # each of the two stopped: its lists again and the call it was stopped at; and the changed issue's
    [ "$OWN" -ge 15 ] && [ "$CALLS" -le $((ONE + 2 * (ONE - OWN) + 3)) ] || fail "($M, $H) three reads made $CALLS calls, one in one go $ONE, $OWN of them its comments and commits"
    for f in issues prs comments reports rtimes notes upd; do cmp -s "$W/.vid-watch/read/$f" "$O/.vid-watch/read/$f" || fail "($M, $H) the $f are not one read's: $(diff "$W/.vid-watch/read/$f" "$O/.vid-watch/read/$f" | head -n 4 | cut -c1-300)"; done
    if [ "$H" = refresh ]; then j=.vid-watch/console.json; else j=s.json; fi
    for d in "$W" "$O"; do jq -S 'del(.written, .cardsDir)' "$d/$j" > "$d/j"; done; cmp -s "$W/j" "$O/j" || fail "($M, $H) $j is not one read's: $(diff "$W/j" "$O/j" | head -n 6 | cut -c1-300)"
    [ "$H" != refresh ] || RO=$OWN; done; done
# kept from a read begun 24 hours ago: all of it again
M=manual; W=$T/w9; wp_note ana-eng s "$W"; CALLS=0; : > "$T/had"; stopped "$W" 6 refresh; echo $(($(date +%s) - 86401)) > "$W/.vid-watch/part/at"; go "$W" refresh
[ "$(wc -l < "$T/own")" = "$RO" ] || fail "24 hours after it began, what a read stopped had was taken: $(wc -l < "$T/own") calls, not $RO"
echo 'watch-read-resume: ok'
