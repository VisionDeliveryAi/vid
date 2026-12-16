#!/bin/sh
# Purpose: selftest case — what a move of the records does when the old place is not as it left it (RECORDS-REPO §3.2, the second table). On
# fixtures/records.sh's project, a move stopped with the old lock dated ahead and this folder's setting the new one, before the new place's save
# (not proved) and after it (proved). In each, the old records branch is made absent, at O, at an older head, at a newer one, or not to be
# read, and the old lock absent, this move's, another's, a live session's, or not to be read; then state-move --start: each cell of the table below, its exit
# and its words (the last three locks are judged before the branch is looked at: at two branches each). Ended: the old branch gone, the records whole at the new place. Else: the old branch as it was found, and the line
# names what the owner can do. Then (B) a folder whose setting is the old one, the old lock gone: it never goes on at the old place beside a
# proved new one. Last, the ways out the lines name, each followed to its end; a session's lock gone cold; both old branches removed by hand, from an
# empty folder too. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"
fail() { echo "state-move-states: ${CELL:-}: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
OLD=owner/code-spec; NEW=owner/shop-state; MV='the-records-moved-to-'; BR=refs/heads/vid-state/records
rr_project "$T/p"; C start; C end; rr_saved || fail 'the toy could not save'; HO=$(rr_head $OLD); cd "$T"; cp -Rp p p0; cp -Rp gh gh0; rr_stopper
# the two stops: the new place's save about to be pushed (the setting written, not proved), and the old branch about to be removed (proved)
cd p; rr_stop before 99; G state-move $NEW --words 'yes, move them'; [ "$RC" = 0 ] || fail 'the move of the toy did not end'
K2=$(awk -v o=" $(rr_at $OLD) :$BR" 'index($0, o) { print $1; exit }' "$T/stop.log"); K1=$(awk -v n="$(rr_at $NEW) " -v b=":$BR" -v k="${K2:-0}" 'index($0, n) && index($0, b) && $1 < k { l = $1 } END { print l }' "$T/stop.log"); [ -n "$K1" ] || fail 'no push removes the old branch, or saves at the new place before it'
for s in "no $K1" "yes $K2"; do cd "$T"; rm -rf p gh; cp -Rp p0 p; cp -Rp gh0 gh; cd p; rr_stop before "${s#* }"; G state-move $NEW --words 'yes, move them'; [ -s "$T/stop.hit" ] && grep -qx "state-repo: $NEW" .vid/tw/settings || fail "the stop $s was not made"; cd "$T"; mv p "${s% *}.p"; mv gh "${s% *}.gh"; done
: > "$T/stop"; OG=$T/gh/repos/owner%code-spec/remote.git
gc() { GIT_AUTHOR_NAME=a GIT_AUTHOR_EMAIL=a@b GIT_COMMITTER_NAME=a GIT_COMMITTER_EMAIL=a@b git --git-dir="$OG" commit-tree "$@"; }
# lay <proved: no|yes> <branch> <lock> [<folder>]: the state, in $T/gh, and the folder in $T/p
lay() { CELL="proved $1, old branch $2, old lock $3"; cd "$T"; rm -rf p gh e nofetch; cp -Rp "${4:-$1.p}" p; cp -Rp "$1.gh" gh; cd p; O=$(rr_head $OLD); rm -f .vid/lock-session; rr_free $NEW   # the dead act's lock there, gone
  case $2 in absent) git --git-dir="$OG" update-ref -d $BR ;; older) git --git-dir="$OG" update-ref $BR "$HO" ;; newer) git --git-dir="$OG" update-ref $BR "$(gc "$O^{tree}" -p "$O" -m later)" ;; esac
  case $3 in absent) rr_free $OLD ;; another) lock "${MV}owner/another" 4102444800 ;; session) lock rr-other "$(date +%s)" ;; cold) lock rr-other 1 ;; esac
  # a place's one fetch that cannot be made; the branch's head kept out of this folder's own copy, so it has to be fetched
  [ "$3" != unread ] || printf '%s refs/heads/vid-state/lock' "$(rr_at $OLD)" > "$T/nofetch"
  if [ "$2" = unread ]; then git --git-dir="$OG" update-ref $BR "$(gc "$O^{tree}" -p "$O" -m later)"; [ -s "$T/nofetch" ] || printf '%s refs/heads/vid-state/records' "$(rr_at $OLD)" > "$T/nofetch"; fi; B0=$(rr_head $OLD); }
lock() { _b=$(printf 'session: %s\nmachine: -\nat: %s\nafter: -\n' "$1" "$2" | git --git-dir="$OG" hash-object -w --stdin); _t=$(printf '100644 blob %s\tlock\n' "$_b" | git --git-dir="$OG" mktree); git --git-dir="$OG" update-ref refs/heads/vid-state/lock "$(gc "$_t" -m l)"; }
ended() { [ "$RC" = 0 ] && [ -z "$(rr_head $OLD)" ] || fail "the move did not end (exit $RC)"; _n=$(rr_head $NEW); git --git-dir="$(rr_at $NEW)" merge-base --is-ancestor "${1:-$O}" "$_n" && git --git-dir="$(rr_at $NEW)" show "$_n:tw/log" | grep -q "^state-cleared from=$OLD " || fail 'the new place has not the records from before, or not the end'
  [ "$(cat .vid/state-at)" = "$_n" ] || fail "the folder is not at the new place's head"; }
kept() { [ "$RC" = "$1" ] && grep -q "$2" "$T/out" || fail "exit $RC, not $1 with \"$2\""; [ "$(rr_head $OLD)" = "$B0" ] || fail 'the old records branch was changed'; [ -z "$(rr_head $NEW)" ] || git --git-dir="$(rr_at $NEW)" cat-file -e "$(rr_head $NEW)" || fail 'the new place is broken'; }
UNR='could not be read'; OTH='the records moved to owner/another: run /vid:vid-run owner/another'; RUN="a run is open at $OLD (rr-other)"; MORE="$OLD still holds records the new place does not have.*remove that branch by hand"; GOON="run /vid:vid-run $OLD in an empty folder"
# the table: <proved> <old branch> <old lock> = end, or <exit> <what the line says>; the new place's save comes before the old branch is read whole, so what is there is judged at 11
while read -r p b l w; do [ -n "$p" ] || continue; lay "$p" "$b" "$l"; G state-move --start
  case $w in end) ended ;; *) _x=${w%% *}; eval "_y=\$${w#* }"; kept "$_x" "$_y" ;; esac; done <<'TABLE'
no absent absent end
no absent this end
no absent another 1 OTH
no absent session 1 RUN
no absent unread 1 UNR
no atO absent end
no atO this end
no older absent end
no older this end
no newer absent 1 GOON
no newer this 4 MORE
no newer another 1 OTH
no newer session 1 RUN
no newer unread 1 UNR
no unread absent 1 UNR
no unread this 4 UNR
yes absent absent end
yes absent this end
yes absent another 1 OTH
yes absent session 1 RUN
yes absent unread 4 UNR
yes atO absent end
yes atO this end
yes older absent end
yes older this end
yes newer absent 4 MORE
yes newer this 4 MORE
yes newer another 1 OTH
yes newer session 1 RUN
yes newer unread 4 UNR
yes unread absent 4 UNR
yes unread this 4 UNR
TABLE
# B: a folder whose setting is the old one, at O (it holds the move's line), the old lock gone
for p in no yes; do for b in absent atO older; do lay "$p" "$b" absent; sed '/^state-repo:/d' .vid/tw/settings > "$T/s"; cat "$T/s" > .vid/tw/settings; grep -v '^state-moved' .vid/tw/log > "$T/s"; cat "$T/s" > .vid/tw/log; printf '%s\n' "$O" > .vid/state-at; CELL="B, $CELL"
  G state-move --start; ended; done; done
lay yes newer absent; sed '/^state-repo:/d' .vid/tw/settings > "$T/s"; cat "$T/s" > .vid/tw/settings; printf '%s\n' "$O" > .vid/state-at; CELL="B, $CELL"; C start; kept 1 "$OLD and $NEW each hold records the other lacks.*remove the branch vid-state/records"
git --git-dir="$OG" update-ref -d $BR; C start; ended; C end
# B, the new place not to be read, by git or by GitHub: whether it is proved is not known, so nothing goes on at the old one
mkdir "$T/nobin"; R=$(command -v git); OP=$PATH
for n in git gh; do lay yes atO absent; sed '/^state-repo:/d' .vid/tw/settings > "$T/s"; cat "$T/s" > .vid/tw/settings; printf '%s\n' "$O" > .vid/state-at; CELL="B, $CELL, the new place unread by $n"; rm -f "$T/nobin"/*
  if [ "$n" = git ]; then printf '#!/bin/sh\ncase " $* " in *" ls-remote "*shop-state*records*) exit 128 ;; esac\nexec "%s" "$@"\n' "$R" > "$T/nobin/git"; else printf '#!/bin/sh\ncase "$*" in "repo view %s "*) echo "HTTP 503: Service Unavailable" >&2; exit 1 ;; esac\nexec "%s" "$@"\n' $NEW "$T/bin/gh" > "$T/nobin/gh"; fi; chmod +x "$T/nobin/$n"
  PATH="$T/nobin:$PATH"; C start; PATH=$OP; kept 1 "$NEW.* could not be read"; [ -z "$(rr_lock $OLD)" ] || fail 'the old place is held'; done
# the ways out the lines name
lay no atO session; G state-move --start; rr_free $OLD; C start; CELL="$CELL, that run ended"; ended; C end; lay yes atO cold; G state-move --start; ended
lay no newer absent; N=$B0; mkdir "$T/e"; cd "$T/e"; C start --state $OLD; CELL="$CELL, an empty folder"; ended "$N"; C end; cd "$T/p"; C start; CELL="$CELL, and then the first"; ended "$N"; C end
lay yes newer this; C start; [ "$RC" = 0 ] || fail "the start with the new place whole exited $RC"; C end; git --git-dir="$OG" update-ref -d $BR; C start; CELL="$CELL, that branch removed by hand"; ended; C end
for p in no yes; do lay "$p" absent absent; mkdir "$T/e"; cd "$T/e"; C start --state $NEW; CELL="$CELL, an empty folder"; ended; C end; done
echo 'state-move-states: ok'
