#!/bin/sh
# Purpose: selftest case — an accepted ticket is merged while another ticket's work runs, in both ways DevAgent runs, on the fake gh and
# short times. dm.sh merge <n>: the accepted head merged as it stands, its line in the ticket's record; the same call again says so; refused, with
# its reason, while an agent or a run of the ticket works, over an engineer's decision not taken, for a head asked again, and for a known limit not in known-limits.txt yet. In a conversation, a helper at work on
# ticket 1 and none reading GitHub: ticket 2, accepted meanwhile, is merged at its accepted head before the helper ends, the helper, its clone and its
# branch as they were, nothing posted; ticket 3, whose merge GitHub refuses, is tried once, its reason written once in dm-report.txt (AUTO-START F-012), and stays next's `merge` line; the reading ends with the helper, so
# ticket 4, accepted after, waits for next. By the loop, the same while a dev manager's pass runs. A pull request still a draft is taken out of it by the merge itself,
# beside a helper (2), beside a pass (6) and by the call (5); when GitHub refuses that, the merge is refused, with its reason. Skips where devagent/ is absent. Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh — the script it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID CLAUDE_PID 2>/dev/null || true
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); DM=$RT/devagent/dev-manager/dm.sh; FC_MODEL0=$(sed -n 's/^MODEL0=\([^ ]*\).*/\1/p' "$DM"); export FC_MODEL0
T=$(cd "$(mktemp -d)" && pwd -P); LP=''; HOME=$T/home; mkdir -p "$HOME"; export HOME
# the loop, and its pass, stopped by their recorded pids alone
trap 'for p in $LP $(cat "$T"/*/agents/*/pid "$T"/*/.beside/pid 2>/dev/null); do kill "$p" 2>/dev/null || true; done; [ -z "$LP" ] || wait "$LP" 2>/dev/null || true; rm -rf "$T" 2>/dev/null || { sleep 2; rm -rf "$T"; }' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "dm-merge-beside: $*" >&2; cat "$T/out" >&2 2>/dev/null; cat "${W:-$T}"/dm-report.txt "${W:-$T}"/tickets/*.txt >&2 2>/dev/null; exit 1; }
c() { git -C "$T/s" -c user.email=a@b -c user.name=a "$@"; }
git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; echo base > "$T/s/f"; c add f; c commit -qm base; c remote add origin "$T/code.git"; c push -q origin HEAD:refs/heads/main; c fetch -q origin
gh_fake; g() { gh "$@" > /dev/null; }
cat > "$T/bin/claude" <<'C'
#!/bin/sh
printf '{"type":"system","subtype":"init","model":"%s"}\n' "$FC_MODEL0"; exec sleep 120
C
chmod +x "$T/bin/claude"
DM_TICK=1; DM_BESIDE_TICK=2; export DM_TICK DM_BESIDE_TICK   # the idle loop's own tick stays at its five minutes: neither merge below waits for it
note() { W=$T/$1; mkdir -p "$W/tickets" "$W/clones"; DM_WORK=$W; export DM_WORK; printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: %s\n' "$W" "$2" > "$W/dm-note.txt"; }
# tk <n> [<file's content>]: ticket n claimed, its branch pushed, one file or a change of f, and its pull request, numbered n + 10
tk() { g issue create -R owner/code --title "t$1" --body x --label ticket; [ "$(cat "$T/gh/next")" = "$1" ] || fail "ticket $1 is numbered $(cat "$T/gh/next")"; g issue comment "$1" -R owner/code --body 'vid: claimed'
  c checkout -q -B "ticket-$1" origin/main; if [ -n "${2:-}" ]; then echo "$2" > "$T/s/f"; else echo "$1" > "$T/s/f$1"; fi; c add -A; c commit -qm "t$1"; c push -q origin "ticket-$1"; }
h() { c rev-parse "ticket-$1"; }
pr() { g pr create -R owner/code --head "ticket-$1" --base main --title x --body "ticket: #$1" $(case $1 in (2|5|6) echo --draft ;; esac); eval "P$1=$(cat "$T/gh/next")"; }
# ok <n> [<line>]: asked and accepted at its head
ok() { eval "p=\$P$1"; printf 'vid: decide %s\n' "$(h "$1")" > "$T/b"; g pr comment "$p" -R owner/code --body-file "$T/b"; printf 'vid: decision %s\nticket: accepted\n%s\n' "$(h "$1")" "${2:-ROW-1 accepted}" > "$T/b"; g pr comment "$p" -R owner/code --body-file "$T/b"; }
st() { eval "p=\$P$1"; cat "$T/gh/prs/$p/state"; }
mg() { RC=0; sh "$DM" merge "$1" > "$T/out" 2>&1 || RC=$?; }
till() { i=0; while ! eval "$1"; do i=$((i + 1)); [ "$i" -le 40 ] || fail "$2"; sleep 1; done; }
for n in 1 2 3 4 5 6; do case $n in 3) tk 3 mine ;; *) tk "$n" ;; esac; done; for n in 1 2 3 4 5 6; do pr "$n"; done
c checkout -q -B up origin/main; echo theirs > "$T/s/f"; c commit -qam 'main moves on'; c push -q origin up:main; c fetch -q origin
note conv conversation; echo 'engineer: ana' >> "$W/dm-note.txt"
# a helper on ticket 1, and an ended agent of ticket 2 whose clone stands
mkdir -p "$W/agents/builder-1/done" "$W/clones/builder-2-1"; echo 2 > "$W/agents/builder-1/ticket"; echo BU > "$W/agents/builder-1/role"; echo conversation > "$W/agents/builder-1/mode"; echo "$W/clones/builder-2-1" > "$W/agents/builder-1/clone"; cp -R "$W/agents/builder-1" "$W/agents/builder-3"; : > "$W/agents/builder-1/taken"; date +%s > "$W/agents/builder-1/start"
git clone -q -b ticket-1 "$T/code.git" "$W/clones/builder-1-1"; echo 'half a line' > "$W/clones/builder-1-1/wip"; printf 'ticket: 1\nrows: none\nthe job\n' > "$W/job"
sh "$DM" start fixer "$W/job" "$W/clones/builder-1-1" > "$T/out" 2>&1 || fail 'start'; A=$(head -n 1 "$T/out"); B0=$(git -C "$T/code.git" rev-parse refs/heads/ticket-1)
ok 2; ok 3; k=$(cat "$T/gh/issues/2/comments"/* "$T/gh/prs"/*/comments/* | cksum)
till '[ "$(st 2)" = MERGED ]' 'a ticket accepted while a helper works on another is not merged before the helper ends'
[ ! -d "$W/agents/$A/done" ] || fail 'the helper was ended for the merge'
git -C "$T/code.git" log -1 --format=%B main | grep -qx 'Role: MR' && [ "$(git -C "$T/code.git" rev-parse main^2)" = "$(h 2)" ] || fail 'the merge is not of the accepted head, or lacks its role'
till 'grep -q "^merged $(h 2), while $A worked$" "$W/tickets/2.txt" 2>/dev/null' "the record of ticket 2 does not hold the merge beside $A"
till 'grep -q "^not merged $(h 3): " "$W/tickets/3.txt" 2>/dev/null' 'a merge GitHub refuses is not in its record'; sleep 5
[ "$(grep -c "^owner/code pr merge $P3\$" "$T/gh/writes")" = 1 ] || fail "a merge GitHub refused is tried again beside the work: $(grep -c "pr merge $P3" "$T/gh/writes")"
[ "$(grep -c ' #3 is accepted and could not be merged beside other work: .' "$W/dm-report.txt")" = 1 ] && ! grep -q '#3 .*GitHub refused' "$W/dm-report.txt" || fail 'the reason a merge was refused beside the work is not in dm-report.txt once'
[ "$(cat "$W/clones/builder-1-1/wip")" = 'half a line' ] && [ "$(git -C "$W/clones/builder-1-1" symbolic-ref --short HEAD)" = ticket-1 ] && [ "$(git -C "$T/code.git" rev-parse refs/heads/ticket-1)" = "$B0" ] || fail "the helper's clone or branch was touched"
[ "$(cat "$T/gh/issues/2/comments"/* "$T/gh/prs"/*/comments/* | cksum)" = "$k" ] || fail 'something was posted for the merge'
[ -f "$W/agents/builder-3/taken" ] || fail "an ended agent of the merged ticket is left to be worked"
sh "$DM" list > "$T/out" 2>&1; grep -qx 'merged 2, its clones still here' "$T/out" && grep -q "^alive $A " "$T/out" || fail 'list does not name the merged ticket whose clean-up is owed'
sh "$DM" next > "$T/out" 2>&1; grep -qx 'merge 3' "$T/out" && ! grep -q ' 2$' "$T/out" || fail 'next after the merges'
sh "$DM" done "$A" 9 > /dev/null 2>&1 || fail 'done'; till '[ ! -d "$W/.beside" ]' 'the reading beside the helper did not end with it'
mg 6; [ "$RC" = 1 ] && grep -q '^not merged: no open pull request of #6 is accepted' "$T/out" && [ "$(st 6)" = OPEN ] || fail "a ticket nobody accepted ($RC)"
# with no work going on, nothing merges but next's own call: merge, again, an agent of the ticket at work, a known limit
ok 4; sleep 4; [ "$(st 4)" = OPEN ] || fail 'a ticket was merged with no work to stand beside'
rm -rf "$W/clones/builder-2-1"; sh "$DM" list > "$T/out" 2>&1; ! grep -q '^merged ' "$T/out" || fail 'list names a ticket already cleaned up'
printf 'ticket: 4\nrows: none\nthe job\n' > "$W/job"; sh "$DM" start fixer "$W/job" "$W/clones/builder-1-1" > "$T/out" 2>&1; A=$(head -n 1 "$T/out"); mg 4; [ "$RC" = 1 ] && grep -q "^not merged: $A still works on #4" "$T/out" || fail "a merge while an agent of the ticket works ($RC)"
sh "$DM" stop "$A" > /dev/null 2>&1
# a run of the ticket going on; an engineer's decision not taken; the head asked again, both past the list's first 100 comments
mkdir -p "$W/runs/r1"; printf 'ask pr-%s-abc\nstarted 2026-01-01T00:00:00Z\n' "$P4" > "$W/runs/r1/run.txt"; echo $$ > "$W/runs/r1/pid"; mg 4; [ "$RC" = 1 ] && grep -q 'runs/r1 of #4 still goes on' "$T/out" || fail "a merge while a run of the ticket goes on ($RC)"; rm -r "$W/runs/r1"
d=$T/gh/prs/$P4/comments; k=$(ls "$d" | wc -l | tr -d ' '); while [ "$k" -lt 101 ]; do k=$((k + 1)); echo 'DM: note' > "$d/$k"; done
printf 'EN: decision blue\nby: ana\n' > "$d/102"; mg 4; [ "$RC" = 1 ] && grep -q 'is not taken yet' "$T/out" || fail "a merge over an engineer's decision ($RC)"
printf 'DM: taken "EN: decision blue"\n' > "$d/103"; printf 'vid: decide %s\n' "$(h 4)" > "$d/104"; mg 4; [ "$RC" = 1 ] && grep -q 'asked again' "$T/out" && [ "$(st 4)" = OPEN ] || fail "a merge of a head asked again ($RC)"; printf 'vid: decision %s\nticket: accepted\n' "$(h 4)" > "$d/105"
mg 4; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = "merged $(h 4)" ] && [ "$(st 4)" = MERGED ] && [ "$(grep -v '^model: ' "$W/tickets/4.txt")" = "merged $(h 4)" ] || fail "merge ($RC)"
mg 4; [ "$RC" = 0 ] && grep -q '^merged already' "$T/out" && [ "$(grep -vc '^model: ' "$W/tickets/4.txt")" = 1 ] || fail "merge, once merged ($RC)"
# a note not taken goes with no merge: list says it until the record holds it taken; and a merge refused before the work beside it still gives its reason there
printf 'vid: tell 9 — note\nKnow this.\n\nby: RM\n' > "$T/b"; g issue comment 5 -R owner/code --body-file "$T/b"
ok 5 'ROW-7 known limit, ruled'; mg 5; [ "$RC" = 1 ] && grep -q 'known-limits.txt yet: ROW-7$' "$T/out" && [ "$(st 5)" = OPEN ] || fail "a known limit not in the list ($RC)"
echo 'ROW-7 ruled' > "$W/known-limits.txt"; [ "$(cat "$T/gh/prs/$P5/draft")" = true ] || fail 'a refused merge took the pull request out of draft'
mkdir "$T/nr"; printf '#!/bin/sh\n[ "$1 $2" != "pr ready" ] || { echo "no right to do that" >&2; exit 1; }\nexec "%s" "$@"\n' "$(command -v gh)" > "$T/nr/gh"; chmod +x "$T/nr/gh"
RC=0; PATH="$T/nr:$PATH" sh "$DM" merge 5 > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q '^not merged: .*draft' "$T/out" && grep -q "^not merged $(h 5): .*draft" "$W/tickets/5.txt" || fail "a draft GitHub does not let out ($RC)"
mg 5; [ "$RC" = 0 ] && [ "$(st 5)" = MERGED ] || fail "merge with its known limit listed ($RC)"
sh "$DM" list > "$T/out" 2>&1; grep -qx 'note 5 vid: tell 9 — note' "$T/out" || fail 'a note its merge went before is lost'; echo 'taken tell 9' >> "$W/tickets/5.txt"; sh "$DM" list > "$T/out" 2>&1; ! grep -q '^note ' "$T/out" || fail 'a note taken is still said'
grep -v ' #3 is accepted' "$W/dm-report.txt" > "$T/x"; cp "$T/x" "$W/dm-report.txt"; echo 'no backup for fixer-3: the case only' >> "$W/tickets/1.txt"; printf 'ticket: 1\nrows: none\nthe job\n' > "$W/job"; sh "$DM" start fixer "$W/job" "$W/clones/builder-1-1" > "$T/out" 2>&1 || fail 'start'; A=$(head -n 1 "$T/out"); x=$(sed -n 's/^not merged [0-9a-f]*: //p' "$W/tickets/3.txt" | tail -n 1)
till 'grep -qF " #3 is accepted and could not be merged beside other work: $x" "$W/dm-report.txt"' 'a merge refused before gives no reason'; sh "$DM" done "$A" 9 > /dev/null 2>&1; till '[ ! -d "$W/.beside" ]' 'the reading beside did not end'
# the loop: a pass at work, its dev manager alive
g issue edit 3 -R owner/code --add-label blocked; note cmd command; DM_AGENT_CLAUDE=$T/bin/claude; export DM_AGENT_CLAUDE; cp "$W/dm-note.txt" "$T/nl"
sh "$DM" loop "$T/nl" > "$T/loop" 2>&1 < /dev/null & LP=$!
till 'ls "$W/agents" 2>/dev/null | grep -q "^dev-manager-1$" && [ -s "$W/agents/dev-manager-1/pid" ]' 'the loop started no pass'; sleep 1; ok 6
till '[ "$(st 6)" = MERGED ]' 'a ticket accepted while a pass runs is not merged before the pass ends'
kill -0 "$(cat "$W/agents/dev-manager-1/pid")" 2>/dev/null && [ ! -d "$W/agents/dev-manager-1/done" ] || fail 'the pass was ended for the merge'
till 'grep -q "^merged $(h 6), while dev-manager-1 worked$" "$W/tickets/6.txt" 2>/dev/null && grep -q " #6 was merged while dev-manager-1 worked" "$W/dm-report.txt"' 'the loop does not say its merge'
echo 'dm-merge-beside: ok'
