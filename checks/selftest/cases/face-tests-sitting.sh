#!/bin/sh
# Purpose: selftest case — usability 3 (0.26.10.29.6, S9): the test list's sitting. Written from a fixture, convicts
# unless it holds the four sections in order ("The test list, counted" of figures with the values the session gives;
# "Look here first" with Keep it, Remove it and Change it, the last two with words, each entry at ViD's recommendation;
# "Kinds of failure ViD proposes to test for" with Keep it and Drop it, each starting at Keep it; "Asked on their own",
# its item asked on its own), its last line is "I approve the test list. I have not read it line by line.", an entry
# recommended "Remove it" is asked on its own, and a `look` line is refused in it (its section of that name already
# holds what needs the owner). A kind of failure without its line `Then:` is refused, and an empty "Look here first" says the script's
# own sentence (PA3-FIXES R1). Env: CHECKS.
# selftest-reads: the files skills/vid-test-inventory/SKILL.md — the skill text it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"
fail() { echo "face-tests-sitting: $*" >&2; exit 1; }
. "$CHECKS/selftest/fixtures/face.sh"
cat > X <<'L'
section counted
item rows | Tests in the list
value | 214
item owed | Owed to a later stage
value | 37
section look
item ROW-0007 | The unsubscribe test waits on your decision on the time bound
recommend | Keep it
item ROW-0012 | An owed test with no class
recommend | Change it: class it as a rule row
item ROW-0019 | The strength check finds the sign-up test cannot fail
recommend | Remove it: a stronger one replaces it
section kinds
item K1 | A digest sent twice
detail | People stop trusting it
detail | Then: the second one is not sent (ViD's choice: your spec does not say)
item K2 | A digest sent to an address that left
detail | A stranger reads it
detail | Then: nothing is sent to it, and the address is taken off the list
section alone
item W1 | Two failure clauses are narrowed by the review
detail | The sign-up rule, its second clause: narrowed, as your answer says
L
fc_run write tests X; [ "$RC" = 0 ] || fail "the test list's sitting refused: $OUT"
[ "$(fc_json "[(x['id'], x['kind'], x['title']) for x in d['sections']]")" = "[('counted', 'figures', 'The test list, counted'), ('look', 'list', 'Look here first'), ('kinds', 'list', 'Kinds of failure ViD proposes to test for'), ('alone', 'alone', 'Asked on their own')]" ] || fail "sections: $(fc_json "[(x['id'], x['kind'], x['title']) for x in d['sections']]")"
[ "$(fc_json "d['closing']")" = 'I approve the test list. I have not read it line by line.' ] || fail "last line: $(fc_json "d['closing']")"
[ "$(fc_json "[(a['label'], a['words']) for a in d['sections'][1]['acts']]")" = "[('Keep it', False), ('Remove it', True), ('Change it', True)]" ] || fail "Look here first's buttons: $(fc_json "[(a['label'], a['words']) for a in d['sections'][1]['acts']]")"
[ "$(fc_json "[a['label'] for a in d['sections'][2]['acts']]")" = "['Keep it', 'Drop it']" ] || fail 'the kinds of failure have other buttons'
[ "$(fc_json "[i['value'] for i in d['sections'][0]['items']]")" = "['214', '37']" ] || fail "the counts: $(fc_json "[i['value'] for i in d['sections'][0]['items']]")"
[ "$(fc_json "[(i['preset'], i['alone']) for i in d['sections'][1]['items']]")" = "[('keep', False), ('change:class it as a rule row', False), ('', True)]" ] || fail "Look here first starts: $(fc_json "[(i['preset'], i['alone']) for i in d['sections'][1]['items']]")"
[ "$(fc_json "[(i['preset'], i['presetBy']) for i in d['sections'][2]['items']]")" = "[('keep', 'standing'), ('keep', 'standing')]" ] || fail "the kinds start: $(fc_json "[(i['preset'], i['presetBy']) for i in d['sections'][2]['items']]")"
[ "$(fc_json "[i['alone'] for i in d['sections'][3]['items']]")" = '[True]' ] || fail 'the weakened clauses are not asked on their own'
cp .vid/face/sitting.json before
awk '{ print } /^recommend \| Keep it$/ { print "look | An open finding" }' X > Y
fc_run write tests Y; [ "$RC" != 0 ] || fail 'a look line was taken in the test list sitting'
cmp -s before .vid/face/sitting.json || fail 'a refused write changed the sitting'
# PA3-FIXES R1: each kind of failure says what the product then does; with nothing to decide, the script's own sentence
grep -v '^detail | Then: the second' X > Y; fc_run write tests Y; [ "$RC" != 0 ] && printf '%s' "$OUT" | grep -q 'K1.*Then:' || fail "a kind of failure without what the product does then was taken: $OUT"
cmp -s before .vid/face/sitting.json || fail 'a refused write changed the sitting'
fc_run draft tests Y; [ "$RC" = 0 ] || fail "a draft was held to it: $OUT"
awk '/^section look/ { print "empty look | There are no unresolved decisions."; s = 1; next } /^section / { s = 0 } !s' X > Y; fc_run write tests Y
[ "$(fc_json "d['sections'][1]['why']")" = 'ViD has listed no test that waits for a decision of yours. Where it chose for you, the kinds of failure below say so.' ] || fail "an empty Look here first says: $(fc_json "d['sections'][1]['why']")"
# after init the script writes no sitting: the skill has the same mark on the new and changed rows
S=$CHECKS/../skills/vid-test-inventory/SKILL.md; [ ! -f "$S" ] || [ "$(tr '\n' ' ' < "$S" | tr -s ' ' | grep -o "(ViD's choice: your spec does not say)" | wc -l | tr -d ' ')" = 2 ] || fail 'the mark of a choice of ViD does not stand at both places of the skill'
exit 0
