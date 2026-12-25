# Purpose: selftest fixture — a request of the planner's in the spec's home (docs/specs/THREE-LAYERS-3-SPEC.md), on arch.sh's toy of either GitHub mode with its home in use.
# Sourced once $T0 is made (Env: CHECKS, T0, and fail, their own), after records.sh and home.sh's own needs, which it sources; ask.sh's and change.sh's words hold (AS, as_rq, as_st, CH, ch_*).
# ah_toy <auto|manual>: the toy, entered, `spec-writer: home`; P its folder, HH the home's folder in the fake, W a change's why
# ah_ask <verb> <item> [<for> [<more lines>]]: a request made and sent: K its number, I its issue. ah_send: request K sent again
# ah_w <name> <login>: a spec folder of that login, $T/s-<name>, made or entered, its sign-in kept; ch_p goes back to the planner
# ah_body <n>: an issue's text; ah_open: the open issues' numbers on one line; ah_ls: how many comments an issue has
# ah_change <old words> <new words> <n>: in a spec folder, ROW-007 changed, drafted and handed in for request <n>; C its number
. "$CHECKS/selftest/fixtures/ask.sh"; . "$CHECKS/selftest/fixtures/records.sh"; . "$CHECKS/selftest/fixtures/home.sh"
ah_toy() { ch_landing "$1"; P=$PWD; as_noset; echo 'spec-writer: home' >> .vid/tw/settings; HH=$(dirname "$HOMR"); W='/vid fix: seen: the old words ; right: at once ; stays: the rest'; TMPDIR=$T/tmp; export TMPDIR; mkdir -p "$TMPDIR"; }
ah_ask() { as_rq "$@"; AS new "$T/rq"; [ "$RC" = 0 ] || fail "$MODE: the request was refused"; K=$(sed -n 's/^ask //p' "$T/out"); ah_send; }
ah_send() { AS open "$K"; [ "$RC" = 0 ] || fail "$MODE: request $K was not sent (exit $RC)"; I=$(sed -n "s/^ask-sent $K #//p" "$T/out"); [ -n "$I" ] || fail "$MODE: no ask-sent line"; }
ah_w() { if [ -d "$T/s-$1" ]; then FAKE_GH_LOGIN=$2; export FAKE_GH_LOGIN; cd "$T/s-$1"; else ch_open "$T/s-$1" "$2"; fi; }
ah_body() { cat "$HH/issues/$1/body"; }
ah_open() { for _d in "$HH"/issues/*; do [ "$(cat "$_d/state" 2>/dev/null)" != OPEN ] || echo "${_d##*/}"; done | sort -n | paste -sd ' ' -; }
ah_ls() { ls "$HH/issues/$1/comments" 2>/dev/null | grep -c . || :; }
ah_change() { ch_row "$1" "$2"; ch_draft "$W"; CH hand-in "$DN" --answers "$3"; [ "$RC" = 0 ] || fail "$MODE: not handed in for request #$3 (exit $RC)"; C=$(sed -n 's/^change #\([0-9]*\) handed in.*/\1/p' "$T/out"); git checkout -q -- .; }
