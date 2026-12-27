#!/bin/sh
# Purpose: selftest case — a DevAgent reads the others' notes (SHARED-LISTS R1 to R3), on the stand-in GitHub. One named DevAgent saves two set-up
# doors and a file of its test environment, then stops; another's `dm.sh others` prints both lines, each after its token, and lays the file in its
# others/<token>/, with the save's time, and never its own notes. A changed list replaces the old one; a retired name's branch and the one with no
# name are read. A read that fails, or stalls, keeps the folder as it was, says why and exits 1 in time, and the next one reads again. others/ never
# reaches its own notes, not even when its setup record names a file there. With no notes branch yet it prints `none`; a start with no name prints `none` and reads nothing. Skips where
# devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh — the script it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh; RG=$(command -v git)
T=$(cd "$(mktemp -d)" && pwd -P); trap 'for p in $(cat "$T/stalls" 2>/dev/null); do kill -9 "$p" 2>/dev/null || true; done; rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-others: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main
gh_fake
# git's fetch stalls, or fails, while $T/how says so
mkdir -p "$T/sb"; cat > "$T/sb/git" <<EOF
#!/bin/sh
case " \$* " in *' fetch '*) echo fetch >> "$T/glog"; case \$(cat "$T/how" 2>/dev/null) in stall) echo \$\$ >> "$T/stalls"; exec sleep 60 ;; fail) echo 'fatal: unable to access the remote' >&2; exit 128 ;; esac ;; esac
exec "$RG" "\$@"
EOF
chmod +x "$T/sb/git"; PATH=$T/sb:$PATH; export PATH
printf 'vid: registry\nlabels-prefix: \ndevagent-form: 1\nbare-marks: toy-a before #0\n' > "$T/reg"
for l in 'toy-a | token: toy-a | engineer: ann' 'toy-b | token: toy-b | engineer: abe | stage'; do printf 'devagent: %s | time-limit: 86400 | agent-time-limit: 10800 | agent-turn-limit: 500\n' "$l" >> "$T/reg"; done
gh issue create -R owner/code --title 'ViD: the DevAgent registry' --body-file "$T/reg" --label registry > /dev/null
A=$T/a; B=$T/b
st() { w=$1; shift; RC=0; ( cd "$w" && DM_WORK=$w sh "$DM" "$@" ) > "$T/out" 2> "$T/err" || RC=$?; }
ok() { st "$@"; [ "$RC" = 0 ] || fail "$2 in ${1##*/} ($RC)"; }
for k in a b; do mkdir -p "$T/$k"; ok "$T/$k" here owner/code "toy-$k"; done
# before any notes branch: none, and no failure
for r in $("$RG" -C "$T/code.git" for-each-ref --format='%(refname)' refs/heads/vid-dev/); do "$RG" -C "$T/code.git" update-ref -d "$r"; done
ok "$B" others; [ "$(cat "$T/out")" = none ] || fail 'with no notes branch it does not print none'
# the first one's two doors and its environment, then its stop
mkdir -p "$A/bed"; echo 'echo up' > "$A/bed/up.sh"
printf 'repo: x\nstart: sh %s/bed/up.sh\nstand-in: door one — test — none, until step 4\nstand-in: door two — test — none, until ROW-009\n' "$A" > "$A/dev-setup.txt"
ok "$A" next; ok "$A" stopped "the user's stop: switched off"
printf 'repo: x\nstart: sh %s/others/toy-a/bed/up.sh\nstand-in: door of its own — test — none\n' "$B" > "$B/dev-setup.txt"
st "$B" others; [ "$RC" = 0 ] || fail "others ($RC)"
printf 'toy-a stand-in: door one — test — none, until step 4\ntoy-a stand-in: door two — test — none, until ROW-009\n' | cmp -s - "$T/out" || fail "others does not print the other's two doors alone"
[ "$(cat "$B/others/toy-a/bed/up.sh" 2>/dev/null)" = 'echo up' ] || fail "the other's environment file is not in others/toy-a/"
grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:]{8}Z$' "$B/others/toy-a/.saved-at" || fail "the save's time is not kept"
[ ! -e "$B/others/toy-b" ] || fail 'its own notes are in others/'
# a changed list replaces the old; a retired name's branch and the one with no name are read
cat > "$T/put" <<'P'
b=$1; shift; i=$(mktemp -u); h=$(printf "$@" | "$RG" -C "$T/code.git" hash-object -w --stdin); GIT_INDEX_FILE=$i "$RG" -C "$T/code.git" update-index --add --cacheinfo "100644,$h,dev-setup.txt"
t=$(GIT_INDEX_FILE=$i "$RG" -C "$T/code.git" write-tree); rm -f "$i"; c=$("$RG" -C "$T/code.git" -c user.name=a -c user.email=a@b commit-tree "$t" -m notes); "$RG" -C "$T/code.git" update-ref "refs/heads/vid-dev/$b" "$c"
P
put() { T=$T RG=$RG sh "$T/put" "$@"; }
put notes-toy-a 'stand-in: door three — test — none\n'; put notes-toy-old 'repo: x\r\nstand-in: an old door — test — none\r\n'; put notes 'stand-in: a door with no name — test — none\n'
ok "$B" others; printf '%s\n' '- stand-in: a door with no name — test — none' 'toy-a stand-in: door three — test — none' 'toy-old stand-in: an old door — test — none' > "$T/want"
LC_ALL=C sort "$T/out" | cmp -s - "$T/want" || fail 'a changed list, a retired name or the one with no name is not read as it is now'
[ -f "$B/others/-/dev-setup.txt" ] && [ ! -e "$B/others/toy-a/bed" ] || fail "others/ holds what the other's notes no longer do, or lacks the branch with no name"
# a failed read, then a stalled one: the folder kept, the reason said, exit 1, in one try and in time; then a good one
put notes-toy-a 'stand-in: door four — test — none\n'; cp -R "$B/others" "$T/kept"
for h in fail stall; do echo "$h" > "$T/how"; : > "$T/glog"; s=$(date +%s); DM_OTHERS=4; export DM_OTHERS; st "$B" others; unset DM_OTHERS; e=$(($(date +%s) - s)); rm -f "$T/how"
  [ "$RC" = 1 ] && [ ! -s "$T/out" ] || fail "a read that does $h exits $RC, or prints lines"
  grep -q "^dm.sh: the other DevAgents' notes could not be read" "$T/err" || fail "a read that does $h does not say why"
  [ "$(grep -c . "$T/glog")" = 1 ] && [ "$e" -lt 40 ] || fail "a read that does $h: $(grep -c . "$T/glog") tries, $e s"
  diff -r "$T/kept" "$B/others" > /dev/null || fail "a read that does $h changed others/"; done
ok "$B" others; grep -q '^toy-a stand-in: door four' "$T/out" || fail 'the read after a failed one does not read again'
# never saved on, though its own setup record names a file there
mkdir -p "$B/others/toy-a/bed"; echo x > "$B/others/toy-a/bed/up.sh"; echo more > "$B/known-limits.txt"; ok "$B" next
"$RG" -C "$T/code.git" ls-tree -r --name-only refs/heads/vid-dev/notes-toy-b > "$T/tree"; grep -qx known-limits.txt "$T/tree" || fail 'the scene proves nothing: its notes were not saved'
! grep -q others "$T/tree" || fail "its own notes hold the others'"
# with no name: none, and nothing read
C=$T/c; mkdir -p "$C"; printf 'repo: owner/code\nlabels-prefix: \nwork: %s\nagents: conversation\n' "$C" > "$C/dm-note.txt"; : > "$T/glog"
ok "$C" others; [ "$(cat "$T/out")" = none ] && [ ! -s "$T/glog" ] && [ ! -e "$C/others" ] || fail 'a start with no name reads the others'
echo 'devagent-others: ok'
