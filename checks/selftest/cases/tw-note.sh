#!/bin/sh
# Purpose: selftest case — a note, not an amendment, when no row changes (FP-P3 R3.2, R3.3, R3.5), GitHub auto, on TW's toy and the
# fake gh with S02's ticket (#2) open. A decision on ingest, a module of S02, owes `note 2`; github.sh tw-act note 2 posts one comment
# naming it added, logs `noted 2`, keeps the writing as noted-2.md, and due then owes nothing. A second decision owes a second note,
# against the noted writing: it names the new decision alone. checks/round.sh next, with stand-ins for what it calls, runs an owed
# note through tw-act and prints `noted 2`. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "tw-note: $*" >&2; cat "$T/out" "$T/due" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; W=$CHECKS/writer.sh; GS=$CHECKS/github.sh
due() { sh "$GS" spec-export > /dev/null 2>&1; sh "$GS" tw-sync > /dev/null 2>&1; sh "$W" due > "$T/due" 2>&1 || fail 'due failed'; }
last() { d=$T/gh/issues/$1/comments; k=$(ls "$d" 2>/dev/null | sort -n | tail -n 1); [ -n "$k" ] && cat "$d/$k"; }
tw_skel || fail 'the skeleton round failed'
tw_start S02 && tw_post step S02 || fail "S02's ticket failed"; [ "$TW_N" = 2 ] || fail "S02's ticket is #$TW_N"
printf -- '- **D-005** the ingest module keeps each raw page for a week | why: replays | enforced: convention | applies-to: ingest\n' >> DECISIONS.md
g commit -qam 'a module decision'; due
grep -qx 'note 2' "$T/due" || fail "a decision on a module of S02 owes no note: $(paste -sd ';' "$T/due")"
! grep -q '^amend 2$' "$T/due" || fail 'a decision on a module of S02 owes an amendment'
E=$(awk '$1 == "export" { v = $2 } END { print v }' .vid/tw/log)
sh "$GS" tw-act note 2 > "$T/out" 2>&1 || fail 'the note could not be posted'
grep -q 'noted ticket #2' "$T/out" || fail 'the post does not say it noted #2'
last 2 > "$T/c"
[ "$(head -n 1 "$T/c")" = "vid: note. At the spec export $E, what this ticket quotes beside its rows changed. No row of it changed: earlier results stand." ] || fail "the note's first line: $(head -n 1 "$T/c")"
grep -qx -- '- added: D-005: the ingest module keeps each raw page for a week | why: replays | enforced: convention | applies-to: ingest' "$T/c" || fail 'the note does not name D-005 added'
[ "$(tail -n 1 "$T/c")" = 'Each is in full in the spec repository at that export.' ] || fail "the note's last line: $(tail -n 1 "$T/c")"
grep -q "^noted 2 qhash=[0-9a-f]* export=$E at=" .vid/tw/log || fail 'the note is not logged'
[ -s .vid/tw/out/noted-2.md ] || fail 'the noted writing is not kept'
due; [ ! -s "$T/due" ] || fail "due owes something once noted: $(paste -sd ';' "$T/due")"
# a second decision: a second note, against the noted writing
printf -- '- **D-006** the digest module sends at six in the morning | why: commutes | enforced: convention | applies-to: digest\n' >> DECISIONS.md
g commit -qam 'a second module decision'; due; grep -qx 'note 2' "$T/due" || fail "the second decision owes no note: $(paste -sd ';' "$T/due")"
sh "$GS" tw-act note 2 > "$T/out" 2>&1 || fail 'the second note could not be posted'; last 2 > "$T/c"
grep -q '^- added: D-006: ' "$T/c" && ! grep -q 'D-005' "$T/c" || fail "the second note is not against the noted writing: $(cat "$T/c")"
[ "$(grep -c '^noted 2 ' .vid/tw/log)" = 2 ] || fail 'the second note is not logged'
# the round runs an owed note as it runs tell, and prints noted
mkdir -p "$T/p/checks" "$T/p/.vid/tw"; cd "$T/p"
cp "$CHECKS/round.sh" "$CHECKS/lib.sh" "$CHECKS/event.sh" checks/
stub() { printf '#!/bin/sh\n# Purpose: a stand-in for checks/%s.sh, recording its call\necho "%s $*" >> .vid/order\n%s\nexit 0\n' "$1" "$1" "${2:-}" > "checks/$1.sh"; }
stub github 'case $1 in tw-sync) echo "ViD github: sync main=none open tickets none" ;; tw-act) echo "ViD github: noted ticket #$3" ;; esac'
stub writer 'case $1 in due) echo "note 2" ;; esac'
stub close; stub grade; stub walk; stub queue; stub decide; stub decisions
printf '#!/bin/sh\n# Purpose: a stand-in for checks/plan.sh, refusing every start\necho "plan $*" >> .vid/order\nexit 1\n' > checks/plan.sh
printf 'run: active\nsession: S1\nmode: tickets\nstage: 1\n\n## The plan\n\n```vid-plan\nstep S01 | name: one | modules: app | builds-on: - | rows: ROW-001\n```\n' > .vid/RUN-STATE.md
printf 'repo: owner/code\nlabels-prefix:\n' > .vid/tw/settings
RC=0; sh checks/round.sh next > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next exited $RC"
grep -q '^github tw-act note 2$' .vid/order || fail "the round did not run the owed note: $(tr '\n' ';' < .vid/order)"
grep -qx 'noted 2' "$T/out" || fail "the round does not print noted 2: $(cat "$T/out")"
ct_posts auto   # each message left on GitHub has its form in the contract
echo 'tw-note: ok'
