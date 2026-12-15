#!/bin/sh
# Purpose: selftest case — GitHub auto's round's folder (call-cost design §4.4, C5, C6, §8.2's rows "Step: renew", "Saves",
# "Readiness" and "The ticket writer's due"; part 8), counted in one round, `round.sh step` then `round.sh next`, on the ticket
# writer's toy and the fake gh, S01 made ready so the next publishes it: the sign-in checked once (one `gh auth status` in the round);
# `writer.sh due` worked out at most once between two writes (each `worked due` of the round's parts, as lib.sh's dplog counts them
# in VID_COUNT_D, in a stretch with no `dropped` before the next), and at least once; readiness the same (a step's state worked out at
# most once between two writes, and next's `plan.sh ready S01` reusing what its `ready --states` worked out); every save at two GitHub
# calls, ls-remote and push, a fetch the third when the saved head is not held here (the gh calls and git transfers between a
# state-save's start and end, through a checks/ copy whose github.sh lists them and fixtures/call-cost.sh's git shim). The folder: a step replaces one a round that died left; the next
# removes it; a wait makes none. Prints its counts. Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/ into its scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VIDD_OFF VIDM_OFF VIDM_DIR VID_COUNT_D VID_CALL_DIR VID_CALLER VID_WRITER_AT 2>/dev/null || :
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/call-cost.sh"
fail() { echo "call-cost-round-folder: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'
sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'; tw_ready S01 || fail 'S01 could not be made ready'
# the copy: github.sh counts each save's GitHub calls (the fake's log lines and the git shim's transfers between its start and end)
CK=$T/ck; mkdir "$CK"; for f in "$CHECKS"/*; do [ "${f##*/}" = selftest ] || cp -R "$f" "$CK/"; done; mv "$CK/github.sh" "$CK/github-real.sh"
cat > "$CK/github.sh" <<'EOF'
#!/bin/sh
# Purpose: github.sh, each state-save's GitHub calls counted into $CC_SAVES
case ${1:-} in state-save) _a=$(wc -l < "$FAKEGH/log"); _b=$(grep -c '^g	' "$CC_LOG" || true); _r=0; sh "$(dirname "$0")/github-real.sh" "$@" || _r=$?
  { sed -n "$((_a + 1)),\$p" "$FAKEGH/log" | cut -d' ' -f1-4; grep '^g	' "$CC_LOG" | sed -n "$((_b + 1)),\$p" | cut -f2; } | tr ' ' - | paste -sd ' ' - | sed 's/^/save /' >> "$CC_SAVES"; exit "$_r" ;; esac
exec sh "$(dirname "$0")/github-real.sh" "$@"
EOF
cc_shims "$T/shims"; mkdir "$T/gs"; cp "$T/shims/git" "$T/gs/git"
CC_LOG=$T/cc.log; CC_SAVES=$T/saves; VID_COUNT_D=$T/parts; export CC_LOG CC_SAVES VID_COUNT_D; : > "$CC_LOG"; : > "$CC_SAVES"; : > "$VID_COUNT_D"
GD=$(git rev-parse --absolute-git-dir); mkdir -p "$GD/vid-round"; echo gone > "$GD/vid-round/session"; : > "$GD/vid-round/left"   # a round that died
G0=$(wc -l < "$FAKEGH/log" | tr -d ' ')
RC=0; PATH="$T/gs:$PATH" sh "$CK/round.sh" step > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the step exited $RC"
[ -f "$GD/vid-round/session" ] && [ ! -e "$GD/vid-round/left" ] || fail 'the step did not replace the folder a round that died left'
RC=0; PATH="$T/gs:$PATH" sh "$CK/round.sh" next > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the next exited $RC"
grep -q '^published ' "$T/out" || fail 'the next published nothing'
[ ! -e "$GD/vid-round" ] || fail 'the next left the round'"'"'s folder'; ! ls -d "$GD"/vid-round.* > /dev/null 2>&1 || fail 'the next left a folder set aside'
# the sign-in once
A=$(sed -n "$((G0 + 1)),\$p" "$FAKEGH/log" | grep -c '^gh auth status' || true); [ "$A" = 1 ] || fail "$A gh auth status calls in the round, not 1"
# due and readiness: at most once between two writes, and at least once
awk '$1 != "part" { next } $2 == "dropped" { delete W; next } $2 == "worked" { k = $3 " " $4 " " $5; if (k in W) { print "twice: " k; x = 1 } W[k] = 1 } END { exit x }' "$VID_COUNT_D" > "$T/tw" || fail "a part worked out twice between two writes: $(paste -sd ';' - < "$T/tw")"
DW=$(grep -c '^part worked due ' "$VID_COUNT_D" || true); DA=$(grep -c '^part [a-z]* due ' "$VID_COUNT_D" || true); X=$(grep -c '^part dropped' "$VID_COUNT_D" || true)
[ "$DW" -ge 1 ] || fail 'writer.sh due was never worked out in the round'"'"'s folder'
RW=$(grep -c '^part worked ready ' "$VID_COUNT_D" || true); RR=$(grep -c '^part reused ready ' "$VID_COUNT_D" || true)
[ "$RW" -ge 1 ] && grep -q '^part reused ready S01$' "$VID_COUNT_D" || fail "readiness was not kept: worked $RW, reused $RR"
# every save at two GitHub calls
[ -s "$CC_SAVES" ] || fail 'no save in the round'
awk '!($0 == "save git-ls-remote git-push" || $0 == "save git-ls-remote git-fetch git-push") { x = 1 } END { exit x }' "$CC_SAVES" || fail "a save is not ls-remote and push (a fetch the third): $(paste -sd ';' - < "$CC_SAVES")"
S2=$(grep -c ' git-push$' "$CC_SAVES" || true); S3=$(grep -c ' git-fetch ' "$CC_SAVES" || true)
# a wait makes no folder
VID_WAIT_MAX=2 VID_WAIT_TICK=1 sh "$CK/round.sh" wait > "$T/out" 2>&1 || :; [ ! -e "$GD/vid-round" ] || fail 'a wait made the round'"'"'s folder'
echo "call-cost-round-folder: auth=$A due worked=$DW asked=$DA writes-seen=$X ready worked=$RW reused=$RR saves=$S2 of them with a fetch=$S3"
exit 0
