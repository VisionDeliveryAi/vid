#!/bin/sh
# Purpose: selftest case — the skeleton ticket quotes ARCHITECTURE.md's "What the tests need" (writer.sh stack()). On TW's toy
# (fixtures/tw-toy.sh), GitHub auto, its ARCHITECTURE.md given a section whose heading only begins with the section's
# (no such section): (c) the skeleton ticket is byte for byte the one a copy of the
# writer whose stack() is the unchanged one (the stack and the hosting alone) writes, its qhash the same; the skeleton then
# posted and closed, S02's step ticket written; the section added to ARCHITECTURE.md (its heading ending in a tab; followed by another section,
# never quoted) and committed: (d) S02's step ticket is the same but for the export it names, its qhash the same; (a) the skeleton
# ticket's "The stack and hosting" holds, after the hosting, a blank line, the lead line (the ticket builds every test-only
# door the section names, each off on production), a blank line and the section's lines quoted, and nothing of the section
# after it; (e) `writer.sh check` passes it. On the form fixture's toy (fixtures/form.sh), GitHub manual: (b) the same
# section, committed and applied, quoted the same way in the skeleton ticket, which the check passes. Env: CHECKS.
# selftest-reads: the files checks/writer.sh — stack()'s text, replaced by the base's in a copy for the unchanged writer
set -eu
unset VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0/a; mkdir -p "$T"
. "$CHECKS/selftest/fixtures/form.sh"
fail() { echo "tw-skeleton-testability: $*" >&2; cat "$T/out" "$T/werr" "$T/post" >&2 2>/dev/null; exit 1; }
sec() { awk -v s="## $2" '$0 == s { on = 1; next } on && /^## / { exit } on' "$1"; }
kv() { sed -n 1p "$1" | tr ' ' '\n' | sed -n "s/^$2=//p"; }
W=$CHECKS/writer.sh; GS=$CHECKS/github.sh
LEAD='What the tests need from the design, decided at init. This ticket builds every test-only door it names, each off on production:'
# the section a project's ARCHITECTURE.md holds, made up for the toy, and another section after it
cat > "$T0/need" <<'EOF'

- Starting state: a saved search and its digests are made through the product's own forms and the ingest, the clock set first.
- Observed at: the pages a reader sees; a digest sent is read from the mail fake's record of what it was sent.
- Faults planted in: the digest and ingest modules above; the mail provider's own delivery is proved where it runs.
- Time and outside services: the product reads the time only through the one test clock, and sends mail only through the digest module, its fake in tests, which can refuse, time out or answer late.
- Test-only door: the clock control, which sets and moves the test clock; on by the test switch alone, never offered on production.
- Test-only door: the mail fake setting, which puts the mail fake in the mail provider's place; on by the test switch alone, never offered on production.

EOF
addneed() { { printf '\n## What the tests need\t\n'; cat "$T0/need"; printf '## Later notes\n\nA line after the section, never quoted.\n'; } >> ARCHITECTURE.md; g add ARCHITECTURE.md; g commit -qm 'what the tests need'; }
# want <ticket>: "The stack and hosting" holds, after the hosting's quote, a blank line, the lead line, a blank line and the
# section quoted, and nothing else
want() { sec "$1" 'The stack and hosting' > "$T0/sh"
  awk '/^The hosting, decided at init:/ { h = 1; next } d { print; next } h && /^>/ { q = 1; next } h && q { d = 1; print }' "$T0/sh" > "$T0/after"
  { printf '\n%s\n\n' "$LEAD"; sed 's/^/> /; s/^> $/>/' "$T0/need"; echo; } > "$T0/exp"
  cmp -s "$T0/after" "$T0/exp" || { diff "$T0/exp" "$T0/after" >&2 || true; return 1; }
  ! grep -q 'never quoted' "$1"; }
# the unchanged writer: a copy of checks/ whose writer.sh holds the stack() of before the section
cat > "$T0/stack0" <<'EOF'
stack() { printf 'The stack, decided at init:\n\n'; { git show "$AT:BASELINE.md" 2>/dev/null || true; } | awk '/^## Stack[ \t]*$/ { on = 1; next } on && /^## / { exit } on' > "$T/sk"; q_ "$T/sk"
  printf '\nThe hosting, decided at init:\n\n'; sed -n '/^```vid-hosting[[:space:]]*$/,/^```[[:space:]]*$/p' "$T/arch" | grep -v '^```' > "$T/ho" || true; q_ "$T/ho"; }
EOF
B=$T0/checks0; cp -R "$CHECKS" "$B"
awk -v S="$T0/stack0" 'sk && /^[ \t]/ { next } { sk = 0 } /^stack\(\) \{/ { while ((getline l < S) > 0) print l; sk = 1; next } { print }' "$CHECKS/writer.sh" > "$B/writer.sh"
[ "$(grep -c '^stack() {' "$B/writer.sh")" = 1 ] && ! grep -q 'What the tests need from the design' "$B/writer.sh" || fail "the unchanged writer's copy was not made"
# GitHub auto
tw_toy "$T/toy"
printf '\n## What the tests need, a later draft\n\n- Test-only door: none yet.\n' >> ARCHITECTURE.md; g add ARCHITECTURE.md; g commit -qm 'a heading like the section'"'"'s'
tw_ratify 'Yes, publish it' || fail 'the plan was not ratified again'
sh "$GS" spec-setup > "$T/out" 2>&1 && sh "$GS" tw-sync >> "$T/out" 2>&1 && tw_start S01 || fail 'S01 could not be started'
# (c) no section: the skeleton ticket as the unchanged writer writes it
F=$(sh "$W" write skeleton 2> "$T/werr") || fail 'the skeleton ticket was refused'; cp "$F" "$T0/k.md"; cp "${F%.md}.meta" "$T0/k.meta"
F0=$(sh "$B/writer.sh" write skeleton 2> "$T/werr") || fail "the unchanged writer refused the skeleton ticket"
cmp -s "$T0/k.md" "$F0" || { diff "$F0" "$T0/k.md" >&2 || true; fail '(c) with no section the skeleton ticket is not the unchanged writer'"'"'s'; }
[ -n "$(kv "$T0/k.meta" qhash)" ] && [ "$(kv "$T0/k.meta" qhash)" = "$(kv "${F0%.md}.meta" qhash)" ] || fail "(c) the qhash differs: $(kv "$T0/k.meta" qhash), $(kv "${F0%.md}.meta" qhash)"
! grep -qF "$LEAD" "$T0/k.md" || fail '(c) the lead line is printed with no section'
# the skeleton posted and closed; S02's step ticket with no section
tw_post skeleton || fail 'the skeleton ticket was not posted'
for l in 'engines chromium firefox' 'row ROW-003 accepted' 'row ROW-004 accepted' 'closed S01' 'candidate 0' 'staged 0'; do tw_hand "$l"; done
tw_close "$TW_N"; sh "$GS" tw-sync > "$T/out" 2>&1 || fail 'tw-sync failed'
tw_start S02 || fail 'S02 was refused'; F=$(sh "$W" write step S02 2> "$T/werr") || fail "S02's ticket was refused"
E0=$(kv "${F%.md}.meta" export); cp "$F" "$T0/s.md"; cp "${F%.md}.meta" "$T0/s.meta"
# the section added and exported
addneed; tw_ratify 'Yes, publish it' || fail 'the plan was not ratified again'; sh "$GS" spec-export > "$T/out" 2>&1 && sh "$GS" tw-sync >> "$T/out" 2>&1 || fail 'the export or tw-sync failed'
# (d) S02's step ticket: the same, but for the export it names
F=$(sh "$W" write step S02 2> "$T/werr") || fail "S02's ticket was refused with the section"; E1=$(kv "${F%.md}.meta" export)
[ -n "$E0" ] && [ -n "$E1" ] && [ "$E0" != "$E1" ] || fail "the export did not move ($E0, $E1)"
sed "s/$E0/EXPORT/g" "$T0/s.md" > "$T0/s0"; sed "s/$E1/EXPORT/g" "$F" > "$T0/s1"
cmp -s "$T0/s0" "$T0/s1" || { diff "$T0/s0" "$T0/s1" >&2 || true; fail "(d) S02's step ticket changed with the section"; }
[ "$(kv "$T0/s.meta" qhash)" = "$(kv "${F%.md}.meta" qhash)" ] || fail "(d) S02's qhash changed with the section"
! grep -qF 'Test-only door' "$F" || fail '(d) the step ticket quotes the section'
# (a) the skeleton ticket with the section
F=$(sh "$W" write skeleton 2> "$T/werr") || fail 'the skeleton ticket was refused with the section'
want "$F" || fail '(a) the auto skeleton ticket does not quote the section after the hosting, under the lead line'
[ "$(kv "${F%.md}.meta" qhash)" != "$(kv "$T0/k.meta" qhash)" ] || fail '(a) the section is outside the qhash'
# (e) the check passes it
sh "$W" check "$F" > "$T/out" 2>&1 || fail '(e) writer.sh check refuses the skeleton ticket that quotes the section'
# (b) GitHub manual: the same section, committed and applied
T=$T0/b; mkdir -p "$T"; fm_toy "$T/toy" || fail 'the form toy could not be made'
addneed; git rev-parse HEAD > .vid/tw/applied; tw_ratify 'Yes, publish it' || fail '(b) the plan was not ratified again'
fm_prep S01 || fail '(b) the skeleton ticket was not written under GitHub manual'
grep -qx -- '- kind: skeleton' "$FM_F" || fail '(b) not a skeleton ticket'
want "$FM_F" || fail '(b) the manual skeleton ticket does not quote the section after the hosting, under the lead line'
sh "$W" check "$FM_F" > "$T/out" 2>&1 || fail '(b) writer.sh check refuses the manual skeleton ticket that quotes the section'
exit 0
