#!/bin/sh
# Purpose: selftest case — `## Read this first`, the section the ticket writer puts after a ticket's header from ViD's records, on the
# ticket writer's toy (fixtures/tw-toy.sh), in GitHub auto and GitHub manual. With no record the ticket has no such section and its hash
# is of the sections it always was of. A readiness record planted after S02's ticket went out, whose text holds no section, owes no note
# and no amendment. A ticket written then holds each part from its record: what else applies; what was open and how it was settled, the
# owner's answer in their words, a door's draft followed to the one that replaced it, a line of the architecture among the texts of a point and of what else applies, a point about the plan's modules and a mark for a technical design left out, and one of a row it does not hold; the facts, a decision
# labelled fact and the Service: and Old data: lines a note of one of its rows names, no other line of either. No path, secret, pointer or
# command of a record reaches it, and the writer's own check passes over the section and refuses one planted in it. In GitHub auto a
# point settled after S03's ticket, which holds the section, went out owes one note, which quotes the line added and the line gone and is
# owed no more once posted; in GitHub manual nothing is owed, and the amendment written holds it. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
W=$CHECKS/writer.sh; GS=$CHECKS/github.sh; M=auto; H='## Read this first'
fail() { echo "ticket-top: $M: $*" >&2; cat "$T/out" "$T/due" "$T/werr" "$T/post" 2> /dev/null | tail -n 12 >&2; exit 1; }
ap() { [ "$M" = auto ] || git rev-parse HEAD > .vid/tw/applied; }   # in GitHub manual, the commit the team has
due() { { sh "$GS" spec-export && sh "$GS" tw-sync; } > /dev/null 2>&1 || fail 'no export'; sh "$W" due > "$T/due" 2>&1 || fail 'due failed'; }
top() { awk -v h="$H" '$0 == h { on = 1; next } on && /^## / { exit } on' "$1"; }
part() { top "$1" | awk -v p="*$2*" '$0 == p { on = 1; next } on && /^\*[A-Z]/ { exit } on && NF'; }
holds() { part "$TW_F" "$1" | grep -qxF -- "$2" || fail "the part '$1' does not hold: $2 — it is: $(part "$TW_F" "$1")"; }
lacks() { ! top "$TW_F" | grep -qF -- "$1" || fail "the section holds: $1"; }
for M in auto manual; do T=$T0/$M; mkdir "$T"; tw_toy "$T/toy" > "$T/out" 2>&1 || fail 'no toy'
  [ "$M" = auto ] || { TW_WORDS='Yes, send it'; printf 'setup-answered key=github-mode value="manual" words="by hand" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup; }
  pt_set ROW-019 "$(grep '^ROW-019 |' INVENTORY.md) | cases: [1] a digest of one job; [2] a digest of no job"; g commit -qam 'cases'; ap; tw_ratify 'Yes, publish it' || fail 'no ratification'
  tw_skel || fail 'the skeleton round failed'; tw_start S02 && tw_post step S02 || fail "S02's ticket failed"; N2=$TW_N
  ! grep -qF "$H" "$TW_F" || fail 'a ticket with no record has the section'
  QH=$(awk '/^## / { s = substr($0, 4); next } s == "Header" && /^- (kind|step|rows|earlier work):/ { print; next } s ~ /^(The step|Rows|Requirements|Decisions|Rules that bear on these rows|Laws|Non-goals|Rows a ruling reached|Grading checklist and records|Golden sets|The stack and hosting)$/' "$TW_F" | git hash-object --stdin | cut -c1-12)
  sed -n 1p "${TW_F%.md}.meta" | grep -q " qhash=$QH " || fail 'its hash is not the hash it always was'
  due; [ ! -s "$T/due" ] || fail 'a ticket with no record owes something'
  # the readiness record, then nothing owed to a ticket already out
  mkdir -p .vid/decide/queue .vid/plan; printf '2026-12-01T01:00:00Z\town:1\t-\tone day; no longer, whatever the plan\towner\tanswered\n' > .vid/decide/queue/answers
  cat > .vid/plan/ready <<'R'
finding S02 1 number ROW-001 | technical | how often the feed is read
settled S02 1 none - at=2026-12-01T00:00:00Z | the hour the settings give
applies S02 ROW-001 D-003 | the saved state is one line
finding S03 1 number ROW-007 | product | how long the unsubscribe page keeps the address.
settled S03 1 question own:1 at=2026-12-01T00:00:00Z | asked
settled S03 1 none - at=2026-12-01T02:00:00Z | the answer is enough
finding S03 2 case ROW-019 [2] | the list of digests with no job | ROW-001, REQ-001
settled S03 2 decision D-004 at=2026-12-01T02:00:00Z | none is sent; see `src/app/mail.ts` and .vid/tw/log, run --all with KEY=abc or ghp_abcdEFGH1234567890abcdEFGH12 when >= 2 and/or < 5
finding S03 3 contradiction D-004 A-005 RULE-001 | technical | plain words against a link
settled S03 3 plan 20261201T000000Z-x at=2026-12-01T02:00:00Z | the footer goes first
finding S03 4 world ROW-010 | a real mailbox | none
settled S03 4 question own:2 at=2026-12-01T02:00:00Z | asked
finding S03 5 seam SEAM-001 | probe: owed
settled S03 5 none - at=2026-12-01T02:00:00Z | tried on the test site
finding S03 6 modules | digest
finding S03 9 design ROW-006 | once | "every page" (REQ-012) | looked in the plan | S04 | How is it kept?
settled S03 6 plan 20261201T000000Z-x at=2026-12-01T02:00:00Z | the digest too
finding S03 8 number ROW-014 | product | how long a search is kept
finding S03 10 contradiction ARCHITECTURE ARCHITECTURE ROW-019 | technical | the web pages send the digest mail, and only the mail worker may send mail
finding S03 11 contradiction ARCHITECTURE D-004 ROW-019 | technical | the mail worker writes the footer, and the web pages write it
settled S03 11 question own:3 at=2026-12-01T00:00:00Z | asked
finding S03 12 contradiction ARCHITECTURE ARCHITECTURE ROW-007 | technical | the web pages keep the address, and only the store may keep one
settled S03 12 question own:1 at=2026-12-01T00:00:00Z | asked
applies S03 ROW-019 ARCHITECTURE | only the mail worker calls the mail provider
finding S03 7 number ROW-017 | technical | a row of another step
applies S03 ROW-019 D-002 | it is one click | and no sign-in
applies S03 ROW-019 D-002 | it is one click, with no sign-in
applies S03 ROW-006 D-088 | a decision that is gone
applies S03 ROW-017 D-001 | a row of another step
R
  OC='owner chose'   # an owner's quote, put together here so that this file holds none
  printf 'settled S03 1 none - at=2026-12-01T03:00:00Z | %s "one day"\n' "${OC% chose}:" >> .vid/plan/ready
  printf 'settled S03 8 door 1 at=2026-12-01T02:00:00Z | the %s "a year"\n' "$OC" >> .vid/plan/ready
  mkdir -p .vid/decide/drafts/1 .vid/decide/drafts/2; echo x > .vid/decide/drafts/1/base; echo 2 > .vid/decide/drafts/1/replaced; echo x > .vid/decide/drafts/2/landed
  due; [ ! -s "$T/due" ] || fail 'a ticket already out with no section owes something for this release'
  # the facts
  printf '\n## What the tests need\n\n- Service: SEAM-001 — asked ; answers: yes, no, late: an hour\n- Service: SEAM-002 — asked ; answers: a page\n- Old data: the saved-search file — missing: its day\n- Old data: the old footer list — doubled: two lines\n' >> ARCHITECTURE.md
  printf 'N-1 | REQ-002 | a bounce of SEAM-001 comes an hour late | end: ROW-010 (1), ROW-019 [2]\nN-2 | REQ-001 | a page of SEAM-002 is cut | end: ROW-005\nN-3 | REQ-012 | the old footer list holds two lines | end: ROW-019\n' > NOTES.md
  printf -- '- **D-005** the mail service answers within a minute on weekdays | why: told by the team | enforced: convention | label: fact | applies-to: ROW-006\n- **D-006** the search engine drops accents | why: told by the team | enforced: convention | label: fact | applies-to: ROW-017\n' >> DECISIONS.md
  g add -A; g commit -qm 'the facts'; ap; tw_ratify 'Yes, the facts too' || fail 'the facts were not ratified'; due
  tw_start S03 || fail 'S03 was not admitted'; tw_post step S03 || fail "S03's ticket failed"; N3=$TW_N
  [ "$(grep -n '^## ' "$TW_F" | head -n 3 | cut -d: -f2- | paste -sd, -)" = '## Header,## Read this first,## The step' ] || fail 'the section does not stand after the header'
  holds 'What else applies' '- ROW-019, ARCHITECTURE: only the mail worker calls the mail provider.'
  holds 'What else applies' '- ROW-019, D-002: it is one click, with no sign-in.'; lacks 'How is it kept'; lacks 'ROW-006: not tried'; lacks D-088; lacks 'another step'; lacks 'and no sign-in'
  O='What was open, and how it was settled'
  holds "$O" '- ROW-007: the spec did not say: how long the unsubscribe page keeps the address. The product owner answered: "one day; no longer, whatever the plan". No change was needed: the product owner: one day.'
  holds "$O" '- D-004, A-005, RULE-001: two texts did not agree: plain words against a link. Settled by a change of the plan: the footer goes first.'
  holds "$O" '- ARCHITECTURE, ARCHITECTURE, ROW-019: two texts did not agree: the web pages send the digest mail, and only the mail worker may send mail. Still open.'
  holds "$O" '- ARCHITECTURE, D-004, ROW-019: two texts did not agree: the mail worker writes the footer, and the web pages write it. Asked of the product owner: no answer yet.'
  holds "$O" '- ARCHITECTURE, ARCHITECTURE, ROW-007: two texts did not agree: the web pages keep the address, and only the store may keep one. The product owner answered: "one day; no longer, whatever the plan".'
  holds "$O" '- ROW-010: it needs what is not built: a real mailbox. Asked of the product owner: no answer yet.'
  holds "$O" '- ROW-014: the spec did not say: how long a search is kept. Settled by a change of the spec: the product owner chose: a year.'
  holds "$O" '- SEAM-001: not tried for real yet. No change was needed: tried on the test site.'
  part "$TW_F" "$O" | grep -qF -- '- ROW-019 [2]: it names the list of digests with no job, looked for in ROW-001, REQ-001. Settled by D-004: none is sent; see' || fail "the case point: $(part "$TW_F" "$O")"
  part "$TW_F" "$O" | grep -qF -- 'when at least 2 or under 5' || fail 'the marks of a record are not put in words'
  for x in src/app mail.ts .vid/ '`' --all KEY= ghp_ 'the digest too'; do lacks "$x"; done
  holds Facts '> - **D-005** the mail service answers within a minute on weekdays | why: told by the team | enforced: convention | label: fact | applies-to: ROW-006'
  holds Facts '> - Service: SEAM-001 — asked ; answers: yes, no, late: an hour'; holds Facts '> - Old data: the old footer list — doubled: two lines'
  lacks SEAM-002; lacks 'saved-search file'; lacks accents; lacks 'Not shown here'; lacks 'Also shown here'
  sh "$W" check "$TW_F" > "$T/out" 2>&1 || fail "the ticket does not pass the writer's check"
  # the writer's refusals run over the section
  awk -v h="$H" '{ print } $0 == h { print "\n- see src/app/mail.ts" }' "$TW_F" > "$T/planted"; RC=0; sh "$W" check "$T/planted" > "$T/out" 2>&1 || RC=$?
  [ "$RC" = 1 ] && grep -q 'a file path — src/app/mail.ts' "$T/out" || fail 'the check does not read the section'
  # a point settled once the ticket is out
  due; ! grep -q " $N3\$" "$T/due" || fail 'S03 owes something once posted'
  printf 'settled S03 4 none - at=2026-12-02T02:00:00Z | a mailbox of the team is used, as the %s "theirs"\n' "$OC" >> .vid/plan/ready; due
  if [ "$M" = auto ]; then grep -qx "note $N3" "$T/due" || fail 'a point settled owes no note'; ! grep -q "^amend $N3" "$T/due" || fail 'a point settled owes an amendment'
    sh "$GS" tw-act note "$N3" > "$T/out" 2>&1 || fail 'the note could not be posted'
    C=$T/gh/issues/$N3/comments; C=$C/$(ls "$C" | sort -n | tail -n 1)
    grep -qxF -- "- $O, added: ROW-010: it needs what is not built: a real mailbox. No change was needed: a mailbox of the team is used, as the product owner chose: theirs." "$C" || fail "the note does not quote the line added: $(cat "$C")"
    grep -qxF -- "- $O, no longer there: ROW-010: it needs what is not built: a real mailbox. Asked of the product owner: no answer yet." "$C" || fail 'the note does not quote the line gone'
    ! grep -q 'ROW-007' "$C" || fail 'the note quotes a line that did not change'; due; ! grep -q " $N3\$" "$T/due" || fail 'the note is owed again'
  else ! grep -q " $N3\$" "$T/due" || fail 'GitHub manual owes something for the section'
    TW_F=$(sh "$W" write amend "$N3" 2> "$T/werr") || fail 'the amendment was not written'; holds "$O" '- ROW-010: it needs what is not built: a real mailbox. No change was needed: a mailbox of the team is used, as the product owner chose: theirs.'; fi
  TW_F=$(sh "$W" write amend "$N2" 2> "$T/werr") || fail "S02's amendment was not written"
  holds 'What else applies' '- ROW-001, D-003: the saved state is one line.'; holds "$O" '- ROW-001: the spec did not say: how often the feed is read. No change was needed: the hour the settings give.'
  cd "$T0"; done
echo 'ticket-top: ok'
