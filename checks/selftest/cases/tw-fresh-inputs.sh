#!/bin/sh
# Purpose: selftest case — a ticket file written before its handed records or the spec moved reads stale (writer.sh fresh). On TW's
# toy, a CLAUDE.md with an Import law committed, the skeleton round done and S02 admitted, S02's step ticket written: (a) with
# nothing changed it reads fresh; (b) a `row … accepted` line appended to .vid/tw/handed after it was written, it reads stale,
# "the handed records moved"; (c) written again, then a committed edit of CLAUDE.md's law, it reads stale, "the spec moved";
# (d) written again, its meta without the line that records those two inputs (a file written before they were recorded), it
# reads stale; written again, fresh; (e) S02's ticket posted (#2, GitHub auto) and a decision on its module committed, the note
# owed to #2 likewise: fresh, stale after a handed line, fresh written again, stale after a law edit. Env: CHECKS.
# selftest-reads: its fixture alone — TW's toy, built in a scratch folder
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "tw-fresh-inputs: $*" >&2; cat "$T/out" "$T/werr" "$T/sk" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; W=$CHECKS/writer.sh
printf '# JobDigest — CLAUDE.md (a stand-in)\n\n## Import law\n\nEvery module imports only the modules it names.\n' > CLAUDE.md; g add CLAUDE.md; g commit -qm 'the law'
tw_ratify 'Yes, publish it' || fail 'the plan was not ratified again'
tw_skel || fail 'the skeleton round failed'
tw_start S02 || fail 'S02 was refused'
wr() { F=$(sh "$W" write step S02 2> "$T/werr") || fail "S02's ticket was refused"; }
fr() { RC=0; sh "$W" fresh "$F" > "$T/out" 2>&1 || RC=$?; }
# (a) nothing changed: fresh
wr; fr; [ "$RC" = 0 ] || fail "(a) a ticket with nothing changed reads stale: $(cat "$T/out")"
# (b) a handed line appended
tw_hand 'row ROW-001 accepted'; fr
[ "$RC" = 1 ] || fail '(b) a ticket written before a row was accepted reads fresh'
grep -q 'the handed records moved' "$T/out" || fail "(b) the stale line does not name the handed records: $(cat "$T/out")"
# (c) a committed law edit
wr; fr; [ "$RC" = 0 ] || fail "(c) the ticket written again reads stale: $(cat "$T/out")"
printf 'Every module keeps its own data.\n' >> CLAUDE.md; g commit -qam 'the law, edited'; fr
[ "$RC" = 1 ] || fail '(c) a ticket written before a law edit reads fresh'
grep -q 'the spec moved' "$T/out" || fail "(c) the stale line does not name the spec: $(cat "$T/out")"
# (d) a meta from before: stale once
wr; sed -n 1p "${F%.md}.meta" > "$T/m1"; grep -v '^inputs ' "${F%.md}.meta" | sed 1d >> "$T/m1"; cat "$T/m1" > "${F%.md}.meta"; fr
[ "$RC" = 1 ] || fail '(d) a ticket whose meta records neither input reads fresh'
wr; fr; [ "$RC" = 0 ] || fail "(d) the ticket written again reads stale: $(cat "$T/out")"
# (e) a note's meta records the same two inputs
tw_post step S02 || fail "S02's ticket could not be posted: $(cat "$T/post")"; N=$TW_N
printf -- '- **D-005** the ingest module keeps each raw page for a week | why: replays | enforced: convention | applies-to: ingest\n' >> DECISIONS.md
g commit -qam 'a module decision'; sh "$CHECKS/github.sh" spec-export > /dev/null 2>&1; sh "$CHECKS/github.sh" tw-sync > /dev/null 2>&1
wn() { F=$(sh "$W" write note "$N" 2> "$T/werr") || fail "the note of #$N was refused"; F=$(printf '%s\n' "$F" | tail -n 1); }
fn() { RC=0; sh "$W" fresh "$F" "$N" > "$T/out" 2>&1 || RC=$?; }
wn; fn; [ "$RC" = 0 ] || fail "(e) a note with nothing changed reads stale: $(cat "$T/out")"
tw_hand 'row ROW-001 accepted'; fn
[ "$RC" = 1 ] && grep -q 'the handed records moved' "$T/out" || fail "(e) a note written before a handed line reads fresh: $(cat "$T/out")"
wn; fn; [ "$RC" = 0 ] || fail "(e) the note written again reads stale: $(cat "$T/out")"
printf 'Every module logs its own errors.\n' >> CLAUDE.md; g commit -qam 'the law, edited again'; fn
[ "$RC" = 1 ] && grep -q 'the spec moved' "$T/out" || fail "(e) a note written before a law edit reads fresh: $(cat "$T/out")"
exit 0
