#!/bin/sh
# Purpose: selftest case — a call that ends on an error says where it stopped (lib.sh sigend, stopsay). A folder in GitHub manual with a
# read of the call, the scripts a copy. next-move.sh call with a signal from outside while its lines are made: exit 1 as before, and one
# line names the signal, where nothing was said. A script that loads lib.sh and ends on a bare exit 1 says one line, its line and
# function in a shell that knows them, the part it was at in every shell, its exit unchanged; one that said why, one that ends well and
# a usage error say nothing more. round.sh on a failed write of its own does the same, and its failed step says its own line alone.
# Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/ into its scratch folder and runs it there
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "stop-says-where: $*" >&2; cat "$T/out" >&2 2>/dev/null || :; exit 1; }
mkdir -p "$T/k" "$T/p/.vid/tw" "$T/p/.vid/plan" "$T/p/.vid/round"; cp "$CHECKS"/*.sh "$T/k/"; cd "$T/p"
printf '# Run state\n\nmode: tickets\n' > .vid/RUN-STATE.md; echo 'code-repo: owner/code' > .vid/tw/settings
echo 'setup-answered key=github-mode value="manual" words="By hand" at=2026-12-20T10:00:00Z' > .vid/plan/setup; echo 'read 1' > .vid/round/read
run() { RC=0; "$@" > "$T/out" 2>&1 || RC=$?; }
only() { [ "$(grep -c . "$T/out")" = 1 ] && grep -q "$1" "$T/out" || fail "$2"; }
# a signal while the call's lines are made
printf '#!/bin/sh\nkill -TERM "$PPID"\nsleep 1\n' > "$T/k/next.sh"; run sh "$T/k/next-move.sh" call
[ "$RC" = 1 ] || fail "a call ended by a signal exits $RC"; only '^ViD next-move: stopped — a signal from outside' 'the call ended by a signal does not say so in one line'
# its own refusal is its one line; a usage error too
printf '#!/bin/sh\nexit 1\n' > "$T/k/next.sh"; run sh "$T/k/next-move.sh" call; [ "$RC" = 1 ] || fail "the refusal exits $RC"; only "^ViD next-move: refused — the call's lines" 'a refusal says more than its line'
run sh "$T/k/next-move.sh" call nomove; [ "$RC" = 2 ] && ! grep -q 'stopped' "$T/out" || fail "a usage error (exit $RC) says it stopped"
# a bare exit 1, in every shell here
cat > "$T/k/toy.sh" <<'E'
set -u; HERE=$(cd "$(dirname "$0")" && pwd); . "$HERE/lib.sh"; prog() { PRG_=$2; }
trap 'stopsay $? "${LINENO:-}"; echo "left $?"' EXIT
deep() {
  false || exit 1
}
case $1 in said) STS_=1; exit 1 ;; well) exit 0 ;; esac
prog on 'Your list'; deep
E
for s in sh dash bash; do command -v "$s" > /dev/null 2>&1 || continue; run "$s" "$T/k/toy.sh" bare
  [ "$RC" = 1 ] && grep -q 'ViD toy: stopped.*"Your list".*(exit 1)' "$T/out" && grep -qx 'left 1' "$T/out" || fail "$s: a bare exit 1 (now $RC) does not say where"
  [ "$s" != bash ] || grep -q 'at line 4, in deep' "$T/out" || fail 'the line and the function are not named'
  for a in said well; do run "$s" "$T/k/toy.sh" "$a"; ! grep -q stopped "$T/out" || fail "$s: $a: it says it stopped"; done; done
# round.sh: a write of its own that fails, and a step of its own that fails
printf '#!/bin/sh\nexit 0\n' > "$T/k/github.sh"; printf '#!/bin/sh\ncase $1 in lock-renew) echo "no reply" >&2; exit 1 ;; esac\nexit 0\n' > "$T/k/gh2"
sed 's/^cmd_asks() {/cmd_asks() { exit 1; /' "$T/k/round.sh" > "$T/k/r.sh"; grep -q '^cmd_asks() { exit 1; ' "$T/k/r.sh" || fail 'round.sh has no cmd_asks to stand in for'; mv "$T/k/r.sh" "$T/k/round.sh"
run sh "$T/k/round.sh" asks; [ "$RC" = 1 ] || fail "round.sh exits $RC"; only '^ViD round: stopped' 'round.sh on a bare exit 1 does not say where'
cp "$CHECKS/round.sh" "$T/k/round.sh"; mv "$T/k/gh2" "$T/k/github.sh"; run sh "$T/k/round.sh" asks; [ "$RC" = 1 ] && grep -q '^error lock-renew' "$T/out" && ! grep -q stopped "$T/out" || fail "round.sh's own failure (exit $RC) says it stopped, or not why"
echo 'stop-says-where: ok'
